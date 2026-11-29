import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

void main() => runApp(const ChibiMoodApp());

/// Một trạng thái cảm xúc của chibi.
class Mood {
  final String id;
  final String name;
  final String emoji;
  final String thought;
  final Color color;

  const Mood({
    required this.id,
    required this.name,
    required this.emoji,
    required this.thought,
    required this.color,
  });
}

const List<Mood> moods = [
  Mood(
    id: 'happy',
    name: 'Vui vẻ',
    emoji: '😄',
    thought: 'Hôm nay trời đẹp quá, mình lại được khen nên tim đang nhảy múa nè! Cười mãi không tắt được luôn 😆',
    color: Color(0xFFF59E0B),
  ),
  Mood(
    id: 'sad',
    name: 'Buồn bã',
    emoji: '😢',
    thought: 'Hôm nay mình hơi buồn... có ai đó nhớ mình không nhỉ? Có lẽ một cái ôm là đủ rồi.',
    color: Color(0xFF3B82F6),
  ),
  Mood(
    id: 'angry',
    name: 'Tức giận',
    emoji: '😠',
    thought: 'Ủa, ai làm rơi mất cái bánh của mình thế? Mình đang bực lắm đó, phải tìm ra ngay!',
    color: Color(0xFFEF4444),
  ),
  Mood(
    id: 'surprised',
    name: 'Ngạc nhiên',
    emoji: '😲',
    thought: 'Không thể tin được! Bạn vừa tặng mình quà thật à? Mình sửng sốt luôn rồi này!',
    color: Color(0xFF8B5CF6),
  ),
  Mood(
    id: 'thinking',
    name: 'Suy nghĩ',
    emoji: '🤔',
    thought: 'Hmm... chiều nay nên vẽ tiếp hay đi dạo? Để mình tính thêm chút nữa rồi quyết định nha.',
    color: Color(0xFF0D9488),
  ),
  Mood(
    id: 'sleepy',
    name: 'Buồn ngủ',
    emoji: '😴',
    thought: 'Zzz... mắt mình nặng quá rồi. Cho mình chợp mắt năm phút thôi, đừng đánh thức mình nhé...',
    color: Color(0xFF6366F1),
  ),
  Mood(
    id: 'bored',
    name: 'Chán nản',
    emoji: '😑',
    thought: 'Chẳng có gì mới cả... mình đang ngóng một điều bất ngờ, nhưng chờ mãi vẫn chưa tới.',
    color: Color(0xFF64748B),
  ),
  Mood(
    id: 'love',
    name: 'Phải lòng',
    emoji: '😍',
    thought: 'Từ lúc gặp bạn, tim mình cứ thổn thức không thôi. Mình thích bạn nhiều lắm, thật sự đó!',
    color: Color(0xFFEC4899),
  ),
  Mood(
    id: 'scared',
    name: 'Sợ hãi',
    emoji: '😨',
    thought: 'Úi trời, vừa rồi có tiếng động lạ trong góc nhà... mình hơi run rồi, ở đây với mình nhé!',
    color: Color(0xFFA16207),
  ),
  Mood(
    id: 'confused',
    name: 'Bối rối',
    emoji: '😵‍💫',
    thought: 'Khoan đã, mình là ai, đang ở đâu, tại sao lại có đến 12 cái mặt thế này nhỉ? Đầu mình xoay rồi!',
    color: Color(0xFFF97316),
  ),
  Mood(
    id: 'proud',
    name: 'Tự hào',
    emoji: '😎',
    thought: 'Xong rồi! Mình vừa hoàn thành đúng 12 trạng thái cảm xúc, quá là tuyệt vời phải không?',
    color: Color(0xFF16A34A),
  ),
  Mood(
    id: 'laughing',
    name: 'Bật cười',
    emoji: '🤣',
    thought: 'Hahaha! Trò đùa của bạn hài hước quá, mình không nhịn được nữa rồi. Cười đến trào nước mắt luôn!',
    color: Color(0xFF84CC16),
  ),
];

class ChibiMoodApp extends StatelessWidget {
  const ChibiMoodApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Chibi 12 cảm xúc',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const ChibiMoodPage(),
    );
  }
}

