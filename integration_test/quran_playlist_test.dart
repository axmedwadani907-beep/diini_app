import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:just_audio/just_audio.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late Directory fixtureDirectory;

  setUp(() async {
    fixtureDirectory =
        await Directory.systemTemp.createTemp('quran-playlist-test-');
  });

  tearDown(() async {
    if (await fixtureDirectory.exists()) {
      await fixtureDirectory.delete(recursive: true);
    }
  });

  Future<File> createTone(String name, Duration duration) async {
    const sampleRate = 16000;
    const channels = 1;
    const bitsPerSample = 16;
    final sampleCount = sampleRate * duration.inMilliseconds ~/ 1000;
    final dataSize = sampleCount * channels * bitsPerSample ~/ 8;
    final bytes = ByteData(44 + dataSize);
    void writeText(int offset, String value) {
      for (var i = 0; i < value.length; i++) {
        bytes.setUint8(offset + i, value.codeUnitAt(i));
      }
    }

    writeText(0, 'RIFF');
    bytes.setUint32(4, 36 + dataSize, Endian.little);
    writeText(8, 'WAVE');
    writeText(12, 'fmt ');
    bytes.setUint32(16, 16, Endian.little);
    bytes.setUint16(20, 1, Endian.little);
    bytes.setUint16(22, channels, Endian.little);
    bytes.setUint32(24, sampleRate, Endian.little);
    bytes.setUint32(
        28, sampleRate * channels * bitsPerSample ~/ 8, Endian.little);
    bytes.setUint16(32, channels * bitsPerSample ~/ 8, Endian.little);
    bytes.setUint16(34, bitsPerSample, Endian.little);
    writeText(36, 'data');
    bytes.setUint32(40, dataSize, Endian.little);
    for (var i = 0; i < sampleCount; i++) {
      final sample = (1200 * (i % 80 < 40 ? 1 : -1)).toInt();
      bytes.setInt16(44 + i * 2, sample, Endian.little);
    }
    final file = File('${fixtureDirectory.path}/$name.wav');
    await file.writeAsBytes(bytes.buffer.asUint8List());
    return file;
  }

  testWidgets('Android advances through five Ayah playlist items', (_) async {
    final files = [
      for (var index = 0; index < 5; index++)
        await createTone('ayah_$index', const Duration(seconds: 2)),
    ];
    final player = AudioPlayer(useLazyPreparation: true);
    addTearDown(player.dispose);
    var playbackStarted = false;
    var playbackStoppedBeforeLastItem = false;
    var reachedLastItem = false;
    var bufferingAfterStart = false;
    final stateSubscription = player.playerStateStream.listen((state) {
      if (state.playing) playbackStarted = true;
      if (playbackStarted && !reachedLastItem && !state.playing) {
        playbackStoppedBeforeLastItem = true;
      }
      if (playbackStarted &&
          !reachedLastItem &&
          state.processingState == ProcessingState.buffering) {
        bufferingAfterStart = true;
      }
    });
    addTearDown(stateSubscription.cancel);

    await player.setAudioSources([
      for (final file in files) AudioSource.file(file.path),
    ]);
    final lastAyahStarted = player.currentIndexStream
        .firstWhere((index) => index == 4)
        .timeout(const Duration(seconds: 30));
    unawaited(player.play());
    await lastAyahStarted;
    reachedLastItem = true;

    expect(player.currentIndex, 4);
    expect(player.playing, isTrue);
    expect(playbackStoppedBeforeLastItem, isFalse);
    expect(bufferingAfterStart, isFalse);
  });

  testWidgets('Pause and Resume preserve the current position', (_) async {
    final file = await createTone('pause_resume', const Duration(seconds: 5));
    final player = AudioPlayer(useLazyPreparation: true);
    addTearDown(player.dispose);
    await player.setAudioSource(AudioSource.file(file.path));
    unawaited(player.play());
    await player.playerStateStream
        .firstWhere((state) => state.playing)
        .timeout(const Duration(seconds: 10));
    await player.positionStream
        .firstWhere((position) => position > const Duration(milliseconds: 700))
        .timeout(const Duration(seconds: 10));

    await player.pause();
    final pausedAt = player.position;
    await Future<void>.delayed(const Duration(milliseconds: 600));
    expect(player.position, pausedAt);

    final resumedPosition = player.positionStream
        .firstWhere((position) =>
            position > pausedAt + const Duration(milliseconds: 150))
        .timeout(const Duration(seconds: 10));
    unawaited(player.play());
    await resumedPosition;
    expect(player.playing, isTrue);
  });
}
