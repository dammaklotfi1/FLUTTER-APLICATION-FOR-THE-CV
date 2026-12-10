import 'package:flutter/widgets.dart';

import 'models/student.dart';

/// Rend les données (les 2 portfolios) accessibles à toutes les pages,
/// quelle que soit la route (/, /portfolio/lotfi, /portfolio/friend).
///
/// C'est le même principe que Theme.of(context) : un InheritedWidget placé
/// AU-DESSUS de MaterialApp. Quand MyApp appelle setState(), toutes les
/// pages qui utilisent PortfolioScope.of(context) se reconstruisent.
class PortfolioScope extends InheritedWidget {
  final List<Student> students;
  final bool loading;

  /// À appeler après chaque modification : reconstruit + sauvegarde.
  final Future<void> Function() onSaved;

  /// Remet le portfolio d'un étudiant aux données de son CV.
  final Future<void> Function(String slug) onReset;

  const PortfolioScope({
    super.key,
    required this.students,
    required this.loading,
    required this.onSaved,
    required this.onReset,
    required super.child,
  });

  static PortfolioScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<PortfolioScope>();
    assert(scope != null, 'PortfolioScope introuvable');
    return scope!;
  }

  Student? bySlug(String slug) {
    for (final s in students) {
      if (s.slug == slug) return s;
    }
    return null;
  }

  // Les objets Student sont modifiés directement : on prévient toujours.
  @override
  bool updateShouldNotify(PortfolioScope oldWidget) => true;
}
