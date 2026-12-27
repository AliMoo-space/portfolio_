import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/features/portfolio/data/models/about_models.dart';
import 'package:portfolio/features/portfolio/data/models/portfolio_profile.dart';
import 'package:portfolio/features/portfolio/data/models/skill_models.dart';

/// Single source of truth for all static portfolio copy, links, experience,
/// credentials, and technical stack data.
abstract final class PortfolioCatalog {
  const PortfolioCatalog._();

  static const String _email = 'ali5553754@gmail.com';
  static const String _phoneDisplay = '+20 155 171 3043';
  static const String _phoneUrl = 'tel:+201551713043';
  static const String _whatsAppUrl = 'https://wa.me/201551713043';
  static const String _githubUrl = 'https://github.com/AliMoo-space';
  static const String _githubReposUrl =
      'https://github.com/AliMoo-space?tab=repositories';
  static const String _linkedInUrl =
      'https://www.linkedin.com/in/ali-flutter-dev/';
  static const String _locationMapsUrl =
      'https://maps.google.com/?q=Mansoura,Egypt';
  static const String _cvUrl =
      'https://drive.google.com/drive/folders/1axHapRU2vwj_838B8KlsThV3VgEh1oTa?usp=sharing';

  static const PortfolioProfile profile = PortfolioProfile(
    name: 'Ali Mohamed',
    monogram: 'AM',
    roleTitle: 'Flutter & Mobile Product Engineer',
    shortRole: 'Flutter Developer — Egypt, Gulf & Remote',
    availabilityLabel:
        'Available for full-time & freelance roles — remote across the Gulf & worldwide',
    heroBio:
        'I architect and ship production Flutter applications using Clean Architecture, BLoC/Cubit, and reliable REST & Firebase integrations — engineered to feel native on every screen.',
    aboutBio:
        'Computer Science graduate specializing in Flutter, Dart, BLoC/Cubit, Clean Architecture, REST APIs, and Firebase. I care deeply about writing clean, maintainable mobile systems that scale smoothly from first release to production.',
    portraitTitle: 'B.Sc. Computer Science',
    portraitSubtitle: 'Flutter & Clean Architecture',
    contactHeadline: "Let's build your next mobile product.",
    contactDescription:
        'Looking for a Flutter engineer to join your team or take a mobile application from architecture to production on Google Play & the App Store? Based in Mansoura, Egypt and available remotely across Saudi Arabia, the UAE, Qatar, Kuwait and worldwide. Reach out directly and I will respond promptly.',
    email: _email,
    phoneDisplay: _phoneDisplay,
    phoneUrl: _phoneUrl,
    location: 'Mansoura, Egypt',
    locationMapsUrl: _locationMapsUrl,
    cvUrl: _cvUrl,
    githubUrl: _githubUrl,
    githubReposUrl: _githubReposUrl,
    linkedInUrl: _linkedInUrl,
    whatsAppUrl: _whatsAppUrl,
    copyrightText: '© 2026 Ali Mohamed. Built with Flutter.',
    proofMetrics: [
      ProofMetric(label: 'Current Role', value: 'Flutter Dev at Serv5'),
      ProofMetric(label: 'Published Apps', value: 'Google Play & App Store'),
      ProofMetric(label: 'Location', value: 'Mansoura, Egypt'),
    ],
    heroSocials: [
      SocialLink(
        label: 'GitHub',
        value: 'AliMoo-space',
        url: _githubUrl,
        icon: AppIconData.fa(FontAwesomeIcons.github),
      ),
      SocialLink(
        label: 'LinkedIn',
        value: 'ali-flutter-dev',
        url: _linkedInUrl,
        icon: AppIconData.fa(FontAwesomeIcons.linkedinIn),
      ),
      SocialLink(
        label: 'WhatsApp',
        value: _phoneDisplay,
        url: _whatsAppUrl,
        icon: AppIconData.fa(FontAwesomeIcons.whatsapp),
      ),
    ],
    contactChannels: [
      SocialLink(
        label: 'Email',
        value: _email,
        url: 'mailto:$_email',
        icon: AppIconData.fa(FontAwesomeIcons.envelope),
      ),
      SocialLink(
        label: 'Phone',
        value: _phoneDisplay,
        url: _phoneUrl,
        icon: AppIconData.fa(FontAwesomeIcons.phone),
      ),
      SocialLink(
        label: 'Location',
        value: 'Mansoura, Egypt',
        url: _locationMapsUrl,
        icon: AppIconData.fa(FontAwesomeIcons.locationDot),
      ),
      SocialLink(
        label: 'LinkedIn',
        value: 'ali-flutter-dev',
        url: _linkedInUrl,
        icon: AppIconData.fa(FontAwesomeIcons.linkedinIn),
      ),
      SocialLink(
        label: 'GitHub',
        value: 'AliMoo-space',
        url: _githubUrl,
        icon: AppIconData.fa(FontAwesomeIcons.github),
      ),
    ],
  );

  static const List<EngineeringPillar> pillars = [
    EngineeringPillar(
      icon: Icons.architecture_rounded,
      title: 'Clean Architecture',
      description:
          'Layered, testable codebases with strict separation of domain, data, and UI.',
    ),
    EngineeringPillar(
      icon: Icons.devices_rounded,
      title: 'Cross-Platform Craft',
      description:
          'Responsive Flutter apps engineered cleanly across Android, iOS, and Web.',
    ),
    EngineeringPillar(
      icon: Icons.bolt_rounded,
      title: 'State Management',
      description:
          'Deterministic, reactive UI flows structured with BLoC and Cubit patterns.',
    ),
    EngineeringPillar(
      icon: Icons.speed_rounded,
      title: 'UI & Performance',
      description:
          'Smooth frame pacing, crisp typography, and resilient offline/API handling.',
    ),
  ];

