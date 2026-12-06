import 'dart:io' show File;
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart' show rootBundle;
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ChibiMoodApp(store: PrefsThoughtStore(prefs)));
}

/// Một trạng thái cảm xúc. [spriteIndex] là ô tương ứng trong ảnh 12 trạng thái.
class Mood {
  final String id;
  final String name;
  final String emoji;
  final String thought;
  final Color color;
  final int spriteIndex;

  const Mood({
    required this.id,
    required this.name,
    required this.emoji,
    required this.thought,
    required this.color,
    required this.spriteIndex,
  });
}

/// Một pack gồm 12 trạng thái + ảnh sprite sheet của pack đó.
class MoodPack {
  final String id;
  final String name;
  final String spriteAsset;
  final int columns;
  final int rows;
  final List<Mood> moods;

  const MoodPack({
    required this.id,
    required this.name,
    required this.spriteAsset,
    required this.columns,
    required this.rows,
    required this.moods,
  });
}

const List<Mood> _baseMoods = [
  Mood(id: 'happy', name: 'Vui vẻ', emoji: '😄', color: Color(0xFFF59E0B), spriteIndex: 0,
      thought: 'Hôm nay trời đẹp quá, mình lại được khen nên tim đang nhảy múa nè! Cười mãi không tắt được luôn 😆'),
  Mood(id: 'sad', name: 'Buồn bã', emoji: '😢', color: Color(0xFF3B82F6), spriteIndex: 1,
      thought: 'Hôm nay mình hơi buồn... có ai đó nhớ mình không nhỉ? Có lẽ một cái ôm là đủ rồi.'),
  Mood(id: 'angry', name: 'Tức giận', emoji: '😠', color: Color(0xFFEF4444), spriteIndex: 2,
      thought: 'Ủa, ai làm rơi mất cái bánh của mình thế? Mình đang bực lắm đó, phải tìm ra ngay!'),
  Mood(id: 'surprised', name: 'Ngạc nhiên', emoji: '😲', color: Color(0xFF8B5CF6), spriteIndex: 3,
      thought: 'Không thể tin được! Bạn vừa tặng mình quà thật à? Mình sửng sốt luôn rồi này!'),
  Mood(id: 'thinking', name: 'Suy nghĩ', emoji: '🤔', color: Color(0xFF0D9488), spriteIndex: 4,
      thought: 'Hmm... chiều nay nên vẽ tiếp hay đi dạo? Để mình tính thêm chút nữa rồi quyết định nha.'),
  Mood(id: 'sleepy', name: 'Buồn ngủ', emoji: '😴', color: Color(0xFF6366F1), spriteIndex: 5,
      thought: 'Zzz... mắt mình nặng quá rồi. Cho mình chợp mắt năm phút thôi, đừng đánh thức mình nhé...'),
  Mood(id: 'bored', name: 'Chán nản', emoji: '😑', color: Color(0xFF64748B), spriteIndex: 6,
      thought: 'Chẳng có gì mới cả... mình đang ngóng một điều bất ngờ, nhưng chờ mãi vẫn chưa tới.'),
  Mood(id: 'love', name: 'Phải lòng', emoji: '😍', color: Color(0xFFEC4899), spriteIndex: 7,
      thought: 'Từ lúc gặp bạn, tim mình cứ thổn thức không thôi. Mình thích bạn nhiều lắm, thật sự đó!'),
  Mood(id: 'scared', name: 'Sợ hãi', emoji: '😨', color: Color(0xFFA16207), spriteIndex: 8,
      thought: 'Úi trời, vừa rồi có tiếng động lạ trong góc nhà... mình hơi run rồi, ở đây với mình nhé!'),
  Mood(id: 'confused', name: 'Bối rối', emoji: '😵‍💫', color: Color(0xFFF97316), spriteIndex: 9,
      thought: 'Khoan đã, mình là ai, đang ở đâu, tại sao lại có đến 12 cái mặt thế này nhỉ? Đầu mình xoay rồi!'),
  Mood(id: 'proud', name: 'Tự hào', emoji: '😎', color: Color(0xFF16A34A), spriteIndex: 10,
      thought: 'Xong rồi! Mình vừa hoàn thành đúng 12 trạng thái cảm xúc, quá là tuyệt vời phải không?'),
  Mood(id: 'laughing', name: 'Bật cười', emoji: '🤣', color: Color(0xFF84CC16), spriteIndex: 11,
      thought: 'Hahaha! Trò đùa của bạn hài hước quá, mình không nhịn được nữa rồi. Cười đến trào nước mắt luôn!'),
];

