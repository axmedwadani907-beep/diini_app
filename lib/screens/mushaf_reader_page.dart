import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../services/mushaf_page_service.dart';
import '../services/storage_service.dart';
import '../theme/app_theme.dart';

class MushafReaderPage extends StatefulWidget {
  final int initialPage;
  final MushafPageService? pageService;

  const MushafReaderPage({
    super.key,
    this.initialPage = 1,
    this.pageService,
  });

  @override
  State<MushafReaderPage> createState() => _MushafReaderPageState();
}

class _MushafReaderPageState extends State<MushafReaderPage> {
  static const _paper = Color(0xFFFBF9F2);
  late final MushafPageService _service;
  late final PageController _pageController;
  late final Future<List<MushafPageInfo>> _metadata;
  late int _page;
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _service = widget.pageService ?? MushafPageService.instance;
    _page = widget.initialPage.clamp(1, MushafPageService.pageCount).toInt();
    _pageController = PageController(initialPage: _page - 1);
    _metadata = _service.loadMetadata();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) {
    final next = index + 1;
    setState(() {
      _page = next;
      _zoomed = false;
    });
    unawaited(StorageService.instance.setLastMushafPage(next));
  }

  void _goToPage(int page) {
    final target = page.clamp(1, MushafPageService.pageCount).toInt();
    if ((target - _page).abs() > 3) {
      _pageController.jumpToPage(target - 1);
      return;
    }
    _pageController.animateToPage(
      target - 1,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeInOut,
    );
  }

  Future<void> _jumpToPage() async {
    final controller = TextEditingController(text: '$_page');
    final result = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('U bood bogga'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Bogga (1–604)',
            border: OutlineInputBorder(),
          ),
          onSubmitted: (value) {
            final page = int.tryParse(value);
            if (page != null && page >= 1 && page <= 604) {
              Navigator.pop(context, page);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Ka noqo'),
          ),
          FilledButton(
            onPressed: () {
              final page = int.tryParse(controller.text);
              if (page != null && page >= 1 && page <= 604) {
                Navigator.pop(context, page);
              }
            },
            child: const Text('Fur bogga'),
          ),
        ],
      ),
    );
    controller.dispose();
    if (result != null) _goToPage(result);
  }

  Future<void> _showDownloadManager() => showModalBottomSheet<void>(
        context: context,
        showDragHandle: true,
        isScrollControlled: true,
        builder: (context) => _MushafDownloadSheet(service: _service),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _paper,
      appBar: AppBar(
        title: const Text(
          'Mushafka Madiina',
          maxLines: 1,
          style: TextStyle(fontSize: 18),
        ),
        actions: [
          IconButton(
            tooltip: 'Soo dejiso bogagga offline',
            onPressed: _showDownloadManager,
            icon: const Icon(Icons.cloud_download_outlined),
          ),
          IconButton(
            tooltip: 'U bood bogga',
            onPressed: _jumpToPage,
            icon: const Icon(Icons.find_in_page_outlined),
          ),
          PopupMenuButton<void>(
            tooltip: 'Xogta Mushafka',
            icon: const Icon(Icons.info_outline_rounded),
            onSelected: (_) => showAboutDialog(
              context: context,
              applicationName: 'Mushafka Madiina',
              applicationVersion: 'Madinah V4 • Ḥafṣ',
              children: const [
                Text(
                  'Sawirradu waa bogagga Mushafka Madiina ee aan wax laga beddelin. '
                  'Xogta bogagga, juzka iyo xizbiga waxaa laga soo qaatay AlQuran Cloud. '
                  'Ilaha iyo shatiyada: Quran Images (MIT), asal ahaan KFGQPC Mushaf V4.',
                ),
              ],
            ),
            itemBuilder: (_) => const [
              PopupMenuItem<void>(value: null, child: Text('Isha iyo shatiga')),
            ],
          ),
        ],
      ),
      body: FutureBuilder<List<MushafPageInfo>>(
        future: _metadata,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
                child: Text('Xogta Mushafka lama akhrin karin.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final info = snapshot.data![_page - 1];
          return Column(
            children: [
              _MushafMetadataBar(info: info),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: MushafPageService.pageCount,
                  physics: _zoomed
                      ? const NeverScrollableScrollPhysics()
                      : const PageScrollPhysics(),
                  onPageChanged: _onPageChanged,
                  itemBuilder: (context, index) => _MushafPageCanvas(
                    key: ValueKey('mushaf_page_${index + 1}'),
                    page: index + 1,
                    service: _service,
                    onZoomChanged: (zoomed) {
                      if (_zoomed != zoomed && mounted) {
                        setState(() => _zoomed = zoomed);
                      }
                    },
                  ),
                ),
              ),
              _MushafPageControls(
                page: _page,
                onPrevious: _page > 1 ? () => _goToPage(_page - 1) : null,
                onNext: _page < MushafPageService.pageCount
                    ? () => _goToPage(_page + 1)
                    : null,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MushafMetadataBar extends StatelessWidget {
  final MushafPageInfo info;

  const _MushafMetadataBar({required this.info});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF4F0E4),
        border: Border.all(color: emerald.withValues(alpha: 0.46)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(
            info.surahName,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: accentColor(context),
              fontSize: 16,
            ),
          ),
          Text(
            info.arabicName,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              fontSize: 20,
              color: accentColor(context),
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            runSpacing: 4,
            children: [
              _MetadataChip(label: 'Juz', value: '${info.juz}'),
              _MetadataChip(label: 'Hizb', value: '${info.hizb}'),
              _MetadataChip(label: 'Bog', value: '${info.page}/604'),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  final String label;
  final String value;

  const _MetadataChip({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: emerald.withValues(alpha: 0.28)),
        ),
        child: Text(
          '$label $value',
          style: TextStyle(
            color: accentColor(context),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _MushafPageCanvas extends StatefulWidget {
  final int page;
  final MushafPageService service;
  final ValueChanged<bool> onZoomChanged;

  const _MushafPageCanvas({
    super.key,
    required this.page,
    required this.service,
    required this.onZoomChanged,
  });

  @override
  State<_MushafPageCanvas> createState() => _MushafPageCanvasState();
}

class _MushafPageCanvasState extends State<_MushafPageCanvas> {
  late Future<File> _pageFile;
  final TransformationController _transform = TransformationController();
  bool _zoomed = false;

  @override
  void initState() {
    super.initState();
    _pageFile = widget.service.loadPage(widget.page);
  }

  @override
  void didUpdateWidget(covariant _MushafPageCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page != widget.page || oldWidget.service != widget.service) {
      _transform.value = Matrix4.identity();
      _setZoomed(false);
      _pageFile = widget.service.loadPage(widget.page);
    }
  }

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _setZoomed(bool value) {
    if (_zoomed == value) return;
    _zoomed = value;
    widget.onZoomChanged(value);
  }

  void _doubleTapZoom() {
    if (_zoomed) {
      _transform.value = Matrix4.identity();
      _setZoomed(false);
    } else {
      _transform.value = Matrix4.identity()..scaleByDouble(2, 2, 1, 1);
      _setZoomed(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      return FutureBuilder<File>(
        future: _pageFile,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_rounded, size: 40),
                    const SizedBox(height: 10),
                    const Text(
                      'Boggan weli qalabkan kuma kaydsana, internet-kana lama heli karo.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => setState(() =>
                          _pageFile = widget.service.loadPage(widget.page)),
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Mar kale isku day'),
                    ),
                  ],
                ),
              ),
            );
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return GestureDetector(
            onDoubleTap: _doubleTapZoom,
            child: InteractiveViewer(
              transformationController: _transform,
              minScale: 1,
              maxScale: 4,
              panEnabled: _zoomed,
              scaleEnabled: true,
              clipBehavior: Clip.hardEdge,
              onInteractionUpdate: (_) =>
                  _setZoomed(_transform.value.getMaxScaleOnAxis() > 1.02),
              onInteractionEnd: (_) =>
                  _setZoomed(_transform.value.getMaxScaleOnAxis() > 1.02),
              child: SizedBox(
                width: constraints.maxWidth,
                height: constraints.maxHeight,
                child: Center(
                  child: Image.file(
                    snapshot.data!,
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                    semanticLabel: 'Bogga ${widget.page} ee Mushafka Madiina',
                  ),
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

class _MushafPageControls extends StatelessWidget {
  final int page;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  const _MushafPageControls({
    required this.page,
    required this.onPrevious,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        margin: const EdgeInsets.fromLTRB(18, 4, 18, 8),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xFFF4F0E4),
          border: Border.all(color: emerald.withValues(alpha: 0.42)),
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x12000000), blurRadius: 8, offset: Offset(0, 3)),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            IconButton(
              tooltip: 'Bogga hore',
              onPressed: onPrevious,
              icon: const Icon(Icons.chevron_left_rounded),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 7),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: emerald.withValues(alpha: 0.5)),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.auto_awesome,
                      size: 14, color: accentColor(context)),
                  const SizedBox(width: 8),
                  Text(
                    '$page / 604',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: accentColor(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.auto_awesome,
                      size: 14, color: accentColor(context)),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Bogga xiga',
              onPressed: onNext,
              icon: const Icon(Icons.chevron_right_rounded),
            ),
          ],
        ),
      ),
    );
  }
}

class _MushafDownloadSheet extends StatefulWidget {
  final MushafPageService service;

  const _MushafDownloadSheet({required this.service});

  @override
  State<_MushafDownloadSheet> createState() => _MushafDownloadSheetState();
}

class _MushafDownloadSheetState extends State<_MushafDownloadSheet> {
  MushafPageService get service => widget.service;

  @override
  void initState() {
    super.initState();
    unawaited(service.refreshCacheProgress());
  }

  void _startOrResume() {
    if (service.progress.status == MushafDownloadStatus.paused) {
      service.resumeDownload();
    } else {
      unawaited(service.downloadAll().catchError((Object _) {}));
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(22, 6, 22, 28),
        child: ListenableBuilder(
          listenable: service,
          builder: (context, _) {
            final progress = service.progress;
            final running = progress.status == MushafDownloadStatus.running;
            final paused = progress.status == MushafDownloadStatus.paused;
            final completed = progress.status == MushafDownloadStatus.completed;
            return Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Kaydi Mushafka offline',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Bogagga waxaa lagu kaydinayaa qalabkaaga. Marka la dhammeeyo, '
                  'Mushafka waad akhrin kartaa internet la’aan. Qiyaastii 32 MB.',
                ),
                const SizedBox(height: 18),
                LinearProgressIndicator(
                  value: completed ? 1 : progress.fraction,
                  minHeight: 7,
                  borderRadius: BorderRadius.circular(8),
                ),
                const SizedBox(height: 8),
                Text(
                  '${progress.downloaded} / 604 bog ayaa la kaydiyey',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subColor(context)),
                ),
                if (progress.currentPage > 0 && running)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      'Bogga ${progress.currentPage} ayaa la soo dejinayaa…',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: subColor(context), fontSize: 12),
                    ),
                  ),
                if (paused)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text('Soo dejintu waa la hakiyey.',
                        textAlign: TextAlign.center),
                  ),
                if (progress.error != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      'Bogga ${progress.failedPage ?? progress.currentPage} lama soo dejin. Hubi internet-ka oo sii wad.',
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: running ? service.pauseDownload : _startOrResume,
                  icon: Icon(
                      running ? Icons.pause_rounded : Icons.download_rounded),
                  label: Text(
                    running
                        ? 'Haki soo dejinta'
                        : paused
                            ? 'Sii wad'
                            : completed
                                ? 'Dhammaatay'
                                : progress.error != null
                                    ? 'Sii wad soo dejinta'
                                    : 'Soo dejiso 604 bog',
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
