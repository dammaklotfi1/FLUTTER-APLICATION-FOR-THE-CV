/// Une compétence, rangée dans une catégorie du CV
/// (ex : "React" dans "Web" ou "Frontend").
/// Les CV ne donnent pas de niveau : on n'en invente pas.
class Skill {
  final String id;
  String name;
  String category;

  Skill({required this.id, required this.name, required this.category});

  /// Objet Dart -> Map (pour jsonEncode puis SharedPreferences).
  Map<String, dynamic> toJson() => {'id': id, 'name': name, 'category': category};

  /// Map (venant de jsonDecode) -> objet Dart.
  Skill.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        name = json['name'],
        category = json['category'];
}
