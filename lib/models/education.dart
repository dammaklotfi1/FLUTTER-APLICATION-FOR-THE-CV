/// Une formation (diplôme, établissement, années).
class Education {
  String degree;
  String school;
  String location;
  String period;
  String details; // ex : matières suivies (peut être vide)

  Education({
    required this.degree,
    required this.school,
    required this.location,
    required this.period,
    this.details = '',
  });

  Map<String, dynamic> toJson() => {
        'degree': degree,
        'school': school,
        'location': location,
        'period': period,
        'details': details,
      };

  Education.fromJson(Map<String, dynamic> json)
      : degree = json['degree'],
        school = json['school'],
        location = json['location'] ?? '',
        period = json['period'],
        details = json['details'] ?? '';
}

/// Une langue parlée, avec son niveau s'il est indiqué dans le CV.
class SpokenLanguage {
  String name;
  String level; // ex : "C1" ; vide si le CV ne le précise pas

  SpokenLanguage({required this.name, this.level = ''});

  Map<String, dynamic> toJson() => {'name': name, 'level': level};

  SpokenLanguage.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        level = json['level'] ?? '';
}
