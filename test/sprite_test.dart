import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';

import 'package:chibi_mood/main.dart';

void main() {
  test('spriteSourceRect chia đúng lưới 4x3', () {
    Rect cell(int index) => spriteSourceRect(
          imageWidth: 1024,
          imageHeight: 768,
          columns: 4,
          rows: 3,
          index: index,
        );

    expect(cell(0), const Rect.fromLTWH(0, 0, 256, 256));
    expect(cell(5), const Rect.fromLTWH(256, 256, 256, 256));
    expect(cell(11), const Rect.fromLTWH(768, 512, 256, 256));
  });

  test('spriteSourceRect chia đúng lưới 3x4', () {
    final rect = spriteSourceRect(
      imageWidth: 900,
      imageHeight: 1200,
      columns: 3,
      rows: 4,
      index: 7,
    );
    expect(rect.left, 300); // cột 1
    expect(rect.top, 600); // hàng 2
    expect(rect.width, 300);
    expect(rect.height, 300);
  });

  test('MemoryThoughtStore lưu chữ, ảnh và lưới theo key', () async {
    final store = MemoryThoughtStore();
    final pack = packs.first;
    final mood = pack.moods.first;

    expect(store.read(pack, mood), mood.thought);
    await store.write(pack, mood, 'Nội dung mới');
    expect(store.read(pack, mood), 'Nội dung mới');

    await store.setImage('sprite_${pack.id}', '/tmp/sheet.png');
    expect(store.getImage('sprite_${pack.id}'), '/tmp/sheet.png');

    await store.setInt('grid_cols_${pack.id}', 3);
    await store.setInt('grid_rows_${pack.id}', 4);
    expect(store.getInt('grid_cols_${pack.id}'), 3);
    expect(store.getInt('grid_rows_${pack.id}'), 4);
  });
}
