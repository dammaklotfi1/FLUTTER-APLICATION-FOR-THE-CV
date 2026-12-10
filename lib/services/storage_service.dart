import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/student.dart';

/// Centralise TOUTE la persistance locale de l'application.
/// Les écrans ne parlent jamais directement à SharedPreferences :
/// ils passent par ce service (même principe que l'Atelier 8).
class StorageService {
  final SharedPreferencesAsync _prefs = SharedPreferencesAsync();

  // "v3" : nouvelle structure (formation, langues avec niveau, catégories
  // de compétences du CV...). On ne relit pas les anciens formats.
  static const String _studentsKey = 'students_v3';

  /// `List<Student>` -> `List<Map>` -> String JSON -> SharedPreferences.
  Future<void> saveStudents(List<Student> students) async {
    final list = students.map((student) => student.toJson()).toList();
    await _prefs.setString(_studentsKey, jsonEncode(list));
  }

  /// Renvoie null si rien n'a encore été sauvegardé (premier lancement).
  Future<List<Student>?> loadStudents() async {
    final value = await _prefs.getString(_studentsKey);
    if (value == null) return null;
    final decoded = jsonDecode(value) as List<dynamic>;
    return decoded
        .map((item) => Student.fromJson(item as Map<String, dynamic>))
        .toList();
  }
}
