import 'package:balatha_game/game/sound_service.dart';
import 'package:balatha_game/game/storage_service.dart';
import 'package:balatha_game/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('Splash screen shows Ahmed Ashraf logo and transitions to home', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final storage = StorageService();
    await storage.load();
    final sound = SoundService(soundEnabled: false, hapticsEnabled: false);

    await tester.pumpWidget(BalathaApp(storage: storage, sound: sound));
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('أحمد أشرف'), findsOneWidget);
    expect(find.text('AHMED ASHRAF'), findsOneWidget);

    // Wait for automatic transition to HomeScreen
    await tester.pump(const Duration(milliseconds: 2400));
    await tester.pump(const Duration(milliseconds: 700));

    expect(find.text('بَلَطْها!'), findsWidgets);
    expect(find.text('ابدأ اللعب'), findsOneWidget);
    expect(find.text('الثيمات'), findsOneWidget);
    expect(find.text('المهمات'), findsOneWidget);
  });
}