  static const List<ExperienceItem> experiences = [
    ExperienceItem(
      company: 'Serv5',
      role: 'Flutter Developer',
      period: 'Aug 2026 – Present',
      location: 'Mansoura, Egypt',
      isCurrent: true,
      description:
          'Developing and maintaining production Flutter features using Clean Architecture, BLoC/Cubit, and GetIt; integrating REST APIs with Dio, authentication interceptors, token refresh, and structured error handling; implementing location-based attendance and push/local notifications.',
      tags: [
        'Clean Architecture',
        'BLoC / Cubit',
        'GetIt',
        'Dio',
        'Token Refresh',
        'Location Attendance',
        'Notifications',
      ],
    ),
    ExperienceItem(
      company: 'Growfet',
      role: 'Flutter Developer Intern',
      period: 'Oct 2025 – Jul 2026',
      location: 'Mansoura, Egypt',
      description:
          'Built feature-based Flutter modules using Clean Architecture and BLoC/Cubit; contributed to code reviews, architectural refactoring, and collaborative agile delivery workflows.',
      tags: [
        'Feature-Based',
        'Clean Architecture',
        'BLoC / Cubit',
        'Code Reviews',
        'Team Workflows',
      ],
    ),
  ];

  static const EducationInfo education = EducationInfo(
    degree: 'B.Sc. Computer Science — Information Systems',
    institution: 'Kafr El-Sheikh University',
    periodAndLocation: '2022 – 2026, Egypt',
  );

  static const List<TrainingEntry> trainings = [
    TrainingEntry(
      title: 'ITI Summer Internship — Flutter Track',
      period: 'Jul – Aug 2025',
    ),
    TrainingEntry(
      title: 'Flutter Intensive Training — Tharwat Samy',
      period: 'Mar – Jun 2025',
    ),
    TrainingEntry(
      title: 'Complete Flutter & Dart Development Course',
      period: 'Sep 2024',
    ),
  ];

  static const List<LanguageProficiency> languages = [
    LanguageProficiency(language: 'Arabic', level: 'Native'),
    LanguageProficiency(language: 'English', level: 'Intermediate'),
  ];

  static const List<FeaturedSkill> featuredSkills = [
    FeaturedSkill(
      name: 'Flutter',
      icon: AppIconData.material(Icons.flutter_dash),
    ),
    FeaturedSkill(
      name: 'Dart',
      icon: AppIconData.material(Icons.code_rounded),
    ),
    FeaturedSkill(
      name: 'BLoC / Cubit',
      icon: AppIconData.material(Icons.bolt_rounded),
    ),
    FeaturedSkill(
      name: 'Clean Architecture',
      icon: AppIconData.material(Icons.architecture_rounded),
    ),
    FeaturedSkill(
      name: 'REST APIs & Dio',
      icon: AppIconData.material(Icons.api_rounded),
    ),
    FeaturedSkill(
      name: 'Firebase & FCM',
      icon: AppIconData.material(Icons.local_fire_department_rounded),
    ),
    FeaturedSkill(
      name: 'Git & GitHub',
      icon: AppIconData.fa(FontAwesomeIcons.github),
    ),
    FeaturedSkill(
      name: 'Google Maps & GPS',
      icon: AppIconData.material(Icons.location_on_outlined),
    ),
  ];

  static const List<SkillCategory> skillCategories = [
    SkillCategory(
      title: 'Architecture & Principles',
      icon: Icons.architecture_rounded,
      skills: [
        'Dart',
        'OOP',
        'SOLID',
        'Clean Architecture',
        'Feature-based Architecture',
      ],
    ),
    SkillCategory(
      title: 'State Management & Routing',
      icon: Icons.alt_route_rounded,
      skills: ['BLoC', 'Cubit', 'GetIt', 'GoRouter'],
    ),
    SkillCategory(
      title: 'Networking & APIs',
      icon: Icons.cloud_sync_rounded,
      skills: [
        'REST APIs',
        'Dio',
        'JSON Parsing',
        'Interceptors',
        'Token Refresh',
        'Error Handling',
      ],
    ),
    SkillCategory(
      title: 'Cloud & Local Storage',
      icon: Icons.storage_rounded,
      skills: [
        'Firebase Authentication',
        'FCM',
        'Supabase',
        'Hive',
        'SharedPreferences',
        'Flutter Secure Storage',
      ],
    ),
    SkillCategory(
      title: 'UI & Native Capabilities',
      icon: Icons.devices_rounded,
      skills: [
        'Responsive/Adaptive UI',
        'Localization',
        'Material Design',
        'GPS/Location',
        'Google Maps',
        'Push/Local Notifications',
      ],
    ),
    SkillCategory(
      title: 'Tools & Development',
      icon: Icons.terminal_rounded,
      skills: [
        'Git',
        'GitHub',
        'Postman',
        'VS Code',
        'Android Studio',
        'Xcode',
      ],
    ),
  ];

  static int get totalTechnologiesCount =>
      skillCategories.fold(0, (sum, category) => sum + category.skills.length);
}
