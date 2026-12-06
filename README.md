# Chibi 12 cảm xúc

App Flutter: chọn 1 trong 12 trạng thái khuôn mặt, có dòng trạng thái ở đầu, box mây suy nghĩ và ảnh nền.

## Tính năng

- **Dòng trạng thái** đầu màn hình: emoji + tên cảm xúc + `n/12`.
- **Box mây suy nghĩ** nằm trên đầu chibi: chữ tự wrap, box tự giãn chiều cao → hiện đủ chữ, không cắt, không che mặt. **Chạm vào mây để sửa chữ**, bấm Lưu, có nút "Đặt lại mặc định".
- Nội dung đã sửa lưu bằng **SharedPreferences**, key `thought.<pack_id>.<mood_id>`; pack đang chọn cũng được nhớ (`selected_pack`).
- **Nhiều pack**: mỗi pack 12 cảm xúc, chọn bằng chip "Bộ trạng thái". Chữ sửa ở mỗi pack độc lập.
- **Chibi từ sprite sheet**: 1 ảnh gồm 12 ô, cắt bằng `drawImageRect` và giữ đúng tỉ lệ. Nếu ảnh lỗi sẽ tự fallback sang chibi vẽ bằng `CustomPaint`.
- **Nền ảnh + widget trong suốt**: `Stack` gồm ảnh nền, lớp phủ mờ, rồi UI bán trong suốt lên trên.
- **Chọn ảnh ngay trong app**: nút hình ảnh trên thanh công cụ → "Đổi ảnh nền" hoặc "Đổi ảnh 12 trạng thái" (chọn từ thư viện). Ảnh được **copy vào thư mục documents** của app (không phụ thuộc cache), đường dẫn lưu trong SharedPreferences; có nút dùng lại ảnh mặc định. Dùng `image_picker` + `path_provider`.
- **Ảnh sprite riêng cho từng pack**: sau khi chọn ảnh, app hỏi lưới chia ô (4x3, 3x4, 6x2, 12x1...) và lưu lựa chọn theo pack.

## Chạy app

Cần Flutter SDK và Android SDK (`ANDROID_HOME` / `sdk.dir` trong `android/local.properties`).

```bash
cd chibi_mood
flutter pub get
flutter run          # hoặc flutter build apk --release
```

Kiểm tra:

```bash
flutter analyze
flutter test
```

## Thay ảnh / thêm pack

- Ảnh placeholder nằm trong `assets/images/`:
  - `background.png` — ảnh nền (720x1280).
  - `chibi_sheet_basic.png`, `chibi_sheet_cute.png` — mỗi ảnh 1024x768 = 12 ô 256x256, nền trong suốt.
- Muốn đổi artwork: ghi đè 3 file đó (cùng tên/kích thước), hoặc đổi đường dẫn trong `MoodPack.spriteAsset`. Không cần sửa code vẽ.
- Muốn thêm pack: thêm 1 phần tử vào danh sách `packs` trong `lib/main.dart` với `id`, `name`, `spriteAsset`, `columns`, `rows`, `moods`.
- Nếu ảnh có số cột/hàng khác 4x3: chọn lưới ngay trong app sau khi chọn ảnh, hoặc đổi `columns`/`rows` mặc định trong `MoodPack`. `spriteIndex` của mỗi mood là ô từ 0 đến 11 (từ trái sang phải, trên xuống dưới).
- Muốn tạo lại ảnh placeholder: `python3 tools/generate_placeholders.py`.

## Cấu trúc chính (`lib/main.dart`)

- `Mood`, `MoodPack`: dữ liệu cảm xúc và pack.
- `ThoughtStore` / `PrefsThoughtStore` / `MemoryThoughtStore`: lưu chữ đã sửa.
- `_ThoughtCloud` + `_CloudPainter`: box mây, chạm để sửa.
- `SpriteSheet` + `_SpriteChibiPainter`: tải/cắt sprite sheet (asset hoặc ảnh do người dùng chọn); `spriteSourceRect` là hàm tính ô nguồn, có test riêng.
- `_ChibiPainter`: chibi vector dự phòng khi thiếu ảnh.

## Test

- `test/widget_test.dart`: đổi trạng thái, sửa chữ + đổi pack vẫn giữ chữ, kiểm tra sprite painter được dùng.
- `test/layout_test.dart`: cả 2 pack ở 320dp — chữ đủ, mây không chồng lên chibi, không tràn layout.
- `test/sprite_test.dart`: công thức cắt ô sprite (4x3 và 3x4) + lưu chữ/ảnh/lưới theo key.
