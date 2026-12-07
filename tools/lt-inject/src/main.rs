//! `lt-inject` — paleidžia larp.exe (CNF) suspenduotą, suleidžia mūsų DLL
//! (`LoadLibraryW` per nuotolinį thread'ą) ir tęsia procesą. Paskui laukia, kol
//! žaidimas baigsis, ir perduoda jo exit kodą — tad `launch.ps1` jį kviečia
//! vietoj `larp.exe` be jokių kitų pakeitimų.
//!
//! Numatytai suleidžiami abu modai iš žaidimo `mods\`, kiekvienas savo thread'u;
//! tvarka nesvarbi, nes abu tik registruoja laukimą žaidimo atvaizdo:
//! `lt_hook.dll` (vertimas) ir `lt_fp.dll` (pirmo asmens kamera). Nesant failo —
//! praleidžiam ir pranešame; nepavykus suleisti — žaidimą vis tiek paleidžiame
//! be to modo, o ne paliekame sustabdytą procesą.
//!
//! Testui kelius galima perrašyti aplinkos kintamaisiais `LT_INJECT_TARGET`
//! (paleidžiamas exe) ir `LT_INJECT_DLL` (tada suleidžiamas tik tas vienas).
//!
//! Visi likę komandinės eilutės argumentai perduodami larp.exe žodis į žodį
//! (su originaliomis kabutėmis — kelias „GTA VI XBOX" turi tarpus).

use std::ffi::c_void;
use std::process::exit;
use std::sync::OnceLock;

use windows_sys::Win32::Foundation::{CloseHandle, GetLastError, HANDLE, WAIT_FAILED};
use windows_sys::Win32::System::LibraryLoader::{GetModuleHandleW, GetProcAddress};
use windows_sys::Win32::System::Memory::{
    VirtualAllocEx, VirtualFreeEx, MEM_COMMIT, MEM_RELEASE, MEM_RESERVE, PAGE_READWRITE,
};
use windows_sys::Win32::System::Environment::GetCommandLineW;
use windows_sys::Win32::System::Threading::{
    CreateProcessW, CreateRemoteThread, GetExitCodeProcess, GetExitCodeThread, ResumeThread,
    TerminateProcess, WaitForSingleObject, CREATE_SUSPENDED, INFINITE, PROCESS_INFORMATION,
    STARTUPINFOW,
};
use windows_sys::Win32::System::Diagnostics::Debug::WriteProcessMemory;

const LARP: &str = r"larp.exe";
const MODS: &str = r"mods";
/// Suleidžiami modai, iš eilės.
const DLLS: [&str; 2] = ["lt_hook.dll", "lt_fp.dll"];

type LoadLibraryW = unsafe extern "system" fn() -> isize;

fn wide(s: &str) -> Vec<u16> {
    s.encode_utf16().chain(std::iter::once(0)).collect()
}

fn die(msg: &str) -> ! {
    eprintln!("lt-inject: {msg}");
    exit(1);
}

/// Pirmasis žinomas („argv[0]") tokenas iš nykios komandinės eilutės — jo pabaigos indeksas.
/// Tokenas gali būti kabutėse; viduje kabučių tarpai neskiria.
fn end_of_first_token(raw: &[u16]) -> usize {
    if raw.first() == Some(&(b'"' as u16)) {
        return match raw[1..].iter().position(|&c| c == b'"' as u16) {
            Some(i) => i + 2,
            None => raw.len(),
        };
    }
    match raw.iter().position(|&c| c == b' ' as u16 || c == b'\t' as u16) {
        Some(i) => i,
        None => raw.len(),
    }
}

