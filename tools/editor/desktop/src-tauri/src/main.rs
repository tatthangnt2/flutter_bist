// BIST Editor desktop app (Tauri 2): one window per file, the page is editor.html in host mode (see ../../host.js).
// Opens files from the command line (`bist-editor a.bist`), by double click (.bist is associated with the app), by
// dropping them on a window and from File → Open… / Open Folder…; a second launch hands its files to the running app.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::collections::{BTreeMap, HashMap};
use std::path::{Path, PathBuf};
use std::sync::atomic::{AtomicBool, AtomicUsize, Ordering};
use std::sync::Mutex;

use tauri::menu::{Menu, MenuBuilder, MenuItemBuilder, PredefinedMenuItem, SubmenuBuilder};
use tauri::{AppHandle, DragDropEvent, Emitter, Manager, RunEvent, WebviewUrl, WebviewWindow, WebviewWindowBuilder, WindowEvent, Wry};
use tauri_plugin_dialog::{DialogExt, MessageDialogButtons, MessageDialogKind};

const APP: &str = "BIST Editor";

/// The file of each window (label → file) and whether it has unsaved changes
#[derive(Default, Clone)]
struct Doc {
    path: Option<String>,
    dirty: bool,
}
#[derive(Default)]
struct Docs(Mutex<HashMap<String, Doc>>);

static NEXT: AtomicUsize = AtomicUsize::new(1);
static OPENED_AT_START: AtomicBool = AtomicBool::new(false);

fn file_name(path: &Option<String>) -> String {
    path.as_deref()
        .and_then(|p| Path::new(p).file_name())
        .map(|n| n.to_string_lossy().into_owned())
        .unwrap_or_else(|| "Untitled.bist".into())
}

/// What a window is asked to open: a file, and the folder the user chose (None: the folder is found from the file)
#[derive(serde::Serialize, Clone)]
struct Open {
    path: String,
    root: Option<String>,
}

/// The script a folder opens with: its project.bist (the one nearest to the folder), else main.bist, else the first file with a script(…)
fn entry_of(dir: &Path) -> Option<PathBuf> {
    let mut files = BTreeMap::new();
    read_into(dir, "", &mut files, &mut 1000);
    let near = |name: &str| files.keys().filter(|p| p.rsplit('/').next() == Some(name)).min_by_key(|p| p.matches('/').count()).map(|p| p.as_str());
    let name = near("project.bist")
        .or_else(|| near("main.bist"))
        .or_else(|| files.iter().find(|(_, t)| t.lines().any(|l| l.starts_with("script("))).map(|(p, _)| p.as_str()))
        .or_else(|| files.keys().next().map(|p| p.as_str()))?;
    Some(name.split('/').fold(dir.to_path_buf(), |d, n| d.join(n)))
}

/// Opens a file, or a folder of scripts
fn open_path(app: &AppHandle, path: String) {
    let dir = PathBuf::from(&path);
    if !dir.is_dir() {
        return open_window(app, Some(path), None);
    }
    match entry_of(&dir) {
        Some(f) => open_window(app, Some(f.to_string_lossy().into_owned()), Some(path)),
        None => app.dialog().message(format!("No .bist files in {}", file_name(&Some(path)))).title(APP).kind(MessageDialogKind::Info).show(|_| {}),
    }
}

/// Opens [path] (None = a new script): in a window that already shows it, in an empty untitled window, or a new window
fn open_window(app: &AppHandle, path: Option<String>, root: Option<String>) {
    let reuse = {
        let docs = app.state::<Docs>();
        let docs = docs.0.lock().unwrap();
        let same = path.as_ref().and_then(|p| docs.iter().find(|(_, d)| d.path.as_deref() == Some(p.as_str())).map(|(l, _)| l.clone()));
        if let Some(l) = same {
            if let Some(w) = app.get_webview_window(&l) {
                let _ = w.unminimize();
                let _ = w.set_focus();
            }
            return;
        }
        if path.is_some() {
            docs.iter().find(|(_, d)| d.path.is_none() && !d.dirty).map(|(l, _)| l.clone())
        } else {
            None
        }
    };
    if let (Some(l), Some(p)) = (reuse, path.clone()) {
        if let Some(w) = app.get_webview_window(&l) {
            let _ = w.emit_to(w.label(), "open-path", Open { path: p, root });
            let _ = w.set_focus();
            return;
        }
    }
    let label = format!("doc{}", NEXT.fetch_add(1, Ordering::SeqCst));
    let mut url = String::from("index.html");
    if let Some(p) = &path {
        url.push_str("?file=");
        url.push_str(&encode(p));
        if let Some(r) = &root {
            url.push_str("&root=");
            url.push_str(&encode(r));
        }
    }
    app.state::<Docs>().0.lock().unwrap().insert(label.clone(), Doc { path: path.clone(), dirty: false });
    let built = WebviewWindowBuilder::new(app, &label, WebviewUrl::App(url.into()))
        .title(format!("{} – {APP}", file_name(&path)))
        .inner_size(1440.0, 900.0)
        .min_inner_size(900.0, 560.0)
        .build();
    if let Err(e) = built {
        eprintln!("{APP}: can't open a window: {e}");
    }
}

