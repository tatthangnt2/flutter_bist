# BistProvider

[English](../provider.md) · Tiếng Việt

`BistProvider` kết nối bộ thực thi kiểm thử với ứng dụng. Đây là **một class duy nhất**: mọi phương thức đều có triển khai mặc định, hoạt động được với ứng dụng Flutter thuần hoặc trả về trạng thái "not supported" đối với những tính năng cần thông tin đặc thù của ứng dụng.

Chỉ cần kế thừa class này và ghi đè những phương thức cần thiết:

```dart
await Bist.init(provider: MyBistProvider(), scriptAssets: 'assets/bist/');
```

Một thư viện UI có thể cung cấp provider riêng (kế thừa `BistProvider` và tích hợp navigation, HTTP client cùng các widget của thư viện). Ứng dụng sử dụng thư viện đó có thể tiếp tục kế thừa provider để mở rộng thêm (ví dụ: tích hợp Dio adapter).

## Màn hình và ứng dụng

| Phương thức | Mặc định | Khi nào cần ghi đè |
|---|---|---|
| `rootContext` | `WidgetsBinding.rootElement` | Khi ứng dụng render vào một root element khác. |
| `dialogContext` | `Navigator` được nhận diện bởi `Bist.navigatorObserver` | Khi các dialog `confirm` / `ask` cần sử dụng một Navigator khác. |
| `isReady` | Root element và một Navigator đã tồn tại | Khi `runFromEnvironment` (`BIST_RUN_IDS`) cần chờ ứng dụng hoàn tất đăng nhập / màn hình khởi động (splash). |
| `appVersion` | `null` (mọi kịch bản đều được áp dụng) | Khi sử dụng `minVersion` / `maxVersion` – trả về phiên bản như `'1.2.0+15'` (xem `TestVersion.tryFrom`). |
| `env(key)` | `null` | Khi sử dụng `getEnv` / `{{env:key}}`, ví dụ: `user.name`, `app.version`, … Các khóa có dấu hiệu chứa thông tin nhạy cảm sẽ không được truyền đến phương thức này. |
| `toast(message)` | `SnackBar` | Khi ứng dụng có cơ chế hiển thị toast riêng. |
| `tempDir()` | `Directory.systemTemp` | Khi cần thay đổi nơi lưu thư mục kết quả (`bist/<run time>/<test number>/`: log, lỗi, ảnh chụp màn hình) và các file mẫu. Có thể sử dụng một vị trí khác, ví dụ thông qua `path_provider`. |
| `storageDir()` | iOS `Library/Application Support/flutter_bist`, Android `files/flutter_bist`, nền tảng khác `<tempDir>/flutter_bist` | Nơi ⚙ Cài đặt nhớ qua các lần mở ứng dụng (các nguồn kịch bản đã thêm và kịch bản của chúng, nguồn đang dùng), ví dụ `getApplicationSupportDirectory()` của `path_provider`. |

`Bist.instance.values['key'] = () => value;` được kiểm tra trước khi gọi `env`. Cách này thuận tiện khi cần cung cấp một vài giá trị của ứng dụng mà không phải triển khai provider riêng.

Các khóa có sẵn:

- `route`
- `app.version`
- `server.name`

## Điều hướng

| Phương thức | Mặc định |
|---|---|
| `currentRoute` | Tên của `PageRoute` trên cùng (cần khai báo `Bist.navigatorObserver` trong `navigatorObservers`). |
| `go(path)` (`nav`) | `Navigator.pushNamed` |
| `back()` (`back`) | `Navigator.maybePop` |
| `routeOf(element)` (bộ lọc `route:`) | `ModalRoute.of(element).settings.name` |

Khi sử dụng `go_router`, `beamer` hoặc `auto_route`, hãy ghi đè `currentRoute` và `go` để sử dụng location và cơ chế điều hướng tương ứng của router.

## Máy chủ

