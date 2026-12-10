/// Un dépôt GitHub tel que renvoyé par l'API REST
/// GET https://api.github.com/users/{username}/repos
/// On ne garde que les champs utiles du JSON.
class GitHubRepo {
  final String name;
  final String description;
  final String language;
  final int stars;
  final String htmlUrl;
  final DateTime updatedAt;

  GitHubRepo({
    required this.name,
    required this.description,
    required this.language,
    required this.stars,
    required this.htmlUrl,
    required this.updatedAt,
  });

  /// Certains champs peuvent être null dans le JSON de GitHub
  /// (description, language) : on utilise ?? pour donner une valeur par défaut.
  GitHubRepo.fromJson(Map<String, dynamic> json)
      : name = json['name'],
        description = json['description'] ?? '',
        language = json['language'] ?? 'Autre',
        stars = json['stargazers_count'] ?? 0,
        htmlUrl = json['html_url'],
        updatedAt = DateTime.parse(json['updated_at']);
}

/// Le profil public d'un utilisateur GitHub
/// GET https://api.github.com/users/{username}
class GitHubUser {
  final String login;
  final String name;
  final String avatarUrl;
  final int publicRepos;
  final int followers;

  GitHubUser({
    required this.login,
    required this.name,
    required this.avatarUrl,
    required this.publicRepos,
    required this.followers,
  });

  GitHubUser.fromJson(Map<String, dynamic> json)
      : login = json['login'],
        name = json['name'] ?? json['login'],
        avatarUrl = json['avatar_url'],
        publicRepos = json['public_repos'] ?? 0,
        followers = json['followers'] ?? 0;
}

/// Résultat combiné : le profil + ses dépôts.
class GitHubProfile {
  final GitHubUser user;
  final List<GitHubRepo> repos;

  GitHubProfile({required this.user, required this.repos});
}