fn encode(s: &str) -> String {
    s.bytes()
        .map(|b| match b {
            b'A'..=b'Z' | b'a'..=b'z' | b'0'..=b'9' | b'-' | b'_' | b'.' | b'~' => (b as char).to_string(),
            _ => format!("%{b:02X}"),
        })
        .collect()
}

/// Files given on a command line (the app's own or a second launch's), relative to [cwd]
fn files_in(args: &[String], cwd: &Path) -> Vec<String> {
    args.iter()
        .skip(1)
        .filter(|a| !a.starts_with('-'))
        .map(|a| {
            let p = PathBuf::from(a);
            let p = if p.is_absolute() { p } else { cwd.join(p) };
            p.to_string_lossy().into_owned()
        })
        .collect()
}

fn focused(app: &AppHandle) -> Option<WebviewWindow> {
    app.webview_windows().into_values().find(|w| w.is_focused().unwrap_or(false))
}

/// Debug / tests only (feature "shot", macOS): a PNG of the page of [w] at twice its size in points
#[cfg(all(feature = "shot", target_os = "macos"))]
fn shot(w: &WebviewWindow, out: String) {
    use objc2_app_kit::{NSBitmapImageFileType, NSBitmapImageRep, NSImage};
    use objc2_foundation::{MainThreadMarker, NSDictionary, NSError, NSNumber};
    use objc2_web_kit::{WKSnapshotConfiguration, WKWebView};
    let _ = w.with_webview(move |wv| unsafe {
        let view: &WKWebView = &*(wv.inner() as *const WKWebView);
        let cfg = WKSnapshotConfiguration::new(MainThreadMarker::new().unwrap());
        let width = objc2_app_kit::NSView::frame(view).size.width;
        cfg.setSnapshotWidth(Some(&NSNumber::new_f64(width * 2.0)));
        let block = block2::RcBlock::new(move |img: *mut NSImage, _err: *mut NSError| {
            let Some(img) = img.as_ref() else { return };
            let png = img
                .TIFFRepresentation()
                .and_then(|t| NSBitmapImageRep::imageRepWithData(&t))
                .and_then(|r| r.representationUsingType_properties(NSBitmapImageFileType::PNG, &NSDictionary::new()));
            if let Some(png) = png {
                let _ = std::fs::write(&out, png.to_vec());
            }
        });
        view.takeSnapshotWithConfiguration_completionHandler(Some(&cfg), &block);
    });
}

#[tauri::command]
fn debug_shot(_window: WebviewWindow, _path: String) {
    #[cfg(all(feature = "shot", target_os = "macos"))]
    shot(&_window, _path);
}

#[tauri::command]
fn read_text(path: String) -> Result<String, String> {
    std::fs::read_to_string(&path).map_err(|e| e.to_string())
}

#[tauri::command]
fn write_text(path: String, text: String) -> Result<(), String> {
    if let Some(dir) = Path::new(&path).parent() {
        std::fs::create_dir_all(dir).map_err(|e| e.to_string())?;
    }
    std::fs::write(&path, text).map_err(|e| e.to_string())
}

/// Is there a file or folder at [path]?
#[tauri::command]
fn file_exists(path: String) -> bool {
    Path::new(&path).exists()
}

fn to_trash(p: &Path) -> Result<(), trash::Error> {
    #[allow(unused_mut)]
    let mut t = trash::TrashContext::default();
    // Not through Finder: that asks the user for the right to control it
    #[cfg(target_os = "macos")]
    trash::macos::TrashContextExtMacos::set_delete_method(&mut t, trash::macos::DeleteMethod::NsFileManager);
    t.delete(p)
}