class ChibiMoodPage extends StatefulWidget {
  const ChibiMoodPage({super.key});

  @override
  State<ChibiMoodPage> createState() => _ChibiMoodPageState();
}

class _ChibiMoodPageState extends State<ChibiMoodPage> {
  int _index = 0;

  void _randomMood() {
    final random = math.Random();
    var next = random.nextInt(moods.length);
    if (next == _index) next = (next + 1) % moods.length;
    setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final mood = moods[_index];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Chibi 12 cảm xúc'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Trạng thái ngẫu nhiên',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: _randomMood,
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _statusLine(mood),
                  const SizedBox(height: 18),
                  Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 520),
                      child: Column(
                        children: [
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutBack,
                            child: _ThoughtCloud(
                              key: ValueKey('cloud_${mood.id}'),
                              text: mood.thought,
                              color: mood.color,
                            ),
                          ),
                          AnimatedSwitcher(
                            duration: const Duration(milliseconds: 280),
                            switchInCurve: Curves.easeOutBack,
                            child: _Chibi(
                              key: ValueKey('chibi_${mood.id}'),
                              mood: mood,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  _moodPicker(),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  /// Dòng trạng thái nằm ngay đầu màn hình.
  Widget _statusLine(Mood mood) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: mood.color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mood.color.withValues(alpha: 0.55), width: 1.5),
      ),
      child: Row(
        children: [
          Text(mood.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Trạng thái: ${mood.name}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: mood.color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: mood.color,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_index + 1}/12',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _moodPicker() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            const Text(
              'Chọn trạng thái',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.black54),
            ),
            TextButton.icon(
              onPressed: _randomMood,
              icon: const Icon(Icons.shuffle_rounded, size: 16),
              label: const Text('Ngẫu nhiên'),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: List.generate(moods.length, (i) {
            final mood = moods[i];
            final selected = i == _index;
            return Material(
              color: selected ? mood.color : Colors.white,
              borderRadius: BorderRadius.circular(20),
              elevation: selected ? 2 : 0.5,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _index = i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(mood.emoji, style: const TextStyle(fontSize: 15)),
                      const SizedBox(width: 5),
                      Text(
                        mood.name,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                          color: selected ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ],
    );
  }
}

/// Box đám mây suy nghĩ: nằm phía trên đầu chibi, tự giãn chiều cao theo chữ
/// nên chữ luôn hiển thị đủ (không bị cắt) và không bao giờ che mặt chibi.
class _ThoughtCloud extends StatelessWidget {
  final String text;
  final Color color;

  const _ThoughtCloud({super.key, required this.text, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CustomPaint(
          painter: _CloudPainter(color),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 18),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
                color: Color(0xFF27303F),
              ),
            ),
          ),
        ),
        const SizedBox(height: 1),
        SizedBox(
          width: 46,
          height: 28,
          child: CustomPaint(painter: _ThoughtDotsPainter(color)),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

/// Vẽ khung mây bằng một path duy nhất (không có đường viền bên trong).
class _CloudPainter extends CustomPainter {
  final Color color;

  const _CloudPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(0, 0, size.width, size.height).deflate(5);
    final l = rect.left;
    final t = rect.top;
    final r = rect.right;
    final b = rect.bottom;

    final path = Path()
      ..moveTo(l + 22, b)
      ..lineTo(r - 22, b)
      ..quadraticBezierTo(r, b, r, b - 22)
      ..lineTo(r, t + 26)
      ..cubicTo(r, t + 10, r - 6, t, r - 30, t + 7)
      ..cubicTo(r - 42, t - 3, r - 62, t - 3, r - 78, t + 9)
      ..cubicTo(r - 104, t - 2, l + 104, t - 2, l + 78, t + 9)
      ..cubicTo(l + 62, t - 3, l + 42, t - 3, l + 30, t + 7)
      ..cubicTo(l + 6, t, l, t + 10, l, t + 26)
      ..lineTo(l, b - 22)
      ..quadraticBezierTo(l, b, l + 22, b)
      ..close();

    canvas.save();
    canvas.translate(0, 3);
    canvas.drawPath(
      path,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );
    canvas.restore();
    canvas.drawPath(path, Paint()..color = Colors.white);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.4
        ..color = color.withValues(alpha: 0.7),
    );
  }

  @override
  bool shouldRepaint(covariant _CloudPainter oldDelegate) => oldDelegate.color != color;
}

/// Hai chấm tròn nhỏ nối mây với đầu chibi (kiểu bong bóng suy nghĩ).
class _ThoughtDotsPainter extends CustomPainter {
  final Color color;

