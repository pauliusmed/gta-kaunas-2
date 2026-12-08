//! `lt_hook.dll` — lietuviškų tekstų hook'as, įkeliamas iš runner'io mods katalogo
//! (`%LOCALAPPDATA%\darner\mods`, `%LOCALAPPDATA%\revictory\mods` ir kt.).
//!
//! Runner'is kiekvieną `.dll` iš mods katalogo užkrauna `run` pradžioje, dar prieš žaidimo atvaizdo
//! krovimą (`LoadLibraryExW(..., 0)` iš `<runner>-image-<hash>.dll`). Todėl čia registruojamas
//! sistemos loader pranešimas: hook'ai įdiegiami tą akimirką, kai žaidimo atvaizdas jau sukrautas
//! ir perkeltas, bet dar neveikia joks žaidimo thread'as. Pats hook'as (`arabic.rs`) — tas pats,
//! kuris veikia Mandy.

// `probe` / `fit` / `canary` režimai čia nepasiekiami (jie dirba per Mandy DirectStorage kelią),
// todėl dalis `arabic.rs` kodo lieka nepanaudota — tai sąmoninga, failas laikomas toks pats kaip Mandy.
#[allow(dead_code)]
#[path = "arabic.rs"]
mod arabic;

use std::ffi::{c_void, OsString};
use std::io::Write;
use std::panic::{catch_unwind, AssertUnwindSafe};
use std::path::PathBuf;
use std::sync::atomic::{AtomicBool, AtomicIsize, Ordering};
use std::time::{Duration, Instant, SystemTime, UNIX_EPOCH};

use windows_sys::Win32::Foundation::CloseHandle;
use windows_sys::Win32::System::LibraryLoader::{GetModuleFileNameW, GetModuleHandleW};
use windows_sys::Win32::System::Threading::CreateThread;

/// Žaidimo atvaizdo vardai, kuriuos runner'ių loaderiai sukuria iš originalo hash'o pirmų 16
/// simbolių (`prepare.rs`: `<runner>-image-<hash>.dll`). Build'as 1.0.2.1, kurio tikisi
/// `arabic::hooks`: Darner sukuria `darner-image-…`, ReVictory ir VIctory fork'ai —
/// `victory-image-…`. Naudojama `GetModuleHandleW` apklausai; loader callback'e vardas
/// atpažįstamas pagal pabaigą (`TITLE_MODULE_SUFFIX`), tad dengia ir būsimus fork'us.
const TITLE_MODULES: [&str; 3] = [
    "darner-image-b99f876b74d4a77f.dll",
    "victory-image-b99f876b74d4a77f.dll",
    "larp-image-b99f876b74d4a77f.dll",
];

/// Atvaizdo vardo pabaiga, pagal kurią loader callback'as atpažįsta žaidimo atvaizdą.
const TITLE_MODULE_SUFFIX: &str = "image-b99f876b74d4a77f.dll";

/// `arabic::hooks::EXPECTED_BUILD_HASH` (ten private) — perduodama kaip žinomas build'as:
/// atvaizdą atpažįstame pagal modulio vardą ir trijų hook vietų parašus.
const EXPECTED_BUILD_HASH: &str =
    "b99f876b74d4a77f03af5f878223b27bd647b5c35a79d5decd9f716504239e93";

/// Trijų hook vietų parašai (`arabic::hooks`: `SITE_A_SIG`, `SITE_B_SIG` nuo `SITE_B_RVA - 7`,
/// `SITE_C_SIG`) — patikrinami prieš diegdami, kad nebūtų liesta kito atvaizdo atmintis.
const SITE_A_RVA: usize = 0x375D280;
const SITE_A_SIG: [u8; 12] =
    [0x56, 0x57, 0x53, 0x48, 0x83, 0xEC, 0x40, 0x45, 0x31, 0xC9, 0x31, 0xF6];
const SITE_B_RVA: usize = 0x0C3F49E;
const SITE_B_SIG_OFFSET: usize = 7;
const SITE_B_SIG: [u8; 15] =
    [0xFF, 0x50, 0x08, 0x84, 0xC0, 0x74, 0x05, 0x48, 0x8B, 0x7C, 0x24, 0x40, 0x8A, 0x4E, 0x2F];
const SITE_C_RVA: usize = 0x27F7A70;
const SITE_C_SIG: [u8; 12] =
    [0x56, 0x48, 0x83, 0xEC, 0x30, 0x48, 0x8D, 0x44, 0x24, 0x50, 0xBA, 0x00];

