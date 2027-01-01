# Cài đặt BIST

[English](../../references/install.md) · *Tiếng Việt* &emsp;&emsp;&emsp;&emsp; [Tổng quan](../README.md) &emsp; [Kịch bản](scripts.md) &emsp; **Cài đặt** &emsp; [MCP](mcp.md)  

Trang này dành cho lập trình viên thêm BIST vào một ứng dụng Flutter: ghi gì vào `pubspec.yaml` và `main()`, làm sao để
kiểm thử viên thấy nút BIST, kịch bản lấy từ đâu, và cách cho BIST biết router, HTTP client, widget riêng của ứng dụng.
Ứng dụng Flutter thuần chỉ cần bước 1–4; bước 7 dành cho ứng dụng dùng go_router, Dio, widget riêng…

## 1. Thêm package

```yaml
dependencies:
  flutter_bist:
    git:
      url: https://github.com/tatthangnt2/flutter_bist.git
      ref: main
```

flutter_bist không phụ thuộc plugin nào: chạy được trên Android, iOS, desktop và web (JS và Wasm; MCP qua cầu nối, xem [mcp.md](mcp.md) mục 2.5).

## 2. Khởi chạy BIST trong `main()`

```dart
import 'package:flutter/material.dart';
import 'package:flutter_bist/flutter_bist.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Bist.init(scriptAssets: 'assets/bist/'); // BistProvider mặc định: ứng dụng Flutter thuần
  runApp(MaterialApp(
    navigatorObservers: [Bist.navigatorObserver], // route cho nav / back / route:
    builder: BistView.overlay,                    // nút "BIST" nổi
    routes: {...},
  ));
}
```

Tham số của `Bist.init`:

| Tham số | Mặc định | Ý nghĩa |
|---|---|---|
| `provider` | `BistProvider()` | Cách BIST làm việc với ứng dụng ([bước 7](#7-kết-nối-ứng-dụng-bistprovider)). |
| `scriptAssets` | `null` (không nạp gì) | Thư mục asset chứa kịch bản: nạp mọi tệp `*.json` trong đó (và tệp `*.bist` cũ chứa JSON; tệp `.bist` dạng mã thì bỏ qua). |
| `scripts` | `[]` | Kịch bản dạng chữ, thay cho asset ([không nằm trong bản lên cửa hàng](#not-in-store)). |
| `showBistOverlay` | `null` | Hiện nút BIST: `true` hiện cả trong bản Release, `false` không bao giờ hiện, `null` chỉ hiện ở bản debug / profile, trừ khi có `SHOW_BIST_OVERLAY=true` ([bước 4](#4-nút-và-bảng-bist)). |
| `dartDefine` | `true` | Đọc `BIST_RUN_IDS`, `BIST_RUN_TAGS`, `BIST_RUN_MODE`, `BIST_MCP_PORT` từ `--dart-define` ([bước 6](#6-chạy-từ-dòng-lệnh-hoặc-ai-agent)). |

Lệnh chờ tới khi nạp xong kịch bản và trả về số tệp kịch bản đã nạp. Thiếu `Bist.navigatorObserver` thì provider mặc
định không biết route hiện tại.

## 3. Thêm kịch bản vào ứng dụng

Viết kịch bản ([Kịch bản](scripts.md)), đặt các tệp `.json` đã xuất vào `assets/bist/` (tệp mã `.bist` để cạnh cũng được) và khai báo thư mục trong
`pubspec.yaml`:

```yaml
flutter:
  assets:
    - assets/bist/
```

Mỗi tệp kịch bản là một `BistScript` có `id` trùng tên tệp; các tệp được nạp theo thứ tự tên. Tệp định dạng cũ (gốc
`BistSuite`, schema 4) vẫn nạp được, kèm cảnh báo "old format" – chuyển một lần bằng `dart run flutter_bist:migrate
assets/bist` (thêm `--dry-run` để chỉ xem thay đổi). Có thể thêm kịch bản bằng mã
(`Bist.instance.add(...)`, `Bist.instance.loadAssets(...)`) hoặc để kiểm thử viên thêm từ URL / JSON dán vào
([bước 5](#5-nguồn-kịch-bản--cài-đặt)). Ứng dụng kiểm từng kịch bản khi nạp: tệp lỗi bị bỏ qua và in lỗi ra console;
cảnh báo (bước tìm theo chữ trong bộ không đặt `locale`, định dạng cũ, kịch bản viết cho phiên bản khác) chỉ in ra. Kịch
bản có `appIds` chỉ gồm ứng dụng khác thì hiện "Not applicable" và không chạy; nguồn URL / dán mà mọi kịch bản đều cho
ứng dụng khác thì bị từ chối. Muốn vậy, trả tên package trong `BistProvider.appPackage` ([bên dưới](#màn-hình-và-ứng-dụng)).

<a id="not-in-store"></a>**Không để kịch bản trong bản lên cửa hàng.** Asset có trong mọi bản build, và ai cũng mở được tệp APK, IPA để đọc. Muốn chỉ bản
dùng để kiểm thử mới có kịch bản thì xuất thêm ra mã Dart:

```bash
node <flutter_bist>/bin/bist.mjs <thư mục dự án> <thư mục JSON> --dart bist/scripts.g.dart
```

Không khai báo thư mục JSON trong `pubspec.yaml`. Bản kiểm thử chạy từ một `main()` riêng (`flutter run -t bist/main.dart`):

```dart
import 'scripts.g.dart';

await Bist.init(scripts: bistScripts);
```

Bản lên cửa hàng chạy từ `lib/main.dart`, tệp này không import `scripts.g.dart` nên bản build không có kịch bản. Nếu hai loại bản
dùng chung một `main()` thì đặt lời gọi sau một hằng số, trình biên dịch sẽ bỏ danh sách này khỏi bản lên cửa hàng:

```dart
if (const String.fromEnvironment('ENV') != 'production') await Bist.init(scripts: bistScripts);
```

Kiểm một lần trên tệp thật: `unzip -p app.aab | grep -c '<id một bài của bạn>'` in ra `0`.

## 4. Nút và bảng BIST

`builder: BistView.overlay` đặt một nút tròn **BIST** kéo được lên trên ứng dụng. Chạm vào nút thì bảng BIST mở ra trên
nền ứng dụng làm mờ: thanh tiêu đề (‹ · "BIST v…" kèm nguồn kịch bản và máy chủ ở dòng dưới · ⚙), rồi tới các mục
**Test data**, **Test script** và **Test result** (tiếng Việt: Dữ liệu thử, Kịch bản, Kết quả). Cách kiểm thử viên dùng: [Tổng quan, Bước 3](../README.md#bước-3-chạy-trên-ứng-dụng).
**Dữ liệu thử** liệt kê [`data`](scripts.md#data) của các kịch bản, mỗi giá trị một dòng, tên viết như trong bước (`user.name` cho `{{data.user.name}}`); giá trị có tên giống mật khẩu hiện là `••••`.

| Muốn | Làm |
|---|---|
| Có nút ở bản debug / profile (mặc định) | Không cần làm gì. |
| Có nút ở bản Release cho kiểm thử viên | `Bist.init(..., showBistOverlay: true)` hoặc `flutter build … --dart-define=SHOW_BIST_OVERLAY=true`. |
| Không bao giờ có nút (vd. bản store vẫn chạy `BIST_RUN_IDS`) | `showBistOverlay: false`, hoặc `BistView.overlay(context, child, enabled: false)`. |
| Đặt các mục vào màn gỡ lỗi riêng của ứng dụng | `BistView.units()` (Test script) và `BistView.results()` (Test result), hoặc cả `BistView()`. `style: BistSectionStyle(...)` đổi dòng tiêu đề (chữ, số đếm, mũi tên) theo màn của ứng dụng. `BistView.pausedBar(onRun:)` đặt dưới danh sách: lần chạy đang tạm dừng, **Cancel** (Huỷ), **Continue** (Tiếp tục); `onRun` để đóng bảng của ứng dụng. |
| Chữ tiếng Việt | `BistView.overlay(context, child, localizations: const BistLocalizationVi())`, hoặc theo ngôn ngữ ứng dụng: `localizationsDelegates: [const BistLocalizationsDelegate({'vi': BistLocalizationVi()}), ...]`. |

Không đưa nút vào bản phát hành lên store: ai cũng có thể chạy kịch bản trên tài khoản thật.

**Giao diện.** BIST vẽ nút, bảng và mọi popup bằng theme sáng riêng, `BistView.theme` (nền trắng, `Colors.blueAccent`,
chữ đen 80 %, viền ô nhập xám), nên theme tối hoặc màu khác của ứng dụng không làm đổi giao diện BIST. Dùng
`BistView.theme` nếu thêm dòng riêng vào bảng.

## 5. Nguồn kịch bản (⚙ Cài đặt)

Màn ⚙ Cài đặt của bảng có, từ trên xuống: **BIST v…** kèm công tắc hiện hoặc ẩn nút BIST, **Máy chủ** khi ứng dụng khai danh sách
([cả hai ở bên dưới](#công-tắc-nút-bist-và-máy-chủ--cài-đặt)), rồi **Nguồn BIST**.

**Nguồn BIST** mở danh sách các nguồn kịch bản: kịch bản của ứng dụng **In the app (default)**,
rồi các nguồn kiểm thử viên thêm – một URL "(URL)" hoặc JSON dán vào "(Paste)". Mỗi lúc chỉ dùng một nguồn; **SET** để
chuyển, giữ lâu để xoá nguồn đã thêm, **Add** mở popup gồm tên và một ô nhập: một dòng `http(s)://…` được hiểu là URL,
còn lại là JSON kịch bản. Nguồn được kiểm như asset trước khi thêm (lỗi thì popup vẫn mở). Danh sách nguồn và nguồn
đang dùng được nhớ qua các lần mở ứng dụng trong `BistProvider.storageDir()`; URL được tải lại khi mở ứng dụng, mất mạng
thì dùng bản đã lưu ("saved copy from HH:mm"). Trên web, nguồn lưu trong `localStorage` của trình duyệt, URL do trình
duyệt tải: máy chủ phải cho phép origin của trang (CORS), không thì báo lỗi.

<img src="../../images/bist_settings.png" alt="Cài đặt BIST: nguồn kịch bản và công tắc tính năng thử" width="260">

Làm bằng mã:

| API | Chức năng |
|---|---|
| `Bist.instance.sources` | Mọi nguồn: `BistSource.app` trước, rồi các nguồn đã thêm, cũ trước. |
| `Bist.instance.source` | Nguồn đang dùng (`id`, `kind`: `app` / `url` / `paste`, `name`, `url`, `time`, `savedCopy`, `suites`). |
| `Bist.instance.addSource(name:, input: / url: / json:, use: true)` | Thêm nguồn (tải / kiểm ngay); trả về lỗi, hoặc `null` khi đã thêm. |
| `Bist.instance.useSource(id)` | Chuyển sang một nguồn (URL được tải lại); trả về lỗi, hoặc `null`. |
| `Bist.instance.useAppScripts()` | Quay về kịch bản của ứng dụng (`useSource('app')`). |
| `Bist.instance.removeSource(id)` | Xoá nguồn đã thêm; nếu đang dùng thì chuyển về kịch bản của ứng dụng. |
| `Bist.isUrl(text)` | Cách ô Add phân biệt URL với JSON. |
| `Bist.instance.checkScripts()` | Báo cáo **Check scripts**: các bước của kịch bản đã nạp mà phần tử không có trên màn này, cảnh báo tìm theo chữ thiếu `locale`, và kịch bản định dạng cũ hoặc cho ứng dụng / phiên bản khác. |
| `Bist.instance.stop()` | Dừng lần chạy đang diễn ra sớm nhất có thể; `false` khi không có gì đang chạy. Bước đang chạy bỏ dở, phần dọn dẹp (`after`) vẫn chạy. Bài đã xong giữ kết quả, bài bị cắt ngang là `skipped`, các bài còn lại không chạy; kết quả có `stopped`. |
| `Bist.instance.pause()` / `resume()` | Giữ yên lần chạy đang diễn ra, rồi chạy tiếp từ chỗ đó. Kiểm thử viên chạm nút **BIST** là tạm dừng: bảng mở ra, dưới đáy có **Cancel** (Huỷ: kết thúc lần chạy, phần dọn dẹp vẫn chạy) và **Continue** (Tiếp tục); chạm ▶ thì có thêm **Run from the start** (Chạy lại từ đầu). Thời gian tạm dừng không tính vào timeout nào. Nút gỡ lỗi nổi của riêng ứng dụng: bọc trong `BistTouchThrough` (chạm của kịch bản đi xuyên qua nút), và gọi `await pause()` trước khi mở bảng. |

Màn Cài đặt còn hiện các **công tắc tính năng thử** của ứng dụng, khai báo trong `BistProvider.toggles`
([bên dưới](#công-tắc-tính-năng-thử-toggle--cài-đặt)).

Và **mục riêng** của ứng dụng (`BistProvider.settingItems`), nằm trên các công tắc: ví dụ tài khoản đang đăng nhập
([bên dưới](#mục-riêng-trong--cài-đặt)).

## 6. Chạy từ dòng lệnh hoặc AI Agent

- `flutter run --dart-define=BIST_RUN_IDS=login,orders.add` chạy các kịch bản này (id hoặc số như `1.2`) khi ứng dụng sẵn
  sàng (`BistProvider.isReady`); `--dart-define=BIST_RUN_TAGS=smoke` chạy mọi bài có một trong các tag đó, mỗi kịch
  bản một lần chạy, kèm những gì các bài đó cần (`pre`, `needs`, các bài đứng trước trong chuỗi). Chỉ ở bản debug / profile. `--dart-define=BIST_SETTINGS={"account":"review"}` đặt cài đặt lần chạy của kịch bản (không có thì
  dùng mặc định).
- `--dart-define=BIST_RUN_MODE=quick` chỉ chạy [kịch bản chính](scripts.md#run-modes), `full` (mặc định) chạy mọi bài,
  `deep` chạy thêm các bài do BIST tự sinh (tối đa 40 bài mỗi lần chạy, muốn nhiều hơn thì đặt
  `--dart-define=BIST_DEEP_MAX=100`). Không ghi id và tag thì chạy mọi kịch bản. Giá trị sai thì không chạy gì và in lỗi.
- `--dart-define=BIST_RUN_LOCALES=en,vi`, `--dart-define=BIST_RUN_SIZES=phone,desktop` chỉ chạy các
  [ngôn ngữ, khổ màn](scripts.md#locales) này của kịch bản; không ghi thì chạy hết, lượt này xong tới lượt kia. Các dòng `BIST|` và
  `junit.xml` ghi ngôn ngữ, khổ màn của từng lượt.
- Mỗi bước in một dòng JSON `BIST|{...}` – đọc trong output của `flutter run` hoặc bằng `adb logcat -d | grep "BIST|"` –
  nên kiểm được kịch bản mà không cần nhìn màn hình.
- Mỗi lần chạy ghi một thư mục kết quả trong `BistProvider.tempDir()/bist/<yyyy-MM-dd HH-mm-ss>/`: mỗi bài một thư mục
  (`1.1.1/`) gồm `pre.log` / `step.log` / `after.log` (mỗi thao tác một dòng: `<bước> ✓|✗ <lệnh>`, bước lỗi kèm lỗi, log
  lỗi của ứng dụng và chữ trên màn), `error.log`, `app_errors.log`, ảnh JPEG `shot_<giai đoạn>_<bước>.jpg` (bước lỗi và bước có
  `shot: true`), `snapshot_<giai đoạn>_<bước>.txt` (bước `snapshot()`), và `junit.xml` của cả lần chạy. Dòng `BIST|` của
  mỗi bài và mỗi lần chạy ghi thư mục của nó (`dir`).
- Lỗi ứng dụng ném ra trong lúc bài chạy (ngoại lệ không ai bắt, màn bị tràn) được ghi dưới bài đó với tên `appErrors`,
  trong bảng BIST, dòng `BIST|`, `app_errors.log` và `junit.xml`. Lỗi này không làm bài hỏng: mọi bước đều qua thì bài vẫn
  đạt.
- AI Agent điều khiển ứng dụng qua MCP Server trong ứng dụng và MCP Bridge trên máy tính:
  `--dart-define=BIST_MCP_PORT=7357` và `claude mcp add bist -- dart run flutter_bist:bist_mcp`. Xem [MCP](mcp.md).

## 7. Kết nối ứng dụng: `BistProvider`

`BistProvider` kết nối bộ chạy kịch bản với ứng dụng. Đây là **một class duy nhất**: mọi phương thức đều có mặc định,
chạy được với ứng dụng Flutter thuần hoặc báo "not supported" với tính năng cần hiểu biết riêng về ứng dụng. Kế thừa và
ghi đè những gì cần:

```dart
class MyBistProvider extends BistProvider {
  @override
  String? get currentRoute => router.location; // go_router, beamer, …

  @override
  Future<void> go(String path) async => router.go(path);

  @override
  bool get isProduction => Env.server == Server.production; // kịch bản `writes: true` bị từ chối

  @override
  String? testData(String group, String field) => testAccounts[group]?[field]; // {{tc:Admin.password}}

  @override
  void attachNetwork(BistNetworkHook hook) => dio.interceptors.insert(0, BistDioInterceptor(hook)); // mockApi / offline

  @override
  List<String?>? textsOf(Widget w) => w is MyButton ? [w.label] : null; // widget riêng
}

await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
```

Một thư viện UI có thể cung cấp provider riêng (kế thừa `BistProvider` với navigation, HTTP client và widget của thư
viện); ứng dụng dùng thư viện đó kế thừa tiếp (vd. thêm Dio adapter). Các nhóm phương thức:

### Màn hình và ứng dụng

| Phương thức | Mặc định | Khi nào cần ghi đè |
|---|---|---|
| `rootContext` | `WidgetsBinding.rootElement` | Khi ứng dụng render vào một root element khác. |
| `dialogContext` | `Navigator` được nhận diện bởi `Bist.navigatorObserver` | Khi các dialog `confirm` / `ask` cần sử dụng một Navigator khác. |
| `isReady` | Root element và một Navigator đã tồn tại | Khi `runFromEnvironment` (`BIST_RUN_IDS`) cần chờ ứng dụng hoàn tất đăng nhập / màn hình khởi động (splash). |
| `appVersion` | `null` (không kiểm phiên bản) | Trả về `'1.2.0+15'`: kịch bản có `appIds` ghi phiên bản khác vẫn chạy, kèm cảnh báo. |
| `appPackage` | `null` (mọi kịch bản đều được áp dụng) | Trả về package / bundle id (`com.example.app`; `packageName` của package_info_plus; trên web là tên kịch bản dùng): kịch bản có `appIds` chỉ gồm ứng dụng khác là "Not applicable". |
| `platform` | `android`, `ios`, `web`… của ứng dụng đang chạy | Phần nền tảng trong khoá `appIds` khác. |
| `env(key)` | `null` | Khi sử dụng `getEnv` / `{{env:key}}`, ví dụ: `user.name`, `app.version`, … Các khóa có dấu hiệu chứa thông tin nhạy cảm sẽ không được truyền đến phương thức này. |
| `toast(message)` | `SnackBar` | Khi ứng dụng có cơ chế hiển thị toast riêng. |
| `tempDir()` | `Directory.systemTemp` | Khi cần thay đổi nơi lưu thư mục kết quả (`bist/<run time>/<test number>/`: log, lỗi, ảnh chụp màn hình) và các file mẫu. Có thể sử dụng một vị trí khác, ví dụ thông qua `path_provider`. |
| `storageDir()` | iOS `Library/Application Support/flutter_bist`, Android `files/flutter_bist`, nền tảng khác `<tempDir>/flutter_bist` | Nơi ⚙ Cài đặt nhớ qua các lần mở ứng dụng (các nguồn kịch bản đã thêm và kịch bản của chúng, nguồn đang dùng), ví dụ `getApplicationSupportDirectory()` của `path_provider`. |

`Bist.instance.values['key'] = () => value;` được kiểm tra trước khi gọi `env`. Cách này thuận tiện khi cần cung cấp một vài giá trị của ứng dụng mà không phải triển khai provider riêng.

Các khóa có sẵn:

- `route`
- `app.version`
- `server.name`
- `locale`: ngôn ngữ đang hiển thị
- `size`: [khổ màn](scripts.md#locales) của lượt chạy; kịch bản không đặt khổ thì là `phone`, `tablet` hoặc `desktop` theo cửa sổ

### Điều hướng

| Phương thức | Mặc định |
|---|---|
| `currentRoute` | Tên của `PageRoute` trên cùng (cần khai báo `Bist.navigatorObserver` trong `navigatorObservers`). |
| `go(path)` (`nav`) | `Navigator.pushNamed` |
| `back()` (`back`) | `Navigator.maybePop` |
| `routeOf(element)` (bộ lọc `route:`) | `ModalRoute.of(element).settings.name` |

Khi sử dụng `go_router`, `beamer` hoặc `auto_route`, hãy ghi đè `currentRoute` và `go` để sử dụng location và cơ chế điều hướng tương ứng của router.

### Máy chủ

| Phương thức | Mặc định |
|---|---|
| `isProduction` | `false` |
| `serverName` | `null` |
| `switchServer(name, timeout)` (`server`) | Không được hỗ trợ. |

Một script hoặc suite có `writes: true` sẽ tạo mới hoặc thay đổi dữ liệu. BIST từ chối thực thi các bước kiểm thử khi `isProduction` có giá trị `true`.

Nếu không chắc chắn môi trường hiện tại có phải Production hay không, hãy trả về `true`.

### Ngôn ngữ

| Phương thức | Mặc định |
|---|---|
| `currentLocale` | Ngôn ngữ của `Localizations` của ứng dụng (`MaterialApp`), không có thì lấy của thiết bị, ví dụ `vi`, `en-US`. `app_info` của MCP hiển thị giá trị này. |
| `switchLocale(code)` (`locale`, `locale` của bộ / ca) | Không được hỗ trợ. |

Kịch bản tìm phần tử theo chữ chỉ đúng với một ngôn ngữ, trừ khi dùng [`arb.<khoá>`](scripts.md#arb). Bộ / ca có `locale: 'vi'` chuyển ứng dụng sang ngôn ngữ đó trước bước đầu và chuyển lại khi xong. Cài `switchLocale` giống thao tác đổi ngôn ngữ trong ứng dụng, chờ màn hình dựng lại rồi trả về ngôn ngữ đang dùng:

```dart
@override
Future<String?> switchLocale(String code) async {
  await AppSettings.instance.setLocale(Locale(code)); // whatever the app's language setting does
  await WidgetsBinding.instance.endOfFrame;            // rebuilt in the new language
  return currentLocale;
}
```
 Chưa cài thì kịch bản có `locale` vẫn chạy khi ứng dụng đang đúng ngôn ngữ; khác ngôn ngữ thì báo lỗi trước bước đầu.

### Nút tải lại kịch bản (`refreshScripts`)

| Phương thức | Mặc định |
|---|---|
| `refreshScripts` | `null`: không có nút. |

Dành cho ứng dụng lấy kịch bản từ máy chủ. Trả về một `BistRefresh` (`Future<String?> Function()`) thì mục **Kịch bản** có nút ↻ cạnh ▶: bấm nút thì BIST gọi hàm này, hiện vòng quay tới khi xong rồi hiện ✓. Hàm trả về `null` khi kịch bản đã là bản mới nhất, hoặc lỗi gặp phải; lỗi hiện chữ đỏ dưới tiêu đề và kịch bản đang có vẫn giữ nguyên. Ứng dụng tự nạp bản mới (`Bist.add`). Getter được đọc mỗi lần vẽ mục: trả về `null` khi chưa có nơi để tải, ví dụ khi chưa đăng nhập. Đang chạy kịch bản thì nút ↻ bị khoá.

```dart
@override
BistRefresh? get refreshScripts => account == null ? null : () async => (await loadScripts()) ? null : 'mất kết nối';
```

### Công tắc tính năng thử (`toggle`, ⚙ Cài đặt)

| Phương thức | Mặc định |
|---|---|
| `toggles` | Không có. |

Tính năng đang thử, công tắc gỡ lỗi: khai báo `BistToggle(id, label, read:, write:)` thì màn ⚙ Cài đặt của BIST hiện mỗi cái một công tắc, kịch bản bật / tắt bằng `toggle(id, on)`, `app_info` của MCP liệt kê ở `toggles`:

```dart
@override
List<BistToggle> get toggles => [
  BistToggle('new-checkout', 'New checkout screen', read: () => flags.newCheckout, write: (on) => flags.newCheckout = on),
];
```

### Công tắc nút BIST và máy chủ (⚙ Cài đặt)

| Phương thức | Mặc định |
|---|---|
| `saveShowOverlay(on)` | Không làm gì: lần mở sau nút hiện theo `Bist.init(showBistOverlay:)`. |
| `showOverlayInfo` | `null`: "Hiện nút BIST trên app". |
| `servers` | Rỗng: không có dòng **Máy chủ**. |
| `selectServer(name)` | `switchServer(name, 30 giây)`. |

Công tắc cạnh **BIST v…** đổi `Bist.instance.showOverlay` ngay. Ứng dụng lưu lựa chọn trong `saveShowOverlay` rồi truyền lại vào `Bist.init(showBistOverlay:)`; `showOverlayInfo` là dòng chữ dưới tiêu đề, ví dụ cách mở lại nút.

`servers` liệt kê các máy chủ kiểm thử viên được chọn, lấy từ đâu cũng được (bản build, cấu hình từ xa): `BistServer(name, url:, note:)`, `note` là chữ xám sau tên. Máy chủ trùng tên với `serverName` có dấu ✓, các máy chủ khác có nút **ĐẶT**; nút này gọi `selectServer` và hiện lỗi mà hàm trả về. Ứng dụng cần hỏi trước, hoặc phải mở lại, thì tự viết `selectServer` và gọi `BistOwnUi.closeAll()` trước khi mở hộp thoại của mình.

```dart
@override
List<BistServer> get servers => [
  for (final s in config.servers) BistServer(s.name, url: s.url, note: s.isRemote ? 'RemoteConfig' : ''),
];

@override
Future<void> saveShowOverlay(bool on) => prefs.setBool('bist-button', on); // Bist.init(showBistOverlay: prefs.getBool('bist-button'))
```

### Mục riêng trong ⚙ Cài đặt

| Phương thức | Mặc định |
|---|---|
| `settingItems(context)` | Không có. |

Ứng dụng tự thêm dòng vào màn ⚙ Cài đặt của BIST, thường là `BistSettingItem`. Bảng BIST che ứng dụng, nên dòng nào mở hộp thoại hay màn hình của ứng dụng thì gọi `BistOwnUi.closeAll()` trước và dùng `context` của ứng dụng:

```dart
@override
List<Widget> settingItems(BuildContext context) => [
  BistSettingItem('Account', subtitle: account.email, onPressed: () {
    BistOwnUi.closeAll(); // the BIST box covers the app
    showAccountDialog(navigatorKey.currentContext!);
  }),
];
```

### Dữ liệu kiểm thử và log

| Phương thức | Chức năng |
|---|---|
| `testData(group, field)` | Cung cấp dữ liệu cho `{{tc:<group>.<field>}}` – tài khoản kiểm thử và các dữ liệu khác được lưu bên ngoài kịch bản. |
| `listenLogs(onLog)` → hàm dừng | Phục vụ `expectLog` và thu thập lỗi ứng dụng trong kết quả kiểm thử (`BistLog` với `level: 'error'`). |
| `logHistory` | Cho phép `getLog` tìm kiếm cả những log được ghi trước khi kịch bản bắt đầu chạy. |

`BistLog(tag, level:, time:, data:)`:

- `tag`: Nội dung có thể tìm kiếm, ví dụ `POST /api/login`.
- `data`: Dữ liệu thuộc kiểu `Map` / `List` / `String`.

Có thể sử dụng `getLog(path: 'responseBody.data.userId')` để truy cập sâu vào dữ liệu. Các chuỗi JSON sẽ được tự động giải mã trong quá trình truy xuất.

### Giả lập mạng (`mockApi`, `offline`, `resetApi`)

Bộ thực thi chịu trách nhiệm xử lý logic so khớp (URL chứa `api`, HTTP method, `times`, `delay` và chế độ ngoại tuyến).

Provider chỉ cần chuyển tiếp các thao tác tương ứng đến HTTP client của ứng dụng:

```dart
@override
void attachNetwork(BistNetworkHook hook) => _hook = hook; // mockApi / offline đầu tiên của một lần chạy

@override
void detachNetwork() => _hook = null; // Kết thúc lần chạy
```

Với mỗi request, tầng HTTP của ứng dụng cần gọi `hook(method, uri)`:

| Giá trị trả về | Ý nghĩa |
|---|---|
| `null` | Gửi request thực tế đến máy chủ. |
| `BistOffline()` | Làm request thất bại như khi xảy ra lỗi kết nối mạng. |
| `BistMockResponse(status, body, message: …)` | Trả về phản hồi giả lập cho HTTP client. `isError` được xác định khi `status >= 400`; `message` là thông báo lỗi từ máy chủ được tìm thấy trong body (`message` / `error` / `title`). |

Ví dụ tích hợp với Dio:

```dart
class BistDioInterceptor extends Interceptor {
  final BistNetworkHook hook;
  BistDioInterceptor(this.hook);

  @override
  Future<void> onRequest(RequestOptions o, RequestInterceptorHandler h) async {
    final rs = await hook(o.method, o.uri);
    switch (rs) {
      case null:
        return h.next(o);
      case BistOffline():
        return h.reject(DioException.connectionError(requestOptions: o, reason: 'BIST offline'));
      case BistMockResponse(isError: false):
        return h.resolve(Response(requestOptions: o, statusCode: rs.status, data: jsonDecode(rs.body)));
      case BistMockResponse():
        final res = Response(requestOptions: o, statusCode: rs.status, data: rs.body, statusMessage: rs.message);
        return h.reject(DioException.badResponse(statusCode: rs.status, requestOptions: o, response: res));
    }
  }
}
```

Hãy đưa phản hồi giả lập đi qua cùng quy trình xử lý phản hồi như request thực tế (làm mới token, phân tích lỗi, …) để ứng dụng hiển thị kết quả đúng như những gì người dùng thực sự nhìn thấy.

### Chọn file (`pickFile`)

`addPickFile(url, name:)` tải file về và đưa vào hàng đợi. Khi ứng dụng mở trình chọn file / hình ảnh tiếp theo, file đã được đưa vào hàng đợi sẽ được trả về thay cho trình chọn file của hệ điều hành.

`closePickFiles()` khôi phục các trình chọn file thực tế và trả về số lượng file trong hàng đợi chưa được sử dụng.

Core không phụ thuộc vào bất kỳ plugin nào, vì vậy việc tích hợp hoàn toàn do provider đảm nhiệm. Ví dụ: thay thế `ImagePickerPlatform.instance` / `FilePicker.platform` trong thời gian các file đang nằm trong hàng đợi.

### Widget tùy chỉnh

`widgetOf(w)` trả về loại widget (`WidgetType`, `null` nghĩa là không xác định). Triển khai mặc định đã nhận diện được các widget Material / Cupertino.

Để hỗ trợ widget riêng, hãy ghi đè phương thức này và sử dụng `super.widgetOf(w)` làm phương án dự phòng:

```dart
@override
WidgetType? widgetOf(Widget w) => switch (w) {
  PrimaryButton() => WidgetType.button,
  InputText() => WidgetType.input,
  SvgPicture() => WidgetType.image,
  InputDropdown() => WidgetType.dropdown,
  _ => super.widgetOf(w),
};
```

Các phương thức khác trả về `null` khi widget không thuộc phạm vi xử lý của provider. Khi đó, các quy tắc nhận diện Material / Cupertino tích hợp sẵn sẽ được áp dụng.

| Phương thức | Chức năng |
|---|---|
| `textsOf(w)` | Cung cấp các nội dung văn bản dùng để tìm kiếm widget. Ví dụ: nút chỉ hiển thị icon nhưng có nhãn riêng, hoặc ô nhập liệu có nhãn do chính widget quản lý. |
| `widgetOf(w)` | Xác định loại widget cho bộ lọc `type: button / input / text / image / checkbox / radio / dropdown`. Hỗ trợ nhận diện nút bao quanh văn bản / icon, ô nhập liệu nằm cạnh nhãn và dropdown được sử dụng bởi `input(value)`. |
| `isEnabled(w)` | Phục vụ kiểm tra `expect(enabled: true)`. |
| `checkedOf(w)` / `selectedOf(w)` | Phục vụ kiểm tra `expect(checked: …)` / `expect(selected: …)`. |
| `enterText(field, value)` | Xử lý lệnh `input` đối với các ô nhập liệu cần cơ chế xử lý đặc biệt. Trả về một `Future` (lỗi hoặc `null`). |
| `inputDate(field, text, date, end:)` | Xử lý `inputDate` / `inputDateRange` đối với các trường nhập ngày tùy chỉnh của ứng dụng. |