const List<String> _cuteNames = [
  'Hí hửng', 'Ủa...', 'Grr gừ', 'Ối trời', 'Hmm hmm', 'Ngủ nướng',
  'Hơi chán', 'Thích quá', 'E sợ', 'Xoay xoay', 'Tuyệt vời', 'Cười khúc khích',
];

final List<Mood> _cuteMoods = List.generate(_baseMoods.length, (i) {
  final base = _baseMoods[i];
  return Mood(
    id: 'cute_${base.id}',
    name: _cuteNames[i],
    emoji: base.emoji,
    color: base.color,
    thought: '${_cuteNames[i]} nè! Đây là nội dung riêng của bộ "Dễ thương", bạn có thể chạm vào mây để sửa lại.',
    spriteIndex: i,
  );
});

/// Thêm pack mới chỉ cần thêm 1 phần tử vào danh sách này.
final List<MoodPack> packs = [
  MoodPack(
    id: 'basic',
    name: 'Cơ bản',
    spriteAsset: 'assets/images/chibi_sheet_basic.png',
    columns: 4,
    rows: 3,
    moods: _baseMoods,
  ),
  MoodPack(
    id: 'cute',
    name: 'Dễ thương',
    spriteAsset: 'assets/images/chibi_sheet_cute.png',
    columns: 4,
    rows: 3,
    moods: _cuteMoods,
  ),
];

/// Giữ tên cũ để test và code khác dễ dùng.
final List<Mood> moods = _baseMoods;

/// Lưu nội dung mây đã sửa. SharedPreferences khi chạy app,
/// bản bộ nhớ dùng cho test/khi chưa khởi tạo plugin.
abstract class ThoughtStore {
  String read(MoodPack pack, Mood mood);
  Future<void> write(MoodPack pack, Mood mood, String text);
  Future<void> reset(MoodPack pack, Mood mood);
  String get selectedPackId;
  Future<void> setSelectedPack(String id);

  /// key: `bg` (ảnh nền) hoặc `sprite_<pack_id>` (ảnh 12 trạng thái).
  String? getImage(String key);
  Future<void> setImage(String key, String? path);

  int? getInt(String key);
  Future<void> setInt(String key, int? value);
}

String _thoughtKey(MoodPack pack, Mood mood) => 'thought.${pack.id}.${mood.id}';

class MemoryThoughtStore implements ThoughtStore {
  final Map<String, String> _data = {};
  String _packId = packs.first.id;

  @override
  String read(MoodPack pack, Mood mood) => _data[_thoughtKey(pack, mood)] ?? mood.thought;

  @override
  Future<void> write(MoodPack pack, Mood mood, String text) async {
    _data[_thoughtKey(pack, mood)] = text;
  }

  @override
  Future<void> reset(MoodPack pack, Mood mood) async {
    _data.remove(_thoughtKey(pack, mood));
  }

  @override
  String get selectedPackId => _packId;

  @override
  Future<void> setSelectedPack(String id) async => _packId = id;

  @override
  String? getImage(String key) => _data['image.$key'];

  @override
  Future<void> setImage(String key, String? path) async {
    if (path == null) {
      _data.remove('image.$key');
    } else {
      _data['image.$key'] = path;
    }
  }

  @override
  int? getInt(String key) => int.tryParse(_data['int.$key'] ?? '');

  @override
  Future<void> setInt(String key, int? value) async {
    if (value == null) {
      _data.remove('int.$key');
    } else {
      _data['int.$key'] = '$value';
    }
  }
}

