# Chibi 12 cảm xúc

App Flutter nhỏ: chọn 1 trong 12 trạng thái khuôn mặt của chibi.

- **Dòng trạng thái** nằm ngay đầu màn hình (emoji + tên cảm xúc + số thứ tự `n/12`).
- **Box mây suy nghĩ** nằm phía trên đầu chibi: chữ tự wrap, box tự giãn chiều cao nên hiện đủ chữ, không cắt và không che mặt chibi.
- **Chibi** vẽ hoàn toàn bằng `CustomPaint` (không cần ảnh/assets), mỗi cảm xúc có mắt, mày, miệng và phụ kiện riêng.
- 12 nút chọn cảm xúc + nút **Ngẫu nhiên**, bấm là chuyển ngay.
- Giao diện cuộn được, hiển thị tốt trên màn hình Android nhỏ (đã test ở 320dp).

## Chạy app

Cần Flutter SDK và Android SDK (`ANDROID_HOME` / `sdk.dir` trong `android/local.properties`).

```bash
cd chibi_mood
flutter pub get
flutter run          # hoặc: flutter build apk --debug
```

Kiểm tra:

```bash
flutter analyze
flutter test
```

## Cấu trúc

- `lib/main.dart`: toàn bộ UI, dữ liệu 12 cảm xúc, `CustomPainter` cho mây và chibi.
- `test/widget_test.dart`: kiểm tra đổi trạng thái.
- `test/layout_test.dart`: kiểm tra 12 trạng thái ở 320dp (chữ đủ, mây không che mặt, không tràn layout).
