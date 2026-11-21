# U-PIG Phishing Detection

Flutter client cho FastAPI trong `../upig_phase2_resume_8epoch`. Mọi prediction trong app đến từ backend thật; không có checkpoint, inference, WebView hoặc dữ liệu demo trong Flutter.

Cập nhật UI 10/11/2026: Scanner chỉ chạy Full Scan, bỏ bộ chọn Quick/Full. Giao diện navy–mint, form URL gọn hơn và bố cục hai cột trên desktop. Lịch sử Quick cũ vẫn đọc được. Analyzer sạch, 37 test đạt (1 live test mặc định skip), bao gồm dark/light ở 320/390/1280 px và cỡ chữ lớn. Ảnh preview có thể tạo bằng `flutter test test/ui_responsive_test.dart --dart-define=CAPTURE_UI=true`, lưu trong `build/ui-preview/`.

## Đổi IP backend qua Settings hoặc .env

Kiểm tra cập nhật cấu hình: 44 test đạt, 1 live test mặc định skip; analyzer không có issue. APK debug build thành công; task release `processReleaseMainManifest` cũng đạt.

Kiểm thử Android cho `APP_ALLOW_HTTP` dùng `scripts/verify_android_env.ps1 -AllCases`: đã kiểm chứng giá trị có nháy đơn/nháy kép, comment cùng dòng và `false` bằng manifest release thật; script khôi phục nguyên file .env khi kết thúc. Cờ này nhận literal `true`/`false` (có thể có dấu nháy/comment), không dùng nội suy biến cho riêng cờ HTTP.

Trên Scanner, bấm nút bánh răng **Server settings** (hoặc tab Settings). Nhập IP máy chạy FastAPI, ví dụ `192.168.1.6`, rồi bấm **Save & connect**. App tự thêm `http://` và port `8000` cho IP nhập trần. Có thể nhập `192.168.1.6:9000` hoặc URL đầy đủ `https://api.example.com`. Địa chỉ được lưu trên thiết bị và giữ lại sau khi mở lại app; kết nối Dio cập nhật ngay, scan đang theo dõi dừng và trạng thái server được kiểm tra lại. **Use default server** xóa override trên máy và trở về cấu hình mặc định.

Mặc định được nạp từ `flutter_pbl6/.env` trước khi tạo DI:

```dotenv
APP_API_BASE_URL=http://192.168.1.6:8000
APP_API_PORT=8000
APP_ALLOW_HTTP=true
```

IP trên là IP LAN của PC tại lúc triển khai, có thể đổi khi chuyển mạng/DHCP. Thứ tự ưu tiên: **địa chỉ đã lưu trong Settings → APP_API_BASE_URL từ dart-define (nếu có) → .env → fallback platform**. Để đổi cấu hình mặc định cho bản cài mới, sửa .env rồi rebuild app; để đổi trên bản đang cài, dùng Settings, không cần build lại. `.env` không chứa secret; file được bundle vào app và đã nằm trong .gitignore. Sau khi clone, nếu chưa có file, chạy `Copy-Item .env.example .env`.

Dùng LAN hiện tại: `APP_ALLOW_HTTP=true` cho phép HTTP trong Dart và main manifest Android, kể cả bản release. Khi host backend HTTPS, đặt `APP_API_BASE_URL=https://your-api.example.com`, đổi `APP_ALLOW_HTTP=false` và rebuild; các địa chỉ HTTP lưu trước đó sẽ bị bỏ qua. Có thể chuyển URL HTTPS trực tiếp qua Settings trước khi rebuild.

## Cấu trúc

```text
lib/main.dart                         # await DI rồi runApp
lib/src/common/
  theme/                              # Material 3 dark/light
  utils/                              # URL validation
  widgets/                            # responsive constraints, card, heading
lib/src/core/
  app/                                # providers, lifecycle, navigation shell
  config/                             # dart-define, settings store/Cubit
  di/                                 # GetIt tập trung
  network/                            # Dio, interceptor, error mapping
  router/                             # result route
lib/src/module/phishing/
  domain/{entity,repository,usecase}/  # immutable typed entities, abstractions
  data/{api,model,datasource,repository}/
  cubit/                              # Scan, History, ServerStatus
  presentation/{pages,widgets}/        # Scanner, Result, Detail, History, Settings
test/                                 # unit, widget, contract, opt-in live test
```

