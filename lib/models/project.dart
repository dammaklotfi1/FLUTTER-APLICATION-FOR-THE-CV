import 'package:flutter/material.dart';

/// Un projet du CV.
class Project {
  final String id;
  String title;
  String subtitle; // ex : "Jeu web", "PFE project"
  String period; // ex : "2025–2026" (peut être vide si le CV ne la donne pas)
  String description;
  List<String> technologies;
  String icon; // clé d'icône (voir icons ci-dessous)
  String? link; // lien GitHub / démo, seulement s'il existe

  Project({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.period,
    required this.description,
    required this.technologies,
    this.icon = 'code',
    this.link,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'subtitle': subtitle,
        'period': period,
        'description': description,
        'technologies': technologies,
        'icon': icon,
        'link': link,
      };

  Project.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        title = json['title'],
        subtitle = json['subtitle'] ?? '',
        period = json['period'] ?? '',
        description = json['description'],
        // jsonDecode renvoie une List<dynamic> : on la convertit en List<String>.
        technologies = List<String>.from(json['technologies']),
        icon = json['icon'] ?? 'code',
        link = json['link'];

  /// Icônes disponibles pour la vignette d'un projet.
  static const Map<String, IconData> icons = {
    'fruit': Icons.eco_rounded,
    'food': Icons.fastfood_rounded,
    'game': Icons.sports_esports_rounded,
    'shield': Icons.shield_outlined,
    'learning': Icons.auto_stories_rounded,
    'groups': Icons.groups_rounded,
    'school': Icons.school_rounded,
    'library': Icons.local_library_rounded,
    'factory': Icons.precision_manufacturing_rounded,
    'web': Icons.language_rounded,
    'mobile': Icons.phone_iphone_rounded,
    'code': Icons.code_rounded,
  };

  IconData get iconData => icons[icon] ?? Icons.code_rounded;
}