/// `LoadLibraryW` adresas iš savo kernel32 (target'e jis tas pats — ASLR per sistemą).
fn load_library_w() -> Option<LoadLibraryW> {
    static FOUND: OnceLock<Option<LoadLibraryW>> = OnceLock::new();
    *FOUND.get_or_init(|| {
        // SAFETY: nuolatinė sistemos biblioteka, jau sukrauta šiame procese.
        let kernel32 = unsafe { GetModuleHandleW(wide("kernel32.dll").as_ptr()) };
        if kernel32.is_null() {
            return None;
        }
        // SAFETY: galiojanti kernel32 rankena ir NUL-užbaigtas pavadinimas. `GetProcAddress`
        // grąžina būtent `unsafe extern "system" fn() -> isize`, t. y. `LoadLibraryW` tipą.
        unsafe { GetProcAddress(kernel32, b"LoadLibraryW\0".as_ptr()) }
    })
}

/// Suleidžia DLL į procesą ir grąžina `LoadLibraryW` rezultatą (modulio rankeną).
/// Nepavykus — klaidos tekstas. Remote atmintis visada atlaisvinama.
fn inject(process: HANDLE, dll: &str) -> Result<usize, String> {
    // DLL kelias į target'o atmintį.
    let path = wide(dll);
    let bytes = path.len() * 2;
    // SAFETY: procesas — galiojanti CreateProcessW rankena; commit+reserve po vieną puslapį
    // seką NUL pabaigai.
    let remote = unsafe {
        VirtualAllocEx(process, std::ptr::null(), bytes, MEM_COMMIT | MEM_RESERVE, PAGE_READWRITE)
    };
    if remote.is_null() {
        return Err(format!("VirtualAllocEx klaida {}", unsafe { GetLastError() }));
    }
    let outcome = inject_at(process, remote, path.as_ptr(), bytes);
    // SAFETY: `remote` — ką tik VirtualAllocEx išskirtas regionas; su MEM_RELEASE dydis turi būti 0.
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
    // SAFETY: laukiame paties sukurto thread'o — kol LoadLibraryW grįš.
    let waited = unsafe { WaitForSingleObject(thread, INFINITE) };
    let mut code: u32 = 0;
    // SAFETY: thread'as jau baigęs (arba laukimas nepavyko); skaitome jo exit kodą ir uždarome.
    unsafe {
        GetExitCodeThread(thread, &mut code);
        CloseHandle(thread);
    }
    if waited == WAIT_FAILED {
        return Err("WaitForSingleObject (injekcijos thread'as)".into());
    }
    if code == 0 {
        return Err("LoadLibraryW grąžino NULL — DLL neįsikrovė".into());
    }
    Ok(code as usize)
}

/// Suleidžia visus DLL iš sąrašo į suspenduotą procesą. Grąžina (suleista, nepavyko, nėra failo).
fn inject_all(process: HANDLE, dlls: &[String]) -> (usize, usize, usize) {
    let (mut done, mut failed, mut missing) = (0, 0, 0);
    for dll in dlls {
        let name = dll.rsplit('\\').next().unwrap_or(dll);
        if !std::path::Path::new(dll).is_file() {
            missing += 1;
            println!("lt-inject: {name} praleistas — failo nėra ({dll})");
            continue;
        }
        match inject(process, dll) {
            Ok(handle) => {
                done += 1;
                println!("lt-inject: {name} suleistas, LoadLibraryW → {handle:#010x}");
            }
            Err(msg) => {
                failed += 1;
                println!("lt-inject: {name} NESULEISTAS — {msg}");
            }
        }
    }
    (done, failed, missing)
}

fn main() {
    // SAUGUMAS: visi tolesni unsafe iškvietimai naudoja rankenas/bufelius, sukurtus čia pat,
    // ir gyvus iki atitinkamo CloseHandle / proceso pabaigos.
    unsafe { run() }
}