Luồng: `Widget → Cubit → UseCase → Repository interface → Repository implementation → RemoteDataSource → PhishingApi → Dio → FastAPI`.

GetIt đăng ký singleton/lazy singleton cho preferences, Dio, API, datasources, repositories và stateless use cases. Các Cubit là factory, được `BlocProvider(create:)` sở hữu và dispose. Settings có Cubit/store riêng. Widgets không gọi API hoặc storage; domain không import Flutter, Dio hay data layer. DTO viết tay, không cần code generation.

Một MaterialApp, bottom navigation trên điện thoại, NavigationRail trên màn hình rộng. Result/Detail mở bằng Navigator từ response thật hoặc bản ghi history. Giao diện tiếng Anh; dark/light/system preference lưu local.

## Chạy backend và app

Giữ Flutter SDK hiện có; phiên kiểm tra dùng Flutter 3.35.1 / Dart 3.9.0. Backend cần dependencies và ba file trong `models/`: `upig_phase1_best.pt`, `upig_phase2_resume_best.pt`, `decision_thresholds_val.json`. Xem README backend để cài Python/Playwright Chromium.

```powershell
# Terminal backend, dùng một worker vì queue nằm trong process
cd upig_phase2_resume_8epoch
python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --workers 1

# Terminal Flutter
cd flutter_pbl6
flutter pub get

# Android Emulator
flutter run -d <emulator-id> --dart-define=APP_API_BASE_URL=http://10.0.2.2:8000

# Điện thoại Android thật: cùng Wi-Fi, thay bằng IPv4 LAN của PC
flutter run -d <phone-id> --dart-define=APP_API_BASE_URL=http://192.168.1.10:8000

# Windows cùng máy backend
flutter run -d windows --dart-define=APP_API_BASE_URL=http://127.0.0.1:8000

# Web debug: đặt CORS_ORIGINS=http://localhost:5200 trong .env backend rồi restart
flutter run -d chrome --web-hostname localhost --web-port 5200 --dart-define=APP_API_BASE_URL=http://127.0.0.1:8000

# Khi deploy HTTPS: đặt APP_ALLOW_HTTP=false trong .env trước khi build
flutter build apk --release --dart-define=APP_API_BASE_URL=https://your-api.example.com
flutter build web --dart-define=APP_API_BASE_URL=https://your-api.example.com
```

LAN cần backend bind `0.0.0.0` và firewall cho phép port trong mạng tin cậy. `localhost` trên điện thoại không phải PC. Settings cho phép đổi server ở mọi chế độ build; địa chỉ đã lưu trên thiết bị được ưu tiên khi khởi động. URL server không nhận credentials/path/query/fragment.

Android INTERNET permission nằm trong main manifest; main manifest lấy chính sách cleartext từ `APP_ALLOW_HTTP` trong .env khi build. iOS giữ ATS mặc định, dùng HTTPS cho API iOS. macOS có network-client entitlement. Web cần CORS đúng origin và port ở backend; không thêm Access-Control-Allow-Origin từ Flutter. Web HTTPS cần API HTTPS để tránh mixed content.

API key development: thêm `--dart-define=APP_API_KEY=<development-key>` khi chạy. Chỉ gửi X-API-Key nếu khác rỗng. Không có màn hình nhập key, không lưu key vào preferences/history, không log URL/body/header. **Dart defines nằm trong binary, không bảo vệ được production secret**; không commit key. Production cần cơ chế xác thực server phù hợp trước phân phối. Dio không theo redirect để tránh chuyển header sang origin khác.

Thông số tùy chọn: `APP_POLL_INTERVAL_MS=2000`, `APP_SCAN_TIMEOUT_SECONDS=180`; dùng giá trị dương hợp lý.

## Hành vi