/// Takes a .bist (or .arb) file of the folder [root] off the disk: [trash] = deleted by the user → the system's trash; else it was
/// moved (its text is already in the new file) → deleted, with the folders below [root] that are left empty
#[tauri::command]
async fn delete_file(path: String, root: String, trash: bool) -> Result<(), String> {
    let (p, root) = (PathBuf::from(&path), PathBuf::from(&root));
    let inside = p.strip_prefix(&root).is_ok_and(|r| r.components().all(|c| matches!(c, std::path::Component::Normal(_))));
    if !inside || !is_ours(&p) {
        return Err("not a file of the project in the open folder".into());
    }
    if !p.exists() {
        return Ok(());
    }
    if trash {
        return to_trash(&p).map_err(|e| e.to_string());
    }
    std::fs::remove_file(&p).map_err(|e| e.to_string())?;
    let mut dir = p.parent();
    while let Some(d) = dir.filter(|d| *d != root) {
        if std::fs::remove_dir(d).is_err() {
            break;
        }
        dir = d.parent();
    }
    Ok(())
}

/// The .bist files a script can import: the folder `bist` (or bist-…) it is in, else the highest folder above it that still holds .bist files
#[derive(serde::Serialize)]
struct Folder {
    root: String,
    file: String,
    files: BTreeMap<String, String>,
}

fn is_bist(p: &Path) -> bool {
    p.is_file() && p.extension().is_some_and(|e| e == "bist")
}

/// A file the page reads and writes: a .bist, or the texts of a project (localizations/app_en.arb)
fn is_ours(p: &Path) -> bool {
    let named = |x: Option<&std::ffi::OsStr>, n: &str| x.is_some_and(|x| x == n);
    named(p.extension(), "bist") || (named(p.extension(), "arb") && named(p.parent().and_then(Path::file_name), "localizations"))
}

fn named_bist(d: &Path) -> bool {
    d.file_name().and_then(|n| n.to_str()).is_some_and(|n| n == "bist" || n.starts_with("bist-") || n.starts_with("bist_"))
}

fn root_of(path: &Path) -> Option<PathBuf> {
    let mut root = path.parent()?.to_path_buf();
    if let Some(d) = path.ancestors().skip(1).take(6).find(|d| named_bist(d)) {
        return Some(d.to_path_buf());
    }
    for d in root.clone().ancestors().skip(1).take(5) {
        if !std::fs::read_dir(d).is_ok_and(|l| l.flatten().any(|e| is_bist(&e.path()))) {
            break;
        }
        root = d.to_path_buf();
    }
    Some(root)
}

/// [dirs]: how many folders may still be read (a script kept in Downloads must not read the whole disk)
fn read_into(dir: &Path, at: &str, files: &mut BTreeMap<String, String>, dirs: &mut u32) {
    if *dirs == 0 {
        return;
    }
    *dirs -= 1;
    let Ok(list) = std::fs::read_dir(dir) else { return };
    for e in list.flatten() {
        let (p, name) = (e.path(), e.file_name().to_string_lossy().into_owned());
        if files.len() >= 500 {
            return;
        }
        // Not through links: they can lead back to a folder above
        if e.file_type().is_ok_and(|t| t.is_dir()) {
            if !name.starts_with('.') && name != "node_modules" && name != "build" {
                read_into(&p, &format!("{at}{name}/"), files, dirs);
            }
        } else if p.is_file() && is_ours(&p) {
            if let Ok(text) = std::fs::read_to_string(&p) {
                files.insert(format!("{at}{name}"), text);
            }
        }
    }
}

#[tauri::command]
async fn read_folder(path: String, root: Option<String>) -> Result<Folder, String> {
    let p = PathBuf::from(&path);
    let root = root.map(PathBuf::from).or_else(|| root_of(&p)).ok_or("no folder")?;
    let file = p.strip_prefix(&root).map_err(|e| e.to_string())?.components().map(|c| c.as_os_str().to_string_lossy()).collect::<Vec<_>>().join("/");
    let mut files = BTreeMap::new();
    read_into(&root, "", &mut files, &mut 1000);
    Ok(Folder { root: root.to_string_lossy().into_owned(), file, files })
}

/// `lib/l10n` from the text of a l10n.yaml
fn arb_dir(yaml: &str) -> String {
    let v = yaml.lines().find_map(|l| l.strip_prefix("arb-dir:")).unwrap_or("");
    let v = v.split(" #").next().unwrap_or("").trim().trim_matches(['\'', '"']);
    if v.is_empty() { "lib/l10n".into() } else { v.into() }
}