class PrefsThoughtStore implements ThoughtStore {
  final SharedPreferences _prefs;

  PrefsThoughtStore(this._prefs);

  static const _selectedPackKey = 'selected_pack';

  @override
  String read(MoodPack pack, Mood mood) => _prefs.getString(_thoughtKey(pack, mood)) ?? mood.thought;

  @override
  Future<void> write(MoodPack pack, Mood mood, String text) =>
      _prefs.setString(_thoughtKey(pack, mood), text);

  @override
  Future<void> reset(MoodPack pack, Mood mood) => _prefs.remove(_thoughtKey(pack, mood));

  @override
  String get selectedPackId => _prefs.getString(_selectedPackKey) ?? packs.first.id;

  @override
  Future<void> setSelectedPack(String id) => _prefs.setString(_selectedPackKey, id);

  @override
  String? getImage(String key) => _prefs.getString('image.$key');

  @override
  Future<void> setImage(String key, String? path) => path == null
      ? _prefs.remove('image.$key')
      : _prefs.setString('image.$key', path);

  @override
  int? getInt(String key) => _prefs.getInt('int.$key');

  @override
  Future<void> setInt(String key, int? value) => value == null
      ? _prefs.remove('int.$key')
      : _prefs.setInt('int.$key', value);
}

class ChibiMoodApp extends StatefulWidget {
  final ThoughtStore? store;

  const ChibiMoodApp({super.key, this.store});

  @override
  State<ChibiMoodApp> createState() => _ChibiMoodAppState();
}

class _ChibiMoodAppState extends State<ChibiMoodApp> {
  late final ThoughtStore _store;

  @override
  void initState() {
    super.initState();
    _store = widget.store ?? MemoryThoughtStore();
  }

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
      home: ChibiMoodPage(store: _store),
    );
  }
}

class ChibiMoodPage extends StatefulWidget {
  final ThoughtStore store;

  const ChibiMoodPage({super.key, required this.store});

  @override
  State<ChibiMoodPage> createState() => _ChibiMoodPageState();
}

class _ChibiMoodPageState extends State<ChibiMoodPage> {
  late int _packIndex;
  int _moodIndex = 0;
  String? _bgPath;
  final Map<String, String?> _spritePaths = {};
  final Map<String, ({int columns, int rows})> _grids = {};
  final Map<String, Future<ui.Image?>> _spriteCache = {};

  @override
  void initState() {
    super.initState();
    final saved = widget.store.selectedPackId;
    _packIndex = packs.indexWhere((p) => p.id == saved);
    if (_packIndex < 0) _packIndex = 0;
    _bgPath = widget.store.getImage('bg');
    for (final pack in packs) {
      _spritePaths[pack.id] = widget.store.getImage('sprite_${pack.id}');
      final columns = widget.store.getInt('grid_cols_${pack.id}');
      final rows = widget.store.getInt('grid_rows_${pack.id}');
      if (columns != null && rows != null) {
        _grids[pack.id] = (columns: columns, rows: rows);
      }
    }
  }

  ({int columns, int rows}) _gridFor(MoodPack pack) =>
      _grids[pack.id] ?? (columns: pack.columns, rows: pack.rows);

  MoodPack get _pack => packs[_packIndex];
  Mood get _mood => _pack.moods[_moodIndex];
  String get _thought => widget.store.read(_pack, _mood);

