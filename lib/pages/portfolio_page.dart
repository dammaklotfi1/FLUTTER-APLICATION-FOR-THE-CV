import 'package:flutter/material.dart';

import '../app_scope.dart';
import '../components/portfolio/content_sections.dart';
import '../components/portfolio/github_section.dart';
import '../components/portfolio/hero_section.dart';
import '../components/portfolio/projects_section.dart';
import '../components/portfolio/section_props.dart';
import '../components/portfolio/sidebar.dart';
import '../components/portfolio/skills_section.dart';
import '../components/portfolio/top_bar.dart';
import '../data/labels.dart';
import '../models/student.dart';
import '../theme/app_theme.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/luxe.dart';
import 'edit_profile_page.dart';

/// Routes /portfolio/lotfi et /portfolio/friend : le portfolio d'un étudiant.
/// Ordinateur : barre latérale fixe à gauche + contenu à droite.
/// Téléphone : la barre latérale passe dans un tiroir (Drawer).
class PortfolioPage extends StatefulWidget {
  final String slug;

  const PortfolioPage({super.key, required this.slug});

  @override
  State<PortfolioPage> createState() => _PortfolioPageState();
}

class _PortfolioPageState extends State<PortfolioPage> {
  static const _sectionCount = 9;
  static const _topBarHeight = 72.0;

  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _scroll = ScrollController();
  final _keys = List.generate(_sectionCount, (_) => GlobalKey());
  bool _editing = false; // mode édition (CRUD) activé ou non
  int _active = 0; // section actuellement visible

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_updateActive);
  }

  @override
  void dispose() {
    _scroll.removeListener(_updateActive);
    _scroll.dispose();
    super.dispose();
  }

  /// Indicateur du menu : la dernière section dont le haut est passé
  /// sous la barre du haut est la section "active".
  void _updateActive() {
    int index = 0;
    if (_scroll.hasClients &&
        _scroll.position.pixels >= _scroll.position.maxScrollExtent - 4) {
      index = _sectionCount - 1;
    } else {
      for (int i = _sectionCount - 1; i >= 0; i--) {
        final box = _keys[i].currentContext?.findRenderObject() as RenderBox?;
        if (box == null || !box.attached) continue;
        if (box.localToGlobal(Offset.zero).dy <= _topBarHeight + 160) {
          index = i;
          break;
        }
      }
    }
    if (index != _active) setState(() => _active = index);
  }

  /// Défilement doux jusqu'à une section.
  void _goTo(int index) {
    final ctx = _keys[index].currentContext;
    if (ctx == null) return;
    setState(() => _active = index);
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 850),
      curve: Curves.easeInOutCubic,
    );
  }

  /// « Back to Home » : retour à la route "/".
  void _home() {
    Navigator.pushNamedAndRemoveUntil(context, '/', (route) => false);
  }

  Future<void> _editProfile(Student student, PortfolioScope scope) async {
    // Navigator.push renvoie la valeur passée à Navigator.pop(context, valeur).
    final saved = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => EditProfilePage(student: student)),
    );
    if (saved != true) return;
    await scope.onSaved();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(student.isFrench ? 'Profil enregistré' : 'Profile saved')));
  }

  Future<void> _reset(Student student, PortfolioScope scope) async {
    final fr = student.isFrench;
    final ok = await showConfirmDialog(
      context,
      title: fr ? 'Restaurer les données du CV ?' : 'Restore the CV data?',
      message: fr
          ? 'Toutes les modifications de ce portfolio seront remplacées par les informations du CV.'
          : 'All changes to this portfolio will be replaced by the CV information.',
      confirmLabel: fr ? 'Restaurer' : 'Restore',
    );
    if (!ok) return;
    await scope.onReset(student.slug);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(fr ? 'Données du CV restaurées' : 'CV data restored')));
  }

  @override
  Widget build(BuildContext context) {
    final scope = PortfolioScope.of(context);
    if (scope.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final student = scope.bySlug(widget.slug);
    if (student == null) {
      return Scaffold(
        body: Center(child: LuxeButton(label: 'Back to Home', onPressed: _home)),
      );
    }

    final t = Labels(student.isFrench);
    final width = MediaQuery.sizeOf(context).width;
    final compact = width < 1024;
    final p = SectionProps(
      student: student,
      t: t,
      editing: _editing,
      compact: compact,
      onSaved: scope.onSaved,
    );

    final navItems = [
      SectionNavItem(Icons.person_outline_rounded, t.profile),
      SectionNavItem(Icons.school_outlined, t.education),
      SectionNavItem(Icons.info_outline_rounded, t.aboutShort),
      SectionNavItem(Icons.work_outline_rounded, t.experienceShort),
      SectionNavItem(Icons.code_rounded, t.projectsShort),
      SectionNavItem(Icons.settings_outlined, t.skillsShort),
      SectionNavItem(Icons.language_rounded, t.languagesShort),
      SectionNavItem(Icons.hub_outlined, t.github),
      SectionNavItem(Icons.mail_outline_rounded, t.contact),
    ];

    // Les sections, dans le même ordre que le menu.
    final sections = <Widget>[
      HeroSection(p: p, onEditProfile: () => _editProfile(student, scope)),
      EducationSection(p: p),
      AboutSection(p: p),
      ExperienceSection(p: p),
      ProjectsSection(p: p),
      SkillsSection(p: p),
      LanguagesSection(p: p),
      GitHubSection(key: ValueKey('github_${student.slug}'), p: p),
      ContactSection(p: p),
    ];

    final pad = compact ? 14.0 : 28.0;
    final content = SingleChildScrollView(
      controller: _scroll,
      padding: EdgeInsets.fromLTRB(pad, pad, pad, 32),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100),
          child: Column(
            children: [
              for (int i = 0; i < sections.length; i++)
                Padding(
                  key: _keys[i],
                  padding: const EdgeInsets.only(bottom: 18),
                  child: Reveal(child: sections[i]),
                ),
              _Footer(student: student, t: t),
            ],
          ),
        ),
      ),
    );

    Widget sidebar({required bool inDrawer}) => PortfolioSidebar(
          p: p,
          items: navItems,
          activeIndex: _active,
          onSelect: (i) {
            if (inDrawer) Navigator.pop(context); // fermer le tiroir
            _goTo(i);
          },
          onEditProfile: () {
            if (inDrawer) Navigator.pop(context);
            _editProfile(student, scope);
          },
          onReset: () {
            if (inDrawer) Navigator.pop(context);
            _reset(student, scope);
          },
        );

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.background,
      drawer: compact
          ? Drawer(width: 320, child: SafeArea(child: sidebar(inDrawer: true)))
          : null,
      body: Stack(
        children: [
          const Positioned.fill(child: _Backdrop()),
          SafeArea(
            child: Column(
              children: [
                PortfolioTopBar(
                  t: t,
                  compact: compact,
                  editing: _editing,
                  onHome: _home,
                  onToggleEdit: () => setState(() => _editing = !_editing),
                  onOpenMenu: () => _scaffoldKey.currentState?.openDrawer(),
                  links: [(t.aboutShort, 2), (t.projectsShort, 4), (t.skillsShort, 5), (t.contact, 8)],
                  onLink: _goTo,
                ),
                if (_editing)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    color: AppColors.gold.withValues(alpha: 0.10),
                    child: Text(
                      t.fr
                          ? 'Mode édition : ajoutez, modifiez ou supprimez des éléments. Tout est enregistré automatiquement.'
                          : 'Edit mode: add, edit or delete items. Everything is saved automatically.',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: AppColors.gold, fontSize: 13),
                    ),
                  ),
                Expanded(
                  child: compact
                      ? content
                      : Row(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(width: 300, child: sidebar(inDrawer: false)),
                            Expanded(child: content),
                          ],
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Fond discret du portfolio : deux halos très doux.
class _Backdrop extends StatelessWidget {
  const _Backdrop();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment(-0.9, -0.8),
          radius: 1.2,
          colors: [Color(0x1A8755E8), Color(0x00090A10)],
        ),
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: Alignment(1, 1),
            radius: 1.1,
            colors: [Color(0x14D6B77A), Color(0x00090A10)],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final Student student;
  final Labels t;

  const _Footer({required this.student, required this.t});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        spacing: 20,
        runSpacing: 8,
        children: [
          Text('© 2026 ${student.displayName}. ${t.fr ? 'Tous droits réservés.' : 'All rights reserved.'}',
              style: AppText.small.copyWith(fontSize: 12)),
          Text(t.fr ? 'Réalisé avec Flutter et passion' : 'Made with Flutter and passion',
              style: AppText.small.copyWith(fontSize: 12)),
        ],
      ),
    );
  }
}
