import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_scope.dart';
import 'data/friend.dart';
import 'data/lotfi.dart';
import 'models/student.dart';
import 'pages/home_page.dart';
import 'pages/portfolio_page.dart';
import 'services/storage_service.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

/// MyApp POSSÈDE les données des deux portfolios (setState, comme dans les
/// ateliers) et les partage à toutes les routes grâce à PortfolioScope.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final StorageService _storage = StorageService();
  final List<Student> _students = [];
  bool _loading = true;

  /// Données initiales : celles des deux CV.
  static List<Student> _seed() => [lotfiData(), friendData()];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    List<Student>? saved;
    try {
      saved = await _storage.loadStudents();
    } catch (_) {
      saved = null; // données illisibles : on repart des CV
    }
    if (!mounted) return;
    setState(() {
      _students
        ..clear()
        ..addAll(saved ?? _seed());
      _loading = false;
    });
  }

  /// Appelée par les pages après chaque modification.
  Future<void> _onSaved() async {
    setState(() {});
    await _storage.saveStudents(_students);
  }

  Future<void> _onReset(String slug) async {
    final fresh = slug == 'lotfi' ? lotfiData() : friendData();
    final index = _students.indexWhere((s) => s.slug == slug);
    if (index < 0) return;
    setState(() => _students[index] = fresh);
    await _storage.saveStudents(_students);
  }

  /// Routes de l'application :
  ///   /                    -> accueil (les deux cartes)
  ///   /portfolio/lotfi     -> portfolio de Lotfi
  ///   /portfolio/friend    -> portfolio du binôme (alias /portfolio/houcyne)
  /// Une route inconnue renvoie null (elle est alors ignorée ou redirigée).
  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';
    if (name == '/') return _fade(const HomePage(), settings);

    final match =
        RegExp(r'^/portfolio/(lotfi|friend|houcyne)/?$').firstMatch(name);
    if (match != null) {
      final slug = match.group(1) == 'lotfi' ? 'lotfi' : 'friend';
      return _fade(PortfolioPage(slug: slug), settings);
    }
    return null;
  }

  /// Transition entre pages : fondu + léger glissement vers le haut.
  PageRoute<dynamic> _fade(Widget page, RouteSettings settings) {
    return PageRouteBuilder(
      settings: settings,
      transitionDuration: const Duration(milliseconds: 650),
      reverseTransitionDuration: const Duration(milliseconds: 450),
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved =
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic);
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.02), end: Offset.zero)
                .animate(curved),
            child: child,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return PortfolioScope(
      students: _students,
      loading: _loading,
      onSaved: _onSaved,
      onReset: _onReset,
      child: MaterialApp(
        title: 'Our Portfolios',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.dark,
        locale: const Locale('fr'),
        supportedLocales: const [Locale('fr'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        initialRoute: '/',
        onGenerateRoute: _onGenerateRoute,
        onUnknownRoute: (settings) =>
            _fade(const HomePage(), const RouteSettings(name: '/')),
      ),
    );
  }
}