  Future<ui.Image?> _sprite(MoodPack pack) {
    final custom = _spritePaths[pack.id];
    final source = custom ?? pack.spriteAsset;
    final key = '${pack.id}|$source';
    return _spriteCache.putIfAbsent(
      key,
      () => custom == null ? SpriteSheet.load(pack.spriteAsset) : SpriteSheet.loadFile(custom),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _closeSheet() {
    if (Navigator.canPop(context)) Navigator.pop(context);
  }

  Future<void> _pickImage({required bool background}) async {
    final pack = _pack;
    _closeSheet();
    try {
      final xFile = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        maxWidth: background ? 2160 : null,
        imageQuality: background ? 90 : null,
      );
      if (xFile == null || !mounted) return;

      var grid = _gridFor(pack);
      if (!background) {
        final picked = await _chooseGrid(grid);
        if (picked != null) grid = picked;
        if (!mounted) return;
      }

      final old = background ? _bgPath : _spritePaths[pack.id];
      final saved = await _persistPicked(
        xFile,
        background ? 'chibi_bg' : 'chibi_sprite_${pack.id}',
      );
      await _deleteOldImage(old);
      if (!mounted) return;

      setState(() {
        if (background) {
          _bgPath = saved;
        } else {
          _spritePaths[pack.id] = saved;
          _grids[pack.id] = grid;
          _spriteCache.removeWhere((key, _) => key.startsWith('${pack.id}|'));
        }
      });

      if (background) {
        await widget.store.setImage('bg', saved);
        _toast('Đã cập nhật ảnh nền');
      } else {
        await widget.store.setImage('sprite_${pack.id}', saved);
        await widget.store.setInt('grid_cols_${pack.id}', grid.columns);
        await widget.store.setInt('grid_rows_${pack.id}', grid.rows);
        _toast('Đã cập nhật ảnh 12 trạng thái cho pack "${pack.name}"');
      }
    } catch (error) {
      if (!mounted) return;
      _toast('Không chọn được ảnh: $error');
    }
  }

  Future<void> _changeGrid(MoodPack pack) async {
    final picked = await _chooseGrid(_gridFor(pack));
    if (picked == null || !mounted) return;
    setState(() => _grids[pack.id] = picked);
    await widget.store.setInt('grid_cols_${pack.id}', picked.columns);
    await widget.store.setInt('grid_rows_${pack.id}', picked.rows);
    _toast('Đã đổi lưới ảnh: ${picked.columns} cột × ${picked.rows} hàng');
  }

  Future<({int columns, int rows})?> _chooseGrid(({int columns, int rows}) current) {
    const layouts = [(12, 1), (6, 2), (4, 3), (3, 4), (2, 6), (1, 12)];
    return showDialog<({int columns, int rows})>(
      context: context,
      builder: (ctx) => SimpleDialog(
        title: const Text('Ảnh chia thành mấy ô?'),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 8),
            child: Text(
              'Chọn lưới khớp với ảnh 12 trạng thái của bạn. Hiện tại: '
              '${current.columns} cột × ${current.rows} hàng.',
              style: const TextStyle(fontSize: 13, color: Colors.black54),
            ),
          ),
          for (final layout in layouts)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                ctx,
                (columns: layout.$1, rows: layout.$2),
              ),
              child: Text(
                '${layout.$1} cột × ${layout.$2} hàng'
                '${layout.$1 == current.columns && layout.$2 == current.rows ? ' (hiện tại)' : ''}',
              ),
            ),
        ],
      ),
    );
  }

  Future<String> _persistPicked(XFile file, String prefix) async {
    final dir = await getApplicationDocumentsDirectory();
    final name = file.name;
    final dot = name.lastIndexOf('.');
    final ext = dot >= 0 ? name.substring(dot).toLowerCase() : '.png';
    final target = File(
      '${dir.path}/${prefix}_${DateTime.now().millisecondsSinceEpoch}$ext',
    );
    await File(file.path).copy(target.path);
    return target.path;
  }

  Future<void> _deleteOldImage(String? path) async {
    if (path == null) return;
    try {
      final dir = await getApplicationDocumentsDirectory();
      if (!path.startsWith(dir.path)) return;
      final file = File(path);
      if (await file.exists()) await file.delete();
    } catch (_) {
      // Không xoá được ảnh cũ cũng không ảnh hưởng app.
    }
  }

  Future<void> _resetImages({required bool background, MoodPack? pack}) async {
    final target = pack ?? _pack;
    _closeSheet();
    final key = background ? 'bg' : 'sprite_${target.id}';
    final old = background ? _bgPath : _spritePaths[target.id];

    setState(() {
      if (background) {
        _bgPath = null;
      } else {
        _spritePaths[target.id] = null;
        _grids.remove(target.id);
        _spriteCache.removeWhere((cacheKey, _) => cacheKey.startsWith('${target.id}|'));
      }
    });

    await _deleteOldImage(old);
    await widget.store.setImage(key, null);
    if (!background) {
      await widget.store.setInt('grid_cols_${target.id}', null);
      await widget.store.setInt('grid_rows_${target.id}', null);
    }
    _toast(
      background
          ? 'Đã dùng lại ảnh nền mặc định'
          : 'Đã dùng lại ảnh 12 trạng thái mặc định của pack "${target.name}"',
    );
  }

  void _showSettings() {
    final pack = _pack;
    final grid = _gridFor(pack);
    final customBg = _bgPath != null;
    final customSprite = _spritePaths[pack.id] != null;

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) => ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(ctx).height * 0.85,
        ),
        child: SingleChildScrollView(
          child: SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 0, 20, 8),
                  child: Row(
                    children: [
                      Icon(Icons.settings_outlined),
                      SizedBox(width: 8),
                      Text(
                        'Cài đặt',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    'HÌNH ẢNH',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.8,
                      color: Colors.black45,
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.wallpaper_outlined),
                  title: const Text('Ảnh nền'),
                  subtitle: Text(
                    customBg ? 'Đang dùng ảnh tuỳ chỉnh' : 'Đang dùng ảnh mặc định',
                  ),
                  onTap: () => _pickImage(background: true),
                  trailing: TextButton(
                    onPressed:
                        customBg ? () => _resetImages(background: true) : null,
                    child: const Text('Mặc định'),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.collections_outlined),
                  title: const Text('Ảnh 12 trạng thái'),
                  subtitle: Text(
                    'Pack "${pack.name}" · '
                    '${customSprite ? 'ảnh tuỳ chỉnh' : 'ảnh mặc định'} · '
                    'lưới ${grid.columns}×${grid.rows}',
                  ),
                  onTap: () => _pickImage(background: false),
                  trailing: TextButton(
                    onPressed: customSprite
                        ? () => _resetImages(background: false, pack: pack)
                        : null,
                    child: const Text('Mặc định'),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.grid_view_outlined),
                  title: const Text('Chỉnh lưới ảnh'),
                  subtitle: Text(
                    'Hiện tại: ${grid.columns} cột × ${grid.rows} hàng (12 ô)',
                  ),
                  onTap: () {
                    Navigator.pop(ctx);
                    _changeGrid(pack);
                  },
                ),
                const Divider(height: 1),
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Text(
                    'Ảnh pack cần đúng 12 ô, mỗi ô một cảm xúc, đọc từ trái sang phải '
                    'rồi xuống hàng. Chạm vào từng dòng để chọn ảnh mới từ thư viện.',
                    style: TextStyle(fontSize: 12, height: 1.4, color: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _background() {
    final path = _bgPath;
    if (path != null) {
      return Image.file(
        File(path),
        fit: BoxFit.cover,
        cacheWidth: 1600,
        errorBuilder: (_, _, _) => _assetBackground(),
      );
    }
    return _assetBackground();
  }

  Widget _assetBackground() {
    return Image.asset(
      'assets/images/background.png',
      fit: BoxFit.cover,
      errorBuilder: (_, _, _) => Container(color: const Color(0xFF1E1B3A)),
    );
  }

  void _selectPack(int index) {
    setState(() {
      _packIndex = index;
      _moodIndex = 0;
    });
    widget.store.setSelectedPack(packs[index].id);
  }

  void _randomMood() {
    final random = math.Random();
    var next = random.nextInt(_pack.moods.length);
    if (next == _moodIndex) next = (next + 1) % _pack.moods.length;
    setState(() => _moodIndex = next);
  }

  Future<void> _editThought(Mood mood) async {
    final result = await showDialog<String?>(
      context: context,
      builder: (_) => _EditThoughtDialog(
        mood: mood,
        initial: widget.store.read(_pack, mood),
      ),
    );

    if (result != null && mounted) {
      final text = result.trim();
      if (text.isEmpty) {
        await widget.store.reset(_pack, mood);
      } else {
        await widget.store.write(_pack, mood, text);
      }
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final mood = _mood;
    final pack = _pack;

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.black.withValues(alpha: 0.28),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          'Chibi 12 cảm xúc',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            shadows: [Shadow(color: Colors.black45, blurRadius: 4)],
          ),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Cài đặt ảnh nền và ảnh 12 trạng thái',
            icon: const Icon(Icons.settings_outlined),
            onPressed: _showSettings,
          ),
          IconButton(
            tooltip: 'Trạng thái ngẫu nhiên',
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: _randomMood,
          ),
        ],
      ),
      body: Stack(
        children: [
          Positioned.fill(child: _background()),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(color: Color(0x1A000000)),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _statusLine(mood),
                      const SizedBox(height: 14),
                      _packPicker(),
                      const SizedBox(height: 14),
                      Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 520),
                          child: Column(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                switchInCurve: Curves.easeOutBack,
                                child: _ThoughtCloud(
                                  key: ValueKey('cloud_${pack.id}_${mood.id}'),
                                  text: _thought,
                                  color: mood.color,
                                  onEdit: () => _editThought(mood),
                                ),
                              ),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 280),
                                switchInCurve: Curves.easeOutBack,
                                child: _Chibi(
                                  key: ValueKey('chibi_${pack.id}_${mood.id}'),
                                  mood: mood,
                                  grid: _gridFor(pack),
                                  spriteFuture: _sprite(pack),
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
        ],
      ),
    );
  }

  Widget _statusLine(Mood mood) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: mood.color.withValues(alpha: 0.65), width: 1.5),
      ),
      child: Row(
        children: [
          Text(mood.emoji, style: const TextStyle(fontSize: 24)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Trạng thái: ${mood.name}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: mood.color),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: mood.color, borderRadius: BorderRadius.circular(20)),
            child: Text(
              '${_moodIndex + 1}/12',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _packPicker() {
    return Column(
      children: [
        const Text(
          'Bộ trạng thái',
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Colors.white70),
        ),
        const SizedBox(height: 6),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            for (var i = 0; i < packs.length; i++)
              ChoiceChip(
                label: Text(packs[i].name),
                avatar: const Icon(Icons.collections_outlined, size: 14),
                selected: i == _packIndex,
                onSelected: (_) => _selectPack(i),
              ),
          ],
        ),
      ],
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
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            TextButton.icon(
              onPressed: _randomMood,
              icon: const Icon(Icons.shuffle_rounded, size: 16),
              label: const Text('Ngẫu nhiên'),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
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
          children: List.generate(_pack.moods.length, (i) {
            final mood = _pack.moods[i];
            final selected = i == _moodIndex;
            return Material(
              color: selected ? mood.color : Colors.white.withValues(alpha: 0.92),
              borderRadius: BorderRadius.circular(20),
              elevation: selected ? 2 : 0.5,
              child: InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => setState(() => _moodIndex = i),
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

/// Dialog sửa chữ. Controller thuộc về dialog nên được dispose đúng lúc.
class _EditThoughtDialog extends StatefulWidget {
  final Mood mood;
  final String initial;

  const _EditThoughtDialog({required this.mood, required this.initial});

  @override
  State<_EditThoughtDialog> createState() => _EditThoughtDialogState();
}

class _EditThoughtDialogState extends State<_EditThoughtDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Sửa chữ · ${widget.mood.name}'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _controller,
              maxLines: 6,
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Nội dung trong mây',
                border: OutlineInputBorder(),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                onPressed: () => _controller.text = widget.mood.thought,
                child: const Text('Đặt lại mặc định'),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Hủy'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _controller.text),
          child: const Text('Lưu'),
        ),
      ],
    );
  }
}

