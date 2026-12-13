import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:biblia_app/main.dart';
import 'package:biblia_app/ui/app_theme.dart';
import 'package:biblia_app/ui/theme_art.dart';
import 'package:biblia_app/ui/settings_page.dart';
import 'package:biblia_app/ui/bible_page.dart';
import 'package:biblia_app/ui/reader_page.dart';
import 'package:biblia_app/ui/search_page.dart';
import 'package:biblia_app/ui/notes_page.dart';
import 'package:biblia_app/ui/favorites_page.dart';
import 'package:biblia_app/ui/highlights_page.dart';
import 'package:biblia_app/data/bible_loader.dart';
import 'package:biblia_app/features/auth/services/auth_service.dart';
import 'package:biblia_app/features/auth/screens/profile_page.dart';
import 'package:biblia_app/features/auth/screens/auth_page.dart';
import 'package:biblia_app/features/studies/screens/studies_page.dart';
import 'package:biblia_app/features/studies/screens/study_detail_page.dart';
import 'package:biblia_app/features/studies/models/study.dart';
import 'package:biblia_app/features/studies/services/studies_storage_service.dart';
import 'package:biblia_app/features/studies/widgets/study_form_sheet.dart';
import 'package:biblia_app/features/studies/widgets/add_to_study_sheet.dart';
import 'package:biblia_app/features/forces/screens/forces_page.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory temp;
  late AuthService auth;
  setUpAll(() async {
    for (final option in AppTheme.themeOptions()) {
      await ThemeArt.preload(option['key']!);
    }
    temp = await Directory.systemTemp.createTemp('biblia_theme_test_');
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
    auth = AuthService(Hive.box('auth'));
    await StudiesStorageService(Hive.box('studies')).saveStudy(Study(
        id: 'qa-study',
        title: 'Estudo de João',
        description: 'Reflexões',
        colorValue: 0xFF355F49,
        iconCodePoint: Icons.menu_book.codePoint,
        createdAt: DateTime(2026),
        updatedAt: DateTime(2026)));
    final now = DateTime.now();
    await Hive.box('settings').putAll({
      'daily_day_key': '${now.year}-${now.month}-${now.day}',
      'daily_verse_index': 4,
      'daily_photo_index': 0
    });
    final icons = File(
        'C:/develop/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (await icons.exists()) {
      await (FontLoader('MaterialIcons')
            ..addFont(
                Future.value(ByteData.sublistView(await icons.readAsBytes()))))
          .load();
    }
    await auth.register(
        name: 'Gustavo', email: 'qa@example.test', password: 'teste123');
    final font = File('C:/Windows/Fonts/segoeui.ttf');
    if (await font.exists()) {
      final loader = FontLoader('Roboto')
        ..addFont(Future.value(ByteData.sublistView(await font.readAsBytes())));
      await loader.load();
    }
  });

  test('legacy migration preserves user settings and persisted selection',
      () async {
    final box = Hive.box('settings');
    await box.putAll({
      'themeKey': 'premium_gold',
      'fontSize': 21,
      'lastBook': 'jo',
      'lastChapter': 3,
      'themeMode': 'dark'
    });
    await Hive.box('notes').put('jo|3|16', 'Minha reflexão');
    await Hive.box('favorites').put('jo|3|16', true);
    await AppTheme.migrate(box);
    expect(box.get('themeKey'), AppTheme.illustrated);
    expect(box.get('fontSize'), 21);
    expect(Hive.box('notes').get('jo|3|16'), 'Minha reflexão');
    expect(Hive.box('favorites').get('jo|3|16'), true);
    await box.put('themeKey', AppTheme.garden);
    await box.close();
    final reopened = await Hive.openBox('settings');
    await AppTheme.migrate(reopened);
    expect(reopened.get('themeKey'), AppTheme.garden);
    await reopened.putAll({'fontSize': 17, 'themeMode': 'light'});
  });

  for (final option in AppTheme.themeOptions()) {
    final key = option['key']!;
    testWidgets('all routes $key light and dark', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      debugPrint('QA: loading Bible');
      final data = await tester
          .runAsync(() => BibleLoader.loadFromAssets('assets/biblia/nvi.json'));
      debugPrint('QA: Bible loaded');
      final pages = <String, Widget>{
        'home': HomePage(user: auth.currentUser!, authService: auth),
        'bible': const BiblePage(),
        'reader': ReaderPage(data: data!, book: 'JO', chapter: 3),
        'search': const SearchPage(),
        'notes': const NotesPage(),
        'favorites': const FavoritesPage(),
        'highlights': const HighlightsPage(),
        'studies': const StudiesPage(),
        'study-detail': const StudyDetailPage(studyId: 'qa-study'),
        'study-form': Scaffold(body: StudyFormSheet(onSubmit: (_) async {})),
        'add-to-study': const Scaffold(
            body: AddToStudySheet(book: 'JO', chapter: 3, verse: 16)),
        'forces': const ForcesPage(),
        'profile': ProfilePage(authService: auth),
        'settings': const SettingsPage(),
        'auth': AuthPage(authService: auth),
      };
      for (final dark in [false, true]) {
        for (final entry in pages.entries) {
          debugPrint('QA: $key ${entry.key} dark=$dark');
          await tester.pumpWidget(MaterialApp(
              debugShowCheckedModeBanner: false,
              theme:
                  dark ? AppTheme.darkFromKey(key) : AppTheme.lightFromKey(key),
              home: entry.value));
          await tester.pump(const Duration(milliseconds: 400));
          await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 150)));
          await tester.pump(const Duration(milliseconds: 400));
          expect(tester.takeException(), isNull,
              reason: '$key / ${entry.key} / dark=$dark');
          if (const bool.fromEnvironment('GENERATE_THEME_PREVIEWS') &&
              !dark &&
              ['home', 'reader', 'settings'].contains(entry.key)) {
            await expectLater(find.byType(MaterialApp),
                matchesGoldenFile('../output/qa/$key-${entry.key}.png'));
          }
          if (entry.key == 'search') {
            await tester.enterText(find.byType(TextField), 'pastor');
            await tester.testTextInput.receiveAction(TextInputAction.search);
            await tester.pumpAndSettle();
            expect(find.byType(ListTile), findsWidgets);
          }
          if (entry.key == 'reader') {
            final firstVerse = data.versesOf('JO', 3)[1]!;
            final previous = Hive.box('favorites').get('JO|3|1') == true;
            await tester.longPress(find.text(firstVerse));
            await tester.pumpAndSettle();
            expect(find.text('Marca-texto'), findsOneWidget);
            await tester.tap(find.text('Favorito'));
            await tester.pumpAndSettle();
            expect(Hive.box('favorites').get('JO|3|1'), !previous);
            await tester.longPress(find.text(firstVerse));
            await tester.pumpAndSettle();
            await tester.tap(find.text('Nota'));
            await tester.pumpAndSettle();
            await tester.enterText(find.byType(TextField), 'Reflexão de teste');
            await tester.tap(find.text('Salvar'));
            await tester.pumpAndSettle();
            expect(Hive.box('notes').get('JO|3|1'), 'Reflexão de teste');
          }
          await tester.pumpWidget(const SizedBox());
          await tester.pumpAndSettle();
        }
      }
    });
  }

  testWidgets('themes remain usable at 320px with large text', (tester) async {
    final oldHandler = FlutterError.onError;
    FlutterError.onError = (details) {
      debugPrint(details.toString());
      oldHandler?.call(details);
    };
    addTearDown(() => FlutterError.onError = oldHandler);
    tester.view.physicalSize = const Size(320, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final option in AppTheme.themeOptions()) {
      for (final page in <Widget>[
        HomePage(user: auth.currentUser!, authService: auth),
        const SettingsPage()
      ]) {
        await tester.pumpWidget(MaterialApp(
            theme: AppTheme.lightFromKey(option['key']!),
            builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(textScaler: const TextScaler.linear(2)),
                child: child!),
            home: page));
        await tester.pump(const Duration(milliseconds: 400));
        expect(tester.takeException(), isNull,
            reason: '${option['key']} ${page.runtimeType}');
        await tester.pumpWidget(const SizedBox());
      }
    }
  });
}
