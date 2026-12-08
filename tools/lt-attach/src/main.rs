//! `lt-attach` — prijungia mod DLL prie jau veikiančio proceso (pvz., `larp.exe`).
//!
//! Skirtingai nuo `lt-inject`, jis nepaduoda komandinės eilutės ir nelaukia proceso
//! pabaigos: tik atidaro procesą pagal PID, suleidžia kiekvieną nurodytą DLL per
//! `LoadLibraryW` ir išeina. Skirtas launcher'iui, kuris paleidžia LARP jo paties
//! `launch.ps1` keliu, o modus įkelia jau startavus `larp.exe`.
//!
//! Naudojimas: `lt-attach <pid> <dll> [dll...]`.

use std::ffi::c_void;
use std::process::exit;

use windows_sys::Win32::Foundation::{CloseHandle, GetLastError, HANDLE};
use windows_sys::Win32::System::Diagnostics::Debug::WriteProcessMemory;
use windows_sys::Win32::System::LibraryLoader::{GetModuleHandleW, GetProcAddress};
use windows_sys::Win32::System::Memory::{
    VirtualAllocEx, VirtualFreeEx, MEM_COMMIT, MEM_RELEASE, MEM_RESERVE, PAGE_READWRITE,
};
use windows_sys::Win32::System::Threading::{
    CreateRemoteThread, GetExitCodeThread, OpenProcess, WaitForSingleObject, INFINITE,
    PROCESS_CREATE_THREAD, PROCESS_QUERY_INFORMATION, PROCESS_VM_OPERATION, PROCESS_VM_READ,
    PROCESS_VM_WRITE,
};

type LoadLibraryW = unsafe extern "system" fn() -> isize;

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

fn die(msg: &str) -> ! {
    eprintln!("lt-attach: {msg}");
    exit(1);
}

/// `LoadLibraryW` adresas iš savo kernel32 (target'e jis tas pats — ASLR per sistemą).
fn load_library_w() -> Option<LoadLibraryW> {
    // SAFETY: nuolatinė sistemos biblioteka, jau sukrauta šiame procese.
    let kernel32 = unsafe { GetModuleHandleW(wide("kernel32.dll").as_ptr()) };
    if kernel32.is_null() {
        return None;
    }
    // SAFETY: galiojanti kernel32 rankena ir NUL-užbaigtas pavadinimas.
    unsafe { GetProcAddress(kernel32, b"LoadLibraryW\0".as_ptr()) }
}

/// Suleidžia DLL į procesą ir grąžina `LoadLibraryW` rezultatą (modulio rankeną).
fn inject(process: HANDLE, dll: &str) -> Result<usize, String> {
    let path = wide(dll);
    let bytes = path.len() * 2;
    // SAFETY: procesas — galiojanti OpenProcess rankena; commit+reserve po vieną puslapį.
    let remote = unsafe {
        VirtualAllocEx(process, std::ptr::null(), bytes, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE)
    };
    if remote.is_null() {
        return Err(format!("VirtualAllocEx klaida {}", unsafe { GetLastError() }));
    }
    let outcome = inject_at(process, remote, path.as_ptr(), bytes);
    // SAFETY: `remote` — ką tik VirtualAllocEx išskirtas regionas; su MEM_RELEASE dydis 0.
    unsafe { VirtualFreeEx(process, remote, 0, MEM_RELEASE) };
    outcome
}

/// `LoadLibraryW(remote kelias)` nuotoliniu thread'u ir laukia jo pabaigos.
fn inject_at(process: HANDLE, remote: *mut c_void, path: *const u16, bytes: usize) -> Result<usize, String> {
    // SAFETY: remote buferis bent `bytes` dydžio; šaltinis — `path` su ta pačia NUL pabaiga.
    if unsafe { WriteProcessMemory(process, remote, path.cast(), bytes, std::ptr::null_mut()) } == 0 {
        return Err(format!("WriteProcessMemory klaida {}", unsafe { GetLastError() }));
    }
    let Some(load_library_w) = load_library_w() else {
        return Err("LoadLibraryW adresas nerastas".into());
    };
    let mut tid: u32 = 0;
    // SAFETY: start rutina — LoadLibraryW; jos argumentas — remote kelias su NUL pabaiga.
    let thread = unsafe {
        CreateRemoteThread(
            process,
            std::ptr::null(),
            0,
            Some(std::mem::transmute::<LoadLibraryW, unsafe extern "system" fn(*mut c_void) -> u32>(
                load_library_w,
            )),
            remote,
            0,
            &mut tid,
        )
    };
    if thread.is_null() {
        return Err(format!("CreateRemoteThread klaida {}", unsafe { GetLastError() }));
    }
    // SAFETY: laukiame paties sukurto thread'o — kol LoadLibraryW grįš. Buferis atlaisvinamas
    // tik po to, kad thread'as jo nenaudotų po free.
    unsafe { WaitForSingleObject(thread, INFINITE) };
    let mut code: u32 = 0;
    // SAFETY: thread'as baigėsi; skaitome exit kodą ir uždarome.
    unsafe {
        GetExitCodeThread(thread, &mut code);
        CloseHandle(thread);
    }
    if code == 0 {
        return Err("LoadLibraryW grąžino NULL — DLL neįsikrovė".into());
    }
    Ok(code as usize)
}

fn main() {
    let args: Vec<String> = std::env::args().skip(1).collect();
    if args.len() < 2 {
        die("usage: lt-attach <pid> <dll> [dll...]");
    }
    let pid: u32 = args[0]
        .parse()
        .unwrap_or_else(|_| die(&format!("pid must be a number, not '{}'", args[0])));
    let dlls = &args[1..];

    let access = PROCESS_CREATE_THREAD
        | PROCESS_QUERY_INFORMATION
        | PROCESS_VM_OPERATION
        | PROCESS_VM_WRITE
        | PROCESS_VM_READ;
    // SAFETY: standartinis OpenProcess; rankena uždaroma prieš exit.
    let process = unsafe { OpenProcess(access, 0, pid) };
    if process.is_null() {
        die(&format!(
            "OpenProcess({pid}) klaida {} (ar procesas gyvas ir ar tokie patys privilegijų lygiai?)",
            unsafe { GetLastError() }
        ));
    }

    let (mut loaded, mut failed) = (0usize, 0usize);
    for dll in dlls {
        let name = dll.rsplit('\\').next().unwrap_or(dll);
        if !std::path::Path::new(dll).is_file() {
            eprintln!("lt-attach: {name} praleistas — failo nėra ({dll})");
            failed += 1;
            continue;
        }
        match inject(process, dll) {
            Ok(handle) => {
                loaded += 1;
                println!("lt-attach: {name} suleistas, LoadLibraryW -> {handle:#010x}");
            }
            Err(msg) => {
                failed += 1;
                eprintln!("lt-attach: {name} NESULEISTAS — {msg}");
            }
        }
    }
    // SAFETY: rankena sukurta šiame procese ir daugiau nenaudojama.
    unsafe { CloseHandle(process) };
    println!("lt-attach: suleista {loaded}, nepavyko {failed}");
    exit(if failed == 0 { 0 } else { 1 });
}
