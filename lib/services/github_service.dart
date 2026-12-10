import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/github_repo.dart';

/// Service externe : l'API REST publique de GitHub.
/// Pas besoin de clé API (limite : 60 requêtes / heure / adresse IP).
class GitHubService {
  static const String _baseUrl = 'https://api.github.com';

  /// Lance les deux requêtes GET en parallèle (Future.wait)
  /// puis regroupe le profil et les dépôts dans un seul objet.
  Future<GitHubProfile> fetchProfile(String username) async {
    final results = await Future.wait([
      _get('/users/$username'),
      _get('/users/$username/repos?sort=updated&per_page=30'),
    ]);

    final user = GitHubUser.fromJson(results[0] as Map<String, dynamic>);
    final repos = (results[1] as List<dynamic>)
        .map((item) => GitHubRepo.fromJson(item as Map<String, dynamic>))
        .toList();

    return GitHubProfile(user: user, repos: repos);
  }

  /// Requête HTTP GET + décodage JSON + gestion des codes d'erreur.
  Future<dynamic> _get(String path) async {
    final url = Uri.parse('$_baseUrl$path');
    final response = await http.get(
      url,
      headers: {'Accept': 'application/vnd.github+json'},
    ).timeout(const Duration(seconds: 10));

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    if (response.statusCode == 404) {
      throw Exception('Utilisateur GitHub introuvable');
    }
    if (response.statusCode == 403 || response.statusCode == 429) {
      throw Exception('Limite de requêtes GitHub atteinte, réessayez plus tard');
    }
    throw Exception('Erreur serveur (${response.statusCode})');
  }
}
