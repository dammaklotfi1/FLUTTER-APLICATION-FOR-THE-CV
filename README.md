# MyPortfolio – Mon portfolio étudiant

Application **Flutter** réalisée dans le cadre du **projet DS de Développement Mobile** à l'Institut International de Technologie (IIT) de Sfax, par le binôme :

- **Lotfi Dammak** – Licence Génie Logiciel et Systèmes d'Information, 3ème année
- **Houcyne Chanbi** – Licence Génie Logiciel et Systèmes d'Information, 3ème année

Une page d'accueil unique présente les deux étudiants ; chacun possède son propre portfolio, indépendant de l'autre, dont les informations sont reprises fidèlement de son CV.

📄 **Dossier complet de soutenance (PDF, 23 pages)** : [docs/MyPortfolio_Dossier_Soutenance.pdf](docs/MyPortfolio_Dossier_Soutenance.pdf) – lancement, architecture, explications techniques, code commenté et questions / réponses.

## Aperçu

| Accueil | Portfolio de Lotfi |
|---|---|
| ![Accueil](docs/screenshots/1_accueil.jpg) | ![Portfolio de Lotfi](docs/screenshots/2_portfolio_lotfi.jpg) |

| Portfolio de Houcyne | Version téléphone |
|---|---|
| ![Portfolio de Houcyne](docs/screenshots/4_portfolio_houcyne.jpg) | ![Version téléphone](docs/screenshots/7_telephone_portfolio.jpg) |

## Fonctionnalités (exigences du sujet)

| Exigence | Réalisation |
|---|---|
| Consultation des deux portfolios | Page d'accueil avec une carte par étudiant ; chaque carte ouvre sa route |
| Informations personnelles et académiques | Bannière, barre latérale, Formation, Profil professionnel, Contact |
| Compétences et projets mis en valeur | Projets détaillés (technologies, période) et compétences par catégorie du CV |
| Ajout, modification, suppression | Mode édition : projets, compétences, expériences, profil (photo, liens, langues) |
| Conservation des données | Sauvegarde en JSON avec `shared_preferences` après chaque modification |
| Service externe via API REST | API publique GitHub (profil et dépôts) affichée avec `FutureBuilder` |
| Navigation fluide | Routes nommées, transitions, menu latéral animé, tiroir sur téléphone |

## Routes

| Adresse | Page |
|---|---|
| `/` | Accueil « Our Portfolios » |
| `/portfolio/lotfi` | Portfolio de Lotfi Dammak |
| `/portfolio/friend` | Portfolio de Houcyne Chanbi (alias `/portfolio/houcyne`) |

## Lancer le projet

Prérequis : [Flutter](https://docs.flutter.dev/get-started/install) (testé avec Flutter 3.47 / Dart 3.13).

```bash
flutter pub get
flutter run              # téléphone Android branché ou émulateur
flutter run -d chrome    # version web
flutter test             # tests automatiques
```

Générer l'application Android installable :

```bash
flutter build apk --release
# -> build/app/outputs/flutter-apk/app-release.apk
```

## Architecture

```
lib/
├─ main.dart          MyApp : données des deux portfolios + routes
├─ app_scope.dart     PortfolioScope (InheritedWidget) : partage des données
├─ theme/             palette, polices, ThemeData
├─ data/              lotfi.dart, friend.dart (données des CV), labels.dart (fr / en)
├─ models/            Student, Education, Experience, Project, Skill, GitHubRepo
├─ services/          stockage, API GitHub, photo (image_picker), liens (url_launcher)
├─ components/        home/ (accueil) et portfolio/ (sections)
├─ pages/             accueil, portfolio, formulaires
└─ widgets/           composants du design et décor dessiné (CustomPainter)
```

- **État** : `MyApp` possède les données ; `PortfolioScope`, placé au-dessus de `MaterialApp`, les rend accessibles à toutes les routes. Chaque modification appelle `onSaved()` → `setState` puis sauvegarde.
- **Persistance** : les deux portfolios sont enregistrés en une chaîne JSON (`toJson` / `fromJson`) sous la clé `students_v3`.
- **API REST** : `GitHubService` envoie deux requêtes GET en parallèle (`Future.wait`) et gère les codes 200 / 404 / 403.

## Technologies

Flutter · Dart · `http` · `shared_preferences` · `image_picker` · `url_launcher` · polices Cormorant Garamond et Inter (intégrées)

---

Projet DS – Développement Mobile · IIT Sfax · 2026
