# Catalog: aspects and subgroups

*English* · [Tiếng Việt](../../vi/testcase/catalog/README.md)

The 8 aspects of testing, their subgroups, codes and number of cases. A case code has 1 letter for the aspect, 2 letters for the subgroup, 2 digits for the cluster and 2 digits for the case: `IKB-0201` is case 01 of cluster 02, subgroup Keyboard (KB), aspect Interaction (I). A code never changes and is never reused.

The number of cases is counted by `scripts/update-catalog.py`; do not edit it by hand.

| Aspect | Code | Folder | Subgroups | Cases |
|---|---|---|---|---|
| Interaction | I | `interaction/` | 17 | 428 |
| UI | U | `ui/` | 16 | 248 |
| Data | D | `data/` | 16 | 211 |
| Reliability | R | `reliability/` | 11 | 122 |
| Function | F | `function/` | 16 | 163 |
| Compatibility | C | `compatibility/` | 12 | 107 |
| Security | S | `security/` | 14 | 150 |
| Performance | P | `performance/` | 13 | 85 |
| **Total** | | | **115** | **1514** |

## I – Interaction

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| ITA | [`tap.md`](interaction/tap.md) | Tap | 23 | Available |
| IDB | [`double_tap.md`](interaction/double_tap.md) | Double tap | 13 | Available |
| ILP | [`long_press.md`](interaction/long_press.md) | Long press | 20 | Available |
| ISW | [`swipe.md`](interaction/swipe.md) | Swipe on an item | 17 | Available |
| IDR | [`drag.md`](interaction/drag.md) | Drag and drop | 15 | Available |
| ISC | [`scroll.md`](interaction/scroll.md) | Scrolling content | 38 | Available |
| IPN | [`pinch.md`](interaction/pinch.md) | Pinch and multi-finger gestures: zoom in, zoom out, rotate | 12 | Available |
| IKB | [`keyboard.md`](interaction/keyboard.md) | On-screen keyboard | 108 | Available |
| IFC | [`focus.md`](interaction/focus.md) | Focus | 23 | Available |
| INV | [`navigation.md`](interaction/navigation.md) | Navigation | 32 | Available |
| IIP | [`input.md`](interaction/input.md) | Input and value selection | 42 | Available |
| ICP | [`select_copy.md`](interaction/select_copy.md) | Selecting, copying and pasting text | 17 | Available |
| IHW | [`hardware_key.md`](interaction/hardware_key.md) | Hardware buttons and physical keyboard | 9 | Available |
| ISG | [`system_gesture.md`](interaction/system_gesture.md) | System gestures | 9 | Available |
| INU | [`native_ui.md`](interaction/native_ui.md) | Native OS UI | 19 | Available |
| IRP | [`rapid_repeat.md`](interaction/rapid_repeat.md) | Rapid, repeated and overlapping actions | 20 | Available |
| IPT | [`pointer.md`](interaction/pointer.md) | Pointer: mouse, trackpad, scroll wheel, hover | 11 | Available |

## U – UI

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| ULY | [`layout.md`](ui/layout.md) | Layout, alignment, safe area | 13 | Available |
| USZ | [`size_spacing.md`](ui/size_spacing.md) | Size and spacing | 11 | Available |
| UCO | [`color.md`](ui/color.md) | Color, light and dark mode | 9 | Available |
| UTY | [`typography.md`](ui/typography.md) | Typography | 11 | Available |
| UIC | [`image_icon.md`](ui/image_icon.md) | Images and icons | 24 | Available |
| UTX | [`text_content.md`](ui/text_content.md) | Text content, truncation, overflow | 19 | Available |
| UST | [`state.md`](ui/state.md) | States: normal, pressed, selected, disabled, focused, hovered | 18 | Available |
| ULD | [`loading.md`](ui/loading.md) | Loading and progress | 19 | Available |
| UEM | [`empty_state.md`](ui/empty_state.md) | Empty state | 10 | Available |
| UER | [`error_state.md`](ui/error_state.md) | Error state | 12 | Available |
| UDG | [`dialog_popup.md`](ui/dialog_popup.md) | Dialogs, popups, bottom sheets | 34 | Available |
| UMN | [`menu_tooltip.md`](ui/menu_tooltip.md) | Menus and tooltips | 13 | Available |
| URE | [`responsive.md`](ui/responsive.md) | Responsive layout | 9 | Available |
| UAC | [`accessibility.md`](ui/accessibility.md) | Accessibility | 27 | Available |
| UFB | [`feedback_message.md`](ui/feedback_message.md) | Short messages: snackbar, toast, banner | 11 | Available |
| UAN | [`animation.md`](ui/animation.md) | Animations and screen transitions | 8 | Available |

