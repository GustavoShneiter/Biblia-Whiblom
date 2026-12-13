import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ui/app_theme.dart';
import 'ui/theme_art.dart';
import 'data/bible_loader.dart';
import 'data/book_names.dart';
import 'ui/reader_page.dart';
import 'ui/daily_verse_card.dart';

import 'ui/bible_page.dart';
import 'ui/highlights_page.dart';
import 'ui/favorites_page.dart';
import 'ui/notes_page.dart';
import 'ui/search_page.dart';
import 'ui/settings_page.dart';
import 'features/forces/screens/forces_page.dart';
import 'features/forces/services/forces_storage_service.dart';
import 'features/auth/screens/auth_page.dart';
import 'features/auth/screens/profile_page.dart';
import 'features/auth/services/auth_service.dart';
import 'features/auth/services/firebase_auth_service.dart';
import 'features/studies/screens/studies_page.dart';
import 'features/studies/services/studies_storage_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  await Hive.initFlutter();
  await Hive.openBox('highlights');
  await Hive.openBox('notes');
  await Hive.openBox('favorites');
  await Hive.openBox('settings');
  await AppTheme.migrate(Hive.box('settings'));
  await Hive.openBox(AuthService.boxName);
  await Hive.openBox(ForcesStorageService.boxName);
  await Hive.openBox(StudiesStorageService.boxName);

  runApp(const BibliaApp());
}

class BibliaApp extends StatelessWidget {
  const BibliaApp({super.key});

  ThemeMode _parseThemeMode(String? v) {
    switch ((v ?? 'system').toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  @override
  Widget build(BuildContext context) {
    final settings = Hive.box('settings');

    return ValueListenableBuilder(
      valueListenable:
          settings.listenable(keys: [AppTheme.kThemeKey, 'themeMode']),
      builder: (context, box, _) {
        final themeKey =
            (settings.get(AppTheme.kThemeKey) ?? AppTheme.brownWhite)
                .toString();
        final themeMode =
            _parseThemeMode(settings.get('themeMode')?.toString());

        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Bíblia',
          theme: AppTheme.lightFromKey(themeKey),
          darkTheme: AppTheme.darkFromKey(themeKey),
          themeMode: themeMode,
          home: const _AuthGate(),
        );
      },
    );
  }
}

class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  late final FirebaseAuthService _authService;

  @override
  void initState() {
    super.initState();
    _authService = FirebaseAuthService(Hive.box(AuthService.boxName));
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppUser?>(
      stream: _authService.userChanges,
      initialData: _authService.currentUser,
      builder: (context, snapshot) {
        final user = snapshot.data;
        if (user == null) return AuthPage(authService: _authService);
        return HomePage(user: user, authService: _authService);
      },
    );
  }
}

