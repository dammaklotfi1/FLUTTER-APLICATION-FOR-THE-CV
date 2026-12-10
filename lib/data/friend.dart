import '../models/education.dart';
import '../models/experience.dart';
import '../models/project.dart';
import '../models/skill.dart';
import '../models/student.dart';

/// Portfolio du binôme : Houcyne CHANBI.
/// Source : son CV (Houcyne_Chanbi_CV.pdf), en anglais. Rien n'est inventé.
/// Son nom d'utilisateur GitHub vient de l'adresse de son portfolio
/// (joexv1.github.io), qui est publiée par le compte GitHub "joexv1".
Student friendData() {
  return Student(
    id: 'student_2',
    slug: 'friend',
    lang: 'en',
    accent: 'cyan',
    fullName: 'Houcyne CHANBI',
    headline: 'Software Engineering Student',
    title: 'Software Engineering Student | Full-Stack .NET & React | '
        'Seeking a PFE Internship',
    intro: 'Builds full-stack applications with ASP.NET Core and React.',
    cardTags: ['ASP.NET Core', 'React', 'TypeScript'],
    location: 'Sfax, Tunisia',
    email: 'houcynejoe09@gmail.com',
    phone: '+216 94 235 334',
    linkedinUrl: 'linkedin.com/in/houcyne-joe-3a90a4304',
    websiteUrl: 'joexv1.github.io/houcyne-chanbi',
    githubUsername: 'joexv1',
    cvUrl: '',
    profile: 'Final-year Software Engineering and Information Systems (GLSI) '
        'student at the Institut International de Technologie (IIT), seeking '
        'a final-year internship (PFE) in software development. Builds '
        'full-stack applications with ASP.NET Core and React, with experience '
        'in layered architecture, secure JWT APIs, and maintainable, tested code.',
    education: [
      Education(
        degree: 'Bachelor’s Degree in Software Engineering & Information '
            'Systems (GLSI) – 3rd year',
        school: 'Institut International de Technologie (IIT)',
        location: 'Sfax',
        period: '2026–2027',
        details: 'Relevant coursework: Web Frameworks, Service-Oriented '
            'Architecture, Mobile Development (Flutter), Object-Oriented '
            'Programming.',
      ),
    ],
    experiences: [
      Experience(
        id: 'h_e1',
        title: 'Stock Controller',
        organization: 'SOCOPRA',
        location: 'Sfax',
        period: 'June 2026 – September 2026',
        description: 'Managed inventory records and stock levels; handled '
            'sales operations and customer orders.',
        technologies: [],
      ),
      Experience(
        id: 'h_e2',
        title: 'Stock Controller',
        organization: 'STE AMIBOIS',
        location: 'Sfax',
        period: 'July 2024',
        description: 'Maintained inventory records and monitored stock; '
            'supported sales operations and order handling.',
        technologies: [],
      ),
      Experience(
        id: 'h_e3',
        title: 'Administrative Assistant',
        organization: 'Wanderlust Language Center',
        location: 'Sfax',
        period: 'June 2025 – January 2026',
        description: 'Processed student payments and maintained student '
            'records and archives.',
        technologies: [],
      ),
    ],
    projects: [
      Project(
        id: 'h_p1',
        title: 'DropGuard',
        subtitle: 'Order Risk Scoring Platform · PFE project',
        period: '2026',
        description: 'Designed an order-risk platform to assess '
            'cash-on-delivery refusal and delivery-failure risk, updating '
            'customer scores as order events occur.\n'
            'Built a layered .NET backend with 10 controllers, role-based JWT '
            'authentication, DTOs, and mappers; implemented 64 automated tests.\n'
            'Prototyped an explainable machine-learning service with Python, '
            'FastAPI, and SHAP; best model achieved ROC-AUC 0.72 on 5,000 '
            'synthetic orders.',
        technologies: [
          'ASP.NET Core', 'EF Core', 'SQL Server', 'JWT', 'React', 'TypeScript',
        ],
        icon: 'shield',
      ),
      Project(
        id: 'h_p2',
        title: 'SkillUp',
        subtitle: 'Learning Web Application',
        period: 'Nov 2026',
        description: 'Independently developed a five-module learning app with '
            'a resource catalogue, favorites, revision tracking, AI assistant, '
            'and navigation; added features beyond the course baseline and '
            'presented the project in a 10-minute defense.',
        technologies: ['React', 'Vite', 'React Router', 'LocalStorage'],
        icon: 'learning',
      ),
      Project(
        id: 'h_p3',
        title: 'UniClubs',
        subtitle: 'University Club Management Platform',
        period: '',
        description: 'Developed a web platform for university club '
            'management, including role-based access control.',
        technologies: ['PHP 8', 'MySQL', 'Bootstrap 5'],
        icon: 'groups',
      ),
      Project(
        id: 'h_p4',
        title: 'Unity Game Development',
        subtitle: '',
        period: '',
        description: 'Designed and developed several games using Unity.',
        technologies: ['Unity', 'C#'],
        icon: 'game',
      ),
      Project(
        id: 'h_p5',
        title: 'School Management System',
        subtitle: 'Academic project',
        period: '',
        description: '',
        technologies: ['JavaFX', 'JDBC', 'DAO'],
        icon: 'school',
      ),
      Project(
        id: 'h_p6',
        title: 'Library Management Web API',
        subtitle: 'Academic project',
        period: '',
        description: '',
        technologies: ['ASP.NET MVC', 'Entity Framework'],
        icon: 'library',
      ),
      Project(
        id: 'h_p7',
        title: 'Factory Simulation',
        subtitle: 'Academic project',
        period: '',
        description: 'C++ discrete-event model with interactive browser version.',
        technologies: ['C++'],
        icon: 'factory',
      ),
    ],
    skills: [
      for (final name in [
        'C#', 'Java', 'C++', 'PHP', 'Python', 'TypeScript', 'JavaScript',
      ])
        Skill(id: 'h_lang_$name', name: name, category: 'Languages'),
      for (final name in [
        'ASP.NET Core Web API & MVC', 'Entity Framework Core', 'JWT',
        'Layered architecture', 'DTOs', 'Unit testing',
      ])
        Skill(id: 'h_back_$name', name: name, category: 'Backend'),
      for (final name in [
        'React', 'Vite', 'Tailwind CSS', 'Bootstrap 5', 'React Router',
      ])
        Skill(id: 'h_front_$name', name: name, category: 'Frontend'),
      for (final name in ['SQL Server', 'MySQL', 'JDBC', 'ADO.NET'])
        Skill(id: 'h_db_$name', name: name, category: 'Databases'),
      for (final name in [
        'Flutter', 'JavaFX', 'Unity', 'Visual Studio', 'Swagger / OpenAPI',
        'Maven', 'UML modelling',
      ])
        Skill(id: 'h_other_$name', name: name, category: 'Other'),
    ],
    languages: [
      SpokenLanguage(name: 'Arabic'),
      SpokenLanguage(name: 'French', level: 'B2'),
      SpokenLanguage(name: 'English', level: 'C1'),
      SpokenLanguage(name: 'Spanish', level: 'B1'),
    ],
    interests: 'Game development with Unity, AI and machine learning, '
        'e-commerce and logistics systems, educational technology, and '
        'language learning.',
  );
}