/// [path] without `.` and `..`
fn clean(path: &Path) -> PathBuf {
    let mut out = PathBuf::new();
    for c in path.components() {
        match c {
            std::path::Component::ParentDir => {
                out.pop();
            }
            std::path::Component::CurDir => {}
            c => out.push(c),
        }
    }
    out
}

/// [path] seen from the folder [root], with `/`: `../../lib/l10n/app_en.arb`
fn seen_from(root: &Path, path: &Path) -> String {
    let (a, b): (Vec<_>, Vec<_>) = (root.components().collect(), path.components().collect());
    let same = a.iter().zip(&b).take_while(|(x, y)| x == y).count();
    let up = (same..a.len()).map(|_| "..".to_string());
    up.chain(b[same..].iter().map(|c| c.as_os_str().to_string_lossy().into_owned())).collect::<Vec<_>>().join("/")
}

/// The .arb files of the app the folder [root] is in, for arb.<key>, with its l10n.yaml: path from [root] → text. [dir]: the
/// folder of the project in it; [pattern]: its `texts:` ("" = the app is the nearest folder above with a l10n.yaml or pubspec.yaml)
#[tauri::command]
async fn read_app(root: String, dir: String, pattern: String) -> BTreeMap<String, String> {
    let (root, mut files) = (PathBuf::from(root), BTreeMap::new());
    let at = root.join(dir);
    let mut arbs = None;
    if !pattern.is_empty() {
        arbs = clean(&at.join(pattern)).parent().map(Path::to_path_buf);
    } else if let Some(app) = at.ancestors().take(12).find(|d| d.join("l10n.yaml").is_file() || d.join("pubspec.yaml").is_file()) {
        let yaml = std::fs::read_to_string(app.join("l10n.yaml")).ok();
        arbs = Some(clean(&app.join(arb_dir(yaml.as_deref().unwrap_or("")))));
        if let Some(text) = yaml {
            files.insert(seen_from(&root, &app.join("l10n.yaml")), text);
        }
    }
    let Some(Ok(list)) = arbs.map(std::fs::read_dir) else { return files };
    for p in list.flatten().map(|e| e.path()).filter(|p| p.extension().is_some_and(|e| e == "arb")) {
        if let Ok(text) = std::fs::read_to_string(&p) {
            files.insert(seen_from(&root, &p), text);
        }
    }
    files
}

/// The page tells which file the window shows and whether it has unsaved changes: window title (● = unsaved)
#[tauri::command]
fn set_doc(window: WebviewWindow, docs: tauri::State<Docs>, path: Option<String>, dirty: bool) {
    docs.0.lock().unwrap().insert(window.label().to_string(), Doc { path: path.clone(), dirty });
    let _ = window.set_title(&format!("{}{} – {APP}", if dirty { "● " } else { "" }, file_name(&path)));
}

/// Save dialog of the system: [name] suggested, in the folder of [near] (a file), [ext] = bist | json
#[tauri::command]
async fn pick_save(window: WebviewWindow, name: String, near: Option<String>, ext: String) -> Option<String> {
    let mut d = window.dialog().file().set_parent(&window).set_file_name(&name);
    d = if ext == "json" { d.add_filter("BIST script for the app (JSON)", &["json"]) } else { d.add_filter("BIST script", &["bist"]) };
    if let Some(dir) = near.as_deref().and_then(|p| Path::new(p).parent()) {
        d = d.set_directory(dir);
    }
    d.blocking_save_file().and_then(|p| p.into_path().ok()).map(|p| p.to_string_lossy().into_owned())
}

#[tauri::command]
fn show_error(window: WebviewWindow, message: String) {
    window.dialog().message(message).title(APP).kind(MessageDialogKind::Error).parent(&window).show(|_| {});
}

/// Opens a web page in the user's browser: links of the page (GitHub, where to get an API key). https only
#[tauri::command]
fn open_url(url: String) -> Result<(), String> {
    if !url.starts_with("https://") || url.chars().any(|c| c.is_whitespace() || c.is_control() || c == '"') {
        return Err(format!("Not a web address: {url}"));
    }
    #[cfg(target_os = "macos")]
    let mut cmd = std::process::Command::new("open");
    #[cfg(target_os = "windows")]
    let mut cmd = {
        let mut c = std::process::Command::new("rundll32");
        c.arg("url.dll,FileProtocolHandler");
        c
    };
    #[cfg(not(any(target_os = "macos", target_os = "windows")))]
    let mut cmd = std::process::Command::new("xdg-open");
    cmd.arg(&url).spawn().map(|_| ()).map_err(|e| e.to_string())
}

