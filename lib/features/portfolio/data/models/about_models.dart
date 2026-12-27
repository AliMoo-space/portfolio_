import 'package:flutter/material.dart';

@immutable
class EngineeringPillar {
  const EngineeringPillar({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}

@immutable
class ExperienceItem {
  const ExperienceItem({
    required this.company,
    required this.role,
    required this.period,
    required this.location,
    required this.description,
    required this.tags,
    this.isCurrent = false,
  });

  final String company;
  final String role;
  final String period;
  final String location;
  final String description;
  final List<String> tags;
  final bool isCurrent;
}

@immutable
class EducationInfo {
  const EducationInfo({
    required this.degree,
    required this.institution,
    required this.periodAndLocation,
  });

  final String degree;
  final String institution;
  final String periodAndLocation;
}

@immutable
class TrainingEntry {
  const TrainingEntry({
    required this.title,
    required this.period,
  });

  final String title;
  final String period;
}

@immutable
class LanguageProficiency {
  const LanguageProficiency({
    required this.language,
    required this.level,
  });

  final String language;
  final String level;
}
