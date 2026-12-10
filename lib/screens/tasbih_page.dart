import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class RingPainter extends CustomPainter {
  final double progress;
  final Color track;
  final Color color;

  RingPainter(this.progress, this.track, this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2 - 10;
    final base = Paint()
      ..color = track
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    final active = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..strokeCap = StrokeCap.round;
    canvas.drawCircle(c, r, base);
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      -math.pi / 2,
      2 * math.pi * progress.clamp(0.0, 1.0),
      false,
      active,
    );
  }

  @override
  bool shouldRepaint(covariant RingPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.track != track ||
      oldDelegate.color != color;
}

class TasbihPage extends StatefulWidget {
  const TasbihPage({super.key});

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  late String _selectedId;
  late int _todayTotal;
  bool _favoritesOnly = false;
  final _nameController = TextEditingController();
  final _arabicController = TextEditingController();
  final _meaningController = TextEditingController();
  final _targetController = TextEditingController(text: '33');

  StorageService get _storage => StorageService.instance;
  bool get _isCustom => _selectedId.startsWith('custom:');
  int get _builtinIndex => int.tryParse(_selectedId.substring(8)) ?? 0;
  CustomDhikr? get _customItem {
    if (!_isCustom) return null;
    final id = _selectedId.substring(7);
    for (final item in _storage.getCustomDhikrs()) {
      if (item.id == id) return item;
    }
    return null;
  }

  int get _count => _isCustom
      ? _storage.getCustomDhikrCount(_selectedId.substring(7))
      : _storage.getDhikrItemCount(_builtinIndex);

  int get _target => _customItem?.target ?? dhikrs[_safeBuiltinIndex].target;
  int get _safeBuiltinIndex => _builtinIndex.clamp(0, dhikrs.length - 1);
  String get _name => _customItem?.name ?? dhikrs[_safeBuiltinIndex].name;
  String get _arabic => _customItem?.arabic ?? dhikrs[_safeBuiltinIndex].arabic;
  String get _meaning =>
      _customItem?.meaning ?? dhikrs[_safeBuiltinIndex].meaning;

  @override
  void initState() {
    super.initState();
    _selectedId = _storage.selectedDhikrId ??
        'builtin_${_storage.getSelectedDhikrIndex()}';
    if (_selectedId.startsWith('custom:') && _customItem == null) {
      _selectedId = 'builtin_${_storage.getSelectedDhikrIndex()}';
    }
    _todayTotal = _storage.getTodayDhikrCount();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _arabicController.dispose();
    _meaningController.dispose();
    _targetController.dispose();
    super.dispose();
  }

  bool _isFavorite(String id) {
    if (id.startsWith('custom:')) {
      return _storage.isCustomDhikrFavorite(id.substring(7));
    }
    final index = int.tryParse(id.substring(8));
    return index != null && _storage.getFavoriteDhikrIndices().contains(index);
  }

  Future<void> _toggleFavorite(String id) async {
    if (id.startsWith('custom:')) {
      final itemId = id.substring(7);
      await _storage.setCustomDhikrFavorite(
          itemId, !_storage.isCustomDhikrFavorite(itemId));
    } else {
      final index = int.parse(id.substring(8));
      final indices = _storage.getFavoriteDhikrIndices();
      if (!indices.add(index)) indices.remove(index);
      await _storage.setFavoriteDhikrIndices(indices);
    }
    if (mounted) setState(() {});
  }

  Future<void> _select(String id) async {
    haptic();
    await _storage.setSelectedDhikrId(id);
    if (id.startsWith('builtin_')) {
      await _storage.setSelectedDhikrIndex(int.parse(id.substring(8)));
    }
    if (mounted) setState(() => _selectedId = id);
  }

  Future<void> _increment() async {
    final next = _count + 1;
    haptic(next % _target == 0);
    if (_storage.tasbihSoundEnabled) {
      await SystemSound.play(SystemSoundType.click);
    }
    if (_isCustom) {
      await _storage.setCustomDhikrCount(_selectedId.substring(7), next);
    } else {
      await _storage.setDhikrItemCount(_builtinIndex, next);
    }
    await _storage.incrementTodayDhikr();
    if (mounted) setState(() => _todayTotal++);
  }

  Future<void> _reset() async {
    haptic(true);
    if (_isCustom) {
      await _storage.setCustomDhikrCount(_selectedId.substring(7), 0);
    } else {
      await _storage.setDhikrItemCount(_builtinIndex, 0);
    }
    if (mounted) setState(() {});
  }

