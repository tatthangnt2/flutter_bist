// BIST Editor desktop app (Tauri 2): one window per file, the page is editor.html in host mode (see ../../host.js).
// Opens files from the command line (`bist-editor a.bist`), by double click (.bist is associated with the app), by
// dropping them on a window and from File → Open…; a second launch hands its files to the running app.
#![cfg_attr(not(debug_assertions), windows_subsystem = "windows")]

use std::collections::HashMap;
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

/// Opens [path] (None = a new script): in a window that already shows it, in an empty untitled window, or a new window
fn open_window(app: &AppHandle, path: Option<String>) {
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
            let _ = w.emit_to(w.label(), "open-path", p);
            let _ = w.set_focus();
            return;
        }
    }
    let label = format!("doc{}", NEXT.fetch_add(1, Ordering::SeqCst));
    let mut url = String::from("index.html");
    if let Some(p) = &path {
        url.push_str("?file=");
        url.push_str(&encode(p));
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
    std::fs::write(&path, text).map_err(|e| e.to_string())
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
                open_window(&app, Some(f.to_string_lossy().into_owned()));
            }
        }
    });
}

fn menu(app: &AppHandle) -> tauri::Result<Menu<Wry>> {
    let file = SubmenuBuilder::new(app, "File")
        .item(&MenuItemBuilder::with_id("new", "New Script").accelerator("CmdOrCtrl+N").build(app)?)
        .item(&MenuItemBuilder::with_id("open", "Open…").accelerator("CmdOrCtrl+O").build(app)?)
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
                    None => open_window(app, None),
                }
            }
            for f in files {
                open_window(app, Some(f));
            }
        }))
        .plugin(tauri_plugin_dialog::init())
        .manage(Docs::default())
        .invoke_handler(tauri::generate_handler![read_text, write_text, set_doc, pick_save, show_error, debug_shot])
        .setup(|app| {
            let h = app.handle().clone();
            app.set_menu(menu(&h)?)?;
            app.on_menu_event(|app, e| {
                let id = e.id().as_ref().to_string();
                match id.as_str() {
                    "new" => open_window(app, None),
                    "open" => pick_open(app.clone()),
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
                    open_window(&h, Some(f));
                }
            } else {
                // macOS hands a double-clicked file over after the start (RunEvent::Opened): wait for it before an empty window
                std::thread::spawn(move || {
                    std::thread::sleep(std::time::Duration::from_millis(500));
                    if !OPENED_AT_START.load(Ordering::SeqCst) && h.webview_windows().is_empty() {
                        open_window(&h, None);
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
                    open_window(window.app_handle(), Some(p.to_string_lossy().into_owned()));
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
                    open_window(app, Some(p.to_string_lossy().into_owned()));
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
