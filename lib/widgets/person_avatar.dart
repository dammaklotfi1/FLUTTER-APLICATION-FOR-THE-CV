import 'package:flutter/material.dart';

import '../models/student.dart';
import '../theme/app_theme.dart';

/// Avatar rond : anneau aux couleurs de l'étudiant, photo ou initiales serif.
class PersonAvatar extends StatelessWidget {
  final Student student;
  final double size;
  final bool glow;

  const PersonAvatar({
    super.key,
    required this.student,
    this.size = 120,
    this.glow = true,
  });

  @override
  Widget build(BuildContext context) {
    final accent = Accent.of(student.accent);
    final bytes = student.photoBytes;
    final ring = size * 0.025 < 2 ? 2.0 : size * 0.025;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(ring),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: SweepGradient(colors: [
          accent.main,
          accent.second,
          accent.main.withValues(alpha: 0.6),
          accent.main,
        ]),
        boxShadow: glow
            ? [BoxShadow(color: accent.main.withValues(alpha: 0.35), blurRadius: size * 0.3)]
            : const [],
      ),
      child: Container(
        padding: EdgeInsets.all(ring * 1.4),
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.background,
        ),
        child: ClipOval(
          child: bytes != null
              ? Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true)
              : Container(
                  decoration: const BoxDecoration(
                    gradient: RadialGradient(
                      colors: [Color(0xFF1E1F2E), Color(0xFF0E0F18)],
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    student.initials,
                    style: AppText.display(size * 0.36, weight: FontWeight.w500),
                  ),
                ),
        ),
      ),
    );
  }
}