## D – Data

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| DVL | [`validation.md`](data/validation.md) | Valid and invalid values | 23 | Available |
| DNL | [`empty_null.md`](data/empty_null.md) | Empty, null, whitespace | 14 | Available |
| DBV | [`boundary.md`](data/boundary.md) | Boundaries and limits | 17 | Available |
| DFM | [`format.md`](data/format.md) | Formats (email, phone number, money, numbers) | 20 | Available |
| DTZ | [`datetime.md`](data/datetime.md) | Dates, times, time zones, calendars | 18 | Available |
| DCV | [`conversion.md`](data/conversion.md) | Data conversion | 11 | Available |
| DST | [`storage.md`](data/storage.md) | Saving and reading back | 14 | Available |
| DSY | [`sync.md`](data/sync.md) | Sync and offline | 13 | Available |
| DDU | [`duplicate.md`](data/duplicate.md) | Duplicates | 8 | Available |
| DIT | [`integrity.md`](data/integrity.md) | Integrity and consistency | 10 | Available |
| DCF | [`conflict.md`](data/conflict.md) | Conflicts when several places edit | 8 | Available |
| DLG | [`large_data.md`](data/large_data.md) | Large data | 9 | Available |
| DIE | [`import_export.md`](data/import_export.md) | Import and export | 13 | Available |
| DCH | [`cache.md`](data/cache.md) | Cache and temporary data | 11 | Available |
| DUC | [`text_unicode.md`](data/text_unicode.md) | Unicode text: Vietnamese with diacritics, emoji, normalization, right-to-left | 12 | Available |
| DMD | [`media_file.md`](data/media_file.md) | Files, images, audio, video: type, size, corruption | 10 | Available |

## R – Reliability

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| RIN | [`init.md`](reliability/init.md) | Startup and initialization | 12 | Available |
| RLC | [`lifecycle.md`](reliability/lifecycle.md) | App lifecycle: going to the background, coming back, screen lock | 14 | Available |
| RIR | [`interruption.md`](reliability/interruption.md) | Interruptions: calls, notifications, system dialogs | 13 | Available |
| RNW | [`network_recovery.md`](reliability/network_recovery.md) | Losing and regaining the network, server errors | 10 | Available |
| RER | [`error_exception.md`](reliability/error_exception.md) | Errors, exceptions, hangs | 9 | Available |
| RCR | [`crash_restart.md`](reliability/crash_restart.md) | Crash and reopen | 7 | Available |
| RRS | [`state_restore.md`](reliability/state_restore.md) | State restoration (including when the OS kills the app) | 11 | Available |
| RRP | [`repeat.md`](reliability/repeat.md) | Repeating many times | 9 | Available |
| RCN | [`task_cancel.md`](reliability/task_cancel.md) | Canceling and resuming long tasks | 10 | Available |
| RRL | [`low_resource.md`](reliability/low_resource.md) | Low resources: memory, disk, battery | 8 | Available |
| RAU | [`audio_media_session.md`](reliability/audio_media_session.md) | Audio and video sessions: background playback, headphones, other apps' audio | 19 | Available |

## F – Function

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| FIN | [`init.md`](function/init.md) | Initialization, opening a feature | 8 | Available |
| FCR | [`create.md`](function/create.md) | Create | 12 | Available |
| FLS | [`list.md`](function/list.md) | View a list | 12 | Available |
| FDT | [`detail.md`](function/detail.md) | View details | 7 | Available |
| FUP | [`update.md`](function/update.md) | Edit | 9 | Available |
| FDL | [`delete.md`](function/delete.md) | Delete | 9 | Available |
| FSE | [`search.md`](function/search.md) | Search | 13 | Available |
| FFL | [`filter.md`](function/filter.md) | Filter | 10 | Available |
| FSO | [`sort.md`](function/sort.md) | Sort | 7 | Available |
| FPG | [`pagination.md`](function/pagination.md) | Pagination, load more | 10 | Available |
| FRU | [`business_rule.md`](function/business_rule.md) | Conditions and business rules | 11 | Available |
| FNT | [`result_message.md`](function/result_message.md) | Result messages | 6 | Available |
| FCA | [`cancel.md`](function/cancel.md) | Cancel an action | 7 | Available |
| FPU | [`push_notification.md`](function/push_notification.md) | Push notifications, opening the app from a notification | 25 | Available |
| FST | [`settings.md`](function/settings.md) | User settings: on / off, applied at once, saved | 12 | Available |
| FSH | [`share.md`](function/share.md) | Sharing out, opening shared links | 5 | Available |

