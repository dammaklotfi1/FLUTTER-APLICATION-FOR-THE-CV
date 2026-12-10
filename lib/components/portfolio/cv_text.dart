import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';

/// Affiche un texte du CV fidèlement :
/// - CV français : « Sujet : » suivi du texte (comme dans le CV de Lotfi) ;
/// - CV anglais : une puce par ligne (comme dans le CV de Houcyne).
class CvText extends StatelessWidget {
  final String text;
  final bool french;
  final String subjectLabel;

  const CvText({
    super.key,
    required this.text,
    required this.french,
    required this.subjectLabel,
  });

  @override
  Widget build(BuildContext context) {
    final lines = text
        .split('\n')
        .map((l) => l.trim())
        .where((l) => l.isNotEmpty)
        .toList();
    if (lines.isEmpty) return const SizedBox.shrink();

    if (french && lines.length == 1) {
      return Text.rich(
        TextSpan(children: [
          TextSpan(
            text: '$subjectLabel : ',
            style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.text),
          ),
          TextSpan(text: lines.first),
        ]),
        style: AppText.body,
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 9, right: 12),
                  width: 5,
                  height: 5,
                  decoration: const BoxDecoration(
                    color: AppColors.gold,
                    shape: BoxShape.circle,
                  ),
                ),
                Expanded(child: Text(line, style: AppText.body)),
              ],
            ),
          ),
      ],
    );
  }
}

/// Ligne « Technologies : » suivie des étiquettes.
class TechLine extends StatelessWidget {
  final List<String> technologies;
  final Color color;

  const TechLine({super.key, required this.technologies, required this.color});

  @override
  Widget build(BuildContext context) {
    if (technologies.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const Text('Technologies :',
              style: TextStyle(
                  fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.text)),
          ...technologies.map((t) => TechChip(t, color: color)),
        ],
      ),
    );
  }
}