fn pick_open(app: AppHandle) {
    std::thread::spawn(move || {
        let mut d = app.dialog().file().add_filter("BIST script", &["bist", "json"]);
        if let Some(w) = focused(&app) {
            d = d.set_parent(&w);
            if let Some(dir) = app.state::<Docs>().0.lock().unwrap().get(w.label()).and_then(|x| x.path.clone()) {
                if let Some(parent) = Path::new(&dir).parent() {
                    d = d.set_directory(parent);
                }
            }
        }
        if let Some(files) = d.blocking_pick_files() {
            for f in files.into_iter().filter_map(|p| p.into_path().ok()) {
                open_window(&app, Some(f.to_string_lossy().into_owned()), None);
            }
        }
    });
}

fn pick_folder(app: AppHandle) {
    std::thread::spawn(move || {
        let mut d = app.dialog().file();
        if let Some(w) = focused(&app) {
            d = d.set_parent(&w);
        }
        if let Some(f) = d.blocking_pick_folder().and_then(|p| p.into_path().ok()) {
            open_path(&app, f.to_string_lossy().into_owned());
        }
    });
}

fn menu(app: &AppHandle) -> tauri::Result<Menu<Wry>> {
    let file = SubmenuBuilder::new(app, "File")
        .item(&MenuItemBuilder::with_id("new", "New Script").accelerator("CmdOrCtrl+N").build(app)?)
        .item(&MenuItemBuilder::with_id("open", "Open…").accelerator("CmdOrCtrl+O").build(app)?)
        .item(&MenuItemBuilder::with_id("open_folder", "Open Folder…").accelerator("CmdOrCtrl+Shift+O").build(app)?)
        .separator()
        .item(&MenuItemBuilder::with_id("save", "Save").accelerator("CmdOrCtrl+S").build(app)?)
        .item(&MenuItemBuilder::with_id("save_as", "Save As…").accelerator("CmdOrCtrl+Shift+S").build(app)?)
        .item(&MenuItemBuilder::with_id("export_json", "Save JSON for the App…").accelerator("CmdOrCtrl+E").build(app)?)
        .separator()
        .item(&PredefinedMenuItem::close_window(app, Some("Close Window"))?);
    #[cfg(not(target_os = "macos"))]
    let file = file.separator().item(&PredefinedMenuItem::quit(app, Some("Exit"))?);
    let edit = SubmenuBuilder::new(app, "Edit")
        .item(&PredefinedMenuItem::cut(app, None)?)
        .item(&PredefinedMenuItem::copy(app, None)?)
        .item(&PredefinedMenuItem::paste(app, None)?)
        .item(&PredefinedMenuItem::select_all(app, None)?)
        .build()?;
    let mut m = MenuBuilder::new(app);
    #[cfg(target_os = "macos")]
    {
        let about = SubmenuBuilder::new(app, APP)
            .item(&PredefinedMenuItem::about(app, Some("About BIST Editor"), None)?)
            .separator()
            .item(&PredefinedMenuItem::hide(app, None)?)
            .item(&PredefinedMenuItem::hide_others(app, None)?)
            .item(&PredefinedMenuItem::show_all(app, None)?)
            .separator()
            .item(&PredefinedMenuItem::quit(app, None)?)
            .build()?;
        m = m.item(&about);
    }
    m = m.item(&file.build()?).item(&edit);
    #[cfg(target_os = "macos")]
    {
        let window = SubmenuBuilder::new(app, "Window")
            .item(&PredefinedMenuItem::minimize(app, None)?)
            .item(&PredefinedMenuItem::maximize(app, Some("Zoom"))?)
            .build()?;
        m = m.item(&window);
    }
    m.build()
}

/// Asks before closing a window with unsaved changes (true = close it)
fn ask_discard(app: &AppHandle, parent: Option<&WebviewWindow>, what: String) -> bool {
    let mut d = app
        .dialog()
        .message(what)
        .title(APP)
        .kind(MessageDialogKind::Warning)
        .buttons(MessageDialogButtons::OkCancelCustom("Don't Save".into(), "Cancel".into()));
    if let Some(w) = parent {
        d = d.parent(w);
    }
    d.blocking_show()
}

