import 'package:flutter/material.dart';

import '../../models/github_repo.dart';
import '../../models/project.dart';
import '../../services/github_service.dart';
import '../../services/link_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/luxe.dart';
import 'section_props.dart';

/// Section GitHub : données d'un service externe via l'API REST de GitHub.
/// FutureBuilder gère les 3 états : chargement / erreur / succès (Atelier 7).
class GitHubSection extends StatefulWidget {
  final SectionProps p;

  const GitHubSection({super.key, required this.p});

  @override
  State<GitHubSection> createState() => _GitHubSectionState();
}

class _GitHubSectionState extends State<GitHubSection> {
  final GitHubService _service = GitHubService();
  late final TextEditingController _username;
  Future<GitHubProfile>? _future; // null tant qu'aucune recherche n'est lancée
  bool _showAll = false;

  bool get _fr => widget.p.t.fr;

  @override
  void initState() {
    super.initState();
    _username = TextEditingController(text: widget.p.student.githubUsername);
    // La requête part dans initState() et PAS dans build(),
    // sinon elle serait relancée à chaque reconstruction.
    if (widget.p.student.githubUsername.isNotEmpty) {
      _future = _service.fetchProfile(widget.p.student.githubUsername);
    }
  }

  @override
  void dispose() {
    _username.dispose();
    super.dispose();
  }

