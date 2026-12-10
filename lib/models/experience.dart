/// Une expérience professionnelle (stage, emploi...).
class Experience {
  final String id;
  String title;
  String organization;
  String location;
  String period;
  String description; // une ligne par point (les lignes deviennent des puces)
  List<String> technologies;

  Experience({
    required this.id,
    required this.title,
    required this.organization,
    required this.location,
    required this.period,
    required this.description,
    required this.technologies,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'organization': organization,
        'location': location,
        'period': period,
        'description': description,
        'technologies': technologies,
      };

  Experience.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        title = json['title'],
        organization = json['organization'],
        location = json['location'] ?? '',
        period = json['period'],
        description = json['description'],
        technologies = List<String>.from(json['technologies'] ?? const []);
}