fn main() {
    let app = tauri::Builder::default()
        .plugin(tauri_plugin_single_instance::init(|app, args, cwd| {
            let files = files_in(&args, Path::new(&cwd));
            if files.is_empty() {
                match app.webview_windows().into_values().next() {
                    Some(w) => {
                        let _ = w.unminimize();
                        let _ = w.set_focus();
                    }
                    None => open_window(app, None, None),
                }
            }
            for f in files {
                open_path(app, f);
            }
        }))
        .plugin(tauri_plugin_dialog::init())
        .manage(Docs::default())
        .invoke_handler(tauri::generate_handler![read_text, write_text, read_folder, read_app, file_exists, delete_file, set_doc, pick_save, show_error, open_url, debug_shot])
        .setup(|app| {
            let h = app.handle().clone();
            app.set_menu(menu(&h)?)?;
            app.on_menu_event(|app, e| {
                let id = e.id().as_ref().to_string();
                match id.as_str() {
                    "new" => open_window(app, None, None),
                    "open" => pick_open(app.clone()),
                    "open_folder" => pick_folder(app.clone()),
                    _ => {
                        if let Some(w) = focused(app) {
                            let _ = w.emit_to(w.label(), "menu", id);
                        }
                    }
                }
            });
            // Debug builds only: BIST_EDITOR_EVAL=<file.js> runs that script in the first window (tests of the app)
            #[cfg(debug_assertions)]
            if let Ok(js) = std::env::var("BIST_EDITOR_EVAL") {
                let h2 = h.clone();
                std::thread::spawn(move || {
                    std::thread::sleep(std::time::Duration::from_millis(3000));
                    if let (Ok(code), Some(w)) = (std::fs::read_to_string(&js), h2.webview_windows().into_values().next()) {
                        let _ = w.eval(&code);
                    }

                });
            }
            let cwd = std::env::current_dir().unwrap_or_default();
            let files = files_in(&std::env::args().collect::<Vec<_>>(), &cwd);
            if !files.is_empty() {
                OPENED_AT_START.store(true, Ordering::SeqCst);
                for f in files {
                    open_path(&h, f);
                }
            } else {
                // macOS hands a double-clicked file over after the start (RunEvent::Opened): wait for it before an empty window
                std::thread::spawn(move || {
                    std::thread::sleep(std::time::Duration::from_millis(500));
                    if !OPENED_AT_START.load(Ordering::SeqCst) && h.webview_windows().is_empty() {
                        open_window(&h, None, None);
                    }
                });
            }
            Ok(())
        })
        .on_window_event(|window, event| match event {
            WindowEvent::CloseRequested { api, .. } => {
                let app = window.app_handle().clone();
                let label = window.label().to_string();
                let doc = app.state::<Docs>().0.lock().unwrap().get(&label).cloned().unwrap_or_default();
                if doc.dirty {
                    api.prevent_close();
                    std::thread::spawn(move || {
                        let w = app.get_webview_window(&label);
                        if ask_discard(&app, w.as_ref(), format!("{} has unsaved changes. Close it without saving?", file_name(&doc.path))) {
                            app.state::<Docs>().0.lock().unwrap().remove(&label);
                            if let Some(w) = w {
                                let _ = w.destroy();
                            }
                        }
                    });
                }
            }
            WindowEvent::Destroyed => {
                window.app_handle().state::<Docs>().0.lock().unwrap().remove(window.label());
            }
            WindowEvent::DragDrop(DragDropEvent::Drop { paths, .. }) => {
                for p in paths {
                    open_path(window.app_handle(), p.to_string_lossy().into_owned());
                }
            }
            _ => {}
        })
        .build(tauri::generate_context!())
        .expect("error while building BIST Editor");

    app.run(|app, event| match event {
        #[cfg(any(target_os = "macos", target_os = "ios"))]
        RunEvent::Opened { urls } => {
            OPENED_AT_START.store(true, Ordering::SeqCst);
            for u in urls {
                if let Ok(p) = u.to_file_path() {
                    open_path(app, p.to_string_lossy().into_owned());
                }
            }
        }
        RunEvent::ExitRequested { api, code, .. } => {
            // Quit with unsaved windows: ask once
            let dirty: Vec<String> = app.state::<Docs>().0.lock().unwrap().values().filter(|d| d.dirty).map(|d| file_name(&d.path)).collect();
            if !dirty.is_empty() && code.is_none() {
                api.prevent_exit();
                let app = app.clone();
                std::thread::spawn(move || {
                    if ask_discard(&app, None, format!("Unsaved changes in {}. Quit without saving?", dirty.join(", "))) {
                        app.state::<Docs>().0.lock().unwrap().clear();
                        app.exit(0);
                    }
                });
            }
        }
        _ => {}
    });
}
