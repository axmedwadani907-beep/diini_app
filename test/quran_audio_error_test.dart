import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:just_audio/just_audio.dart';
import 'package:jabra_islamic_app/utils/quran_audio_error.dart';

void main() {
  test('audio failures explain server, timeout, URL and format categories', () {
    expect(quranAudioErrorMessage(Exception('HTTP request failed (404)')),
        contains('404'));
    expect(quranAudioErrorMessage(Exception('HTTP request failed (503)')),
        contains('503'));
    expect(quranAudioErrorMessage(TimeoutException('network timeout')),
        contains('waqtigii'));
    expect(quranAudioErrorMessage(const FormatException('invalid URL')),
        contains('Cinwaanka'));
    expect(
        quranAudioErrorMessage(PlayerException(1, 'decoder format error', 2)),
        contains('lama taageero'));
    expect(
        quranAudioErrorMessage(const SocketException('Network is unreachable')),
        contains('internet-ka'));
  });
}
