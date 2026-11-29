import 'package:flutter_test/flutter_test.dart';

import 'package:chibi_mood/main.dart';

void main() {
  testWidgets('hiện dòng trạng thái và 12 nút chọn cảm xúc', (tester) async {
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
}