| Phương thức | Mặc định |
|---|---|
| `isProduction` | `false` |
| `serverName` | `null` |
| `switchServer(name, timeout)` (`server`) | Không được hỗ trợ. |

Một script hoặc suite có `writes: true` sẽ tạo mới hoặc thay đổi dữ liệu. BIST từ chối thực thi các bước kiểm thử khi `isProduction` có giá trị `true`.

Nếu không chắc chắn môi trường hiện tại có phải Production hay không, hãy trả về `true`.

## Ngôn ngữ

| Phương thức | Mặc định |
|---|---|
| `currentLocale` | Ngôn ngữ của `Localizations` của ứng dụng (`MaterialApp`), không có thì lấy của thiết bị, ví dụ `vi`, `en-US`. `app_info` của MCP hiển thị giá trị này. |
| `switchLocale(code)` (`locale`, `locale` của bộ / ca) | Không được hỗ trợ. |

Kịch bản tìm phần tử theo chữ chỉ đúng với một ngôn ngữ. Bộ / ca có `locale: 'vi'` chuyển ứng dụng sang ngôn ngữ đó trước bước đầu và chuyển lại khi xong. Cài `switchLocale` giống thao tác đổi ngôn ngữ trong ứng dụng, chờ màn hình dựng lại rồi trả về ngôn ngữ đang dùng (ví dụ ở [provider.md](../provider.md#language)). Chưa cài thì kịch bản có `locale` vẫn chạy khi ứng dụng đang đúng ngôn ngữ; khác ngôn ngữ thì báo lỗi trước bước đầu.

## Công tắc tính năng thử (`toggle`, ⚙ Cài đặt)

| Phương thức | Mặc định |
|---|---|
| `toggles` | Không có. |

Tính năng đang thử, công tắc gỡ lỗi: khai báo `BistToggle(id, label, read:, write:)` thì màn ⚙ Cài đặt của BIST hiện mỗi cái một công tắc, kịch bản bật / tắt bằng `toggle(id, on)`, `app_info` của MCP liệt kê ở `toggles` (ví dụ ở [provider.md](../provider.md#test-toggles-toggle--settings)).

## Dữ liệu kiểm thử và log

| Phương thức | Chức năng |
|---|---|
| `testData(group, field)` | Cung cấp dữ liệu cho `{{tc:<group>.<field>}}` – tài khoản kiểm thử và các dữ liệu khác được lưu bên ngoài kịch bản. |
| `listenLogs(onLog)` → hàm dừng | Phục vụ `expectLog` và thu thập lỗi ứng dụng trong kết quả kiểm thử (`BistLog` với `level: 'error'`). |
| `logHistory` | Cho phép `getLog` tìm kiếm cả những log được ghi trước khi kịch bản bắt đầu chạy. |

`BistLog(tag, level:, time:, data:)`:

- `tag`: Nội dung có thể tìm kiếm, ví dụ `POST /api/login`.
- `data`: Dữ liệu thuộc kiểu `Map` / `List` / `String`.

Có thể sử dụng `getLog(path: 'responseBody.data.userId')` để truy cập sâu vào dữ liệu. Các chuỗi JSON sẽ được tự động giải mã trong quá trình truy xuất.

## Giả lập mạng (`mockApi`, `offline`, `resetApi`)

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

## Chọn file (`pickFile`)

`addPickFile(url, name:)` tải file về và đưa vào hàng đợi. Khi ứng dụng mở trình chọn file / hình ảnh tiếp theo, file đã được đưa vào hàng đợi sẽ được trả về thay cho trình chọn file của hệ điều hành.

`closePickFiles()` khôi phục các trình chọn file thực tế và trả về số lượng file trong hàng đợi chưa được sử dụng.

Core không phụ thuộc vào bất kỳ plugin nào, vì vậy việc tích hợp hoàn toàn do provider đảm nhiệm. Ví dụ: thay thế `ImagePickerPlatform.instance` / `FilePicker.platform` trong thời gian các file đang nằm trong hàng đợi.

## Widget tùy chỉnh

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