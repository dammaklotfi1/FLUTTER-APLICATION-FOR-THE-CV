import 'dart:convert';
import 'dart:typed_data';

import 'education.dart';
import 'experience.dart';
import 'project.dart';
import 'skill.dart';

/// Le portfolio complet d'UN étudiant du binôme.
/// L'application contient une `List<Student>` de 2 éléments :
/// chaque étudiant a ses propres données, indépendantes de l'autre.
class Student {
  final String id;
  final String slug; // partie de l'URL : /portfolio/lotfi, /portfolio/friend
  String lang; // 'fr' ou 'en' : langue du CV, utilisée pour les titres de section
  String accent; // 'violet' (Lotfi) ou 'cyan' (binôme)

  // --- Identité ---
  String fullName;
  String headline; // titre court (carte d'accueil, bannière)
  String title; // titre complet du CV
  String intro; // courte présentation sur la carte d'accueil
  List<String> cardTags; // compétences mises en avant sur la carte
  String? photoBase64; // photo choisie avec image_picker

  // --- Contact ---
  String location;
  String email;
  String phone;
  String linkedinUrl;
  String websiteUrl;
  String githubUsername;
  String cvUrl;

  // --- Contenu du CV ---
  String profile; // profil professionnel
  List<Education> education;
  List<Experience> experiences;
  List<Project> projects;
  List<Skill> skills;
  List<SpokenLanguage> languages;
  String interests; // centres d'intérêt (vide si absents du CV)

  Student({
    required this.id,
    required this.slug,
    required this.lang,
    required this.accent,
    required this.fullName,
    required this.headline,
    required this.title,
    required this.intro,
    required this.cardTags,
    this.photoBase64,
    required this.location,
    required this.email,
    required this.phone,
    required this.linkedinUrl,
    required this.websiteUrl,
    required this.githubUsername,
    required this.cvUrl,
    required this.profile,
    required this.education,
    required this.experiences,
    required this.projects,
    required this.skills,
    required this.languages,
    required this.interests,
  });

  bool get isFrench => lang == 'fr';

  /// Initiales affichées quand il n'y a pas de photo : "Lotfi DAMMAK" -> "LD".
  String get initials {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return '?';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  String get firstName => fullName.trim().split(RegExp(r'\s+')).first;

  /// Nom affiché en "Prénom Nom" (le CV écrit parfois le nom en capitales).
  String get displayName => fullName
      .trim()
      .split(RegExp(r'\s+'))
      .map((w) => w.isEmpty ? w : w[0].toUpperCase() + w.substring(1).toLowerCase())
      .join(' ');

  /// Catégories de compétences, dans l'ordre où elles apparaissent.
  List<String> get skillCategories {
    final result = <String>[];
    for (final s in skills) {
      if (!result.contains(s.category)) result.add(s.category);
    }
    return result;
  }

  // La photo est stockée en texte (base64) dans le JSON. On garde les octets
  // décodés en cache pour ne pas les re-décoder à chaque build().
  Uint8List? _photoCache;
  String? _photoCacheKey;

  Uint8List? get photoBytes {
    if (photoBase64 == null) return null;
    if (_photoCacheKey != photoBase64) {
      _photoCache = base64Decode(photoBase64!);
      _photoCacheKey = photoBase64;
    }
    return _photoCache;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'slug': slug,
        'lang': lang,
        'accent': accent,
        'fullName': fullName,
        'headline': headline,
        'title': title,
        'intro': intro,
        'cardTags': cardTags,
        'photoBase64': photoBase64,
        'location': location,
        'email': email,
        'phone': phone,
        'linkedinUrl': linkedinUrl,
        'websiteUrl': websiteUrl,
        'githubUsername': githubUsername,
        'cvUrl': cvUrl,
        'profile': profile,
        // Les objets imbriqués sont eux aussi convertis en Map.
        'education': education.map((e) => e.toJson()).toList(),
        'experiences': experiences.map((e) => e.toJson()).toList(),
        'projects': projects.map((p) => p.toJson()).toList(),
        'skills': skills.map((s) => s.toJson()).toList(),
        'languages': languages.map((l) => l.toJson()).toList(),
        'interests': interests,
      };

  Student.fromJson(Map<String, dynamic> json)
      : id = json['id'],
        slug = json['slug'],
        lang = json['lang'] ?? 'fr',
        accent = json['accent'] ?? 'violet',
        fullName = json['fullName'],
        headline = json['headline'] ?? '',
        title = json['title'] ?? '',
        intro = json['intro'] ?? '',
        cardTags = List<String>.from(json['cardTags'] ?? const []),
        photoBase64 = json['photoBase64'],
        location = json['location'] ?? '',
        email = json['email'] ?? '',
        phone = json['phone'] ?? '',
        linkedinUrl = json['linkedinUrl'] ?? '',
        websiteUrl = json['websiteUrl'] ?? '',
        githubUsername = json['githubUsername'] ?? '',
        cvUrl = json['cvUrl'] ?? '',
        profile = json['profile'] ?? '',
        education = _list(json['education'], Education.fromJson),
        experiences = _list(json['experiences'], Experience.fromJson),
        projects = _list(json['projects'], Project.fromJson),
        skills = _list(json['skills'], Skill.fromJson),
        languages = _list(json['languages'], SpokenLanguage.fromJson),
        interests = json['interests'] ?? '';

  /// `List<dynamic>` du JSON -> liste d'objets, avec la fonction fromJson donnée.
  static List<T> _list<T>(
      dynamic value, T Function(Map<String, dynamic>) fromJson) {
    if (value == null) return [];
    return (value as List<dynamic>)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
