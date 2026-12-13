import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:integration_test/integration_test.dart';
import 'package:biblia_app/main.dart';
import 'package:biblia_app/ui/app_theme.dart';
import 'package:biblia_app/ui/reader_page.dart';
import 'package:biblia_app/ui/settings_page.dart';
import 'package:biblia_app/ui/search_page.dart';
import 'package:biblia_app/data/bible_loader.dart';
import 'package:biblia_app/features/auth/services/auth_service.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Android: theme navigation and persistence', (tester) async {
    final temp = await Directory.systemTemp.createTemp('biblia_android_qa_');
    Hive.init(temp.path);
    for (final name in [
      'settings',
      'notes',
      'favorites',
      'highlights',
      'auth',
      'studies',
      'daily_forces'
    ]) {
      await Hive.openBox(name);
    }
    final auth = AuthService(Hive.box('auth'));
    await auth.register(
        name: 'Gustavo', email: 'qa@example.test', password: 'teste123');
    final data = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');
    await binding.convertFlutterSurfaceToImage();
    for (final opt in AppTheme.themeOptions()) {
      final key = opt['key']!;
      await Hive.box('settings').put('themeKey', key);
      for (final page in <Widget>[
        HomePage(user: auth.currentUser!, authService: auth),
        ReaderPage(data: data, book: 'JO', chapter: 3),
        const SearchPage(),
        const SettingsPage(),
      ]) {
        await tester.pumpWidget(MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.lightFromKey(key),
            home: page));
        await tester.pump(const Duration(milliseconds: 900));
        expect(tester.takeException(), isNull);
        if (page is HomePage) {
          final shot = await binding.takeScreenshot('home-$key');
          await File('${temp.path}/home-$key.png').writeAsBytes(shot);
        }
        if (page is SearchPage) {
          await tester.enterText(find.byType(TextField), 'pastor');
          await tester.testTextInput.receiveAction(TextInputAction.search);
          await tester.pump(const Duration(milliseconds: 600));
          expect(find.byType(ListTile), findsWidgets);
        }
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 200));
      }
    }
    await Hive.box('settings').close();
    final reopened = await Hive.openBox('settings');
    expect(reopened.get('themeKey'), AppTheme.reading);
    debugPrint('ANDROID_QA_PATH=${temp.path}');
    await Hive.close();
  });
}
