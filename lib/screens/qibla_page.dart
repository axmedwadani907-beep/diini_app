import 'dart:async';

import 'package:flutter/material.dart';
import 'package:true_compass/true_compass.dart';

import '../services/prayer_service.dart';
import '../services/qibla_service.dart';
import '../theme/app_theme.dart';
import '../widgets/common_widgets.dart';

class QiblaPage extends StatefulWidget {
  const QiblaPage({super.key});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  late final TrueCompass _compass;
  late Future<CompassAvailability> _availability;
  StreamSubscription<bool>? _calibrationSubscription;
  StreamSubscription<CompassAccuracy>? _accuracySubscription;
  bool _needsCalibration = false;
  CompassAccuracy _accuracy = CompassAccuracy.unknown;

  @override
  void initState() {
    super.initState();
    final city = PrayerService.instance.getCurrentCity();
    _compass = TrueCompass(
      options: CompassOptions(
        location: CompassLocation(
          latitude: city.latitude,
          longitude: city.longitude,
        ),
      ),
    );
    _availability = _compass.checkAvailability().then((status) {
      if (status == CompassAvailability.available) _listenToCompass();
      return status;
    });
  }

  void _listenToCompass() {
    if (!mounted) return;
    _calibrationSubscription?.cancel();
    _accuracySubscription?.cancel();
    _calibrationSubscription = _compass.calibrationNeeded.listen((needed) {
      if (mounted) setState(() => _needsCalibration = needed);
    });
    _accuracySubscription = _compass.accuracyChanges.listen((accuracy) {
      if (mounted) setState(() => _accuracy = accuracy);
    });
  }

  Future<void> _requestCompassPermission() async {
    final status = await _compass.requestPermission();
    if (!mounted) return;
    setState(() => _availability = Future.value(status));
    if (status == CompassAvailability.available) _listenToCompass();
  }

  @override
  void dispose() {
    _calibrationSubscription?.cancel();
    _accuracySubscription?.cancel();
    unawaited(_compass.dispose());
    super.dispose();
  }

  String _direction(double angle) {
    const labels = [
      'Waqooyi',
      'Waqooyi-bari',
      'Bari',
      'Koonfur-bari',
      'Koonfur',
      'Koonfur-galbeed',
      'Galbeed',
      'Waqooyi-galbeed'
    ];
    return labels[((angle + 22.5) ~/ 45) % labels.length];
  }

  String get _accuracyMessage => switch (_accuracy) {
        CompassAccuracy.high => 'Saxnaanta dareemaha: wanaagsan.',
        CompassAccuracy.medium =>
          'Saxnaanta dareemaha: dhexdhexaad; u qaado jihada qiyaas.',
        CompassAccuracy.low =>
          'Saxnaanta dareemaha: hoose; hagaaji ka hor intaadan ku tiirsanaan.',
        CompassAccuracy.unreliable =>
          'Akhriska dareemaha laguma kalsoonaan karo hadda.',
        CompassAccuracy.unknown => 'Saxnaanta dareemaha lama sheegin qalabkan.',
      };

  @override
  Widget build(BuildContext context) {
    final city = PrayerService.instance.getCurrentCity();
    final bearing = QiblaService.bearingDegrees(city.latitude, city.longitude);
    final distance = QiblaService.distanceKm(city.latitude, city.longitude);

    return Scaffold(
      appBar: AppBar(title: const Text('Jihada Qiblada')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          AppCard(
            child: Column(
              children: [
                Text(
                  '${bearing.toStringAsFixed(1)}°',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: accentColor(context),
                  ),
                ),
                Text(
                  'Dhanka ${_direction(bearing)} marka laga cabbiro woqooyiga dhabta ah',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: subColor(context)),
                ),
                const SizedBox(height: 4),
                Text(
                  'Masaafad qiyaas ah: ${distance.toStringAsFixed(0)} km • ${city.name}',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 12, color: subColor(context)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          FutureBuilder<CompassAvailability>(
            future: _availability,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const SizedBox(
                  height: 280,
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (snapshot.data == CompassAvailability.permissionRequired) {
                return AppCard(
                  child: Column(
                    children: [
                      Icon(Icons.explore_rounded,
                          size: 42, color: accentColor(context)),
                      const SizedBox(height: 10),
                      Text(
                        'Oggolow dareemaha jihada si kombasku u shaqeeyo. Xagasha kore waxay weli ku salaysan tahay magaalada la doortay.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: inkColor(context)),
                      ),
                      const SizedBox(height: 8),
                      FilledButton.icon(
                        onPressed: _requestCompassPermission,
                        icon: const Icon(Icons.sensors_rounded),
                        label: const Text('Oggolow dareemaha'),
                      ),
                    ],
                  ),
                );
              }
              if (snapshot.data == CompassAvailability.permissionDenied) {
                return AppCard(
                  child: Text(
                    'Oggolaanshaha dareemaha waa la diiday. Ka beddel rukhsadda goobta ama browser-ka; xagasha kore weli waa la heli karaa.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: inkColor(context)),
                  ),
                );
              }
              if (snapshot.data != CompassAvailability.available) {
                return AppCard(
                  child: Column(
                    children: [
                      Icon(Icons.explore_off_rounded,
                          size: 42, color: subColor(context)),
                      const SizedBox(height: 10),
                      Text(
                        'Qalabkani ma hayo dareeme kompas oo la heli karo. Isticmaal xagasha Qiblada ee kore; jihadu waxay ku salaysan tahay magaalada la doortay.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: inkColor(context)),
                      ),
                    ],
                  ),
                );
              }
              return Column(
                children: [
                  CompassView.stream(
                    stream: _compass.headings,
                    size: 290,
                    trueNorth: true,
                    targetBearing: bearing,
                    semanticLabel: 'Kompas muujinaya jihada Qiblada',
                  ),
                  StreamBuilder<CompassHeading>(
                    stream: _compass.headings,
                    builder: (context, headingSnapshot) {
                      final heading = headingSnapshot.data?.trueHeading;
                      return Text(
                        heading == null
                            ? 'Sug cabbirka dareemaha...'
                            : 'Jihada taleefanka: ${heading.toStringAsFixed(0)}° • ${_direction(heading)}',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: subColor(context)),
                      );
                    },
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _accuracyMessage,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: _accuracy.needsCalibration
                          ? Theme.of(context).colorScheme.error
                          : subColor(context),
                    ),
                  ),
                  if (_needsCalibration || _accuracy.needsCalibration) ...[
                    const SizedBox(height: 10),
                    AppCard(
                      child: Row(
                        children: [
                          Icon(Icons.screen_rotation_alt_rounded,
                              color: accentColor(context)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Dareemaha hagaaji: taleefanka u rux qaab siddeed jeer ah.',
                              style: TextStyle(color: inkColor(context)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              );
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Akhriska kompas-ku wuu qaldami karaa meel bir ama birlab u dhow. Qabso taleefanka si siman, kana fogee waxyaabaha birlabta leh.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: subColor(context)),
          ),
        ],
      ),
    );
  }
}
