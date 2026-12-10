/// Textes de l'interface d'un portfolio, dans la langue du CV de l'étudiant :
/// français pour Lotfi, anglais pour Houcyne.
class Labels {
  final bool fr;

  const Labels(this.fr);

  String get myPortfolio => fr ? 'Mon Portfolio' : 'My Portfolio';
  String get profile => fr ? 'Profil' : 'Profile';
  String get education => fr ? 'Formation' : 'Education';
  String get about => fr ? 'Profil professionnel' : 'Professional Profile';
  String get aboutShort => fr ? 'À propos' : 'About';
  String get experience => fr ? 'Expérience professionnelle' : 'Experience';
  String get experienceShort => fr ? 'Expérience' : 'Experience';
  String get projects => fr ? 'Projets techniques' : 'Selected Projects';
  String get projectsShort => fr ? 'Projets' : 'Projects';
  String get skills => fr ? 'Compétences techniques' : 'Technical Skills';
  String get skillsShort => fr ? 'Compétences' : 'Skills';
  String get languages => fr ? 'Langues' : 'Languages & Interests';
  String get languagesShort => fr ? 'Langues' : 'Languages';
  String get github => 'GitHub';
  String get contact => 'Contact';
  String get subject => fr ? 'Sujet' : 'Details';
  String get technologies => 'Technologies';
  String get interests => fr ? 'Centres d’intérêt' : 'Interests';
  String get backHome => fr ? 'Retour à l’accueil' : 'Back to Home';
  String get home => fr ? 'Accueil' : 'Home';
  String get tagline => fr
      ? 'Créons ensemble quelque chose d’exceptionnel.'
      : 'Let’s create something amazing together.';
  String get edit => fr ? 'Modifier' : 'Edit';
  String get editMode => fr ? 'Mode édition' : 'Edit mode';
  String get add => fr ? 'Ajouter' : 'Add';
  String get delete => fr ? 'Supprimer' : 'Delete';
  String get editProfile => fr ? 'Modifier le profil' : 'Edit profile';
  String get downloadCv => fr ? 'Télécharger mon CV' : 'Download my CV';
  String get resetData => fr ? 'Restaurer les données du CV' : 'Restore CV data';
}
