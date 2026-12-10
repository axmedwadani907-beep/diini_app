import 'package:flutter/material.dart';

import 'screens/main_screen.dart';
import 'services/notification_service.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await StorageService.instance.init();
  themeNotifier.value =
      StorageService.instance.darkMode ? ThemeMode.dark : ThemeMode.light;
  hapticsNotifier.value = StorageService.instance.hapticsEnabled;

  await NotificationService.instance.init();
  await NotificationService.instance.rescheduleAllFromSettings();

  runApp(const JabraApp());
}

class JabraApp extends StatelessWidget {
  const JabraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, mode, _) {
        return MaterialApp(
          title: 'JABRA ISLAMIC APP',
          debugShowCheckedModeBanner: false,
          themeMode: mode,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          home: const MainScreen(),
        );
      },
    );
  }
}
