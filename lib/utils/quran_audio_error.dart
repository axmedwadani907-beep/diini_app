import 'dart:async';
import 'dart:io';

import 'package:just_audio/just_audio.dart';

String quranAudioErrorMessage(Object error) {
  if (error is SocketException) {
    final detail = error.message.toLowerCase();
    if (detail.contains('failed host lookup') ||
        detail.contains('unknown host') ||
        detail.contains('no address associated')) {
      return 'Magaca adeegaha codka lama heli karo. Hubi internet-ka ama isku day mar kale.';
    }
    if (detail.contains('network is unreachable') ||
        detail.contains('no route to host') ||
        detail.contains('network is down')) {
      return 'Xiriirka internet-ka lama heli karo.';
    }
    return 'Adeegaha codka lama gaari karo. Hubi xiriirka ama isku day mar kale.';
  }
  if (error is TimeoutException) {
    return 'Codka jawaab kama helin waqtigii loo qabtay. Mar kale isku day.';
  }
  final status = RegExp(r'\b(403|404|5\d\d)\b').firstMatch('$error');
  final statusCode = status == null ? null : int.tryParse(status.group(1)!);
  if (statusCode == 403) return 'Adeegaha codku wuu diiday codsigan (403).';
  if (statusCode == 404) return 'Faylka codka aayaddan lama helin (404).';
  if (statusCode != null && statusCode >= 500) {
    return 'Adeegaha codku hadda ma shaqaynayo ($statusCode). Mar kale isku day.';
  }
  if (error is FormatException) {
    return 'Cinwaanka ama xogta codka lama aqoonsan. Cusboonaysii suuradda oo isku day.';
  }
  if (error is PlayerException) {
    final detail = error.message?.toLowerCase() ?? '';
    if (detail.contains('format') || detail.contains('decoder')) {
      return 'Qaabka faylka codkan lama taageero.';
    }
    return 'Faylka codka lama ciyaari karin. Mar kale isku day.';
  }
  return 'Codka lama heli karin. Mar kale isku day.';
}