/// Box mây: tự giãn theo chữ, nằm trên đầu chibi, chạm để sửa nội dung.
class _ThoughtCloud extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onEdit;

  const _ThoughtCloud({
    super.key,
    required this.text,
    required this.color,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          key: const Key('thought_cloud'),
          onTap: onEdit,
          child: Stack(
            children: [
              CustomPaint(
                painter: _CloudPainter(color),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 18, 42, 18),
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
              Positioned(
                right: 16,
                bottom: 14,
                child: Icon(Icons.edit_outlined, size: 16, color: color.withValues(alpha: 0.8)),
              ),
            ],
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

class _ThoughtDotsPainter extends CustomPainter {
  final Color color;

  const _ThoughtDotsPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    void dot(Offset center, double radius) {
      canvas.drawCircle(center, radius, Paint()..color = Colors.white);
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

/// Tải ảnh sprite sheet 1 lần, chuyển về null nếu thiếu để dùng chibi vector fallback.
class SpriteSheet {
  static Future<ui.Image?> load(String asset) async {
    try {
      final data = await rootBundle.load(asset);
      final codec = await ui.instantiateImageCodec(data.buffer.asUint8List());
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null; // fallback sang chibi vector
    }
  }

  /// Ảnh do người dùng chọn trong app (từ thư viện).
  static Future<ui.Image?> loadFile(String path) async {
    try {
      final bytes = await File(path).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      return frame.image;
    } catch (_) {
      return null;
    }
  }
}

/// Tính ô nguồn trong sprite sheet. Tách riêng để dễ test.
Rect spriteSourceRect({
  required int imageWidth,
  required int imageHeight,
  required int columns,
  required int rows,
  required int index,
}) {
  final cellWidth = imageWidth / columns;
  final cellHeight = imageHeight / rows;
  return Rect.fromLTWH(
    (index % columns) * cellWidth,
    (index ~/ columns) * cellHeight,
    cellWidth,
    cellHeight,
  );
}

class _SpriteChibiPainter extends CustomPainter {
  final ui.Image image;
  final int columns;
  final int rows;
  final int index;

  const _SpriteChibiPainter({
    required this.image,
    required this.columns,
    required this.rows,
    required this.index,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final src = spriteSourceRect(
      imageWidth: image.width,
      imageHeight: image.height,
      columns: columns,
      rows: rows,
      index: index,
    );
    // Giữ đúng tỉ lệ ô ảnh, căn giữa thay vì kéo giãn méo hình.
    final scale = math.min(size.width / src.width, size.height / src.height);
    final dstWidth = src.width * scale;
    final dstHeight = src.height * scale;
    final dst = Rect.fromLTWH(
      (size.width - dstWidth) / 2,
      (size.height - dstHeight) / 2,
      dstWidth,
      dstHeight,
    );
    canvas.drawImageRect(
      image,
      src,
      dst,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(covariant _SpriteChibiPainter old) =>
      old.image != image || old.index != index || old.columns != columns || old.rows != rows;
}

/// Có ảnh thì cắt từ sprite sheet, chưa có thì vẽ bằng vector.
class _Chibi extends StatelessWidget {
  final Mood mood;
  final ({int columns, int rows}) grid;
  final Future<ui.Image?> spriteFuture;

  const _Chibi({
    super.key,
    required this.mood,
    required this.grid,
    required this.spriteFuture,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth.isFinite ? constraints.maxWidth : 260.0;
        final width = math.min(260.0, maxWidth);

        return FutureBuilder<ui.Image?>(
          future: spriteFuture,
          builder: (context, snapshot) {
            final image = snapshot.data;
            final height = image == null ? width * 300 / 260 : width;
            return CustomPaint(
              size: Size(width, height),
              painter: image == null
                  ? _ChibiPainter(mood)
                  : _SpriteChibiPainter(
                      image: image,
                      columns: grid.columns,
                      rows: grid.rows,
                      index: mood.spriteIndex,
                    ),
            );
          },
        );
      },
    );
  }
}

// ---------- Chibi vẽ bằng vector (fallback khi chưa có ảnh) ----------

enum _EyeStyle { open, closedHappy, closedSad, wide, love, half, squint, tiny }

enum _MouthStyle { smile, grin, frown, flat, open, tiny, wavy, sleepy }

enum _BrowStyle { soft, angry, sad, high, thinking, flat }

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

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 286), width: 150, height: 20),
      Paint()..color = Colors.black.withValues(alpha: 0.08),
    );
    _fillRRect(canvas, Rect.fromLTWH(58, 202, 144, 82), 34, mood.color.withValues(alpha: 0.32));
    _strokeRRect(canvas, Rect.fromLTWH(58, 202, 144, 82), 34, mood.color, 2.5);

    canvas.drawCircle(const Offset(130, 126), 82, Paint()..color = _hair);
    for (final x in const [52.0, 208.0]) {
      canvas.drawCircle(Offset(x, 134), 14, Paint()..color = _skin);
      canvas.drawCircle(
        Offset(x, 134),
        14,
        Paint()
          ..style = PaintingStyle.stroke
          ..color = _hair
          ..strokeWidth = 2,
      );
    }

    canvas.drawOval(
      Rect.fromCenter(center: const Offset(130, 132), width: 138, height: 134),
      Paint()..color = _skin,
    );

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

    final config = _faceConfig(mood.id.replaceFirst('cute_', ''));
    _drawBrows(canvas, config.brow);
    _drawEyes(canvas, config.eye);
    _drawMouth(canvas, config.mouth);
    _drawExtras(canvas, mood.id.replaceFirst('cute_', ''));

    canvas.restore();
  }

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
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 2
              ..color = _ink,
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
        canvas.drawLine(const Offset(cx - 11, cy + 2), const Offset(cx + 11, cy + 2), line);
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
        canvas.drawLine(const Offset(cx - 6, cy + 2), const Offset(cx + 6, cy + 2), line);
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
    if (const {'happy', 'love', 'proud', 'laughing'}.contains(id)) {
      for (final cx in const [77.0, 183.0]) {
        canvas.drawOval(
          Rect.fromCenter(center: Offset(cx, 158), width: 22, height: 12),
          Paint()..color = _blush.withValues(alpha: 0.55),
        );
      }
    }
    if (id == 'sad' || id == 'laughing') {
      for (final cx in const [98.0, 162.0]) {
        _drop(canvas, Offset(cx, 152), 6, _tear);
      }
    }
    if (const {'scared', 'confused', 'angry'}.contains(id)) {
      _drop(canvas, const Offset(196, 100), 8, _tear);
    }
    if (id == 'angry') {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..strokeCap = StrokeCap.round
        ..color = const Color(0xFFEF4444);
      canvas.drawLine(const Offset(184, 56), const Offset(200, 72), paint);
      canvas.drawLine(const Offset(200, 56), const Offset(184, 72), paint);
    }
    if (id == 'sleepy') {
      _letter(canvas, 'z', const Offset(192, 92), 18, const Color(0xFF6366F1));
      _letter(canvas, 'z', const Offset(210, 68), 14, const Color(0xFF818CF8));
      _letter(canvas, 'z', const Offset(224, 48), 10, const Color(0xFFA5B4FC));
    }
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
      ..cubicTo(center.dx + radius, center.dy - radius * 0.2, center.dx + radius,
          center.dy + radius, center.dx, center.dy + radius)
      ..cubicTo(center.dx - radius, center.dy + radius, center.dx - radius,
          center.dy - radius * 0.2, center.dx, center.dy - radius * 1.5)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  void _heart(Canvas canvas, Offset center, double size, Color color) {
    final path = Path();
    final top = center.dy - size * 0.35;
    path.moveTo(center.dx, center.dy + size * 0.85);
    path.cubicTo(center.dx - size * 1.6, center.dy - size * 0.15,
        center.dx - size * 0.7, top - size * 0.9, center.dx, top - size * 0.25);
    path.cubicTo(center.dx + size * 0.7, top - size * 0.9,
        center.dx + size * 1.6, center.dy - size * 0.15, center.dx, center.dy + size * 0.85);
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
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: size, fontWeight: FontWeight.w800),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, center - Offset(painter.width / 2, painter.height / 2));
  }

  @override
  bool shouldRepaint(covariant _ChibiPainter oldDelegate) => oldDelegate.mood.id != mood.id;
}
