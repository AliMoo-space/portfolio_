import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../widgets/studio_layout.dart';
import '../widgets/studio_motion.dart';

class _EngineeringPillar {
  final IconData icon;
  final String title;
  final String description;

  const _EngineeringPillar({
    required this.icon,
    required this.title,
    required this.description,
  });
}

const List<_EngineeringPillar> _pillars = [
  _EngineeringPillar(
    icon: Icons.architecture_rounded,
    title: 'Clean Architecture',
    description:
        'Layered, testable codebases with strict separation of domain, data, and UI.',
  ),
  _EngineeringPillar(
    icon: Icons.devices_rounded,
    title: 'Cross-Platform Craft',
    description:
        'Responsive Flutter apps engineered cleanly across Android, iOS, and Web.',
  ),
  _EngineeringPillar(
    icon: Icons.bolt_rounded,
    title: 'State Management',
    description:
        'Deterministic, reactive UI flows structured with BLoC and Cubit patterns.',
  ),
  _EngineeringPillar(
    icon: Icons.speed_rounded,
    title: 'UI & Performance',
    description:
        'Smooth frame pacing, crisp typography, and resilient offline/API handling.',
  ),
];

class _ExperienceItem {
  final String company;
  final String role;
  final String period;
  final String location;
  final String description;
  final List<String> tags;
  final bool isCurrent;

  const _ExperienceItem({
    required this.company,
    required this.role,
    required this.period,
    required this.location,
    required this.description,
    required this.tags,
    this.isCurrent = false,
  });
}

const List<_ExperienceItem> _experiences = [
  _ExperienceItem(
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
  _ExperienceItem(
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

class _TrainingEntry {
  final String title;
  final String period;

  const _TrainingEntry({required this.title, required this.period});
}

const List<_TrainingEntry> _trainings = [
  _TrainingEntry(
    title: 'ITI Summer Internship — Flutter Track',
    period: 'Jul – Aug 2025',
  ),
  _TrainingEntry(
    title: 'Flutter Intensive Training — Tharwat Samy',
    period: 'Mar – Jun 2025',
  ),
  _TrainingEntry(
    title: 'Complete Flutter & Dart Development Course',
    period: 'Sep 2024',
  ),
];

BoxDecoration _studioCardDecoration({
  required bool isDark,
  bool isHovered = false,
  double radius = AppRadius.radius16,
}) {
  return BoxDecoration(
    color: AppColors.card(isDark),
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(
      color: isHovered ? AppColors.brand(isDark) : AppColors.hairline(isDark),
      width: 1,
    ),
    boxShadow: isHovered
        ? [
            BoxShadow(
              color: AppColors.brand(isDark).withValues(
                alpha: isDark ? 0.10 : 0.07,
              ),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ]
        : (isDark
            ? const []
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]),
  );
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = StudioLayout.isMobile(width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return Container(
      width: double.infinity,
      color: AppColors.canvas(isDark),
      padding: EdgeInsets.symmetric(vertical: verticalPad),
      child: StudioContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const StudioSectionHeader(
              title: 'About & Experience',
              subtitle:
                  'Computer Science background, production mobile roles, and how I approach software craft.',
            ),
            Gap(isMobile ? AppSpacing.space24 : AppSpacing.space40),

            // Top Bento Split: Bio + Pillars (left) | Credentials Dossier (right)
            StudioScrollReveal(
              offsetY: 16,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 900) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 7,
                          child: _BioAndPillarsCard(
                            isDark: isDark,
                            isMobile: false,
                            twoColumnPillars: true,
                            minHeight: 492,
                          ),
                        ),
                        const Gap(AppSpacing.space24),
                        Expanded(
                          flex: 5,
                          child: _CredentialsCard(
                            isDark: isDark,
                            isMobile: false,
                            minHeight: 492,
                          ),
                        ),
                      ],
                    );
                  }

                  return Column(
                    children: [
                      _BioAndPillarsCard(
                        isDark: isDark,
                        isMobile: isMobile,
                        twoColumnPillars: constraints.maxWidth >= 540,
                      ),
                      const Gap(AppSpacing.space20),
                      _CredentialsCard(isDark: isDark, isMobile: isMobile),
                    ],
                  );
                },
              ),
            ),

            Gap(isMobile ? AppSpacing.space24 : AppSpacing.space32),

            // Work Experience Editorial Cards
            StudioScrollReveal(
              offsetY: 16,
              delay: const Duration(milliseconds: 60),
              child: _ExperienceSection(isDark: isDark, isMobile: isMobile),
            ),
          ],
        ),
      ),
    );
  }
}

