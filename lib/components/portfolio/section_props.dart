import '../../data/labels.dart';
import '../../models/student.dart';
import '../../theme/app_theme.dart';

/// Ce que chaque section du portfolio reçoit :
/// l'étudiant affiché, les textes dans sa langue, le mode édition,
/// la mise en page (compacte sur téléphone) et le callback de sauvegarde.
class SectionProps {
  final Student student;
  final Labels t;
  final bool editing;
  final bool compact;
  final Future<void> Function() onSaved;

  const SectionProps({
    required this.student,
    required this.t,
    required this.editing,
    required this.compact,
    required this.onSaved,
  });

  Accent get accent => Accent.of(student.accent);
}