unsafe fn run() {
    let target = std::env::var_os("LT_INJECT_TARGET")
        .map(|v| v.to_string_lossy().into_owned())
        .unwrap_or_else(|| LARP.to_string());
    // `LT_INJECT_DLL` nurodo vieną DLL; kitu atveju — abu modai iš `mods\`.
    let dlls: Vec<String> = match std::env::var_os("LT_INJECT_DLL") {
        Some(v) => vec![v.to_string_lossy().into_owned()],
        None => DLLS.iter().map(|dll| format!(r"{MODS}\{dll}")).collect(),
    };

    // Likę argumentai — žodis į žodį (su kabutėmis) perduodami target'ui.
    let raw: Vec<u16> = unsafe {
        let p = GetCommandLineW();
        let mut len = 0usize;
        while *p.add(len) != 0 {
            len += 1;
        }
        std::slice::from_raw_parts(p, len).to_vec()
    };
    let forwarded: String = String::from_utf16_lossy(&raw[end_of_first_token(&raw)..])
        .trim_start()
        .to_string();
    let mut command_line = format!("\"{target}\"");
    if !forwarded.is_empty() {
        command_line.push(' ');
        command_line.push_str(&forwarded);
    }

    let mut app = wide(&target);
    let mut cmd = wide(&command_line);
    let mut si: STARTUPINFOW = unsafe { std::mem::zeroed() };
    si.cb = std::mem::size_of::<STARTUPINFOW>() as u32;
    let mut pi: PROCESS_INFORMATION = unsafe { std::mem::zeroed() };
    // SAFETY: bufeliai gyvi iškvietimo metu; CREATE_SUSPENDED — pagrindinis thread'as sustabdytas.
    let ok = unsafe {
        CreateProcessW(
            app.as_mut_ptr(),
            cmd.as_mut_ptr(),
            std::ptr::null_mut(),
            std::ptr::null_mut(),
            0,
            CREATE_SUSPENDED,
            std::ptr::null_mut(),
            std::ptr::null(),
            &si,
            &mut pi,
        )
    };
    if ok == 0 {
        die(&format!("CreateProcessW klaida {}", unsafe { GetLastError() }));
    }
    println!("lt-inject: {} PID {} (suspenduotas)", target, pi.dwProcessId);

    // SAFETY: `pi.hProcess` — galiojanti proceso rankena iki CloseHandle žemiau.
    let (done, failed, missing) = inject_all(pi.hProcess, &dlls);
    if failed != 0 {
        println!("lt-inject: ĮSPĖJIMAS: {failed} iš {} modų nesuleisti — žaidimas paleidžiamas be jų", dlls.len());
    } else if missing != 0 {
        println!("lt-inject: {missing} iš {} modų praleista (nėra failo), suleista {done}", dlls.len());
    } else {
        println!("lt-inject: suleista {done} iš {} modų", dlls.len());
    }

    // Tęsiam pagrindinį thread'ą — žaidimas startuoja su modais viduje.
    let resumed = unsafe { ResumeThread(pi.hThread) };
    if resumed == u32::MAX {
        // SAFETY: proceso rankena galioja; sustabdyto proceso vienintelis thread'as, kurio
        // nebebus — procesą reikia baigti, kitaip liks zombie.
        unsafe {
            TerminateProcess(pi.hProcess, 1);
            CloseHandle(pi.hThread);
            CloseHandle(pi.hProcess);
        }
        die(&format!("ResumeThread klaida {}", unsafe { GetLastError() }));
    }

    // Laukiam žaidimo pabaigos ir perduodam exit kodą (launch.ps1 jo tikisi).
    if unsafe { WaitForSingleObject(pi.hProcess, INFINITE) } == WAIT_FAILED {
        die("WaitForSingleObject (procesas)");
    }
    let mut exit_code: u32 = 0;
    unsafe { GetExitCodeProcess(pi.hProcess, &mut exit_code) };
    unsafe {
        CloseHandle(pi.hThread);
        CloseHandle(pi.hProcess);
    }
    println!("lt-inject: žaidimas baigėsi, exit {exit_code}");
    exit(exit_code as i32);
}