- Scanner chỉ có Full Scan, gọi POST `/api/v1/scans` một lần. HTTP 202 chỉ tạo job; polling GET `/api/v1/scans/{id}` tuần tự, không request chồng nhau. Chỉ completed có result hợp lệ mới tạo prediction/history. Không còn nút hoặc nhánh Quick Scan cho lượt quét mới; bản ghi Quick cũ vẫn được đọc đúng.
- Poll mỗi 2 giây, tối đa 3 retry GET tạm thời, đọc Retry-After; deadline tổng 180 giây kể cả submit. Không tự retry POST. Retry do người dùng tạo yêu cầu mới.
- Stop following, đổi tab, background và dispose dừng theo dõi, bỏ phản hồi muộn. Backend không có cancel endpoint; server job có thể tiếp tục.
- Progress indeterminate, không bịa phần trăm. Probability/threshold/mode/features/capture status/thời gian lấy từ API. Full trả URL-only/partial có giải thích fallback; warning server được giữ lại.
- Không mở URL, tải favicon, chụp ảnh hoặc hiển thị screenshot preview trên client.
- History tối đa 200 kết quả thành công, serialize từng record; bỏ record hỏng, giữ record tốt; mutation tuần tự tránh lost writes. Lỗi lưu history không làm mất prediction đã nhận.
- Search/filter/date local/xóa từng mục/Clear All có xác nhận. Không lưu API key, HTML hoặc screenshot. URL có thể mang thông tin cá nhân; người dùng có thể xóa toàn bộ.
- Health phân biệt offline/model unavailable/ready. Settings hiển thị device/epoch khi metadata có dữ liệu. Lỗi 401/404/422/429/503/5xx/timeout/network/malformed có thông báo dễ hiểu, không đưa stack trace lên UI.

## Kiểm tra

```powershell
dart format .
flutter analyze
flutter test
flutter build apk --debug --no-pub
```

Mock prediction chỉ nằm trong test. Suite mặc định không cần backend/checkpoint. Bao phủ URL/DTO/enums, endpoint/method/body/header, error mapping/Retry-After, scan success/failure/queued/running/completed/timeout/cancel/close/duplicate submit, storage roundtrip/concurrent saves/delete, health states, input/mode/progress/error/result/fallback/history, navigation và màn hình thấp có keyboard.

Kết quả kiểm tra trong phiên triển khai: format không còn thay đổi; analyze không có issue; 31 test đạt, 1 live test mặc định skip; APK debug và Web đã build thành công. Web build có cảnh báo font CupertinoIcons từ framework và gợi ý Wasm, không làm build thất bại. App sử dụng Material icons. Chưa build iOS/macOS trên máy Windows.

Test live mặc định skip; opt-in gửi URL công khai `https://example.org` và đối chiếu threshold với metadata thật:

```powershell
flutter test test/live_backend_test.dart --dart-define=RUN_LIVE_UPIG=true --dart-define=LIVE_API_URL=http://127.0.0.1:8000 --reporter expanded
```

Đã chạy live tại workspace với checkpoint epoch 8, CUDA:

| Scan | Prediction | Probability | Threshold | Modalities |
| --- | --- | --- | --- | --- |
| Quick | BENIGN | 0.03452691 | 0.53 | URL |
| Full | BENIGN | 0.00401905 | 0.25 | mode full, HTML CAPTURED, screenshot CAPTURED |

Đây là bằng chứng chạy thử một URL, không phải metric chất lượng, dữ liệu runtime hoặc cam kết kết quả lần sau. Lần chạy sandbox đầu nhận HTTP 500 vì tldextract không khóa được cache trong Python site-packages; chạy backend với quyền cache phù hợp đã kiểm chứng thành công, không đổi source backend.

Build Android đầu gặp Kotlin incremental cache do Pub cache ở C: và project ở E:. Gradle fallback vẫn tạo APK; `kotlin.incremental=false` tránh lỗi khác ổ đĩa này.

## Kiểm chứng end-to-end trên thiết bị

1. Test connection: Model ready, đúng epoch/device.
2. Nhập domain hợp lệ rồi bấm Scan Website; app tự chạy Full Scan, không cần chọn chế độ.
3. Quan sát queued/running, đối chiếu result GET theo scan ID. Khi crawler bị chặn, kiểm tra fallback/warning/modality unavailable.
4. Mở history, restart app, kiểm tra kết quả giữ nguyên; thử search/filter/delete/Clear All.
5. Ngắt server/mạng, sai key, model chưa load; kiểm tra thông báo. Dừng theo dõi hoặc đổi tab lúc scan đang chạy: UI không mở result muộn.

## Giới hạn

Không có Android/iOS device kết nối trong phiên này: APK build và widget tests không thay thế chạy trực tiếp emulator/điện thoại. iOS/macOS cần Xcode trên macOS. Release signing còn theo template project; cần keystore/distribution signing trước phát hành. SharedPreferences không phải DB mã hóa, không resume job sau khi process app bị kill. Backend không cung cấp history/cancel/image endpoint; client không giả lập chúng. AI prediction không chứng nhận website an toàn.