class _BioAndPillarsCard extends StatelessWidget {
  final bool isDark;
  final bool isMobile;
  final bool twoColumnPillars;
  final double? minHeight;

  const _BioAndPillarsCard({
    required this.isDark,
    required this.isMobile,
    required this.twoColumnPillars,
    this.minHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: minHeight ?? 0),
      decoration: _studioCardDecoration(isDark: isDark),
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.space20 : AppSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _CardSectionBadge(
            icon: Icons.layers_outlined,
            label: 'Engineering philosophy',
            isDark: isDark,
          ),
          const Gap(AppSpacing.space16),
          AppText(
            'Computer Science graduate specializing in Flutter, Dart, BLoC/Cubit, Clean Architecture, REST APIs, and Firebase. I care deeply about writing clean, maintainable mobile systems that scale smoothly from first release to production.',
            style: isMobile
                ? AppTextStyles.bodyMedium.copyWith(fontSize: 14.5, height: 1.65)
                : AppTextStyles.bodyLarge.copyWith(fontSize: 15.8, height: 1.68),
            color: AppColors.ink(isDark),
          ),
          Gap(isMobile ? AppSpacing.space20 : AppSpacing.space24),
          Container(height: 1, color: AppColors.hairline(isDark)),
          Gap(isMobile ? AppSpacing.space20 : AppSpacing.space24),
          if (twoColumnPillars)
            Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PillarTile(
                        pillar: _pillars[0],
                        isDark: isDark,
                        fixedHeight: true,
                      ),
                    ),
                    const Gap(AppSpacing.space16),
                    Expanded(
                      child: _PillarTile(
                        pillar: _pillars[1],
                        isDark: isDark,
                        fixedHeight: true,
                      ),
                    ),
                  ],
                ),
                const Gap(AppSpacing.space16),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _PillarTile(
                        pillar: _pillars[2],
                        isDark: isDark,
                        fixedHeight: true,
                      ),
                    ),
                    const Gap(AppSpacing.space16),
                    Expanded(
                      child: _PillarTile(
                        pillar: _pillars[3],
                        isDark: isDark,
                        fixedHeight: true,
                      ),
                    ),
                  ],
                ),
              ],
            )
          else
            Column(
              children: _pillars.asMap().entries.map((entry) {
                final isLast = entry.key == _pillars.length - 1;
                return Padding(
                  padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.space12),
                  child: _PillarTile(
                    pillar: entry.value,
                    isDark: isDark,
                    fixedHeight: false,
                  ),
                );
              }).toList(),
            ),
        ],
      ),
    );
  }
}

class _PillarTile extends StatefulWidget {
  final _EngineeringPillar pillar;
  final bool isDark;
  final bool fixedHeight;

  const _PillarTile({
    required this.pillar,
    required this.isDark,
    required this.fixedHeight,
  });

  @override
  State<_PillarTile> createState() => _PillarTileState();
}

class _PillarTileState extends State<_PillarTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, StudioMotion.fast),
        curve: StudioMotion.easeOut,
        constraints: BoxConstraints(
          minHeight: widget.fixedHeight ? 128 : 0,
        ),
        padding: const EdgeInsets.all(AppSpacing.space16),
        decoration: BoxDecoration(
          color: AppColors.panel(isDark),
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(
            color: _isHovered
                ? AppColors.brandBorder(isDark)
                : AppColors.hairline(isDark),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                AnimatedScale(
                  scale: (_isHovered && !disableAnimations) ? 1.08 : 1.0,
                  duration: StudioMotion.duration(context, StudioMotion.fast),
                  curve: StudioMotion.easeOut,
                  child: Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: _isHovered
                          ? AppColors.brandTint(isDark)
                          : AppColors.card(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.radius8),
                      border: Border.all(
                        color: _isHovered
                            ? AppColors.brandBorder(isDark)
                            : AppColors.hairline(isDark),
                      ),
                    ),
                    child: Icon(
                      widget.pillar.icon,
                      size: 17,
                      color: AppColors.brand(isDark),
                    ),
                  ),
                ),
                const Gap(AppSpacing.space12),
                Expanded(
                  child: AppText(
                    widget.pillar.title,
                    style: AppTextStyles.titleSmall.copyWith(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w700,
                    ),
                    color: AppColors.ink(isDark),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.space12),
            AppText(
              widget.pillar.description,
              style: AppTextStyles.bodySmall.copyWith(
                fontSize: 13.0,
                height: 1.5,
              ),
              color: AppColors.inkMuted(isDark),
            ),
          ],
        ),
      ),
    );
  }
}