/// Fallback pack name when neither `DARNER_ARABIC_PACK` nor `VICTORY_ARABIC_PACK` is set.
/// `Play-LT.cmd` always passes an absolute path via `VICTORY_ARABIC_PACK`; this fallback
/// is relative to the process working directory and contains no machine-specific path.
const DEFAULT_PACK: &str = "lt_ui.bin";

/// Savo DLL rankena (DllMain `instance`), kad `default_pack` galėtų rasti pack'ą
/// šalia DLL arba `..\packs\` kataloge.
static INSTANCE: AtomicIsize = AtomicIsize::new(0);

/// Kiek laukti žaidimo atvaizdo, jei loader pranešimų užregistruoti nepavyko.
const POLL_LIMIT: Duration = Duration::from_secs(180);
const POLL_EVERY: Duration = Duration::from_millis(2);

/// Pavėluotas instaliavimas (`LT_HOOK_DELAY_MS`, numatytai 0): CNF (larp) kontekste žaidimas
/// ankstyvame starte suižina int3 assert'ą, jei .text jau patch'intas — pavėliname instaliaciją,
/// kad vientisumo tikrinimas praeitų su švariu kodu. Atsargai po delay'io veikia įprastas kelias
/// (pranešimų registracija + `check_loaded` — atvaizdas jau gali būti sukrautas).
fn start_delay() -> Duration {
    std::env::var("LT_HOOK_DELAY_MS")
        .ok()
        .and_then(|v| v.trim().parse::<u64>().ok())
        .map(|ms| Duration::from_millis(ms))
        .unwrap_or(Duration::ZERO)
}

static INSTALLED: AtomicBool = AtomicBool::new(false);

#[repr(C)]
struct UnicodeString {
    length: u16,
    maximum_length: u16,
    buffer: *mut u16,
}

/// `LDR_DLL_LOADED_NOTIFICATION_DATA` (ntdll), x64.
#[repr(C)]
struct LdrDllLoadedNotificationData {
    flags: u32,
    full_dll_name: *const UnicodeString,
    base_dll_name: *const UnicodeString,
    dll_base: *mut c_void,
    size_of_image: usize,
}

type LdrDllNotificationCallback = Option<
    unsafe extern "system" fn(reason: i32, notification_data: *const c_void, context: *mut c_void) -> i32,
>;

// `raw-dylib`: importas sugeneruojamas iš parašo, Windows SDK ntdll.lib šiam simboliui nereikia.
#[link(name = "ntdll", kind = "raw-dylib")]
unsafe extern "system" {
    fn LdrRegisterDllNotification(
        flags: u32,
        callback: LdrDllNotificationCallback,
        context: *mut c_void,
        cookie: *mut *mut c_void,
    ) -> i32;
}

#[unsafe(no_mangle)]
unsafe extern "system" fn DllMain(_instance: *const c_void, reason: u32, _reserved: *const c_void) -> i32 {
    const DLL_PROCESS_ATTACH: u32 = 1;
    if reason == DLL_PROCESS_ATTACH {
        INSTANCE.store(_instance as isize, Ordering::Release);
        // Jokio darbo loader spynoje: savo thread'as paruošia paketą ir užregistruoja pranešimą.
        // SAFETY: thread'ą kurti ir jo deskriptorių uždaryti iš DllMain galima.
        unsafe {
            let thread = CreateThread(
                std::ptr::null(),
                0,
                Some(start),
                std::ptr::null(),
                0,
                std::ptr::null_mut(),
            );
            if !thread.is_null() {
                CloseHandle(thread);
            }
        }
    }
    1
}

unsafe extern "system" fn start(_param: *mut c_void) -> u32 {
    // Panika neturi išplisti per thread'o pradžią arba loader callback'ą.
    if catch_unwind(AssertUnwindSafe(init)).is_err() {
        log("lt_hook: PANIC init'e");
    }
    0
}

fn init() {
    configure_env();
    arabic::init_from_env();

    let delay = start_delay();
    if delay > Duration::ZERO {
        log(&format!("lt_hook: instaliacija atidėta {} ms (LT_HOOK_DELAY_MS)", delay.as_millis()));
        std::thread::sleep(delay);
    }

    let mut cookie: *mut c_void = std::ptr::null_mut();
    // SAFETY: registruojame savo callback'ą būsimiems atvaizdams; `cookie` — galiojantis išėjimas.
    let status = unsafe { LdrRegisterDllNotification(0, Some(on_load), std::ptr::null_mut(), &mut cookie) };
    if status == 0 {
        log("lt_hook: loader pranešimai užregistruoti, laukiama žaidimo atvaizdo");
    } else {
        log(&format!("lt_hook: LdrRegisterDllNotification failed {status:#010x}; bandoma apklausa"));
    }

    // Atsarga: jei žaidimo atvaizdas jau sukrautas (modas kraunamas vėliau) arba pranešimų nėra.
    check_loaded();
    if status != 0 {
        poll_until_loaded();
    }
}

