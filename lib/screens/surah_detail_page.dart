import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:just_audio/just_audio.dart';
import 'package:share_plus/share_plus.dart';

import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import '../services/quran_audio_cache_service.dart';
import '../services/quran_media_service.dart';
import '../services/quran_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';
import '../utils/quran_audio_error.dart';
import '../widgets/common_widgets.dart';

class SurahDetailPage extends StatefulWidget {
  final SurahInfo surah;
  final int? initialAyahNumber;

  const SurahDetailPage({
    super.key,
    required this.surah,
    this.initialAyahNumber,
  });

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  static AudioPlayer? _activeQuranPlayer;

  late Future<List<AyahItem>> _future;
  late double _fontSize;
  late bool _showTranslation;
  late final ScrollController _scrollController;
  final AudioPlayer _player = AudioPlayer(useLazyPreparation: true);
  final List<StreamSubscription<dynamic>> _audioSubscriptions = [];
  Timer? _bufferingTimer;
  List<Uri> _audioUrls = [];
  List<AudioSource> _audioSources = [];
  final Set<int> _prefetchingIndexes = {};
  List<QuranAudioEdition> _reciters = const [
    QuranAudioEdition(
      identifier: 'ar.alafasy',
      arabicName: 'مشاري العفاسي',
      englishName: 'Alafasy',
    ),
  ];
  String _reciterId = 'ar.alafasy';
  Duration _audioPosition = Duration.zero;
  Duration _audioDuration = Duration.zero;
  int _audioIndex = 0;
  int _selectedAyah = 1;
  int _repeatMode = 0; // 0: off, 1: ayah, 2: surah
  double _speed = 1;
  bool _audioVisible = false;
  bool _playlistLoaded = false;
  bool _audioLoading = false;
  bool _isPlaying = false;
  bool _isPaused = false;
  int _playRequest = 0;
  String? _audioError;
  bool _initialScrollApplied = false;
  OverlayEntry? _ayahMenuEntry;
  bool _ayahMenuClosing = false;
  static const Color _ayahHighlight = Color(0x1F16845B);

  @override
  void initState() {
    super.initState();
    final previousPlayer = _activeQuranPlayer;
    _activeQuranPlayer = _player;
    if (previousPlayer != null && !identical(previousPlayer, _player)) {
      unawaited(previousPlayer.stop());
    }
    _fontSize = StorageService.instance.quranFontSize;
    _showTranslation = StorageService.instance.showQuranTranslation;
    _reciterId = StorageService.instance.quranAudioEdition;
    _selectedAyah = widget.initialAyahNumber ?? 1;
    _future = QuranService.instance.fetchSurah(widget.surah.number);
    _scrollController = ScrollController();
    _audioSubscriptions.add(_player.positionStream.listen((position) {
      if (mounted) setState(() => _audioPosition = position);
    }));
    _audioSubscriptions.add(_player.durationStream.listen((duration) {
      if (mounted && duration != null) {
        setState(() => _audioDuration = duration);
      }
    }));
    _audioSubscriptions.add(_player.playerStateStream.listen((state) {
      if (!mounted) return;
      setState(() {
        _isPlaying = state.playing;
        _isPaused =
            !state.playing && state.processingState == ProcessingState.ready;
        if (state.processingState == ProcessingState.completed) {
          _audioLoading = false;
          _maintainAudioCache(_audioIndex);
        }
      });
    }));
    _audioSubscriptions.add(_player.processingStateStream.listen((state) {
      if (!mounted) return;
      if (state == ProcessingState.buffering && _player.playing) {
        _bufferingTimer?.cancel();
        _bufferingTimer = Timer(const Duration(milliseconds: 300), () {
          if (mounted && _player.processingState == ProcessingState.buffering) {
            setState(() => _audioLoading = true);
          }
        });
      } else if (state == ProcessingState.ready ||
          state == ProcessingState.completed) {
        _bufferingTimer?.cancel();
        if (_audioLoading && _playlistLoaded) {
          setState(() => _audioLoading = false);
        }
      }
    }));
    _audioSubscriptions.add(_player.currentIndexStream.listen((index) {
      if (!mounted ||
          index == null ||
          index < 0 ||
          index >= _audioUrls.length) {
        return;
      }
      final ayahNumber = index + 1;
      setState(() {
        _audioIndex = index;
        _selectedAyah = ayahNumber;
      });
      _maintainAudioCache(index);
      _prefetchNextAyah(index);
      unawaited(StorageService.instance
          .setLastReadPosition(widget.surah.number, ayahNumber));
    }));
    _audioSubscriptions.add(_player.errorStream.listen((error) {
      if (!mounted) return;
      debugPrint('Quran audio player stream error: $error');
      setState(() {
        _audioLoading = false;
        _audioError = quranAudioErrorMessage(error);
      });
    }));
  }