class HomePage extends StatelessWidget {
  final AppUser user;
  final AppAuthService authService;
  const HomePage({super.key, required this.user, required this.authService});
  void _open(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  Future<void> _resume(BuildContext context) async {
    final settings = Hive.box('settings');
    final data = await BibleLoader.loadFromAssets('assets/biblia/nvi.json');
    final book = settings.get('lastBook')?.toString();
    if (!context.mounted) return;
    if (book == null || !data.bookNames.contains(book)) {
      _open(context, const BiblePage());
      return;
    }
    _open(
        context,
        ReaderPage(
            data: data,
            book: book,
            chapter: (settings.get('lastChapter') ?? 1) as int));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final key = AppTheme.keyOf(context);
    final settings = Hive.box('settings');
    return ValueListenableBuilder(
        valueListenable: settings.listenable(),
        builder: (context, box, _) {
          final lastBook = settings.get('lastBook')?.toString();
          final reading = lastBook == null
              ? 'Bíblia'
              : '${bookNamesPt[lastBook] ?? lastBook} ${settings.get('lastChapter') ?? 1}';
          return Scaffold(
              body: SafeArea(
                  child: ListView(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
                      children: [
                    Row(children: [
                      Expanded(
                          child: Text('Olá, ${user.name.split(' ').first}',
                              style: theme.textTheme.headlineLarge
                                  ?.copyWith(fontWeight: FontWeight.w800))),
                      IconButton.filledTonal(
                          tooltip: 'Meu perfil',
                          onPressed: () => _open(
                              context, ProfilePage(authService: authService)),
                          icon: Text(user.name.isEmpty
                              ? '?'
                              : user.name[0].toUpperCase()))
                    ]),
                    const SizedBox(height: 18),
                    InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () => _open(context, const SearchPage()),
                        child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                                color:
                                    theme.colorScheme.surfaceContainerHighest,
                                borderRadius: BorderRadius.circular(16)),
                            child: const Row(children: [
                              Icon(Icons.search),
                              SizedBox(width: 12),
                              Expanded(
                                  child: Text('Buscar na Bíblia',
                                      style: TextStyle(
                                          fontSize: 17,
                                          fontWeight: FontWeight.w600)))
                            ]))),
                    const SizedBox(height: 18),
                    if (key == AppTheme.reading) ...[
                      Text('Continue sua leitura',
                          style: theme.textTheme.titleLarge),
                      const SizedBox(height: 12),
                      Card(
                          clipBehavior: Clip.antiAlias,
                          child: InkWell(
                              onTap: () => _resume(context),
                              child: Row(children: [
                                Expanded(
                                    child: Padding(
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(reading,
                                                  style: theme
                                                      .textTheme.headlineMedium
                                                      ?.copyWith(
                                                          fontWeight:
                                                              FontWeight.w800)),
                                              const SizedBox(height: 12),
                                              const Wrap(
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: [
                                                    Text('Continuar'),
                                                    SizedBox(width: 8),
                                                    Icon(Icons.arrow_forward)
                                                  ]),
                                            ]))),
                                const Expanded(
                                    child: SizedBox(
                                        height: 155,
                                        child: ThemeArt(subject: 'reading'))),
                              ]))),
                      const SizedBox(height: 20),
                    ],
                    const DailyVerseCard(),
                    const SizedBox(height: 24),
                    Text('Continue de onde parou',
                        style: theme.textTheme.titleLarge),
                    const SizedBox(height: 14),
                    if (key == AppTheme.classic || key == AppTheme.reading)
                      Column(children: [
                        if (key != AppTheme.reading)
                          _entry(context, key, reading, 'Continuar leitura',
                              'reading', () => _resume(context)),
                        _entry(context, key, 'Caderno bíblico', 'Meus estudos',
                            'study', () => _open(context, const StudiesPage()),
                            secondary: true),
                      ])
                    else
                      Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                                child: _entry(
                                    context,
                                    key,
                                    reading,
                                    'Continuar leitura',
                                    'reading',
                                    () => _resume(context))),
                            const SizedBox(width: 12),
                            Expanded(
                                child: _entry(
                                    context,
                                    key,
                                    'Caderno bíblico',
                                    'Meus estudos',
                                    'study',
                                    () => _open(context, const StudiesPage()),
                                    secondary: true))
                          ]),
                    const SizedBox(height: 24),
                    Text('Seu espaço', style: theme.textTheme.titleLarge),
                    const SizedBox(height: 10),
                    _row(context, 'Anotações', Icons.edit_note,
                        const NotesPage()),
                    _row(context, 'Versículos marcados', Icons.bookmark_outline,
                        const HighlightsPage()),
                    _row(context, 'Força do dia', Icons.shield_outlined,
                        const ForcesPage()),
                    const SizedBox(height: 12),
                  ])),
              bottomNavigationBar: NavigationBar(
                  selectedIndex: 0,
                  onDestinationSelected: (index) {
                    final pages = <Widget>[
                      const BiblePage(),
                      const StudiesPage(),
                      const FavoritesPage(),
                      const SettingsPage()
                    ];
                    if (index > 0) _open(context, pages[index - 1]);
                  },
                  destinations: const [
                    NavigationDestination(
                        icon: Icon(Icons.home_outlined),
                        selectedIcon: Icon(Icons.home),
                        label: 'Início'),
                    NavigationDestination(
                        icon: Icon(Icons.menu_book_outlined), label: 'Bíblia'),
                    NavigationDestination(
                        icon: Icon(Icons.auto_stories_outlined),
                        label: 'Estudos'),
                    NavigationDestination(
                        icon: Icon(Icons.bookmark_outline), label: 'Salvos'),
                    NavigationDestination(
                        icon: Icon(Icons.tune), label: 'Ajustes'),
                  ]));
        });
  }

  Widget _row(BuildContext context, String title, IconData icon, Widget page) =>
      ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 5),
          leading: Icon(icon),
          title:
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          trailing: const Icon(Icons.chevron_right),
          onTap: () => _open(context, page));
  Widget _entry(BuildContext context, String key, String title, String subtitle,
      String subject, VoidCallback onTap,
      {bool secondary = false}) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    if (key == AppTheme.classic || key == AppTheme.reading) {
      return ListTile(
          contentPadding: const EdgeInsets.symmetric(vertical: 10),
          leading: key == AppTheme.classic
              ? SizedBox(
                  width: 76,
                  height: 64,
                  child: ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: ThemeArt(subject: subject)))
              : const Icon(Icons.auto_stories_outlined),
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          subtitle: Text(subtitle),
          trailing: const Icon(Icons.chevron_right),
          onTap: onTap);
    }
    return Card(
        color: dark
            ? null
            : Color.lerp(AppTheme.panel(key, secondary: secondary),
                AppTheme.backgroundForKey(key, Brightness.light), .65),
        child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: onTap,
            child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                          height: 104,
                          decoration: BoxDecoration(
                              color: AppTheme.panel(key, secondary: secondary),
                              borderRadius: BorderRadius.circular(13)),
                          child: Center(child: ThemeArt(subject: subject))),
                      const SizedBox(height: 16),
                      Text(title,
                          style: Theme.of(context).textTheme.titleMedium),
                      const SizedBox(height: 6),
                      Text(subtitle,
                          style: TextStyle(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant)),
                      const SizedBox(height: 8),
                    ]))));
  }
}