  void _load() {
    final name = _username.text.trim();
    if (name.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _showAll = false;
      _future = _service.fetchProfile(name);
    });
  }

  Future<void> _link(String login) async {
    widget.p.student.githubUsername = login;
    await widget.p.onSaved();
  }

  /// Transforme un dépôt GitHub en projet du portfolio.
  Future<void> _import(GitHubRepo repo) async {
    final messenger = ScaffoldMessenger.of(context);
    final projects = widget.p.student.projects;
    if (projects.any((x) => x.link == repo.htmlUrl || x.title == repo.name)) {
      messenger.showSnackBar(SnackBar(
          content: Text(_fr
              ? '« ${repo.name} » est déjà dans les projets'
              : '“${repo.name}” is already in the projects')));
      return;
    }
    projects.add(Project(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      title: repo.name,
      subtitle: 'GitHub',
      period: '${repo.updatedAt.year}',
      description: repo.description,
      technologies: repo.language == 'Autre' ? [] : [repo.language],
      icon: _iconFor(repo.language),
      link: repo.htmlUrl,
    ));
    await widget.p.onSaved();
    messenger.showSnackBar(SnackBar(
        content: Text(_fr
            ? '« ${repo.name} » ajouté aux projets'
            : '“${repo.name}” added to the projects')));
  }

  static String _iconFor(String language) {
    switch (language) {
      case 'Dart':
      case 'Kotlin':
      case 'Swift':
        return 'mobile';
      case 'JavaScript':
      case 'TypeScript':
      case 'HTML':
      case 'CSS':
      case 'PHP':
        return 'web';
      case 'C#':
      case 'ShaderLab':
        return 'game';
      default:
        return 'code';
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.p;
    return SectionCard(
      icon: Icons.hub_outlined,
      title: p.t.github,
      compact: p.compact,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _fr
                ? 'Dépôts publics chargés en direct depuis l’API REST de GitHub.'
                : 'Public repositories loaded live from the GitHub REST API.',
            style: AppText.small,
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _username,
                  onSubmitted: (_) => _load(),
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: _fr ? 'Nom d’utilisateur GitHub' : 'GitHub username',
                    prefixIcon: const Icon(Icons.alternate_email_rounded),
                    isDense: true,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              LuxeButton(label: _fr ? 'Charger' : 'Load', onPressed: _load),
            ],
          ),
          const SizedBox(height: 18),
          if (_future == null)
            Text(
              _fr
                  ? 'Aucun compte GitHub n’est indiqué dans le CV : saisissez un nom d’utilisateur pour afficher ses dépôts.'
                  : 'Enter a GitHub username to display its repositories.',
              style: AppText.small,
            )
          else
            FutureBuilder<GitHubProfile>(
              future: _future,
              builder: (context, snapshot) {
                // 1) Chargement
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }
                // 2) Erreur (pas d'Internet, utilisateur introuvable...)
                if (snapshot.hasError) {
                  return Row(
                    children: [
                      const Icon(Icons.wifi_off_rounded, color: AppColors.danger),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          snapshot.error.toString().replaceFirst('Exception: ', ''),
                          style: AppText.body,
                        ),
                      ),
                      TextButton(
                          onPressed: _load, child: Text(_fr ? 'Réessayer' : 'Retry')),
                    ],
                  );
                }
                // 3) Succès
                return _profile(snapshot.data!);
              },
            ),
        ],
      ),
    );
  }

  Widget _profile(GitHubProfile profile) {
    final p = widget.p;
    final user = profile.user;
    final linked = p.student.githubUsername == user.login;
    final repos = _showAll ? profile.repos : profile.repos.take(6).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(2),
              decoration: BoxDecoration(shape: BoxShape.circle, gradient: p.accent.gradient),
              child: CircleAvatar(radius: 24, backgroundImage: NetworkImage(user.avatarUrl)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(user.name, style: AppText.display(24)),
                  Text(
                    '@${user.login} · ${user.publicRepos} ${_fr ? 'dépôts publics' : 'public repositories'}',
                    style: AppText.small,
                  ),
                ],
              ),
            ),
            if (!linked && p.editing)
              TextButton.icon(
                onPressed: () => _link(user.login),
                icon: const Icon(Icons.link_rounded, size: 18),
                label: Text(_fr ? 'Lier au profil' : 'Link to profile'),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (profile.repos.isEmpty)
          Text(_fr ? 'Aucun dépôt public.' : 'No public repositories.', style: AppText.small),
        LayoutBuilder(builder: (context, c) {
          final cols = c.maxWidth >= 640 ? 2 : 1;
          final w = (c.maxWidth - (cols - 1) * 12) / cols;
          return Wrap(
            spacing: 12,
            runSpacing: 12,
            children: repos.map((repo) => SizedBox(width: w, child: _repoTile(repo))).toList(),
          );
        }),
        if (profile.repos.length > 6)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: TextButton(
              onPressed: () => setState(() => _showAll = !_showAll),
              child: Text(_showAll
                  ? (_fr ? 'Afficher moins' : 'Show less')
                  : (_fr
                      ? 'Afficher les ${profile.repos.length} dépôts'
                      : 'Show all ${profile.repos.length} repositories')),
            ),
          ),
      ],
    );
  }

  Widget _repoTile(GitHubRepo repo) {
    final d = repo.updatedAt;
    return Hoverable(
      onTap: () => LinkService.openWeb(context, repo.htmlUrl),
      semanticLabel: repo.name,
      builder: (context, hovered) => AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.fromLTRB(14, 12, 6, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: Colors.white.withValues(alpha: hovered ? 0.05 : 0.025),
          border: Border.all(
              color: hovered ? AppColors.gold.withValues(alpha: 0.5) : AppColors.lineSoft),
        ),
        child: Row(
          children: [
            const Icon(Icons.book_outlined, size: 20, color: AppColors.gold),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(repo.name,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                      '${repo.language == 'Autre' && !_fr ? 'Other' : repo.language}'
                      ' · ★ ${repo.stars} · ${d.day}/${d.month}/${d.year}',
                      style: AppText.small.copyWith(fontSize: 12)),
                ],
              ),
            ),
            IconButton(
              tooltip: _fr ? 'Ajouter aux projets' : 'Add to projects',
              icon: const Icon(Icons.add_circle_outline_rounded, color: AppColors.gold),
              onPressed: () => _import(repo),
            ),
          ],
        ),
      ),
    );
  }
}
