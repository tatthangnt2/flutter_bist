# Bài 2. Tổ chức kịch bản

[English](../02_organizing_scripts.md) · *Tiếng Việt*

Kịch bản thường có tiền điều kiện (pre-condition) và nhiều thao tác lặp lại. Để kịch bản gọn và dễ sửa, chúng ta có thể gom các bài cùng chức năng, chạy các bài phụ thuộc nhau theo đúng thứ tự, gọi lại bài có sẵn thay vì chép lại, dùng chung dữ liệu, chuẩn bị trước và dọn dẹp sau.

Kịch bản của mọi dự án viết theo cùng một cây, ba nhóm:

```text
Demo                      # kịch bản của dự án
├── Components            # những gì bài khác dùng lại (suite)
│   ├── Tài khoản
│   └── InputText
├── Screens               # từng màn hình (suite)
│   ├── Đăng nhập
│   └── Đơn hàng
└── Workflows             # từng luồng nghiệp vụ (suite)
    └── Tạo đơn hàng
```

| Nhóm | Mỗi mục là | Kiểm gì |
|---|---|---|
| **Components** | Một phần được dùng lại ở nhiều nơi: bài mà bài khác gọi tới, vd. đăng nhập, đăng xuất, mở Cài đặt; hoặc một component dùng chung, vd. ô nhập | Phần đó tự chạy đúng, để các bài khác chỉ việc gọi |
| **Screens** | Một màn hình | Từng component trên màn hình, các component phối hợp với nhau, chuyển sang màn hình khác rồi quay lại, đưa ứng dụng xuống nền rồi mở lại |
| **Workflows** | Một luồng nghiệp vụ, vd. đơn xin nghỉ: gửi, duyệt, xem kết quả | Luồng chính, từ đầu tới khi đạt mục đích, và các luồng phụ: bị từ chối, huỷ giữa chừng, mất mạng, máy chủ báo lỗi |

Không biết đặt bài ở đâu thì hỏi lần lượt: bài khác có gọi tới nó không, có thì vào **Components**; nó làm một việc nghiệp vụ, hoặc kiểm lúc việc đó trục trặc thì vào **Workflows**; còn lại vào **Screens**. Nhóm nào có bài thì mới hiện trong cây.

Trên bảng BIST, chạm **▶** ở đúng phần cần kiểm: ở **Đăng nhập** để kiểm một màn hình, ở **Screens** để kiểm mọi màn hình, ở **Demo** để kiểm cả dự án, gồm **Screens** và **Workflows**. Nhóm **Components** không có **▶**: bài trong đó chạy khi bài khác gọi tới, và vẫn chạy riêng từng bài được.

Mục 1 đến 5 dưới đây viết đầy đủ cho một mục trong cây là màn hình đăng nhập; mục 6 ghép các mục thành cây của cả dự án. Bài này lấy kịch bản đăng nhập ở [Bài 1. Bắt đầu](01_getting_started.md) và bổ sung dần, mỗi mục thêm một phần, tới khi kiểm đủ màn hình đăng nhập của ứng dụng demo: đăng nhập sai, đăng nhập đúng, đăng xuất, đổi tài khoản. Kịch bản hoàn chỉnh ở [examples/lesson_organize.bist](examples/lesson_organize.bist), chép vào là chạy được.

Để chạy thử riêng được, mục 1 đến 5 viết màn hình đăng nhập gọn trong một tệp, tất cả nằm trong `script(…)`; mục 6 nói trong dự án thì phần nào đặt ở đâu. Mỗi đoạn mã dưới đây đều có phần bao ngoài `script(…)` để bạn thấy phần mới nằm ở đâu. Chú thích `// mới` chỉ phần vừa thêm, `// …` chỉ phần giữ nguyên nên được lược bớt.

## 1. Nhóm kịch bản và nhóm theo trình tự

Bài 1 mới có một bài **Bỏ trống mật khẩu**. Giờ thêm bài **Sai mật khẩu**. Hai bài này không liên quan gì nhau, bài này lỗi thì bài kia vẫn nên chạy, nên gom vào **nhóm kịch bản** (suite).

