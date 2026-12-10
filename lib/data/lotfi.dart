import '../models/education.dart';
import '../models/experience.dart';
import '../models/project.dart';
import '../models/skill.dart';
import '../models/student.dart';

/// Portfolio de Lotfi DAMMAK.
/// Source : son CV (CV_Lotfi_DAMMAK.pdf). Rien n'est inventé : les textes
/// sont repris tels quels. Les liens GitHub / LinkedIn / CV ne figurent pas
/// dans le CV : ils restent vides et se complètent depuis l'application.
Student lotfiData() {
  return Student(
    id: 'student_1',
    slug: 'lotfi',
    lang: 'fr',
    accent: 'violet',
    fullName: 'Lotfi DAMMAK',
    headline: 'Software Engineering Student',
    title: 'Étudiant en 3ème année de Génie Logiciel et Systèmes d’Information',
    intro: 'Passionate about software development and new technologies.',
    cardTags: ['React', 'Next.js', 'TypeScript'],
    location: 'Sfax, Tunisie',
    email: 'dammaklotfi331@gmail.com',
    phone: '+216 51 144 782',
    linkedinUrl: '',
    websiteUrl: '',
    githubUsername: '',
    cvUrl: '',
    profile: 'Étudiant motivé en 3ème année de Génie Logiciel et Systèmes '
        'd’Information, passionné par le développement logiciel et les '
        'nouvelles technologies. Expérience dans la création d’applications '
        'web, de plateformes en ligne et de jeux interactifs, avec de solides '
        'bases en programmation, bases de données et conception d’interfaces.',
    education: [
      Education(
        degree: 'Licence en Génie Logiciel et Systèmes d’Information – 3ème année',
        school: 'Institut International de Technologie (IIT)',
        location: 'Sfax, Tunisie',
        period: '2023–2027',
      ),
    ],
    experiences: [
      Experience(
        id: 'l_e1',
        title: 'Stage d’été – TuniMarket : Plateforme de marketplace',
        organization: 'Société IT Anis',
        location: '',
        period: 'Été 2026',
        description: 'Conception et développement d’une marketplace tunisienne '
            'de produits et de services : annonces, profils vendeurs, '
            'recherche et filtres, système de publicité.',
        technologies: ['Next.js', 'React', 'TypeScript', 'Tailwind CSS', 'PostgreSQL'],
      ),
    ],
    projects: [
      Project(
        id: 'l_p1',
        title: 'Catch Fruit',
        subtitle: 'Jeu web',
        period: '2025–2026',
        description: 'Jeu interactif où le joueur attrape les fruits qui '
            'tombent : score, vies, difficulté progressive et animations.',
        technologies: ['HTML5', 'CSS3', 'JavaScript'],
        icon: 'fruit',
      ),
      Project(
        id: 'l_p2',
        title: 'E-FastOrder',
        subtitle: 'Application de commande',
        period: '2025–2026',
        description: 'Application web de restaurant : menus, panier, prix et '
            'opérations CRUD.',
        technologies: ['ASP.NET MVC', 'C#', 'Entity Framework', 'SQL Server'],
        icon: 'food',
      ),
      Project(
        id: 'l_p3',
        title: 'Jeu 3D',
        subtitle: 'Unity',
        period: '2025–2026',
        description: 'Prototypes de jeux sous Unity et programmation de la '
            'logique de jeu.',
        technologies: ['Unity', 'C#'],
        icon: 'game',
      ),
    ],
    skills: [
      for (final name in ['C', 'C#', 'Java', 'JavaScript', 'TypeScript'])
        Skill(id: 'l_prog_$name', name: name, category: 'Programmation'),
      for (final name in [
        'HTML5', 'CSS3', 'React', 'Next.js', 'Tailwind CSS', 'ASP.NET MVC',
      ])
        Skill(id: 'l_web_$name', name: name, category: 'Web'),
      for (final name in ['SQL', 'SQL Server', 'PostgreSQL'])
        Skill(id: 'l_db_$name', name: name, category: 'Bases de données'),
      for (final name in ['.NET', 'Entity Framework', 'Unity'])
        Skill(id: 'l_tools_$name', name: name, category: 'Outils et technologies'),
    ],
    languages: [
      SpokenLanguage(name: 'Arabe'),
      SpokenLanguage(name: 'Français'),
      SpokenLanguage(name: 'Anglais'),
    ],
    interests: '',
  );
}
