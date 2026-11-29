import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show CustomPaint;

import 'package:chibi_mood/main.dart';

void main() {
  testWidgets('12 trạng thái: chữ hiện đủ, mây không che mặt, không tràn layout',
      (tester) async {
    // Màn hình Android nhỏ: 320 x 640 dp.
    tester.view.physicalSize = const Size(960, 1920);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ChibiMoodApp());
    await tester.pumpAndSettle();

    for (final mood in moods) {
      final chip = find.text(mood.name).last;
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();

      // Dòng trạng thái trên đầu.
      expect(find.text('Trạng thái: ${mood.name}'), findsOneWidget);

      // Toàn bộ nội dung suy nghĩ được giữ lại (không cắt bớt chữ).
      expect(find.text(mood.thought), findsOneWidget);

      // Box mây nằm hoàn toàn phía trên chibi.
      final cloud = tester.getRect(find.text(mood.thought));
      final chibiFinder = find.byWidgetPredicate(
        (w) => w is CustomPaint &&
            w.painter?.runtimeType.toString().contains('Chibi') == true,
      );
      expect(chibiFinder, findsOneWidget);
      final chibi = tester.getRect(chibiFinder);
      expect(
        cloud.bottom < chibi.top,
        isTrue,
        reason: 'Box mây của "${mood.name}" bị chồng lên đầu chibi',
      );
    }
  });
}