  Future<void> _addCustom() async {
    _nameController.clear();
    _arabicController.clear();
    _meaningController.clear();
    _targetController.text = '33';
    final result = await showDialog<CustomDhikr>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ku dar dhikr kuu gaar ah'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Magac'),
              ),
              TextField(
                controller: _arabicController,
                textDirection: TextDirection.rtl,
                decoration:
                    const InputDecoration(labelText: 'Qoraal (ikhtiyaari)'),
              ),
              TextField(
                controller: _meaningController,
                decoration:
                    const InputDecoration(labelText: 'Macne (ikhtiyaari)'),
              ),
              TextField(
                controller: _targetController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Hadafka tirinta'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Jooji')),
          FilledButton(
            onPressed: () {
              final name = _nameController.text.trim();
              final target = int.tryParse(_targetController.text.trim());
              if (name.isEmpty || target == null || target < 1) return;
              Navigator.pop(
                context,
                CustomDhikr(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  arabic: _arabicController.text.trim(),
                  meaning: _meaningController.text.trim(),
                  target: target,
                ),
              );
            },
            child: const Text('Kaydi'),
          ),
        ],
      ),
    );
    if (result == null) return;
    await _storage.saveCustomDhikr(result);
    await _select('custom:${result.id}');
  }

  Future<void> _showHistory() async {
    final history = _storage.getDhikrHistory();
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(context).height * 0.72,
          child: Column(
            children: [
              ListTile(
                title: const Text('Taariikhda Tasbiixda',
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('Wadar guud: ${_storage.getTotalDhikrCount()}'),
                trailing: IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close_rounded),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView.builder(
                  itemCount: history.length,
                  itemBuilder: (context, index) {
                    final entry = history[index];
                    final date = entry.date;
                    final label =
                        '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
                    return ListTile(
                      title: Text(label),
                      trailing: Text('${entry.count}'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final count = _count;
    final progress =
        count % _target == 0 && count > 0 ? 1.0 : (count % _target) / _target;
    final favorites = _storage.getFavoriteDhikrIndices();
    final customItems = _storage.getCustomDhikrs();

    Widget optionCard(String id, String name, String arabic, int target) {
      if (_favoritesOnly && !_isFavorite(id)) return const SizedBox.shrink();
      final selected = id == _selectedId;
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: AppCard(
          onTap: () => _select(id),
          child: Row(
            children: [
              Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  color: selected ? gold : subColor(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name,
                        style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: inkColor(context))),
                    Text('Hadaf: $target',
                        style:
                            TextStyle(fontSize: 12, color: subColor(context))),
                  ],
                ),
              ),
              if (arabic.isNotEmpty)
                Text(arabic,
                    textDirection: TextDirection.rtl,
                    style:
                        TextStyle(fontSize: 18, color: accentColor(context))),
              IconButton(
                tooltip: _isFavorite(id) ? 'Ka saar kaydka' : 'Ku dar kaydka',
                onPressed: () => _toggleFavorite(id),
                icon: Icon(
                    _isFavorite(id)
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color:
                        _isFavorite(id) ? Colors.redAccent : subColor(context)),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Tasbiix'),
        actions: [
          IconButton(
            tooltip:
                _favoritesOnly ? 'Tus dhammaan' : 'Tus kuwa la jecel yahay',
            onPressed: () => setState(() => _favoritesOnly = !_favoritesOnly),
            icon: Icon(_favoritesOnly
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded),
          ),
          IconButton(
            tooltip: _storage.tasbihSoundEnabled ? 'Dami codka' : 'Daar codka',
            onPressed: () async {
              await _storage
                  .setTasbihSoundEnabled(!_storage.tasbihSoundEnabled);
              if (mounted) setState(() {});
            },
            icon: Icon(_storage.tasbihSoundEnabled
                ? Icons.volume_up_rounded
                : Icons.volume_off_rounded),
          ),
          IconButton(
            tooltip: 'Taariikhda',
            onPressed: _showHistory,
            icon: const Icon(Icons.history_rounded),
          ),
          IconButton(
            tooltip: 'Eber ka dhig',
            onPressed: _reset,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCustom,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Dhikr kuu gaar ah'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 100),
        children: [
          AppCard(
            child: Column(
              children: [
                if (_arabic.isNotEmpty)
                  Text(_arabic,
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: inkColor(context))),
                const SizedBox(height: 6),
                Text(_name,
                    style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: accentColor(context))),
                if (_meaning.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(_meaning,
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: subColor(context))),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: GestureDetector(
              onTap: _increment,
              child: SizedBox(
                width: 230,
                height: 230,
                child: CustomPaint(
                  painter: RingPainter(progress,
                      accentColor(context).withValues(alpha: 0.16), gold),
                  child: Center(
                    child: Container(
                      width: 184,
                      height: 184,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [darkGreen, emerald],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: emerald.withValues(alpha: 0.35),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('$count',
                              style: const TextStyle(
                                  fontSize: 48,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          Text('Hadaf: $_target',
                              style:
                                  const TextStyle(fontSize: 13, color: gold)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Center(
            child: Text(
                'Maanta: $_todayTotal  •  Wadar guud: ${_storage.getTotalDhikrCount()}',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: inkColor(context))),
          ),
          const SectionTitle('Dooro Dhikr'),
          for (var index = 0; index < dhikrs.length; index++)
            optionCard('builtin_$index', dhikrs[index].name,
                dhikrs[index].arabic, dhikrs[index].target),
          for (final item in customItems)
            optionCard(
                'custom:${item.id}', item.name, item.arabic, item.target),
          if (_favoritesOnly &&
              favorites.isEmpty &&
              customItems
                  .every((item) => !_storage.isCustomDhikrFavorite(item.id)))
            Padding(
              padding: const EdgeInsets.all(24),
              child: Text('Weli dhikr aad calaamadisay ma jiro.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subColor(context))),
            ),
        ],
      ),
    );
  }
}