  @override
  void dispose() {
    _removeAyahMenu();
    if (identical(_activeQuranPlayer, _player)) _activeQuranPlayer = null;
    _playRequest++;
    _bufferingTimer?.cancel();
    _scrollController.dispose();
    for (final subscription in _audioSubscriptions) {
      subscription.cancel();
    }
    unawaited(_player.dispose());
    super.dispose();
  }

  void _reload() {
    setState(() {
      _initialScrollApplied = false;
      _future = QuranService.instance.fetchSurah(widget.surah.number);
    });
  }

  Future<void> _saveBookmark({required int? ayahNumber}) async {
    final store = StorageService.instance;
    final matches = store
        .getQuranBookmarks()
        .where((bookmark) =>
            bookmark.surahNumber == widget.surah.number &&
            bookmark.ayahNumber == ayahNumber)
        .toList();
    final existing = matches.isEmpty ? null : matches.first;
    final controller = TextEditingController(text: existing?.note ?? '');
    final result = await showDialog<_BookmarkDialogResult>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(existing == null ? 'Kaydi meel' : 'Wax ka beddel'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(
            labelText: 'Qoraal kuu gaar ah (ikhtiyaari)',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(
              context,
              const _BookmarkDialogResult.remove(),
            ),
            child: const Text('Ka saar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Jooji'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              context,
              _BookmarkDialogResult.save(controller.text.trim()),
            ),
            child: const Text('Kaydi'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (!mounted || result == null) return;
    if (result.remove) {
      await store
          .removeQuranBookmark('${widget.surah.number}:${ayahNumber ?? 0}');
    } else {
      await store.saveQuranBookmark(QuranBookmark(
        surahNumber: widget.surah.number,
        ayahNumber: ayahNumber,
        note: result.note,
      ));
    }
    if (mounted) setState(() {});
  }

  Future<void> _loadAudio(int startIndex, int request) async {
    try {
      final urls = await QuranMediaService.instance
          .fetchSurahAudio(widget.surah.number, _reciterId);
      if (urls.length != widget.surah.ayahs) {
        throw const FormatException(
            'Tirada codadka aayaduhu ma dhammaystirna.');
      }
      if (!mounted || request != _playRequest) return;
      _audioUrls = urls;
      _audioIndex = startIndex.clamp(0, urls.length - 1);
      unawaited(_loadReciters());
      await _installPlaylist(_audioIndex, request);
    } catch (error) {
      debugPrint('Quran audio manifest failed: $error');
      if (mounted && request == _playRequest) {
        setState(() {
          _audioLoading = false;
          _audioError = quranAudioErrorMessage(error);
        });
      }
    }
  }

  Future<void> _loadReciters() async {
    try {
      final editions = await QuranMediaService.instance.fetchReciters();
      if (!mounted) return;
      setState(() {
        _reciters = editions;
        if (!editions.any((edition) => edition.identifier == _reciterId)) {
          _reciterId = editions.first.identifier;
        }
      });
    } catch (_) {
      // Keep the saved/default reciter available while offline.
    }
  }

  Future<void> _playAyah(int index) async {
    if (index < 0 || index >= widget.surah.ayahs) return;
    final request = ++_playRequest;
    _selectedAyah = index + 1;
    setState(() {
      _audioVisible = true;
      _audioLoading = true;
      _audioError = null;
      _isPaused = false;
    });
    await StorageService.instance
        .setLastReadPosition(widget.surah.number, _selectedAyah);
    if (_audioUrls.isEmpty) {
      await _loadAudio(index, request);
    } else if (!_playlistLoaded) {
      await _installPlaylist(index, request);
    } else {
      await _playLoadedIndex(index, request: request);
    }
  }

  Future<List<AudioSource>> _buildPlaylistSources() =>
      QuranAudioCacheService.instance.createPlaylistSources(
        _audioUrls,
      );

  void _prefetchNextAyah(int currentIndex) {
    if (_audioSources.isEmpty) return;
    final nextIndex = currentIndex + 1 < _audioSources.length
        ? currentIndex + 1
        : _repeatMode == 2
            ? 0
            : -1;
    if (nextIndex < 0 || !_prefetchingIndexes.add(nextIndex)) return;
    unawaited(QuranAudioCacheService.instance
        .prefetch(_audioSources[nextIndex])
        .whenComplete(() => _prefetchingIndexes.remove(nextIndex)));
  }

  void _maintainAudioCache(int currentIndex) {
    if (currentIndex < 0 || currentIndex >= _audioUrls.length) return;
    final protected = <Uri>{
      _audioUrls[currentIndex],
      if (currentIndex > 0) _audioUrls[currentIndex - 1],
      if (currentIndex + 1 < _audioUrls.length) _audioUrls[currentIndex + 1],
      if (_repeatMode == 2) _audioUrls.first,
    };
    unawaited(QuranAudioCacheService.instance
        .maintainCache(protectedUris: protected));
  }

  LoopMode get _loopMode => switch (_repeatMode) {
        1 => LoopMode.one,
        2 => LoopMode.all,
        _ => LoopMode.off,
      };

  Future<void> _installPlaylist(int index, int request) async {
    try {
      final sources = await _buildPlaylistSources();
      if (!mounted || request != _playRequest) return;
      await _player.setAudioSources(
        sources,
        initialIndex: index,
        initialPosition: Duration.zero,
      );
      if (!mounted || request != _playRequest) return;
      _audioSources = sources;
      await _player.setSpeed(_speed);
      await _player.setLoopMode(_loopMode);
      if (!mounted || request != _playRequest) return;
      _playlistLoaded = true;
      _activeQuranPlayer = _player;
      setState(() {
        _audioIndex = index;
        _selectedAyah = index + 1;
        _audioPosition = Duration.zero;
        _audioDuration = _player.duration ?? Duration.zero;
        _audioLoading = false;
        _audioError = null;
      });
      _prefetchNextAyah(index);
      _startPlayback(request);
    } catch (error) {
      debugPrint('Quran audio playlist setup failed: $error');
      if (mounted && request == _playRequest) {
        setState(() {
          _playlistLoaded = false;
          _audioLoading = false;
          _audioError = quranAudioErrorMessage(error);
        });
      }
    }
  }

  void _startPlayback(int request) {
    unawaited(_player.play().catchError((Object error) {
      debugPrint('Quran audio playback failed: $error');
      if (mounted && request == _playRequest) {
        setState(() {
          _audioLoading = false;
          _audioError = quranAudioErrorMessage(error);
        });
      }
    }));
  }

  Future<void> _playLoadedIndex(int index, {int? request}) async {
    if (_audioUrls.isEmpty || index < 0 || index >= _audioUrls.length) return;
    final playRequest = request ?? ++_playRequest;
    if (!_playlistLoaded) {
      await _installPlaylist(index, playRequest);
      return;
    }
    setState(() {
      _audioIndex = index;
      _selectedAyah = index + 1;
      _audioPosition = Duration.zero;
      _audioError = null;
      _audioLoading = true;
      _isPaused = false;
    });
    try {
      await _player.seek(Duration.zero, index: index);
      if (!mounted || playRequest != _playRequest) return;
      setState(() {
        _audioLoading = false;
        _audioDuration = _player.duration ?? Duration.zero;
      });
      if (!_player.playing) _startPlayback(playRequest);
    } catch (error) {
      debugPrint('Quran Ayah seek failed: $error');
      if (mounted && playRequest == _playRequest) {
        setState(() {
          _audioLoading = false;
          _audioError = 'Aayadda lama diyaarin karin. Isku day mar kale.';
        });
      }
    }
  }

  Future<void> _retryAudio() async {
    final request = ++_playRequest;
    setState(() {
      _audioError = null;
      _audioLoading = true;
    });
    if (_audioUrls.isEmpty) {
      await _loadAudio(_selectedAyah - 1, request);
    } else {
      if (_playlistLoaded) {
        await _player.stop();
        await _player.clearAudioSources();
        _playlistLoaded = false;
        _audioSources = [];
      }
      await _playLoadedIndex(_audioIndex, request: request);
    }
  }

  Future<void> _showAyahActions(
    Offset anchor,
    AyahItem ayah,
  ) async {
    _dismissAyahMenu();
    final screen = MediaQuery.sizeOf(context);
    final isFavorite = StorageService.instance
        .isQuranAyahFavorite(widget.surah.number, ayah.numberInSurah);
    setState(() => _selectedAyah = ayah.numberInSurah);
    unawaited(StorageService.instance
        .setLastReadPosition(widget.surah.number, ayah.numberInSurah));

    final width = (screen.width - 24).clamp(220.0, 320.0);
    const height = 4 * 52.0;
    final left = (anchor.dx - width / 2).clamp(12.0, screen.width - width - 12);
    final preferredTop = anchor.dy + 12;
    final top = (preferredTop + height <= screen.height - 12
            ? preferredTop
            : anchor.dy - height - 12)
        .clamp(12.0, screen.height - height - 12);
    final menuRect = Rect.fromLTWH(left, top, width, height);
    _ayahMenuClosing = false;

    _ayahMenuEntry = OverlayEntry(
      builder: (overlayContext) => Stack(
        children: [
          Positioned.fill(
            child: Listener(
              behavior: HitTestBehavior.translucent,
              onPointerDown: (event) {
                if (!menuRect.contains(event.position)) _dismissAyahMenu();
              },
              child: const SizedBox.expand(),
            ),
          ),
          Positioned.fromRect(
            rect: menuRect,
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0.88, end: 1),
              duration: const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              builder: (context, scale, child) => AnimatedOpacity(
                opacity: _ayahMenuClosing ? 0 : scale.clamp(0, 1),
                duration: const Duration(milliseconds: 120),
                child: AnimatedScale(
                  scale: _ayahMenuClosing ? 0.94 : scale,
                  duration: const Duration(milliseconds: 120),
                  child: child,
                ),
              ),
              child: Material(
                color: cardColor(context),
                elevation: 12,
                clipBehavior: Clip.antiAlias,
                borderRadius: BorderRadius.circular(18),
                child: Column(
                  children: [
                    _actionItem(Icons.headphones_rounded, 'Dhageyso aayaddan',
                        _AyahQuickAction.listen, ayah, anchor),
                    _actionItem(
                      isFavorite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      isFavorite
                          ? 'Ka saar kuwa la jecel yahay'
                          : 'Ku dar kuwa la jecel yahay',
                      _AyahQuickAction.favorite,
                      ayah,
                      anchor,
                    ),
                    _actionItem(Icons.share_rounded, 'Wadaag aayadda',
                        _AyahQuickAction.share, ayah, anchor),
                    _actionItem(
                        Icons.menu_book_rounded,
                        'Turjumaad iyo Tafsiir',
                        _AyahQuickAction.translation,
                        ayah,
                        anchor),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
    Overlay.of(context, rootOverlay: true).insert(_ayahMenuEntry!);
  }

  void _dismissAyahMenu() {
    final entry = _ayahMenuEntry;
    if (entry == null || _ayahMenuClosing) return;
    _ayahMenuClosing = true;
    entry.markNeedsBuild();
    unawaited(Future<void>.delayed(const Duration(milliseconds: 130), () {
      if (identical(_ayahMenuEntry, entry)) _removeAyahMenu();
    }));
  }

  void _removeAyahMenu() {
    final entry = _ayahMenuEntry;
    _ayahMenuEntry = null;
    _ayahMenuClosing = false;
    if (entry == null) return;
    entry.remove();
    entry.dispose();
  }

  Future<void> _runAyahAction(
    _AyahQuickAction action,
    AyahItem ayah,
    Offset anchor,
  ) async {
    switch (action) {
      case _AyahQuickAction.listen:
        await _playAyah(ayah.numberInSurah - 1);
      case _AyahQuickAction.favorite:
        await _toggleAyahFavorite(ayah);
      case _AyahQuickAction.share:
        await _shareAyah(ayah, anchor);
      case _AyahQuickAction.translation:
        await _showAyahTranslation(ayah);
    }
  }

  Widget _actionItem(
    IconData icon,
    String label,
    _AyahQuickAction action,
    AyahItem ayah,
    Offset anchor,
  ) =>
      InkWell(
        onTap: () {
          _dismissAyahMenu();
          unawaited(_runAyahAction(action, ayah, anchor));
        },
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Icon(icon, size: 20, color: accentColor(context)),
                const SizedBox(width: 12),
                Flexible(child: Text(label)),
              ],
            ),
          ),
        ),
      );

  Future<void> _toggleAyahFavorite(AyahItem ayah) async {
    final id = '${widget.surah.number}:${ayah.numberInSurah}';
    final store = StorageService.instance;
    if (store.isQuranAyahFavorite(widget.surah.number, ayah.numberInSurah)) {
      await store.removeQuranAyahFavorite(id);
    } else {
      await store.saveQuranAyahFavorite(QuranAyahFavorite(
        surahNumber: widget.surah.number,
        ayahNumber: ayah.numberInSurah,
        surahName: widget.surah.name,
        arabic: ayah.arabic,
      ));
    }
    if (mounted) {
      setState(() {});
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(
            store.isQuranAyahFavorite(widget.surah.number, ayah.numberInSurah)
                ? 'Aayadda waxaa lagu daray kuwa la jecel yahay'
                : 'Aayadda waa laga saaray kuwa la jecel yahay'),
        duration: const Duration(seconds: 1),
      ));
    }
  }

  Future<void> _shareAyah(
    AyahItem ayah,
    Offset anchor,
  ) async {
    final text =
        '${ayah.arabic}\n${widget.surah.name} • Aayadda ${ayah.numberInSurah}';
    await SharePlus.instance.share(ShareParams(
      title: '${widget.surah.name} ${ayah.numberInSurah}',
      text: text,
      sharePositionOrigin: Rect.fromCenter(
        center: anchor,
        width: 1,
        height: 1,
      ),
    ));
  }

  Future<void> _showAyahTranslation(AyahItem ayah) =>
      showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (context) => SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.surah.name} • Aayadda ${ayah.numberInSurah}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Text(ayah.arabic,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: _fontSize,
                        height: 1.8,
                        color: inkColor(context))),
                const SizedBox(height: 16),
                Text('Turjumaad Soomaali',
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: accentColor(context))),
                const SizedBox(height: 6),
                Text(ayah.somali,
                    style: TextStyle(color: inkColor(context), height: 1.55)),
                const SizedBox(height: 20),
                Text('Tafsiir lama hayo il la xaqiijiyey.',
                    style: TextStyle(color: subColor(context))),
              ],
            ),
          ),
        ),
      );

  Future<void> _selectReciter(String edition) async {
    if (edition == _reciterId) return;
    final request = ++_playRequest;
    await _player.stop();
    await _player.clearAudioSources();
    await StorageService.instance.setQuranAudioEdition(edition);
    if (!mounted || request != _playRequest) return;
    setState(() {
      _reciterId = edition;
      _audioUrls = [];
      _audioSources = [];
      _prefetchingIndexes.clear();
      _audioIndex = _selectedAyah - 1;
      _playlistLoaded = false;
      _audioLoading = true;
    });
    await _loadAudio(_audioIndex, request);
  }

  Future<void> _pauseAudio() async {
    await _player.pause();
  }

  Future<void> _resumeAudio() async {
    _startPlayback(_playRequest);
  }

  Future<void> _stopAudio() async {
    _playRequest++;
    await _player.pause();
    if (_playlistLoaded) await _player.seek(Duration.zero, index: _audioIndex);
    if (mounted) {
      setState(() {
        _audioLoading = false;
        _audioPosition = Duration.zero;
        _isPlaying = false;
        _isPaused = false;
      });
    }
  }

  Future<void> _previousAyah() async {
    if (_audioIndex > 0) await _playLoadedIndex(_audioIndex - 1);
  }

  Future<void> _nextAyah() async {
    if (_audioIndex + 1 < _audioUrls.length) {
      await _playLoadedIndex(_audioIndex + 1);
    }
  }

  Future<void> _changeSurah(int offset) async {
    final index = widget.surah.number - 1 + offset;
    if (index < 0 || index >= surahList.length) return;
    _playRequest++;
    await _player.stop();
    if (!mounted) return;
    final next = surahList[index];
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => SurahDetailPage(
          surah: next,
          initialAyahNumber: offset > 0 ? 1 : next.ayahs,
        ),
      ),
    );
  }

  void _scrollToInitialAyah(int ayahCount) {
    if (_initialScrollApplied || widget.initialAyahNumber == null) return;
    _initialScrollApplied = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients || !mounted) return;
      final selected = widget.initialAyahNumber!.clamp(1, ayahCount);
      final progress =
          selected / (ayahCount + (widget.surah.number == 9 ? 0 : 1));
      final position = _scrollController.position;
      _scrollController.jumpTo(position.maxScrollExtent * progress);
    });
  }

  Widget _audioBar() {
    final maxMs = _audioDuration.inMilliseconds;
    final currentMs = _audioPosition.inMilliseconds.clamp(0, maxMs);
    final selectedReciters =
        _reciters.where((reciter) => reciter.identifier == _reciterId).toList();
    final selectedReciter =
        selectedReciters.isEmpty ? null : selectedReciters.first;
    return SafeArea(
      top: false,
      child: Material(
        elevation: 8,
        color: cardColor(context),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_audioError != null)
                Row(
                  children: [
                    Expanded(
                      child: Text(_audioError!,
                          style: TextStyle(
                              color: Theme.of(context).colorScheme.error)),
                    ),
                    TextButton.icon(
                      onPressed: _audioLoading ? null : _retryAudio,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Mar kale'),
                    ),
                  ],
                ),
              Row(
                children: [
                  Expanded(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _reciterId,
                      underline: const SizedBox.shrink(),
                      items: [
                        for (final reciter in _reciters)
                          DropdownMenuItem(
                            value: reciter.identifier,
                            child: Text(reciter.englishName,
                                overflow: TextOverflow.ellipsis),
                          ),
                      ],
                      onChanged: (edition) {
                        if (edition != null) _selectReciter(edition);
                      },
                    ),
                  ),
                  PopupMenuButton<int>(
                    tooltip: 'Ku celi',
                    initialValue: _repeatMode,
                    onSelected: (mode) async {
                      setState(() => _repeatMode = mode);
                      await _player.setLoopMode(_loopMode);
                    },
                    itemBuilder: (_) => const [
                      PopupMenuItem(value: 0, child: Text('Ku celi: dami')),
                      PopupMenuItem(value: 1, child: Text('Ku celi aayadda')),
                      PopupMenuItem(value: 2, child: Text('Ku celi suuradda')),
                    ],
                    icon: Icon(
                      _repeatMode == 1
                          ? Icons.repeat_one_rounded
                          : Icons.repeat_rounded,
                      color: _repeatMode == 0 ? null : accentColor(context),
                    ),
                  ),
                  PopupMenuButton<double>(
                    tooltip: 'Xawaaraha codka',
                    onSelected: (speed) async {
                      setState(() => _speed = speed);
                      await _player.setSpeed(speed);
                    },
                    itemBuilder: (_) => [
                      for (final speed in [0.75, 1.0, 1.25, 1.5])
                        PopupMenuItem(
                          value: speed,
                          child: Text('${speed}x'),
                        ),
                    ],
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text('${_speed}x',
                          style: TextStyle(color: inkColor(context))),
                    ),
                  ),
                ],
              ),
              Slider(
                min: 0,
                max: maxMs > 0 ? maxMs.toDouble() : 1,
                value: maxMs > 0 ? currentMs.toDouble() : 0,
                onChanged: maxMs == 0
                    ? null
                    : (value) => _player.seek(
                          Duration(milliseconds: value.round()),
                        ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Aayadda ${_audioIndex + 1} / ${widget.surah.ayahs}',
                      style: TextStyle(color: subColor(context), fontSize: 12)),
                  Text(
                    '${selectedReciter?.englishName ?? _reciterId} • AlQuran Cloud',
                    style: TextStyle(color: subColor(context), fontSize: 11),
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Suuraddii hore',
                    onPressed:
                        widget.surah.number > 1 ? () => _changeSurah(-1) : null,
                    icon: const Icon(Icons.skip_previous_rounded),
                  ),
                  IconButton(
                    tooltip: 'Aayaddii hore',
                    onPressed:
                        _audioLoading || _audioUrls.isEmpty || _audioIndex == 0
                            ? null
                            : _previousAyah,
                    icon: const Icon(Icons.navigate_before_rounded),
                  ),
                  IconButton.filled(
                    tooltip: _isPlaying
                        ? 'Hakiso'
                        : _isPaused
                            ? 'Sii wad'
                            : 'Ciyaar',
                    onPressed: _audioLoading
                        ? null
                        : () async {
                            if (_audioUrls.isEmpty) {
                              await _playAyah(_selectedAyah - 1);
                            } else if (_isPlaying) {
                              await _pauseAudio();
                            } else if (_isPaused) {
                              await _resumeAudio();
                            } else {
                              await _playLoadedIndex(_audioIndex);
                            }
                          },
                    icon: _audioLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Icon(_isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded),
                  ),
                  IconButton(
                    tooltip: 'Jooji',
                    onPressed: _stopAudio,
                    icon: const Icon(Icons.stop_rounded),
                  ),
                  IconButton(
                    tooltip: 'Aayadda xigta',
                    onPressed: _audioLoading ||
                            _audioUrls.isEmpty ||
                            _audioIndex + 1 >= _audioUrls.length
                        ? null
                        : _nextAyah,
                    icon: const Icon(Icons.navigate_next_rounded),
                  ),
                  IconButton(
                    tooltip: 'Suuradda xigta',
                    onPressed: widget.surah.number < 114
                        ? () => _changeSurah(1)
                        : null,
                    icon: const Icon(Icons.skip_next_rounded),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isSurahBookmarked =
        StorageService.instance.hasQuranBookmark(widget.surah.number);
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.surah.name} (${widget.surah.arabicName})'),
        actions: [
          IconButton(
            tooltip: 'Kaydi suuraddan',
            icon: Icon(isSurahBookmarked
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded),
            onPressed: () => _saveBookmark(ayahNumber: null),
          ),
          IconButton(
            icon: Icon(_showTranslation
                ? Icons.translate_rounded
                : Icons.subtitles_off_rounded),
            tooltip: 'Turjumaadda Soomaaliga',
            onPressed: () {
              setState(() => _showTranslation = !_showTranslation);
              StorageService.instance.setShowQuranTranslation(_showTranslation);
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_fields_rounded),
            tooltip: 'Cabbirka qoraalka',
            onPressed: () {
              setState(() {
                _fontSize = _fontSize >= 34 ? 22 : _fontSize + 4;
              });
              StorageService.instance.setQuranFontSize(_fontSize);
            },
          ),
        ],
      ),
      bottomNavigationBar: _audioVisible ? _audioBar() : null,
      body: FutureBuilder<List<AyahItem>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.wifi_off_rounded,
                        size: 48, color: subColor(context)),
                    const SizedBox(height: 12),
                    Text(
                      'Suuradda lama soo dejin karin. Hubi internet-kaaga si markii koowaad loo kaydiyo.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: inkColor(context)),
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _reload,
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Isku day mar kale'),
                    ),
                  ],
                ),
              ),
            );
          }

          final ayahs = snapshot.data ?? [];
          _scrollToInitialAyah(ayahs.length);
          return NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (notification is ScrollEndNotification &&
                  _scrollController.hasClients &&
                  _scrollController.position.maxScrollExtent > 0) {
                final position = _scrollController.position;
                final progress = (position.pixels / position.maxScrollExtent)
                    .clamp(0.0, 1.0);
                final ayahNumber = (progress * (ayahs.length - 1)).round() + 1;
                if (ayahNumber != _selectedAyah) {
                  setState(() => _selectedAyah = ayahNumber);
                }
                unawaited(StorageService.instance
                    .setLastReadPosition(widget.surah.number, ayahNumber));
              }
              return false;
            },
            child: ListView.separated(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              itemCount: ayahs.length + (widget.surah.number != 9 ? 1 : 0),
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                if (widget.surah.number != 9 && index == 0) {
                  return AppCard(
                    child: Column(
                      children: [
                        const Text(
                          'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ',
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: emerald,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${widget.surah.revelationType} • ${widget.surah.ayahs} Aayadood',
                          style:
                              TextStyle(fontSize: 12, color: subColor(context)),
                        ),
                      ],
                    ),
                  );
                }

                final ayahIndex = index - (widget.surah.number != 9 ? 1 : 0);
                final ayah = ayahs[ayahIndex];
                final messenger = ScaffoldMessenger.of(context);
                final isBookmarked = StorageService.instance
                    .hasQuranBookmark(widget.surah.number, ayah.numberInSurah);
                final isSelected = _selectedAyah == ayah.numberInSurah;
                return GestureDetector(
                  onLongPressStart: (details) =>
                      _showAyahActions(details.globalPosition, ayah),
                  child: AppCard(
                    color: isSelected ? _ayahHighlight : null,
                    onTap: () async {
                      await StorageService.instance.setLastReadPosition(
                        widget.surah.number,
                        ayah.numberInSurah,
                      );
                      if (!mounted) return;
                      setState(() => _selectedAyah = ayah.numberInSurah);
                      Clipboard.setData(
                        ClipboardData(text: '${ayah.arabic}\n${ayah.somali}'),
                      );
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                              'Aayadda ${ayah.numberInSurah} waa la koobiyey'),
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: gold.withValues(alpha: 0.25),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                '${widget.surah.number}:${ayah.numberInSurah}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                  color: inkColor(context),
                                ),
                              ),
                            ),
                            const Spacer(),
                            if (isSelected)
                              Icon(Icons.menu_book_rounded,
                                  size: 18, color: accentColor(context)),
                            IconButton(
                              tooltip: 'Ciyaar aayadda',
                              visualDensity: VisualDensity.compact,
                              onPressed: () => _playAyah(ayahIndex),
                              icon:
                                  const Icon(Icons.play_circle_outline_rounded),
                            ),
                            IconButton(
                              tooltip: isBookmarked
                                  ? 'Wax ka beddel bookmark-ka'
                                  : 'Kaydi aayadda',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  _saveBookmark(ayahNumber: ayah.numberInSurah),
                              icon: Icon(isBookmarked
                                  ? Icons.bookmark_rounded
                                  : Icons.bookmark_border_rounded),
                            ),
                          ],
                        ),
                        Text(
                          ayah.arabic,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: _fontSize,
                            height: 1.9,
                            color: inkColor(context),
                          ),
                        ),
                        if (_showTranslation && ayah.somali.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          const Divider(height: 1),
                          const SizedBox(height: 10),
                          Text(
                            ayah.somali,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.5,
                              color: subColor(context),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }
}

class _BookmarkDialogResult {
  final String note;
  final bool remove;

  const _BookmarkDialogResult.save(this.note) : remove = false;
  const _BookmarkDialogResult.remove()
      : note = '',
        remove = true;
}

enum _AyahQuickAction { listen, favorite, share, translation }