class _CredentialsCard extends StatelessWidget {
  final bool isDark;
  final bool isMobile;
  final double? minHeight;

  const _CredentialsCard({
    required this.isDark,
    required this.isMobile,
    this.minHeight,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minHeight: minHeight ?? 0),
      decoration: _studioCardDecoration(isDark: isDark),
      padding: EdgeInsets.all(
        isMobile ? AppSpacing.space20 : AppSpacing.space24,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Education
          _CardSectionBadge(
            icon: Icons.school_outlined,
            label: 'Education',
            isDark: isDark,
          ),
          const Gap(AppSpacing.space12),
          AppText(
            'B.Sc. Computer Science — Information Systems',
            style: AppTextStyles.titleSmall.copyWith(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
            ),
            color: AppColors.ink(isDark),
          ),
          const Gap(4),
          AppText(
            'Kafr El-Sheikh University',
            style: AppTextStyles.bodyMedium.copyWith(
              fontSize: 14.0,
              fontWeight: FontWeight.w500,
            ),
            color: AppColors.inkMuted(isDark),
          ),
          const Gap(4),
          AppText(
            '2022 – 2026, Egypt',
            style: AppTextStyles.monoMeta(
              fontSize: 12.0,
              color: AppColors.inkSubtle(isDark),
            ),
          ),

          const Gap(AppSpacing.space20),
          Container(height: 1, color: AppColors.hairline(isDark)),
          const Gap(AppSpacing.space20),

          // Training & Certifications
          _CardSectionBadge(
            icon: Icons.workspace_premium_outlined,
            label: 'Training & certifications',
            isDark: isDark,
          ),
          const Gap(AppSpacing.space12),
          ..._trainings.asMap().entries.map((entry) {
            final item = entry.value;
            final isLast = entry.key == _trainings.length - 1;
            return Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 10),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: AppColors.panel(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                  border: Border.all(color: AppColors.hairline(isDark)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AppText(
                      item.title,
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w600,
                        height: 1.35,
                      ),
                      color: AppColors.ink(isDark),
                    ),
                    const Gap(3),
                    AppText(
                      item.period,
                      style: AppTextStyles.monoMeta(
                        fontSize: 11.5,
                        color: AppColors.inkSubtle(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),

          const Gap(AppSpacing.space20),
          Container(height: 1, color: AppColors.hairline(isDark)),
          const Gap(AppSpacing.space16),

          // Languages
          _CardSectionBadge(
            icon: Icons.translate_rounded,
            label: 'Languages',
            isDark: isDark,
          ),
          const Gap(AppSpacing.space12),
          Row(
            children: [
              Expanded(
                child: _LanguageChip(
                  language: 'Arabic',
                  level: 'Native',
                  isDark: isDark,
                ),
              ),
              const Gap(AppSpacing.space12),
              Expanded(
                child: _LanguageChip(
                  language: 'English',
                  level: 'Intermediate',
                  isDark: isDark,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CardSectionBadge extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isDark;

  const _CardSectionBadge({
    required this.icon,
    required this.label,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: AppColors.brand(isDark)),
        const Gap(AppSpacing.space8),
        Flexible(
          child: AppText(
            label,
            style: AppTextStyles.monoMeta(
              fontSize: 12.0,
              color: AppColors.brand(isDark),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

class _LanguageChip extends StatelessWidget {
  final String language;
  final String level;
  final bool isDark;

  const _LanguageChip({
    required this.language,
    required this.level,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.panel(isDark),
        borderRadius: BorderRadius.circular(AppRadius.radius12),
        border: Border.all(color: AppColors.hairline(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppText(
            language,
            style: AppTextStyles.titleSmall.copyWith(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
            ),
            color: AppColors.ink(isDark),
          ),
          const Gap(2),
          AppText(
            level,
            style: AppTextStyles.labelSmall.copyWith(fontSize: 12.0),
            color: AppColors.inkSubtle(isDark),
          ),
        ],
      ),
    );
  }
}

class _ExperienceSection extends StatelessWidget {
  final bool isDark;
  final bool isMobile;

  const _ExperienceSection({
    required this.isDark,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppSpacing.space12,
          runSpacing: AppSpacing.space4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _CardSectionBadge(
              icon: Icons.work_outline_rounded,
              label: 'Work experience',
              isDark: isDark,
            ),
            AppText(
              '${_experiences.length} roles',
              style: AppTextStyles.monoMeta(
                fontSize: 12.0,
                color: AppColors.inkSubtle(isDark),
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.space16),
        ..._experiences.asMap().entries.map((entry) {
          final isLast = entry.key == _experiences.length - 1;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.space16),
            child: _ExperienceCard(
              item: entry.value,
              isDark: isDark,
              isMobile: isMobile,
            ),
          );
        }),
      ],
    );
  }
}

class _ExperienceCard extends StatefulWidget {
  final _ExperienceItem item;
  final bool isDark;
  final bool isMobile;

  const _ExperienceCard({
    required this.item,
    required this.isDark,
    required this.isMobile,
  });

  @override
  State<_ExperienceCard> createState() => _ExperienceCardState();
}

class _ExperienceCardState extends State<_ExperienceCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final item = widget.item;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, const Duration(milliseconds: 170)),
        curve: StudioMotion.easeOut,
        decoration: _studioCardDecoration(
          isDark: isDark,
          isHovered: _isHovered,
        ),
        padding: EdgeInsets.all(
          widget.isMobile ? AppSpacing.space20 : AppSpacing.space24,
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final bool isWide = constraints.maxWidth >= 680;

            final metaColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.isCurrent) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.liveIndicator.withValues(
                        alpha: isDark ? 0.14 : 0.10,
                      ),
                      borderRadius: BorderRadius.circular(AppRadius.radius6),
                      border: Border.all(
                        color: AppColors.liveIndicator.withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            color: AppColors.liveIndicator,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const Gap(6),
                        AppText(
                          'Current role',
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                            color: isDark
                                ? AppColors.liveIndicator
                                : AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.space8),
                ],
                AppText(
                  item.period,
                  style: AppTextStyles.monoMeta(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink(isDark),
                  ),
                ),
                const Gap(4),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13.5,
                      color: AppColors.inkSubtle(isDark),
                    ),
                    const Gap(4),
                    Flexible(
                      child: AppText(
                        item.location,
                        style: AppTextStyles.bodySmall.copyWith(fontSize: 13.0),
                        color: AppColors.inkSubtle(isDark),
                      ),
                    ),
                  ],
                ),
              ],
            );

            final detailColumn = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: AppSpacing.space8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    AppText(
                      item.role,
                      style: AppTextStyles.cardHeading(
                        fontSize: isWide ? 20.0 : 18.0,
                        color: AppColors.ink(isDark),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.brandTint(isDark),
                        borderRadius: BorderRadius.circular(AppRadius.radius6),
                        border: Border.all(
                          color: AppColors.brandBorder(isDark),
                        ),
                      ),
                      child: AppText(
                        item.company,
                        style: AppTextStyles.labelSmall.copyWith(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.brand(isDark),
                        ),
                      ),
                    ),
                  ],
                ),
                const Gap(AppSpacing.space12),
                AppText(
                  item.description,
                  style: AppTextStyles.bodyMedium.copyWith(
                    fontSize: 14.2,
                    height: 1.62,
                  ),
                  color: AppColors.inkMuted(isDark),
                ),
                const Gap(AppSpacing.space16),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: item.tags.map((tag) {
                    return Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.panel(isDark),
                        borderRadius: BorderRadius.circular(AppRadius.radius6),
                        border: Border.all(color: AppColors.hairline(isDark)),
                      ),
                      child: AppText(
                        tag,
                        style: AppTextStyles.monoMeta(
                          fontSize: 11.5,
                          color: AppColors.inkMuted(isDark),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            );

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 210, child: metaColumn),
                  const Gap(AppSpacing.space24),
                  Expanded(child: detailColumn),
                ],
              );
            }

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                metaColumn,
                const Gap(AppSpacing.space12),
                detailColumn,
              ],
            );
          },
        ),
      ),
    );
  }
}