Tiếp theo là đăng xuất. Muốn đăng xuất thì phải đăng nhập được trước, nên hai bài **Đăng nhập quản trị** và **Đăng xuất** gom vào **nhóm theo trình tự** (sequence): BIST chạy lần lượt từ trên xuống, một bài lỗi thì các bài sau được bỏ qua.

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  locale: 'en',
  appIds: {
    'android:com.example.flutter_bist_example': '1.0.0',
    'ios:com.example.flutterBistExample': '1.0.0',
  },
  units: [
    suite( // mới: nhóm các bài độc lập
      'Đăng nhập sai',
      id: 'lesson_organize.wrong',
      units: [
        test( // bài đã có ở Bài 1
          'Bỏ trống mật khẩu',
          id: 'lesson_organize.wrong.empty_password',
          steps: [
            nav('/login'),
            input('alice', label: 'Username'),
            input('', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Please enter your username and password.'),
          ],
        ),
        test( // mới: vẫn chạy dù bài trên lỗi
          'Sai mật khẩu',
          id: 'lesson_organize.wrong.password',
          steps: [
            nav('/login'),
            input('alice', label: 'Username'),
            input('x', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Wrong password.'),
          ],
        ),
      ],
    ),
    sequence( // mới: nhóm các bài phải chạy theo thứ tự
      'Đăng xuất, đổi tài khoản',
      id: 'lesson_organize.sign_out',
      units: [
        test(
          'Đăng nhập quản trị',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input('bob', label: 'Username'), // app demo: bob là quản trị, tên khác là nhân viên
            input('secret', label: 'Password'), // app demo nhận mật khẩu này
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains), // thấy dòng có chứa chữ (Admin)
          ],
        ),
        test( // bị bỏ qua nếu bài trên lỗi
          'Đăng xuất',
          id: 'lesson_organize.sign_out.logout',
          steps: [
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
      ],
    ),
  ],
);
```

Đăng nhập xong, ứng dụng demo hiện dòng **Signed in as bob (Admin)**. `match: TextMatch.contains` cho phép chỉ so một phần của dòng chữ.

Trong Editor, chọn một bài ở cây rồi bấm **⋮** → **New suite below** để thêm nhóm ngay dưới bài đó; chọn một nhóm thì mục này là **New suite inside** (thêm vào trong nhóm). Thêm bài bằng **New testcase below** hoặc **New testcase** theo cùng cách. Muốn thêm màn hình hoặc luồng thì chọn thư mục của nó ở cây rồi bấm **⋮** → **New screen…** hoặc **New workflow…**. Muốn nhóm theo trình tự thì sửa chữ `suite(` thành `sequence(` trong mã. Chọn một nhóm, khung bên phải chỉ hiện mã của nhóm đó:

<img src="../images/bist_editor_suite.png" alt="BIST Editor khi chọn một nhóm: khung bên phải chỉ hiện mã của nhóm" width="700">

Trên bảng BIST, mỗi nhóm là một dòng có **▶** riêng. Chạy riêng bài **Đăng xuất** thì BIST tự chạy bài **Đăng nhập quản trị** đứng trước nó.

## 2. Gọi lại bài kiểm thử

Giờ thêm bài **Đăng nhập tài khoản khác**: đăng xuất tài khoản quản trị xong, đăng nhập bằng nhân viên và kiểm không còn quyền quản trị. Các bước đăng nhập bắt đầu lặp lại ở nhiều bài. Thay vì chép lại, bạn đưa chúng vào nhóm **Đăng nhập đúng**, đặt `id` cho từng bài, rồi nơi nào cần thì gọi `runTest('<id của bài>')`. Khi màn hình đăng nhập đổi, chỉ phải sửa một chỗ.

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  // … locale, appIds như mục 1
  units: [
    // … nhóm Đăng nhập sai như mục 1
    suite( // mới: các bài đăng nhập để nơi khác gọi lại
      'Đăng nhập đúng',
      id: 'lesson_organize.sign_in',
      units: [
        test( // chuyển từ nhóm theo trình tự sang
          'Đăng nhập quản trị',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input('bob', label: 'Username'),
            input('secret', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains),
          ],
        ),
        test( // mới
          'Đăng nhập nhân viên',
          id: 'lesson_organize.sign_in.staff',
          steps: [
            nav('/login'),
            input('alice', label: 'Username'),
            input('secret', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Staff)', match: TextMatch.contains),
          ],
        ),
      ],
    ),
    sequence(
      'Đăng xuất, đổi tài khoản',
      id: 'lesson_organize.sign_out',
      units: [
        test(
          'Đăng xuất',
          id: 'lesson_organize.sign_out.logout',
          steps: [
            runTest('lesson_organize.sign_in.admin'), // mới: gọi lại bài Đăng nhập quản trị
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
        test( // mới
          'Đăng nhập tài khoản khác',
          id: 'lesson_organize.sign_out.switch',
          steps: [
            runTest('lesson_organize.sign_in.staff'), // gọi lại bài Đăng nhập nhân viên
            notExpect('(Admin)', match: TextMatch.contains), // không còn quyền quản trị
          ],
        ),
      ],
    ),
  ],
);
```

`id` đặt được cho một bài (test) hoặc cho cả nhóm (suite, sequence); gọi `id` của nhóm thì mọi bài trong nhóm được chạy. `id` không được trùng nhau, chỉ gồm chữ không dấu, số, dấu chấm, gạch ngang và gạch dưới; nên đặt theo dạng `<kịch bản>.<nhóm>.<bài>` cho dễ tìm.

Bài được gọi mà lỗi thì bước `runTest` cũng lỗi. Bài được gọi có thể gọi tiếp bài khác, lồng nhau tối đa 5 cấp. Trong Editor, giữ Cmd (macOS) hoặc Ctrl (Windows) rồi bấm vào id trong `runTest('…')` để tới bài đó.

## 3. Dữ liệu dùng chung

Tên `alice`, `bob` đang nằm rải trong nhiều bài. Ghi chúng một lần trong `data` của `script(…)`, rồi trong bước lấy ra bằng `data.<tên>`. Muốn người chạy tự chọn giá trị trước mỗi lần chạy thì viết giá trị đó trong `setting` thay cho `data`, và đọc bằng `setting.<tên>`:

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  // … locale, appIds như mục 1
  data: { // mới: dữ liệu dùng chung cho mọi bài
    admin: 'bob', // tài khoản quản trị
  },
  setting: { // mới: hỏi người chạy trước mỗi lần chạy
    staff: choice( // khoá để các bước đọc
      'Staff account', // nhãn hiện trên hộp thoại chạy
      ['alice', 'carol'], // các giá trị để chọn
      'alice', // giá trị mặc định
    ),
  },
  units: [
    // … nhóm Đăng nhập sai: thay 'alice' bằng setting.staff
    suite(
      'Đăng nhập đúng',
      id: 'lesson_organize.sign_in',
      units: [
        test(
          'Đăng nhập quản trị',
          id: 'lesson_organize.sign_in.admin',
          steps: [
            nav('/login'),
            input(data.admin, label: 'Username'), // mới: thay cho 'bob'
            input('secret', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Admin)', match: TextMatch.contains),
          ],
        ),
        test(
          'Đăng nhập nhân viên',
          id: 'lesson_organize.sign_in.staff',
          steps: [
            nav('/login'),
            input(setting.staff, label: 'Username'), // mới: thay cho 'alice'
            input('secret', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('(Staff)', match: TextMatch.contains),
          ],
        ),
      ],
    ),
    // … nhóm Đăng xuất, đổi tài khoản như mục 2
  ],
);
```

Khi bạn chạm **▶**, hộp thoại chạy có thêm ô **Staff account**; chọn **carol** rồi **Run** thì mọi chỗ dùng `setting.staff` nhận `carol`. Ngoài danh sách lựa chọn còn có ô chữ `text(…)` và công tắc `bool(…)`, cũng viết trong `setting`. Tên trong `data`, `setting` chỉ gồm chữ không dấu, chữ số và `_`, không bắt đầu bằng chữ số, và mỗi tên chỉ khai báo ở một trong hai chỗ. Đặt giá trị vào giữa một câu thì viết `'Xin chào {{setting.staff}}'`. Dự án nhiều tệp thì dữ liệu và cài đặt có tệp riêng ([mục 6](#6-ghép-thành-cây-của-cả-dự-án)).

**Không bao giờ ghi mật khẩu, mã xác thực vào kịch bản**, vì ai mở tệp cũng đọc được. Ứng dụng demo nhận mật khẩu `secret` nên ví dụ ghi thẳng. Ứng dụng thật có dữ liệu kiểm thử riêng, lấy bằng `tc('<nhóm>', '<trường>')`, vd. `input(tc('Admin', 'password'), label: 'Password')`; hỏi lập trình viên tên nhóm, tên trường.

## 4. Kiểm tra và chuẩn bị trước khi kiểm thử (pre-condition)

Bài kiểm thử chỉ đúng khi bắt đầu từ đúng chỗ: đúng tài khoản, đúng quyền, đúng màn hình. Phần kiểm tra và chuẩn bị đó viết trong `pre`, tách khỏi `steps`, để khi lỗi bạn biết ngay là chưa đủ điều kiện chạy chứ không phải chức năng hỏng. `pre` nằm trong `script(…)`, `suite(…)` hay `sequence(…)` thì chạy theo cách của chỗ đó:

| `pre` nằm trong | Bên trong viết | Chạy khi nào | `pre` lỗi thì |
|---|---|---|---|
| `script(…)` | Các bài `test(…)` | Một lần, trước mọi bài | Không bài nào chạy, tất cả ghi **Blocked** |
| `suite(…)` | Các bước | Trước **từng** bài trong nhóm | Bài sắp chạy ghi **Precondition failed**, BIST chuyển sang bài kế tiếp |
| `sequence(…)` | Các bước | Một lần, trước bài đầu tiên của nhóm | Mọi bài trong nhóm ghi **Precondition failed** |

Một bài `test(…)` cũng có `pre` riêng, chạy ngay trước các bước của bài đó. Bạn chạm **▶** chạy riêng một bài thì BIST vẫn chạy `pre` của kịch bản và của nhóm chứa nó.

**`pre` trong `script(…)` và `suite(…)`.** Cả kịch bản cần bắt đầu ở màn hình đăng nhập, nên `pre` của `script(…)` mở màn hình đó một lần và kiểm nút **SIGN IN** đã hiện. Hai bài đăng nhập sai đều bắt đầu bằng `nav('/login')`; đưa dòng này lên `pre` của `suite(…)` thì từng bài không phải viết lại:

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  // … locale, appIds, data, setting như mục 3
  pre: [ // mới: chạy một lần, trước mọi bài
    test(
      'Mở màn hình đăng nhập',
      id: 'lesson_organize.start',
      steps: [
        nav('/login'),
        expect('SIGN IN'),
      ],
    ),
  ],
  units: [
    suite(
      'Đăng nhập sai',
      id: 'lesson_organize.wrong',
      pre: [ // mới: chạy trước từng bài trong nhóm
        nav('/login'),
      ],
      units: [
        test(
          'Bỏ trống mật khẩu',
          id: 'lesson_organize.wrong.empty_password',
          steps: [ // không cần nav('/login') nữa
            input(setting.staff, label: 'Username'),
            input('', label: 'Password'),
            tap('SIGN IN', type: WidgetType.button),
            expect('Please enter your username and password.'),
          ],
        ),
        // … bài Sai mật khẩu: cũng bỏ nav('/login')
      ],
    ),
    // … nhóm Đăng nhập đúng; nhóm Đăng xuất, đổi tài khoản
  ],
);
```

Các bài trong nhóm **Đăng nhập đúng** thì giữ `nav('/login')` trong `steps`, vì `runTest` chỉ chạy bài được gọi, không chạy `pre` của nhóm chứa bài đó.

`pre` của kịch bản không hiện trong cây của Editor: chọn kịch bản (dòng trên cùng), bấm **⋮** → **Add pre unit to the script code…** để thêm.

**`pre` trong `sequence(…)`.** Nhóm **Đăng xuất, đổi tài khoản** phải bắt đầu khi tài khoản quản trị đang đăng nhập. Ở mục 2, bài **Đăng xuất** lần nào cũng đăng nhập lại từ đầu. Viết trong `pre` thì kiểm trước được, thiếu gì mới làm thêm phần đó:

1. Đã đăng nhập chưa? Chưa thì gọi bài đăng nhập.
2. Tài khoản đang đăng nhập có đúng quyền không? Không đúng thì đăng xuất, rồi đăng nhập bằng tài khoản cần dùng.
3. Đang ở đúng màn hình bắt đầu chưa? Chưa thì mở màn hình đó.

Cách viết "chưa đúng thì làm…" là `expect` kèm `onError`: `expect` đạt thì bỏ qua `onError`; `expect` không đạt thì BIST chạy các bước trong `onError`, các bước đó đạt thì coi như đã chuẩn bị xong và đi tiếp.

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  // … locale, appIds, data, setting, pre như trên
  units: [
    // … nhóm Đăng nhập sai, nhóm Đăng nhập đúng
    sequence(
      'Đăng xuất, đổi tài khoản',
      id: 'lesson_organize.sign_out',
      pre: [ // mới: chạy một lần, trước bài đầu tiên của nhóm
        // 1. Đã đăng nhập chưa? Chưa thì đăng nhập
        expect(
          'Signed in as',
          match: TextMatch.contains,
          timeout: 2000, // chỉ chờ 2 giây rồi kết luận là chưa
          onError: [
            runTest('lesson_organize.sign_in.admin'),
          ],
        ),
        // 2. Đúng tài khoản quản trị chưa? Chưa thì đăng xuất, đăng nhập lại
        expect(
          '(Admin)',
          match: TextMatch.contains,
          timeout: 2000,
          onError: [
            tap(icon: 'logout'),
            runTest('lesson_organize.sign_in.admin'),
          ],
        ),
        // 3. Đang ở màn hình bắt đầu chưa? Chưa thì mở màn hình đó
        expect(
          route: '/orders',
          timeout: 2000,
          onError: [
            nav('/orders'),
          ],
        ),
      ],
      units: [
        test(
          'Đăng xuất',
          id: 'lesson_organize.sign_out.logout',
          steps: [ // không cần runTest đăng nhập nữa
            tap(icon: 'logout'),
            expect('SIGN IN'),
          ],
        ),
        // … bài Đăng nhập tài khoản khác như mục 2
      ],
    ),
  ],
);
```

Cách này cần màn hình có chữ cho biết tài khoản và quyền. Ứng dụng của bạn hiện chúng ở màn hình khác, vd. trang cá nhân, thì thêm `nav(…)` tới màn hình đó ở đầu `pre`. Không hiện ở đâu cả thì nhờ lập trình viên cho BIST đọc được tài khoản đang đăng nhập, rồi kiểm bằng lệnh `getEnv` (xem [Danh sách lệnh](references/scripts.md#5-danh-sách-lệnh)).

## 5. Dọn dẹp sau kiểm thử

Chạy xong nên trả ứng dụng về trạng thái ban đầu (đăng xuất, xoá dữ liệu vừa tạo, về màn hình đầu) để lần chạy sau không bị ảnh hưởng. Phần dọn dẹp viết trong `after`, đặt ở cùng những chỗ với `pre`: trong `script(…)` chạy một lần sau mọi bài, trong `suite(…)` chạy sau từng bài, trong `sequence(…)` chạy một lần sau bài cuối.

Bài **Đăng nhập tài khoản khác** để lại tài khoản nhân viên đang đăng nhập, nên nhóm này cần đăng xuất khi xong; cả kịch bản thì kết thúc ở màn hình đăng nhập:

```dart
script(
  'Màn hình đăng nhập',
  id: 'lesson_organize',
  // … locale, appIds, data, setting, pre như mục 4
  units: [
    // … nhóm Đăng nhập sai, nhóm Đăng nhập đúng
    sequence(
      'Đăng xuất, đổi tài khoản',
      id: 'lesson_organize.sign_out',
      // … pre như mục 4
      after: [ // mới: chạy một lần, sau bài cuối của nhóm
        tap(icon: 'logout'),
      ],
      units: [
        // … bài Đăng xuất, bài Đăng nhập tài khoản khác
      ],
    ),
  ],
  after: [ // mới: chạy một lần, sau mọi bài
    test(
      'Về màn hình đăng nhập',
      id: 'lesson_organize.end',
      steps: [
        nav('/login'),
      ],
    ),
  ],
);
```

`after` luôn chạy, kể cả khi bài kiểm thử hoặc `pre` lỗi. Trong Editor, thêm `after` cho kịch bản bằng **⋮** → **Add after unit to the script code…**.

Vậy là kịch bản đăng nhập đã đủ: hai bài đăng nhập sai, hai bài đăng nhập đúng, đăng xuất và đổi tài khoản, tự chuẩn bị trước và tự dọn dẹp sau. Mở [examples/lesson_organize.bist](examples/lesson_organize.bist) để xem toàn bộ và chạy thử.

## 6. Ghép thành cây của cả dự án

Dự án thật có nhiều màn hình, nên mỗi mục trong cây viết một tệp. Dự án nào cũng có bốn thư mục và hai tệp như nhau, nằm cạnh tệp `project.bist`. Bộ mẫu chạy được trên ứng dụng demo ở [examples/project](examples/project):

```text
project/
├── project.bist              # thông tin dự án: tên, ngôn ngữ, ứng dụng
├── api/                      # phản hồi API giả
│   └── orders.bist
├── components/               # nhóm Components
│   ├── account.bist          # đăng nhập, đăng xuất
│   ├── common.bist           # các bước dùng chung, vd. đăng nhập
│   └── input_text.bist
├── screens/                  # nhóm Screens
│   ├── login.bist
│   └── orders.bist
├── workflows/                # nhóm Workflows
│   └── new_order.bist
├── data.bist                 # dữ liệu các bài dùng chung
└── setting.bist              # những gì cần hỏi trước khi chạy
```

Bốn thư mục và hai tệp `data.bist`, `setting.bist` đều bắt buộc. Thư mục chưa có gì thì để một tệp trống tên `.gitkeep`; `data.bist`, `setting.bist` cũng để trống được. Không đặt gì khác cạnh `project.bist`: tệp, thư mục khác ở đó bị bỏ qua khi xuất và không `import` được. BIST Editor và lệnh xuất kịch bản báo lỗi khi thiếu thư mục hoặc tệp, hoặc một tệp chứa thứ không thuộc về chỗ đó.

Tệp `project.bist` chỉ ghi thông tin của dự án. Mỗi tệp còn lại chứa một mục, là `suite(…)`, `sequence(…)` hoặc `test(…)`, và tự có mặt trong cây, ở nhóm cùng tên với thư mục:

```dart
script(
  'Demo app', // tên dự án
  id: 'project',
  locale: 'en',
  appIds: {
    'android:com.example.flutter_bist_example': '1.0.0',
    'ios:com.example.flutterBistExample': '1.0.0',
  },
);
```

```dart
// screens/orders.bist
import '../components/common.bist'; // signIn(…) và các bước dùng chung khác

suite('Orders', id: 'orders', units: [
  // … test(…), sequence(…), suite(…)
]);
```

Thêm màn hình mới là thêm một tệp, không phải ghi thêm ở đâu nữa. Các mục xếp theo tên tệp. Muốn thứ tự khác thì kéo thả trong cây; Editor tự ghi thứ tự mới vào `project.bist`, vd. `order: ['screens/orders']`: tệp có tên ở đó đứng trước. Nhóm nào dài thì ghi cùng một `group: 'Tài khoản'`, cạnh `id`, cho những tệp đi với nhau: chúng nằm chung dưới mục **Tài khoản**.

Trong Editor, bấm **Open folder…** và chọn thư mục `project`. Dòng trên cùng của cây là dự án: bấm vào tên dự án để mở `project.bist`. **New project…** tạo sẵn tất cả, thư mục và tệp nào cũng có mẫu. Bài hoặc nhóm nào dài thì tách ra tệp riêng: chọn mục đó, bấm **⋮** → **Move to its own file…** và gõ tên tệp, vd. `screens/login.bist`. Editor chuyển mục đó sang, kèm các dòng `import` nó cần.

**Components.** Mỗi bài đặt một `id`, tệp khác gọi bằng `runTest`, không cần `import`: `new_order.bist` mở đầu bằng `runTest('account.staff')` và kết thúc bằng `runTest('account.sign_out')`. `runTest` chỉ tìm thấy bài khi cả hai tệp cùng nằm trong dự án, nên hãy chạy dự án hoặc một mục bên trong nó. Chạy cả dự án thì nhóm này không tự chạy.

Với các loại component thường gặp (ô nhập, nút, công tắc, danh sách…), BIST soạn sẵn các ca cần kiểm, bạn chỉ điền thông tin. Tệp `input_text.bist` cho ra bốn bài chỉ từ một lệnh:

```dart
components.input(
  name: 'Username',
  label: 'Username', // nhãn của ô
  value: 'alice', // chữ mà ô này nhận
  required: true, // không được bỏ trống
  submit: tap('SIGN IN', type: WidgetType.button), // nút kiểm biểu mẫu
  error: expect('Please enter your username and password.'), // thông báo khi bỏ trống
  pre: [
    nav('/login'), // mở một màn hình có dùng component này
  ],
),
```

Các loại khác: [Viết kịch bản](references/scripts.md#test-cases).

**Dữ liệu và cài đặt.** Dữ liệu cả dự án dùng chung và những gì cần hỏi trước khi chạy, mỗi thứ một tệp:

```dart
// data.bist
data(
  admin: 'bob', // tài khoản quản trị
);
```

```dart
// setting.bist
setting(
  staff: choice('Staff account', ['alice', 'carol'], 'alice'),
);
```

Các bước đọc bằng `data.admin`, `setting.staff`, như mục 3. Dữ liệu chỉ một bài cần thì để ngay trong bài đó.

**Workflows.** Các bước của một luồng phụ thuộc nhau nên viết bằng `sequence(…)`, và đánh dấu `tags: ['main']` cho luồng chính. **Quick test** ở cả dự án chỉ chạy những bài và luồng có dấu này; ở màn hình thì đánh dấu bài kiểm việc chính của màn hình đó. Không đánh dấu gì thì Quick test chỉ chạy màn hình đầu tiên.

### 6.1. Giả phản hồi API: thư mục api

Có lúc bài kiểm thử cần một phản hồi mà máy chủ chưa đưa ra được: API chưa triển khai, danh sách phải rỗng, máy chủ phải báo lỗi. Lệnh `mockApi` trả về phản hồi giả. Khi nhiều bài cần cùng một phản hồi, hãy viết một lần thành hàm, trong một tệp ở thư mục `api/`:

```dart
// api/orders.bist
mockOrders() => true; // true: dùng phản hồi giả; false: gọi API thật

orderList() => [
  mockApi(
    '/orders', // mọi request có địa chỉ chứa chữ này
    enable: mockOrders(),
    body: {
      'data': [
        {'id': 1, 'name': 'Order 1'},
      ],
    },
  ),
];
```

Bài nào cần thì ghi `import '../api/orders.bist';` rồi gọi `orderList()` trước bước tải dữ liệu. Khi API đã có, đổi `true` thành `false` ở đúng một chỗ này là mọi bài chuyển sang gọi API thật.

- `enable: false` thì request tới máy chủ thật, nên phải chắc bài đó được phép ghi dữ liệu ở đó. Không gắn công tắc này vào hàm dùng để **chặn** request, vd. chặn gửi tin nhắn.
- Phản hồi giả chỉ một bài cần, vd. máy chủ báo lỗi, thì để ngay trong bài đó.
- Tệp chỉ có hàm thì không hiện thành dòng trong cây. Thư mục `api` chỉ chứa hàm; bài kiểm chính API thì đặt ở **Components** hoặc **Workflows**.

---

Tiếp theo: [Bài 3. Quản lý kịch bản và thói quen tốt](03_managing_scripts.md). Chi tiết kỹ thuật: [Viết kịch bản](references/scripts.md).
