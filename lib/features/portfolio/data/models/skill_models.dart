import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';

@immutable
class FeaturedSkill {
  const FeaturedSkill({
    required this.name,
    required this.icon,
  });

  final String name;
  final AppIconData icon;
}

@immutable
class SkillCategory {
  const SkillCategory({
    required this.title,
    required this.icon,
    required this.skills,
  });

  final String title;
  final IconData icon;
  final List<String> skills;
}
