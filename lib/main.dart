import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'game/sound_service.dart';
import 'game/storage_service.dart';
import 'screens/splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]);
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: Color(0xFF0C1620),
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );

  final storage = StorageService();
  await storage.load();

  final sound = SoundService(
    soundEnabled: storage.soundEnabled,
    hapticsEnabled: storage.hapticsEnabled,
  );

  runApp(BalathaApp(storage: storage, sound: sound));
}

class BalathaApp extends StatelessWidget {
  const BalathaApp({
    super.key,
    required this.storage,
    required this.sound,
  });

  final StorageService storage;
  final SoundService sound;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'بَلَطْها! - أحمد أشرف',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Cairo',
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0C1620),
        useMaterial3: true,
      ),
      builder: (context, child) {
        return Directionality(
          textDirection: TextDirection.rtl,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: SplashScreen(storage: storage, sound: sound),
    );
  }
}
