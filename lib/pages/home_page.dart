import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../components/home/hero.dart';
import '../components/home/home_header.dart';
import '../components/home/home_sections.dart';
import '../components/home/profile_selection.dart';
import '../models/student.dart';
import '../theme/app_theme.dart';
import '../widgets/backgrounds.dart';

/// Route "/" : la page d'accueil unique qui présente les deux portfolios.
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scroll = ScrollController();
  final _cardsKey = GlobalKey();
  final _aboutKey = GlobalKey();
  final _contactKey = GlobalKey();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  /// Défilement doux jusqu'à une section de la page.
  void _scrollTo(GlobalKey key) {
    final ctx = key.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeInOutCubic,
      alignment: 0.05,
    );
  }

  void _toTop() {
    _scroll.animateTo(0,
        duration: const Duration(milliseconds: 800), curve: Curves.easeInOutCubic);
  }

  /// Ouvre /portfolio/lotfi ou /portfolio/friend.
  void _open(Student student) {
    Navigator.pushNamed(context, '/portfolio/${student.slug}');
  }

  @override
  Widget build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    final wide = MediaQuery.sizeOf(context).width >= 720;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          // Le décor reste fixe pendant que le contenu défile (effet de profondeur).
          const Positioned.fill(child: CinematicBackground()),
          if (scope.loading)
            const Center(child: CircularProgressIndicator())
          else
            SingleChildScrollView(
              controller: _scroll,
              child: Column(
                children: [
                  HomeHeader(
                    onHome: _toTop,
                    onAbout: () => _scrollTo(_aboutKey),
                    onContact: () => _scrollTo(_contactKey),
                    onExplore: () => _scrollTo(_cardsKey),
                  ),
                  SizedBox(height: wide ? 56 : 28),
                  const HomeHero(),
                  SizedBox(height: wide ? 64 : 40),
                  Padding(
                    key: _cardsKey,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: ProfileSelection(students: scope.students, onOpen: _open),
                  ),
                  const SizedBox(height: 56),
                  ScrollHint(onTap: () => _scrollTo(_aboutKey)),
                  const SizedBox(height: 24),
                  Container(key: _aboutKey, child: HomeAbout(students: scope.students)),
                  Container(
                    key: _contactKey,
                    child: HomeContact(students: scope.students, onOpen: _open),
                  ),
                  HomeFooter(students: scope.students),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
