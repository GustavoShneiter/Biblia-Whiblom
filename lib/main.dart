import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'ui/app_theme.dart';
import 'ui/glass.dart';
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

  const HomePage({
    super.key,
    required this.user,
    required this.authService,
  });

  ThemeMode _parseThemeMode(String? value) {
    switch ((value ?? 'system').toLowerCase()) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  static void _open(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final settings = Hive.box('settings');

    return ValueListenableBuilder(
      valueListenable:
          settings.listenable(keys: [AppTheme.kThemeKey, 'themeMode']),
      builder: (context, box, _) {
        final mode = _parseThemeMode(settings.get('themeMode')?.toString());
        final themeKey =
            (settings.get(AppTheme.kThemeKey) ?? AppTheme.brownWhite)
                .toString();
        final systemDark = Theme.of(context).brightness == Brightness.dark;
        final isDark =
            mode == ThemeMode.dark || (mode == ThemeMode.system && systemDark);
        final primary = AppTheme.primaryForKey(themeKey);
        final background = isDark
            ? BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    primary.withValues(alpha: 0.26),
                    const Color(0xFF0B0F19),
                    primary.withValues(alpha: 0.16),
                  ],
                ),
              )
            : const BoxDecoration(color: Colors.white);
        final lightGlassGradient = [
          Colors.white.withValues(alpha: 0.78),
          primary.withValues(alpha: 0.16),
        ];

        return Scaffold(
          body: Container(
            decoration: background,
            child: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                children: [
                  _HomeHeader(
                    user: user,
                    isDark: isDark,
                    onToggleTheme: () => settings.put(
                      'themeMode',
                      isDark ? 'light' : 'dark',
                    ),
                    onSearch: () => _open(context, const SearchPage()),
                  ),
                  const SizedBox(height: 22),
                  const RepaintBoundary(child: DailyVerseCard()),
                  const SizedBox(height: 26),
                  Text(
                    'Continue sua jornada',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.4,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Tudo o que você precisa para estudar e registrar.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                  const SizedBox(height: 16),
                  GridView.count(
                    crossAxisCount: 2,
                    childAspectRatio: 1.12,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      _HomeGlassCard(
                        title: 'Bíblia',
                        subtitle: 'Continue sua leitura',
                        icon: Icons.menu_book_rounded,
                        primary: primary,
                        isDark: isDark,
                        lightGradient: lightGlassGradient,
                        onTap: () => _open(context, const BiblePage()),
                      ),
                      _HomeGlassCard(
                        title: 'Estudos',
                        subtitle: 'Caderno bíblico',
                        icon: Icons.auto_stories_rounded,
                        primary: primary,
                        isDark: isDark,
                        lightGradient: lightGlassGradient,
                        onTap: () => _open(context, const StudiesPage()),
                      ),
                      _HomeGlassCard(
                        title: 'Anotações',
                        subtitle: 'Suas reflexões',
                        icon: Icons.edit_note_rounded,
                        primary: primary,
                        isDark: isDark,
                        lightGradient: lightGlassGradient,
                        onTap: () => _open(context, const NotesPage()),
                      ),
                      _HomeGlassCard(
                        title: 'Favoritos',
                        subtitle: 'Versos especiais',
                        icon: Icons.star_rounded,
                        primary: primary,
                        isDark: isDark,
                        lightGradient: lightGlassGradient,
                        onTap: () => _open(context, const FavoritesPage()),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  _SecondaryAction(
                    icon: Icons.highlight_rounded,
                    title: 'Versículos marcados',
                    subtitle: 'Reveja os trechos que você destacou',
                    onTap: () => _open(context, const HighlightsPage()),
                  ),
                  const SizedBox(height: 26),
                  Text(
                    'Aguardando',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w900,
                        ),
                  ),
                  const SizedBox(height: 10),
                  const _ComingSoonAction(
                    icon: Icons.calendar_month_rounded,
                    title: 'Ano Bíblico',
                    subtitle: 'Plano anual de leitura • Em breve',
                  ),
                ],
              ),
            ),
          ),
          bottomNavigationBar: _HomeBottomBar(
            primary: primary,
            onHighlights: () => _open(context, const HighlightsPage()),
            onForces: () => _open(context, const ForcesPage()),
            onProfile: () => _open(
              context,
              ProfilePage(authService: authService),
            ),
            onSettings: () => _open(context, const SettingsPage()),
          ),
        );
      },
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final AppUser user;
  final bool isDark;
  final VoidCallback onToggleTheme;
  final VoidCallback onSearch;

  const _HomeHeader({
    required this.user,
    required this.isDark,
    required this.onToggleTheme,
    required this.onSearch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: cs.primaryContainer,
          backgroundImage:
              user.photoBytes == null ? null : MemoryImage(user.photoBytes!),
          child: user.photoBytes == null
              ? Text(
                  user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
                  style: TextStyle(
                    color: cs.onPrimaryContainer,
                    fontWeight: FontWeight.w900,
                  ),
                )
              : null,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Olá, ${user.name.split(' ').first}',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Que bom ter você por aqui.',
                style: theme.textTheme.bodyMedium?.copyWith(color: cs.outline),
              ),
            ],
          ),
        ),
        _HeaderButton(
          tooltip: 'Buscar',
          icon: Icons.search_rounded,
          onTap: onSearch,
        ),
        const SizedBox(width: 8),
        _HeaderButton(
          tooltip: isDark ? 'Usar modo claro' : 'Usar modo escuro',
          icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
          onTap: onToggleTheme,
        ),
      ],
    );
  }
}

