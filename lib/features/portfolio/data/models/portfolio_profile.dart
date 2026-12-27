import 'package:flutter/foundation.dart';

import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';

@immutable
class SocialLink {
  const SocialLink({
    required this.label,
    required this.value,
    required this.url,
    required this.icon,
  });

  final String label;
  final String value;
  final String url;
  final AppIconData icon;
}

@immutable
class ProofMetric {
  const ProofMetric({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;
}

@immutable
class PortfolioProfile {
  const PortfolioProfile({
    required this.name,
    required this.monogram,
    required this.roleTitle,
    required this.shortRole,
    required this.availabilityLabel,
    required this.heroBio,
    required this.aboutBio,
    required this.portraitTitle,
    required this.portraitSubtitle,
    required this.contactHeadline,
    required this.contactDescription,
    required this.email,
    required this.phoneDisplay,
    required this.phoneUrl,
    required this.location,
    required this.locationMapsUrl,
    required this.cvUrl,
    required this.githubUrl,
    required this.githubReposUrl,
    required this.linkedInUrl,
    required this.whatsAppUrl,
    required this.copyrightText,
    required this.proofMetrics,
    required this.heroSocials,
    required this.contactChannels,
  });

  final String name;
  final String monogram;
  final String roleTitle;
  final String shortRole;
  final String availabilityLabel;
  final String heroBio;
  final String aboutBio;
  final String portraitTitle;
  final String portraitSubtitle;
  final String contactHeadline;
  final String contactDescription;
  final String email;
  final String phoneDisplay;
  final String phoneUrl;
  final String location;
  final String locationMapsUrl;
  final String cvUrl;
  final String githubUrl;
  final String githubReposUrl;
  final String linkedInUrl;
  final String whatsAppUrl;
  final String copyrightText;
  final List<ProofMetric> proofMetrics;
  final List<SocialLink> heroSocials;
  final List<SocialLink> contactChannels;

  String get mailtoUrl => 'mailto:$email';
}