## C – Compatibility

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| CPL | [`platform.md`](compatibility/platform.md) | Platforms: Android, iOS, web | 8 | Available |
| COV | [`os_version.md`](compatibility/os_version.md) | OS versions | 7 | Available |
| CDV | [`device.md`](compatibility/device.md) | Devices and manufacturers | 7 | Available |
| CSZ | [`screen_size.md`](compatibility/screen_size.md) | Screen sizes, split screen, foldables | 8 | Available |
| CDP | [`density.md`](compatibility/density.md) | Resolution, pixel density, zoom | 7 | Available |
| COR | [`orientation.md`](compatibility/orientation.md) | Screen rotation | 10 | Available |
| CBR | [`browser.md`](compatibility/browser.md) | Browsers | 13 | Available |
| CAV | [`app_upgrade.md`](compatibility/app_upgrade.md) | App versions, in-place updates, minimum version | 10 | Available |
| CNW | [`network_type.md`](compatibility/network_type.md) | Network types | 8 | Available |
| CLC | [`locale.md`](compatibility/locale.md) | Language and region | 12 | Available |
| CSY | [`system_settings.md`](compatibility/system_settings.md) | System settings | 9 | Available |
| CPH | [`peripheral.md`](compatibility/peripheral.md) | Peripherals | 8 | Available |

## S – Security

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| SAU | [`authentication.md`](security/authentication.md) | Authentication: sign-in, passwords, OTP, biometrics | 22 | Available |
| SAZ | [`authorization.md`](security/authorization.md) | Authorization, access to other people's data | 12 | Available |
| SSS | [`session.md`](security/session.md) | Sign-in sessions | 14 | Available |
| SAP | [`api_access.md`](security/api_access.md) | API access | 9 | Available |
| SSD | [`sensitive_data.md`](security/sensitive_data.md) | Sensitive data: display, logs, app switcher snapshots, screenshots | 10 | Available |
| SEN | [`encryption.md`](security/encryption.md) | Encryption and secure connections | 9 | Available |
| SIV | [`input_validation.md`](security/input_validation.md) | Input validation: injection, malicious strings, paths | 11 | Available |
| STM | [`tampering.md`](security/tampering.md) | Tampering: forged or modified data, modified app, rooted / jailbroken devices | 8 | Available |
| STK | [`token.md`](security/token.md) | Tokens and credentials | 8 | Available |
| SPV | [`privacy.md`](security/privacy.md) | Privacy: consent, account deletion, private by default | 11 | Available |
| SSG | [`secure_storage.md`](security/secure_storage.md) | Secure storage on the device | 8 | Available |
| SCF | [`config.md`](security/config.md) | Security configuration: defaults, debug mode | 7 | Available |
| SOP | [`os_permission.md`](security/os_permission.md) | OS permissions | 11 | Available |
| SAB | [`abuse_rate_limit.md`](security/abuse_rate_limit.md) | Abuse protection: rate limits, costly features (SMS, email), spam | 10 | Available |

## P – Performance

| Code | File | Subgroup | Cases | Status |
|---|---|---|---|---|
| PST | [`startup.md`](performance/startup.md) | Startup time (cold, warm, hot; first web load) | 8 | Available |
| PSC | [`screen_open.md`](performance/screen_open.md) | Screen opening time | 6 | Available |
| PRS | [`response.md`](performance/response.md) | Response to actions | 7 | Available |
| PLD | [`data_load.md`](performance/data_load.md) | Data loading speed | 7 | Available |
| PPR | [`processing.md`](performance/processing.md) | Processing speed (image compression, encryption, file export) | 7 | Available |
| PSM | [`smoothness.md`](performance/smoothness.md) | Smooth scrolling and animations | 7 | Available |
| PME | [`memory.md`](performance/memory.md) | Memory | 7 | Available |
| PCP | [`cpu.md`](performance/cpu.md) | CPU and device heat | 6 | Available |
| PBT | [`battery.md`](performance/battery.md) | Battery | 6 | Available |
| PNW | [`network_usage.md`](performance/network_usage.md) | Network and mobile data usage | 6 | Available |
| PLT | [`load.md`](performance/load.md) | Load and overload (server) | 6 | Available |
| PSK | [`soak.md`](performance/soak.md) | Long running (soak) | 5 | Available |
| PSZ | [`app_size.md`](performance/app_size.md) | Size of the app, the web build and the data on the device | 7 | Available |