/// Pack'as, kai `DARNER_ARABIC_PACK` / `VICTORY_ARABIC_PACK` nenurodytas:
/// ieškoma šalia DLL (`lt_ui.bin`), tada `..\packs\lt_ui.bin` (paketo išdėstymas),
/// tada `..\lt_ui.bin`; galiausiai lieka CWD fallback.
fn default_pack() -> OsString {
    let instance = INSTANCE.load(Ordering::Acquire) as *mut c_void;
    if !instance.is_null() {
        let mut buf = vec![0u16; 32768];
        // SAFETY: `instance` — šios DLL rankena; buferis pakankamas ilgam keliui.
        let len = unsafe { GetModuleFileNameW(instance, buf.as_mut_ptr(), buf.len() as u32) };
        if len > 0 {
            let dll = PathBuf::from(String::from_utf16_lossy(&buf[..len as usize]));
            if let Some(dir) = dll.parent() {
                let candidates = [
                    dir.join("lt_ui.bin"),
                    dir.join("..").join("packs").join("lt_ui.bin"),
                    dir.join("..").join("lt_ui.bin"),
                ];
                for candidate in candidates {
                    if candidate.is_file() {
                        return candidate.into_os_string();
                    }
                }
            }
        }
    }
    DEFAULT_PACK.into()
}

/// Paketas ir režimas: `DARNER_ARABIC_*`, paskui `VICTORY_ARABIC_*`, paskui numatytasis paketas.
/// `arabic.rs` skaito `VICTORY_ARABIC_*`, tad trūkstamus vardus prilyginame jiems.
fn configure_env() {
    let pack = std::env::var_os("DARNER_ARABIC_PACK")
        .or_else(|| std::env::var_os("VICTORY_ARABIC_PACK"))
        .unwrap_or_else(default_pack);
    let mode = std::env::var_os("DARNER_ARABIC_MODE")
        .or_else(|| std::env::var_os("VICTORY_ARABIC_MODE"))
        .unwrap_or_else(|| "hook".into());
    let include = std::env::var_os("DARNER_ARABIC_INCLUDE_XX")
        .or_else(|| std::env::var_os("VICTORY_ARABIC_INCLUDE_XX"))
        .unwrap_or_else(|| "1".into());
    // SAFETY: proceso pradžia; žaidimo thread'ai dar neegzistuoja, kitos aplinkos neskaito.
    unsafe {
        std::env::set_var("VICTORY_ARABIC_PACK", pack);
        std::env::set_var("VICTORY_ARABIC_MODE", mode);
        std::env::set_var("VICTORY_ARABIC_INCLUDE_XX", include);
    }
}

/// Loader callback'as: kviečiamas iškart po atvaizdo sukrovimo, dar grįžtant `LoadLibraryExW`,
/// todėl žaidimo thread'ai dar neveikia. Paniką sulaikome čia — už jos ribų yra svetimas kodas.
unsafe extern "system" fn on_load(reason: i32, data: *const c_void, _context: *mut c_void) -> i32 {
    const LDR_DLL_NOTIFICATION_REASON_LOADED: i32 = 1;
    if reason != LDR_DLL_NOTIFICATION_REASON_LOADED || data.is_null() {
        return 0;
    }
    let outcome = catch_unwind(AssertUnwindSafe(|| {
        // SAFETY: loader duoda `LDR_DLL_LOADED_NOTIFICATION_DATA` šiai priežasčiai.
        let loaded = unsafe { &*data.cast::<LdrDllLoadedNotificationData>() };
        if loaded.base_dll_name.is_null() {
            return;
        }
        // SAFETY: loaderio suformuotas `UNICODE_STRING`; ilgį duoda pats laukas.
        let (len, buf) = unsafe { ((*loaded.base_dll_name).length, (*loaded.base_dll_name).buffer) };
        if buf.is_null() {
            return;
        }
        // SAFETY: `length` baitų UTF-16 iš loaderio.
        let name: String = unsafe { std::slice::from_raw_parts(buf, usize::from(len) / 2) }
            .iter()
            .map(|u| char::from_u32(u32::from(*u)).unwrap_or('?'))
            .collect();
        if name.len() >= TITLE_MODULE_SUFFIX.len()
            && name[name.len() - TITLE_MODULE_SUFFIX.len()..].eq_ignore_ascii_case(TITLE_MODULE_SUFFIX)
        {
            // SAFETY: atvaizdo bazė ir dydis — iš loaderio; parašai tikrinami `try_install`.
            unsafe { try_install(loaded.dll_base as usize, loaded.size_of_image) };
        }
    }));
    if outcome.is_err() {
        log("lt_hook: PANIC loader callback'e");
    }
    0
}

