import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:my_portfolio/app_scope.dart';
import 'package:my_portfolio/components/home/profile_card.dart';
import 'package:my_portfolio/data/friend.dart';
import 'package:my_portfolio/data/lotfi.dart';
import 'package:my_portfolio/models/github_repo.dart';
import 'package:my_portfolio/models/student.dart';
import 'package:my_portfolio/theme/app_theme.dart';

void main() {
  group('Données des CV', () {
    test('Lotfi : informations reprises du CV', () {
      final s = lotfiData();
      expect(s.slug, 'lotfi');
      expect(s.email, 'dammaklotfi331@gmail.com');
      expect(s.education.single.period, '2023–2027');
      expect(s.experiences.single.organization, 'Société IT Anis');
      expect(s.projects.map((p) => p.title),
          ['Catch Fruit', 'E-FastOrder', 'Jeu 3D']);
      expect(s.skillCategories,
          ['Programmation', 'Web', 'Bases de données', 'Outils et technologies']);
      expect(s.skills.where((k) => k.category == 'Web').length, 6);
    });

    test('Houcyne : informations reprises de son CV', () {
      final s = friendData();
      expect(s.slug, 'friend');
      expect(s.displayName, 'Houcyne Chanbi');
      expect(s.githubUsername, 'joexv1');
      expect(s.experiences.length, 3);
      expect(s.projects.first.title, 'DropGuard');
      expect(s.languages.firstWhere((l) => l.name == 'English').level, 'C1');
      // Le texte modèle laissé dans le CV ne doit pas apparaître.
      for (final p in s.projects) {
        expect(p.description.contains('['), isFalse);
      }
    });

    test('Les deux portfolios sont indépendants', () {
      final a = lotfiData();
      final b = friendData();
      expect(a.id, isNot(b.id));
      expect(a.email, isNot(b.email));
      a.skills.clear();
      expect(b.skills, isNotEmpty);
    });
  });

  group('JSON', () {
    test('Student -> JSON -> Student conserve tout, photo comprise', () {
      final original = friendData()..photoBase64 = base64Encode([1, 2, 3]);
      final restored = Student.fromJson(
          jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>);
      expect(restored.fullName, original.fullName);
      expect(restored.projects.length, original.projects.length);
      expect(restored.projects.first.technologies, contains('ASP.NET Core'));
      expect(restored.education.first.details, original.education.first.details);
      expect(restored.languages.length, 4);
      expect(restored.interests, original.interests);
      expect(restored.photoBytes, [1, 2, 3]);
    });

    test('GitHubRepo.fromJson gère les champs null', () {
      final repo = GitHubRepo.fromJson({
        'name': 'demo',
        'description': null,
        'language': null,
        'stargazers_count': 3,
        'html_url': 'https://github.com/x/demo',
        'updated_at': '2026-11-20T10:00:00Z',
      });
      expect(repo.description, '');
      expect(repo.language, 'Autre');
    });
  });

  group('Interface', () {
    testWidgets('La carte de profil affiche le nom, le titre et le bouton',
        (tester) async {
      var opened = false;
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.dark,
        home: Scaffold(
          body: SingleChildScrollView(
            child: SizedBox(
              width: 390,
              child: ProfileCard(student: friendData(), onOpen: () => opened = true),
            ),
          ),
        ),
      ));
      expect(find.text('Houcyne Chanbi'), findsOneWidget);
      expect(find.text('Software Engineering Student'), findsOneWidget);
      expect(find.text('Explore Portfolio'), findsOneWidget);
      await tester.tap(find.text('Explore Portfolio'));
      expect(opened, isTrue);
    });

    test('PortfolioScope retrouve un étudiant par son slug', () {
      final scope = PortfolioScope(
        students: [lotfiData(), friendData()],
        loading: false,
        onSaved: () async {},
        onReset: (_) async {},
        child: const SizedBox(),
      );
      expect(scope.bySlug('lotfi')?.fullName, 'Lotfi DAMMAK');
      expect(scope.bySlug('friend')?.fullName, 'Houcyne CHANBI');
      expect(scope.bySlug('inconnu'), isNull);
    });
  });
}
