import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CustomPaint, Key, ListTile, TextField;

import 'package:chibi_mood/main.dart';

void main() {
  testWidgets('hiện dòng trạng thái và đổi được cảm xúc', (tester) async {
    await tester.pumpWidget(const ChibiMoodApp());

    expect(find.text('Trạng thái: Vui vẻ'), findsOneWidget);
    expect(find.text('Chọn trạng thái'), findsOneWidget);
    expect(find.text('1/12'), findsOneWidget);

    final chip = find.text('Buồn bã').last;
    await tester.ensureVisible(chip);
    await tester.pumpAndSettle();
    await tester.tap(chip);
    await tester.pumpAndSettle();

    expect(find.text('Trạng thái: Buồn bã'), findsOneWidget);
    expect(find.text('2/12'), findsOneWidget);
  });

  testWidgets('chibi dùng ảnh sprite sheet khi asset có sẵn', (tester) async {
    await tester.pumpWidget(const ChibiMoodApp());
    // Decode ảnh cần event loop thật trong môi trường test.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pump();

    expect(
      find.byWidgetPredicate(
        (w) => w is CustomPaint &&
            w.painter?.runtimeType.toString().contains('SpriteChibi') == true,
      ),
      findsOneWidget,
    );
  });

  testWidgets('sửa chữ trong mây và chuyển pack vẫn giữ nội dung', (tester) async {
    await tester.pumpWidget(const ChibiMoodApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('thought_cloud')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Chữ đã sửa');
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();

    expect(find.text('Chữ đã sửa'), findsOneWidget);

    await tester.tap(find.text('Dễ thương'));
    await tester.pumpAndSettle();
    expect(find.text('Trạng thái: Hí hửng'), findsOneWidget);

    await tester.tap(find.text('Cơ bản'));
    await tester.pumpAndSettle();
    expect(find.text('Chữ đã sửa'), findsOneWidget);
  });

  testWidgets('nút Cài đặt mở bảng chọn ảnh 12 trạng thái', (tester) async {
    await tester.pumpWidget(const ChibiMoodApp());
    await tester.pumpAndSettle();

    // Nút bánh răng thay cho icon hình ảnh cũ.
    final settingsButton = find.byTooltip('Cài đặt ảnh nền và ảnh 12 trạng thái');
    expect(settingsButton, findsOneWidget);

    await tester.tap(settingsButton);
    await tester.pumpAndSettle();

    expect(find.text('Cài đặt'), findsOneWidget);
    expect(find.text('Ảnh nền'), findsOneWidget);
    expect(find.text('Ảnh 12 trạng thái'), findsOneWidget);
    expect(find.text('Chỉnh lưới ảnh'), findsOneWidget);

    final spriteTile = find.text('Ảnh 12 trạng thái');
    expect(
      find.descendant(
        of: find.ancestor(of: spriteTile, matching: find.byType(ListTile)),
        matching: find.textContaining('4×3'),
      ),
      findsOneWidget,
    );
  });
}
