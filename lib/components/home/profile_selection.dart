import 'package:flutter/material.dart';

import '../../models/student.dart';
import '../../widgets/luxe.dart';
import 'profile_card.dart';

/// Les deux cartes côte à côte (empilées sur téléphone).
class ProfileSelection extends StatelessWidget {
  final List<Student> students;
  final ValueChanged<Student> onOpen;

  const ProfileSelection({super.key, required this.students, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    final cardWidth = w >= 900 ? 390.0 : (w - 40).clamp(260.0, 440.0);

    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 32,
      runSpacing: 28,
      children: [
        for (int i = 0; i < students.length; i++)
          SizedBox(
            width: cardWidth,
            child: Reveal(
              delay: Duration(milliseconds: 120 * i),
              child: ProfileCard(
                student: students[i],
                onOpen: () => onOpen(students[i]),
              ),
            ),
          ),
      ],
    );
  }
}