fn looks_like_title(base: usize, size: usize) -> bool {
    if base == 0 {
        return false;
    }
    let matches = |rva: usize, sig: &[u8]| -> bool {
        if rva + sig.len() > size {
            return false;
        }
        // SAFETY: rva + sig.len() <= size — skaitome sukrauto atvaizdo ribose.
        unsafe { std::slice::from_raw_parts((base + rva) as *const u8, sig.len()) == sig }
    };
    matches(SITE_A_RVA, &SITE_A_SIG)
        && matches(SITE_B_RVA - SITE_B_SIG_OFFSET, &SITE_B_SIG)
        && matches(SITE_C_RVA, &SITE_C_SIG)
}

/// Įdiegia hook'us vieną kartą; antras šaukimas (fork'as arba pakartotinė apklausa) nieko nedaro.
unsafe fn try_install(base: usize, size: usize) {
    if INSTALLED.load(Ordering::Acquire) || !looks_like_title(base, size) {
        return;
    }
    if INSTALLED.swap(true, Ordering::AcqRel) {
        return;
    }
    // SAFETY: atvaizdas sukrautas ir perkeltas; parašai patikrinti; kol kas joks jo thread'as neveikia.
    let installed = unsafe { arabic::install_text_hooks(EXPECTED_BUILD_HASH, base, size) };
    if installed == 3 {
        log(&format!("lt_hook: įdiegta {installed} hook'ai (atvaizdas {base:#x}, {size:#x} B)"));
    } else {
        log(&format!(
            "lt_hook: įdiegta tik {installed} iš 3 hook'ų (atvaizdas {base:#x}) — žr. arabic_report.json hook_error"
        ));
    }
}

/// Ar žaidimo atvaizdas jau sukrautas? Jo dydį ima iš PE antraštės.
fn check_loaded() {
    for module in TITLE_MODULES {
        let wide: Vec<u16> = module.encode_utf16().chain(std::iter::once(0)).collect();
        // SAFETY: galiojantis NUL-užbaigtas UTF-16 vardas.
        let base = unsafe { GetModuleHandleW(wide.as_ptr()) } as usize;
        if base == 0 {
            continue;
        }
        // SAFETY: `GetModuleHandleW` grąžino sukrauto modulio bazę; PE antraštė perskaitoma joje.
        let size = unsafe {
            let dos = base as *const u8;
            let lfanew = std::ptr::read_unaligned((base + 0x3C) as *const u32) as usize;
            let opt = dos.add(lfanew + 24);
            if std::ptr::read_unaligned(dos.add(lfanew) as *const u32) != 0x0000_4550
                || lfanew < 0x40
                || lfanew > 0x1000
            {
                return;
            }
            std::ptr::read_unaligned(opt.add(56) as *const u32) as usize
        };
        log(&format!("lt_hook: žaidimo atvaizdas jau sukrautas {base:#x} ({size:#x} B)"));
        // SAFETY: parašai tikrinami `try_install`.
        unsafe { try_install(base, size) };
        return;
    }
}

fn poll_until_loaded() {
    let until = Instant::now() + POLL_LIMIT;
    while Instant::now() < until {
        check_loaded();
        if INSTALLED.load(Ordering::Acquire) {
            return;
        }
        std::thread::sleep(POLL_EVERY);
    }
    log("lt_hook: per laiko ribą žaidimo atvaizdas nepasirodė");
}

/// Eilutė žurnalui `%LOCALAPPDATA%\darner\logs\lt_hook.log` (arba `DARNER_HOME\logs`).
/// Klaidos čia nekelia panikos — logas neturi sutrukdyti žaidimui.
fn log(message: &str) {
    let home = std::env::var_os("DARNER_HOME")
        .or_else(|| std::env::var_os("LOCALAPPDATA").map(|base| {
            std::path::PathBuf::from(base).join("darner").into_os_string()
        }));
    let Some(home) = home else { return };
    let path = std::path::PathBuf::from(home).join("logs").join("lt_hook.log");
    let stamp = SystemTime::now()
        .duration_since(UNIX_EPOCH)
        .map(|d| d.as_secs())
        .unwrap_or(0);
    let line = format!("[{stamp}] {message}\n");
    if let Ok(mut file) = std::fs::OpenOptions::new().create(true).append(true).open(path) {
        let _ = file.write_all(line.as_bytes());
    }
}