  const _ThoughtDotsPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    void dot(Offset center, double radius) {
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = Colors.white,
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = color.withValues(alpha: 0.7),
      );
    }

    dot(Offset(size.width * 0.62, 8), 7);
    dot(Offset(size.width * 0.35, 21), 4.5);
  }

  @override
  bool shouldRepaint(covariant _ThoughtDotsPainter oldDelegate) => oldDelegate.color != color;
}

/// Chibi được vẽ bằng CustomPainter nên không cần ảnh/assets.
class _Chibi extends StatelessWidget {
  final Mood mood;

  const _Chibi({super.key, required this.mood});

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 260.0;
        final width = math.min(260.0, maxWidth);
        final height = width * 300 / 260;
        return CustomPaint(
          size: Size(width, height),
          painter: _ChibiPainter(mood),
        );
      },
    );
  }
}

enum _EyeStyle { open, closedHappy, closedSad, wide, love, half, squint, tiny }

enum _MouthStyle { smile, grin, frown, flat, open, tiny, wavy, sleepy }

class _ChibiPainter extends CustomPainter {
  final Mood mood;

  const _ChibiPainter(this.mood);

  static const _skin = Color(0xFFFFDEB8);
  static const _hair = Color(0xFF463129);
  static const _ink = Color(0xFF2C241F);
  static const _blush = Color(0xFFF9A8B6);
  static const _tear = Color(0xFF60A5FA);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / 260, size.height / 300);

    // Bóng dưới chân + áo.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 286), width: 150, height: 20),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );
    _fillRRect(canvas, Rect.fromLTWH(58, 202, 144, 82), 34, mood.color.withValues(alpha: 0.32));
    _strokeRRect(canvas, Rect.fromLTWH(58, 202, 144, 82), 34, mood.color, 2.5);

    // Tóc sau + tai.
    canvas.drawCircle(const Offset(130, 126), 82, Paint()..color = _hair);
    for (final x in const [52.0, 208.0]) {
      canvas.drawCircle(Offset(x, 134), 14, Paint()..color = _skin);
      canvas.drawCircle(Offset(x, 134), 14, Paint()..style = PaintingStyle.stroke..color = _hair..strokeWidth = 2);
    }

    // Mặt.
    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 132), width: 138, height: 134),
      Paint()..color = _skin,
    );

    // Tóc mái phủ trán (nằm trên trán, không chạm vào mắt).
    final bangs = Path()
      ..moveTo(56, 112)
      ..cubicTo(62, 58, 100, 44, 130, 46)
      ..cubicTo(166, 46, 198, 64, 204, 114)
      ..cubicTo(184, 96, 168, 96, 152, 102)
      ..cubicTo(136, 92, 120, 92, 104, 103)
      ..cubicTo(86, 95, 70, 98, 56, 112)
      ..close();
    canvas.drawPath(bangs, Paint()..color = _hair);
    canvas.drawPath(
      Path()
        ..moveTo(84, 64)
        ..quadraticBezierTo(108, 52, 132, 56),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = Colors.white.withValues(alpha: 0.18),
    );

    final config = _faceConfig(mood.id);
    _drawBrows(canvas, config.brow);
    _drawEyes(canvas, config.eye);
    _drawMouth(canvas, config.mouth);
    _drawExtras(canvas, mood.id);

    canvas.restore();
  }

  /// Trả về (kiểu mày, kiểu mắt, kiểu miệng) - dùng tuple tiện gọn.
  ({_BrowStyle brow, _EyeStyle eye, _MouthStyle mouth}) _faceConfig(String id) {
    switch (id) {
      case 'happy':
        return (brow: _BrowStyle.soft, eye: _EyeStyle.closedHappy, mouth: _MouthStyle.grin);
      case 'sad':
        return (brow: _BrowStyle.sad, eye: _EyeStyle.open, mouth: _MouthStyle.frown);
      case 'angry':
        return (brow: _BrowStyle.angry, eye: _EyeStyle.squint, mouth: _MouthStyle.wavy);
      case 'surprised':
        return (brow: _BrowStyle.high, eye: _EyeStyle.wide, mouth: _MouthStyle.open);
      case 'thinking':
        return (brow: _BrowStyle.thinking, eye: _EyeStyle.half, mouth: _MouthStyle.tiny);
      case 'sleepy':
        return (brow: _BrowStyle.soft, eye: _EyeStyle.closedSad, mouth: _MouthStyle.sleepy);
      case 'bored':
        return (brow: _BrowStyle.flat, eye: _EyeStyle.half, mouth: _MouthStyle.flat);
      case 'love':
        return (brow: _BrowStyle.soft, eye: _EyeStyle.love, mouth: _MouthStyle.smile);
      case 'scared':
        return (brow: _BrowStyle.sad, eye: _EyeStyle.wide, mouth: _MouthStyle.wavy);
      case 'confused':
        return (brow: _BrowStyle.thinking, eye: _EyeStyle.tiny, mouth: _MouthStyle.wavy);
      case 'proud':
        return (brow: _BrowStyle.thinking, eye: _EyeStyle.half, mouth: _MouthStyle.smile);
      case 'laughing':
        return (brow: _BrowStyle.high, eye: _EyeStyle.closedHappy, mouth: _MouthStyle.grin);
      default:
        return (brow: _BrowStyle.soft, eye: _EyeStyle.open, mouth: _MouthStyle.smile);
    }
  }

  void _drawBrows(Canvas canvas, _BrowStyle style) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2
      ..strokeCap = StrokeCap.round
      ..color = _hair;

    Path brow(double cx, double side) {
      final y = 112.0;
      return switch (style) {
        _BrowStyle.soft => Path()
          ..moveTo(cx - 9 * side, y + 1)
          ..quadraticBezierTo(cx, y - 4, cx + 9 * side, y + 1),
        _BrowStyle.angry => Path()
          ..moveTo(cx - 10 * side, y - 5)
          ..lineTo(cx + 10 * side, y + 4),
        _BrowStyle.sad => Path()
          ..moveTo(cx - 10 * side, y + 4)
          ..lineTo(cx + 10 * side, y - 4),
        _BrowStyle.high => Path()
          ..moveTo(cx - 9 * side, y - 5)
          ..quadraticBezierTo(cx, y - 12, cx + 9 * side, y - 5),
        _BrowStyle.thinking => Path()
          ..moveTo(cx - 9 * side, y - (side > 0 ? 2 : 6))
          ..quadraticBezierTo(cx, y - (side > 0 ? 8 : 12), cx + 9 * side, y - (side > 0 ? 6 : 2)),
        _BrowStyle.flat => Path()
          ..moveTo(cx - 9 * side, y)
          ..lineTo(cx + 9 * side, y),
      };
    }

    canvas.drawPath(brow(103, -1), paint);
    canvas.drawPath(brow(157, 1), paint);
  }

  void _drawEyes(Canvas canvas, _EyeStyle style) {
    for (final cx in const [103.0, 157.0]) {
      const cy = 138.0;
      switch (style) {
        case _EyeStyle.open:
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 15, height: 19),
            Paint()..color = _ink,
          );
          canvas.drawCircle(Offset(cx - 2.5, cy - 5), 3, Paint()..color = Colors.white);
          break;
        case _EyeStyle.closedHappy:
          canvas.drawPath(
            Path()
              ..moveTo(cx - 10, cy + 2)
              ..quadraticBezierTo(cx, cy - 12, cx + 10, cy + 2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.4
              ..strokeCap = StrokeCap.round
              ..color = _ink,
          );
          break;
        case _EyeStyle.closedSad:
          canvas.drawPath(
            Path()
              ..moveTo(cx - 10, cy - 2)
              ..quadraticBezierTo(cx, cy + 10, cx + 10, cy - 2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..strokeCap = StrokeCap.round
              ..color = _ink,
          );
          break;
        case _EyeStyle.wide:
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 22, height: 27),
            Paint()..color = Colors.white,
          );
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 22, height: 27),
            Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = _ink,
          );
          canvas.drawCircle(Offset(cx, cy + 2), 5.5, Paint()..color = _ink);
          canvas.drawCircle(Offset(cx - 2, cy - 1), 2, Paint()..color = Colors.white);
          break;
        case _EyeStyle.love:
          _heart(canvas, Offset(cx, cy + 1), 10, const Color(0xFFF43F5E));
          break;
        case _EyeStyle.half:
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy + 4), width: 17, height: 9),
            Paint()..color = _ink,
          );
          canvas.drawPath(
            Path()
              ..moveTo(cx - 10, cy - 2)
              ..lineTo(cx + 10, cy - 2),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3
              ..strokeCap = StrokeCap.round
              ..color = _hair,
          );
          break;
        case _EyeStyle.squint:
          canvas.drawPath(
            Path()
              ..moveTo(cx - 9, cy - 6)
              ..lineTo(cx + 8, cy)
              ..lineTo(cx - 9, cy + 6),
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 3.2
              ..strokeCap = StrokeCap.round
              ..strokeJoin = StrokeJoin.round
              ..color = _ink,
          );
          break;
        case _EyeStyle.tiny:
          canvas.drawOval(
            Rect.fromCenter(center: Offset(cx, cy), width: 8, height: 11),
            Paint()..color = _ink,
          );
          break;
      }
    }
  }

  void _drawMouth(Canvas canvas, _MouthStyle style) {
    const cx = 130.0;
    const cy = 170.0;
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = _ink;

    switch (style) {
      case _MouthStyle.smile:
        canvas.drawPath(
          Path()
            ..moveTo(cx - 13, cy - 3)
            ..quadraticBezierTo(cx, cy + 12, cx + 13, cy - 3),
          line,
        );
        break;
      case _MouthStyle.grin:
        final mouth = Path()
          ..moveTo(cx - 17, cy - 4)
          ..quadraticBezierTo(cx, cy + 22, cx + 17, cy - 4)
          ..close();
        canvas.drawPath(mouth, Paint()..color = _ink);
        canvas.drawPath(
          Path()
            ..moveTo(cx - 9, cy + 9)
            ..quadraticBezierTo(cx, cy + 3, cx + 9, cy + 9)
            ..close(),
          Paint()..color = const Color(0xFFFB7185),
        );
        break;
      case _MouthStyle.frown:
        canvas.drawPath(
          Path()
            ..moveTo(cx - 12, cy + 6)
            ..quadraticBezierTo(cx, cy - 8, cx + 12, cy + 6),
          line,
        );
        break;
      case _MouthStyle.flat:
        canvas.drawLine(
          const Offset(cx - 11, cy + 2),
          const Offset(cx + 11, cy + 2),
          line,
        );
        break;
      case _MouthStyle.open:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy + 3), width: 19, height: 24),
          Paint()..color = _ink,
        );
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy + 12), width: 11, height: 7),
          Paint()..color = const Color(0xFFFB7185),
        );
        break;
      case _MouthStyle.tiny:
        canvas.drawLine(
          const Offset(cx - 6, cy + 2),
          const Offset(cx + 6, cy + 2),
          line,
        );
        break;
      case _MouthStyle.wavy:
        canvas.drawPath(
          Path()
            ..moveTo(cx - 13, cy + 2)
            ..lineTo(cx - 6, cy - 3)
            ..lineTo(cx, cy + 2)
            ..lineTo(cx + 6, cy - 3)
            ..lineTo(cx + 13, cy + 2),
          line,
        );
        break;
      case _MouthStyle.sleepy:
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, cy + 3), width: 11, height: 13),
          Paint()..color = _ink,
        );
        break;
    }
  }

  void _drawExtras(Canvas canvas, String id) {
    // Má hồng cho các cảm xúc dễ thương.
    if (const {'happy', 'love', 'proud', 'laughing'}.contains(id)) {
      for (final cx in const [77.0, 183.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 158), width: 22, height: 12),
          Paint()..color = _blush.withValues(alpha: 0.55),
        );
      }
    }

    // Nước mắt cho trạng thái buồn / cười ra nước mắt.
    if (id == 'sad' || id == 'laughing') {
      for (final cx in const [98.0, 162.0]) {
        _drop(canvas, Offset(cx, 152), 6, _tear);
      }
    }

    // Giọt mồ hôi cho sợ hãi / bối rối / tức giận.
    if (const {'scared', 'confused', 'angry'}.contains(id)) {
      _drop(canvas, const Offset(196, 100), 8, _tear);
    }

    // Dấu hiệu giận dữ phía trên đầu (không chồng lên mặt).
    if (id == 'angry') {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFEF4444);
      canvas.drawLine(const Offset(184, 56), const Offset(200, 72), paint);
      canvas.drawLine(const Offset(200, 56), const Offset(184, 72), paint);
    }

    // Chữ Z z z khi buồn ngủ.
    if (id == 'sleepy') {
      _letter(canvas, 'z', const Offset(192, 92), 18, const Color(0xFF6366F1));
      _letter(canvas, 'z', const Offset(210, 68), 14, const Color(0xFF818CF8));
      _letter(canvas, 'z', const Offset(224, 48), 10, const Color(0xFFA5B4FC));
    }

    // Vòng xoáy khi bối rối.
    if (id == 'confused') {
      final spiral = Path();
      for (var i = 0; i < 60; i++) {
        final a = i * 0.30;
        final rad = 2 + a * 1.6;
        final p = Offset(190 + math.cos(a) * rad, 72 + math.sin(a) * rad);
        if (i == 0) {
          spiral.moveTo(p.dx, p.dy);
        } else {
          spiral.lineTo(p.dx, p.dy);
        }
      }
      canvas.drawPath(
        spiral,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round
          ..color = const Color(0xFFF97316),
      );
    }

    // Lấp lánh tim/ sao cho "phải lòng" và "tự hào".
    if (id == 'love' || id == 'proud') {
      _heart(canvas, const Offset(196, 78), 11, const Color(0xFFF43F5E));
      _sparkle(canvas, const Offset(58, 80), 8, mood.color);
      _sparkle(canvas, const Offset(212, 118), 6, mood.color);
    }
  }

  void _fillRRect(Canvas canvas, Rect rect, double radius, Color color) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()..color = color,
    );
  }

  void _strokeRRect(Canvas canvas, Rect rect, double radius, Color color, double width) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, Radius.circular(radius)),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = width
        ..color = color,
    );
  }

  void _drop(Canvas canvas, Offset center, double radius, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius * 1.5)
      ..cubicTo(center.dx + radius, center.dy - radius * 0.2, center.dx + radius, center.dy + radius, center.dx, center.dy + radius)
      ..cubicTo(center.dx - radius, center.dy + radius, center.dx - radius, center.dy - radius * 0.2, center.dx, center.dy - radius * 1.5)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _heart(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    final top = center.dy - size * 0.35;
    path.moveTo(center.dx, center.dy + size * 0.85);
    path.cubicTo(
      center.dx - size * 1.6, center.dy - size * 0.15,
      center.dx - size * 0.7, top - size * 0.9,
      center.dx, top - size * 0.25,
    );
    path.cubicTo(
      center.dx + size * 0.7, top - size * 0.9,
      center.dx + size * 1.6, center.dy - size * 0.15,
      center.dx, center.dy + size * 0.85,
    );
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _sparkle(Canvas canvas, Offset center, double size, Color color) {
    final path = Path()
      ..moveTo(center.dx, center.dy - size)
      ..lineTo(center.dx + size * 0.3, center.dy - size * 0.3)
      ..lineTo(center.dx + size, center.dy)
      ..lineTo(center.dx + size * 0.3, center.dy + size * 0.3)
      ..lineTo(center.dx, center.dy + size)
      ..lineTo(center.dx - size * 0.3, center.dy + size * 0.3)
      ..lineTo(center.dx - size, center.dy)
      ..lineTo(center.dx - size * 0.3, center.dy - size * 0.3)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _letter(Canvas canvas, String text, Offset center, double size, Color color) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w800)),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ChibiPainter oldDelegate) => oldDelegate.mood.id != mood.id;
}

enum _BrowStyle { soft, angry, sad, high, thinking, flat }
