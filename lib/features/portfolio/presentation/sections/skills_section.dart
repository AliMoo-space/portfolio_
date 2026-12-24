import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../widgets/studio_layout.dart';
import '../widgets/studio_motion.dart';

class SkillCategory {
  final String title;
  final IconData icon;
  final List<String> skills;

  const SkillCategory({
    required this.title,
    required this.icon,
    required this.skills,
  });
}

class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  final List<Map<String, dynamic>> featuredSkills = const [
    {'name': 'Flutter', 'icon': Icons.flutter_dash, 'isFa': false},
    {'name': 'Dart', 'icon': Icons.code_rounded, 'isFa': false},
    {'name': 'BLoC / Cubit', 'icon': Icons.bolt_rounded, 'isFa': false},
    {
      'name': 'Clean Architecture',
      'icon': Icons.architecture_rounded,
      'isFa': false,
    },
    {'name': 'REST APIs & Dio', 'icon': Icons.api_rounded, 'isFa': false},
    {
      'name': 'Firebase & FCM',
      'icon': Icons.local_fire_department_rounded,
      'isFa': false,
    },
    {'name': 'Git & GitHub', 'icon': FontAwesomeIcons.github, 'isFa': true},
    {
      'name': 'Google Maps & GPS',
      'icon': Icons.location_on_outlined,
      'isFa': false,
    },
  ];

  final List<SkillCategory> categories = const [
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
              title: 'Technical Stack',
              subtitle:
                  'Core frameworks, architecture patterns, and production tools I work with daily.',
            ),
            Gap(isMobile ? AppSpacing.space24 : AppSpacing.space40),

            // Core Stack Compact Strip
            AppText(
              'Core stack',
              style: AppTextStyles.monoMeta(
                fontSize: 12.0,
                color: AppColors.brand(isDark),
              ),
            ),
            const Gap(AppSpacing.space12),
            _buildFeaturedGrid(isMobile),

            Gap(isMobile ? AppSpacing.space32 : AppSpacing.space40),

            // Categorized Competencies Matrix
            Wrap(
              spacing: AppSpacing.space12,
              runSpacing: AppSpacing.space4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                AppText(
                  'Domains & competencies',
                  style: AppTextStyles.monoMeta(
                    fontSize: 12.0,
                    color: AppColors.brand(isDark),
                  ),
                ),
                AppText(
                  '31 technologies',
                  style: AppTextStyles.monoMeta(
                    fontSize: 12.0,
                    color: AppColors.inkSubtle(isDark),
                  ),
                ),
              ],
            ),
            const Gap(AppSpacing.space12),
            _buildCategorizedMatrix(isDark),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedGrid(bool isMobile) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final int columns =
            totalWidth >= 920 ? 4 : (totalWidth >= 480 ? 2 : 1);

        if (columns == 1) {
          return Column(
            children: featuredSkills.asMap().entries.map((entry) {
              final isLast = entry.key == featuredSkills.length - 1;
              final skill = entry.value;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.space12),
                child: SizedBox(
                  height: 64,
                  child: SkillCard(
                    name: skill['name'] as String,
                    icon: skill['icon'],
                    isFa: skill['isFa'] == true,
                  ),
                ),
              );
            }).toList(),
          );
        }

        final List<Widget> rows = [];
        for (int i = 0; i < featuredSkills.length; i += columns) {
          final isLastRow = i + columns >= featuredSkills.length;
          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: isLastRow ? 0 : AppSpacing.space12),
              child: Row(
                children: [
                  for (int col = 0; col < columns; col++) ...[
                    if (col > 0) const Gap(AppSpacing.space12),
                    Expanded(
                      child: (i + col) < featuredSkills.length
                          ? SizedBox(
                              height: 70,
                              child: SkillCard(
                                name: featuredSkills[i + col]['name'] as String,
                                icon: featuredSkills[i + col]['icon'],
                                isFa: featuredSkills[i + col]['isFa'] == true,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }
        return Column(children: rows);
      },
    );
  }

  Widget _buildCategorizedMatrix(bool isDark) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalWidth = constraints.maxWidth;
        final int columns =
            totalWidth >= 960 ? 3 : (totalWidth >= 600 ? 2 : 1);

        if (columns == 1) {
          return Column(
            children: categories.asMap().entries.map((entry) {
              final isLast = entry.key == categories.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.space16),
                child: _CategoryCard(
                  category: entry.value,
                  isDark: isDark,
                ),
              );
            }).toList(),
          );
        }

        // Balanced rows with intrinsic matching height — zero wasted empty space!
        final List<Widget> rows = [];
        for (int i = 0; i < categories.length; i += columns) {
          final slice = categories.sublist(
            i,
            (i + columns) > categories.length ? categories.length : i + columns,
          );
          final isLastRow = i + columns >= categories.length;

          rows.add(
            Padding(
              padding: EdgeInsets.only(bottom: isLastRow ? 0 : AppSpacing.space16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int col = 0; col < columns; col++) ...[
                    if (col > 0) const Gap(AppSpacing.space16),
                    Expanded(
                      child: col < slice.length
                          ? RepaintBoundary(
                              child: _CategoryCard(
                                category: slice[col],
                                isDark: isDark,
                                minHeight: columns == 3 ? 216.0 : 204.0,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return Column(children: rows);
      },
    );
  }
}

class SkillCard extends StatefulWidget {
  final String name;
  final dynamic icon;
  final bool isFa;

  const SkillCard({
    super.key,
    required this.name,
    required this.icon,
    this.isFa = false,
  });

  @override
  State<SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<SkillCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, StudioMotion.fast),
        curve: StudioMotion.easeOut,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.space16,
          vertical: AppSpacing.space12,
        ),
        decoration: BoxDecoration(
          color: AppColors.card(isDark),
          borderRadius: BorderRadius.circular(AppRadius.radius12),
          border: Border.all(
            color: _isHovered
                ? AppColors.brand(isDark)
                : AppColors.hairline(isDark),
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.brand(isDark).withValues(
                      alpha: isDark ? 0.12 : 0.08,
                    ),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ]
              : (isDark
                  ? const []
                  : [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ]),
        ),
        child: Row(
          children: [
            AnimatedScale(
              scale: (_isHovered && !disableAnimations) ? 1.08 : 1.0,
              duration: StudioMotion.duration(context, StudioMotion.fast),
              curve: StudioMotion.easeOut,
              child: Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: _isHovered
                      ? AppColors.brandTint(isDark)
                      : AppColors.panel(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.radius8),
                  border: Border.all(
                    color: _isHovered
                        ? AppColors.brandBorder(isDark)
                        : AppColors.hairline(isDark),
                  ),
                ),
                child: Center(
                  child: widget.isFa
                      ? FaIcon(
                          widget.icon,
                          size: 16,
                          color: _isHovered
                              ? AppColors.brand(isDark)
                              : AppColors.ink(isDark),
                        )
                      : Icon(
                          widget.icon,
                          size: 18,
                          color: _isHovered
                              ? AppColors.brand(isDark)
                              : AppColors.ink(isDark),
                        ),
                ),
              ),
            ),
            const Gap(AppSpacing.space12),
            Expanded(
              child: AppText(
                widget.name,
                style: AppTextStyles.titleSmall.copyWith(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w600,
                ),
                color: _isHovered
                    ? AppColors.brand(isDark)
                    : AppColors.ink(isDark),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryCard extends StatefulWidget {
  final SkillCategory category;
  final bool isDark;
  final double? minHeight;

  const _CategoryCard({
    required this.category,
    required this.isDark,
    this.minHeight,
  });

  @override
  State<_CategoryCard> createState() => _CategoryCardState();
}

class _CategoryCardState extends State<_CategoryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = widget.isDark;
    final category = widget.category;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: StudioMotion.duration(context, const Duration(milliseconds: 170)),
        curve: StudioMotion.easeOut,
        constraints: BoxConstraints(minHeight: widget.minHeight ?? 0),
        decoration: BoxDecoration(
          color: AppColors.card(isDark),
          borderRadius: BorderRadius.circular(AppRadius.radius16),
          border: Border.all(
            color: _isHovered
                ? AppColors.brand(isDark)
                : AppColors.hairline(isDark),
          ),
          boxShadow: _isHovered
              ? [
                  BoxShadow(
                    color: AppColors.brand(isDark).withValues(
                      alpha: isDark ? 0.11 : 0.07,
                    ),
                    blurRadius: 18,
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
        ),
        padding: const EdgeInsets.all(AppSpacing.space20),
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
                            : AppColors.panel(isDark),
                        borderRadius: BorderRadius.circular(AppRadius.radius8),
                        border: Border.all(
                          color: _isHovered
                              ? AppColors.brandBorder(isDark)
                              : AppColors.hairline(isDark),
                        ),
                      ),
                      child: Icon(
                        category.icon,
                        size: 17,
                        color: AppColors.brand(isDark),
                      ),
                    ),
                  ),
                  const Gap(AppSpacing.space12),
                  Expanded(
                    child: AppText(
                      category.title,
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                      ),
                      color: AppColors.ink(isDark),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const Gap(AppSpacing.space8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panel(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.radius6),
                      border: Border.all(color: AppColors.hairline(isDark)),
                    ),
                    child: AppText(
                      '${category.skills.length}',
                      style: AppTextStyles.monoMeta(
                        fontSize: 11.5,
                        color: AppColors.inkSubtle(isDark),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(AppSpacing.space16),
              Container(height: 1, color: AppColors.hairline(isDark)),
              const Gap(AppSpacing.space16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: category.skills.map((skillName) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.panel(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.radius8),
                      border: Border.all(color: AppColors.hairline(isDark)),
                    ),
                    child: AppText(
                      skillName,
                      style: AppTextStyles.labelSmall.copyWith(
                        fontSize: 12.8,
                        fontWeight: FontWeight.w500,
                      ),
                      color: AppColors.ink(isDark),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
      ),
    );
  }
}