class _HeaderButton extends StatelessWidget {
  final String tooltip;
  final IconData icon;
  final VoidCallback onTap;

  const _HeaderButton({
    required this.tooltip,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return IconButton.filledTonal(
      tooltip: tooltip,
      onPressed: onTap,
      icon: Icon(icon),
      style: IconButton.styleFrom(
        foregroundColor: cs.primary,
        backgroundColor: cs.primaryContainer.withValues(alpha: 0.55),
      ),
    );
  }
}

class _HomeGlassCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color primary;
  final bool isDark;
  final List<Color> lightGradient;
  final VoidCallback onTap;

  const _HomeGlassCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.primary,
    required this.isDark,
    required this.lightGradient,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return GlassCard(
      onTap: onTap,
      blurSigma: isDark ? 16 : 14,
      enableBackdropFilter: false,
      useGradient:
          !isDark, // dark = sem gradiente (frost), light = com gradiente (bolha)
      tintOpacity: isDark ? 0.10 : 0.0,
      gradientColors: isDark ? null : lightGradient,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: Colors.white.withValues(alpha: isDark ? 0.10 : 0.22),
              border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.14 : 0.22)),
            ),
            child: Icon(icon, color: cs.primary, size: 26),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(context)
                .textTheme
                .titleMedium
                ?.copyWith(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Theme.of(context).colorScheme.outline,
            ),
          ),
        ],
      ),
    );
  }
}

class _SecondaryAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _SecondaryAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Material(
      color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: cs.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: cs.onPrimaryContainer),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: cs.outline),
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: cs.outline),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoonAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _ComingSoonAction({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.32),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: cs.outlineVariant.withValues(alpha: 0.32),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: cs.outline),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(fontWeight: FontWeight.w800)),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 12, color: cs.outline),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Text(
              'AGUARDANDO',
              style: TextStyle(
                color: cs.outline,
                fontSize: 9,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HomeBottomBar extends StatelessWidget {
  final Color primary;
  final VoidCallback onHighlights;
  final VoidCallback onForces;
  final VoidCallback onProfile;
  final VoidCallback onSettings;

  const _HomeBottomBar({
    required this.primary,
    required this.onHighlights,
    required this.onForces,
    required this.onProfile,
    required this.onSettings,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cs = Theme.of(context).colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(20, 6, 20, 10),
      child: Container(
        height: 66,
        decoration: BoxDecoration(
          color: isDark
              ? cs.surfaceContainerHigh.withValues(alpha: 0.96)
              : Colors.white.withValues(alpha: 0.98),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: cs.outlineVariant.withValues(alpha: 0.35)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.28 : 0.1),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            _BottomBarItem(
              icon: Icons.home_rounded,
              label: 'Início',
              selected: true,
              primary: primary,
              onTap: () {},
            ),
            _BottomBarItem(
              icon: Icons.bookmark_rounded,
              label: 'Marcados',
              primary: primary,
              onTap: onHighlights,
            ),
            _BottomBarItem(
              icon: Icons.shield_rounded,
              label: 'Força do dia',
              primary: primary,
              onTap: onForces,
            ),
            _BottomBarItem(
              icon: Icons.person_rounded,
              label: 'Perfil',
              primary: primary,
              onTap: onProfile,
            ),
            _BottomBarItem(
              icon: Icons.tune_rounded,
              label: 'Ajustes',
              primary: primary,
              onTap: onSettings,
            ),
          ],
        ),
      ),
    );
  }
}

class _BottomBarItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final Color primary;
  final VoidCallback onTap;

  const _BottomBarItem({
    required this.icon,
    required this.label,
    required this.primary,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Tooltip(
      message: label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: Semantics(
          button: true,
          selected: selected,
          label: label,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: selected
                  ? primary.withValues(alpha: 0.16)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              icon,
              color: selected ? primary : cs.outline,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }
}
