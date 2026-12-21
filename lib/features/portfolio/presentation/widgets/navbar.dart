import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../../../../core/theme/theme_cubit.dart';
import 'studio_layout.dart';

const String _cvDriveUrl =
    'https://drive.google.com/drive/folders/1axHapRU2vwj_838B8KlsThV3VgEh1oTa?usp=sharing';

class NavBar extends StatelessWidget {
  final VoidCallback onHeroTap;
  final VoidCallback onAboutTap;
  final VoidCallback onSkillsTap;
  final VoidCallback onProjectsTap;
  final VoidCallback onContactTap;
  final PortfolioSection activeSection;
  final bool isScrolled;

  const NavBar({
    super.key,
    required this.onHeroTap,
    required this.onAboutTap,
    required this.onSkillsTap,
    required this.onProjectsTap,
    required this.onContactTap,
    this.activeSection = PortfolioSection.hero,
    this.isScrolled = false,
  });

  Future<void> _openResume() async {
    final uri = Uri.parse(_cvDriveUrl);
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      debugPrint('Could not launch $_cvDriveUrl');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<ThemeCubit>().state;
    final width = MediaQuery.sizeOf(context).width;
    final topSafePadding = MediaQuery.paddingOf(context).top;
    final isMobile = StudioLayout.isMobile(width);
    final isDesktopNav = width >= 860;
    final navHeight =
        isMobile ? StudioLayout.mobileNavHeight : StudioLayout.desktopNavHeight;

    // Use high-opacity matte surface on Web to avoid heavy per-frame BackdropFilter
    // GPU readbacks while scrolling; use subtle frosted glass on native iOS/macOS.
    final backgroundColor = isScrolled
        ? AppColors.canvas(isDark).withValues(
            alpha: kIsWeb ? 0.96 : (isDark ? 0.88 : 0.90),
          )
        : AppColors.canvas(isDark).withValues(alpha: 0.0);

    final barContent = AnimatedContainer(
      duration: MediaQuery.of(context).disableAnimations
          ? Duration.zero
          : const Duration(milliseconds: 220),
      padding: EdgeInsets.only(top: topSafePadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(
          bottom: BorderSide(
            color: isScrolled ? AppColors.hairline(isDark) : AppColors.transparent,
            width: 1,
          ),
        ),
      ),
      child: SizedBox(
        height: navHeight,
        child: StudioContainer(
        child: Row(
          children: [
            // Brand wordmark
            Flexible(
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: GestureDetector(
                  onTap: onHeroTap,
                  behavior: HitTestBehavior.opaque,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppColors.brand(isDark),
                          borderRadius: BorderRadius.circular(2.5),
                        ),
                      ),
                      const Gap(AppSpacing.space8),
                      Flexible(
                        child: AppText(
                          'Ali Mohamed',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.navLogo(
                            fontSize: width < 360 ? 16.5 : 18.5,
                            color: AppColors.ink(isDark),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            if (isDesktopNav) ...[
              const Spacer(),
              // Center navigation links
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _NavLink(
                    label: 'Work',
                    isActive: activeSection == PortfolioSection.projects,
                    isDark: isDark,
                    onTap: onProjectsTap,
                  ),
                  const Gap(AppSpacing.space4),
                  _NavLink(
                    label: 'About',
                    isActive: activeSection == PortfolioSection.about,
                    isDark: isDark,
                    onTap: onAboutTap,
                  ),
                  const Gap(AppSpacing.space4),
                  _NavLink(
                    label: 'Stack',
                    isActive: activeSection == PortfolioSection.skills,
                    isDark: isDark,
                    onTap: onSkillsTap,
                  ),
                  const Gap(AppSpacing.space4),
                  _NavLink(
                    label: 'Contact',
                    isActive: activeSection == PortfolioSection.contact,
                    isDark: isDark,
                    onTap: onContactTap,
                  ),
                ],
              ),
              const Spacer(),
              // Right utility controls
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ResumeNavButton(
                    isDark: isDark,
                    onTap: _openResume,
                  ),
                  const Gap(AppSpacing.space8),
                  _ThemeToggleButton(isDark: isDark),
                ],
              ),
            ] else ...[
              const Spacer(),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ThemeToggleButton(isDark: isDark),
                  const Gap(AppSpacing.space8),
                  _MobileMenuButton(
                    isDark: isDark,
                    onOpen: () => _openMobileMenu(context, isDark),
                  ),
                ],
              ),
            ],
          ],
        ),
        ),
      ),
    );

    if (!isScrolled || kIsWeb) return barContent;

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: barContent,
      ),
    );
  }

  void _openMobileMenu(BuildContext context, bool isDark) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        return Container(
          decoration: BoxDecoration(
            color: AppColors.card(isDark),
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadius.radius20),
            ),
            border: Border(
              top: BorderSide(color: AppColors.hairline(isDark)),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.hairlineStrong(isDark),
                      borderRadius: BorderRadius.circular(AppRadius.radiusFull),
                    ),
                  ),
                ),
                const Gap(AppSpacing.space16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AppText(
                      'Navigation',
                      style: AppTextStyles.titleMedium.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      color: AppColors.ink(isDark),
                    ),
                    IconButton(
                      icon: Icon(
                        Icons.close_rounded,
                        size: 20,
                        color: AppColors.inkMuted(isDark),
                      ),
                      onPressed: () => Navigator.of(modalContext).pop(),
                      tooltip: 'Close menu',
                    ),
                  ],
                ),
                const Gap(AppSpacing.space8),
                _MobileNavItem(
                  label: 'Overview',
                  isActive: activeSection == PortfolioSection.hero,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onHeroTap();
                  },
                ),
                _MobileNavItem(
                  label: 'Selected Work',
                  isActive: activeSection == PortfolioSection.projects,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onProjectsTap();
                  },
                ),
                _MobileNavItem(
                  label: 'About & Experience',
                  isActive: activeSection == PortfolioSection.about,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onAboutTap();
                  },
                ),
                _MobileNavItem(
                  label: 'Technical Stack',
                  isActive: activeSection == PortfolioSection.skills,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onSkillsTap();
                  },
                ),
                _MobileNavItem(
                  label: 'Contact',
                  isActive: activeSection == PortfolioSection.contact,
                  isDark: isDark,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onContactTap();
                  },
                ),
                const Gap(AppSpacing.space12),
                Container(height: 1, color: AppColors.hairline(isDark)),
                const Gap(AppSpacing.space12),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.of(modalContext).pop();
                      _openResume();
                    },
                    icon: Icon(
                      Icons.download_rounded,
                      size: 18,
                      color: AppColors.ink(isDark),
                    ),
                    label: AppText(
                      'Download CV',
                      style: AppTextStyles.labelLarge,
                      color: AppColors.ink(isDark),
                    ),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(color: AppColors.hairlineStrong(isDark)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.radius12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _NavLink extends StatefulWidget {
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _NavLink({
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final highlighted = widget.isActive || _isHovered;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 160),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: widget.isActive
                ? AppColors.brandTint(widget.isDark)
                : (_isHovered
                    ? AppColors.elevated(widget.isDark)
                    : AppColors.transparent),
            borderRadius: BorderRadius.circular(AppRadius.radius8),
          ),
          child: AppText(
            widget.label,
            style: AppTextStyles.navItem(
              fontSize: 14.5,
              fontWeight: widget.isActive ? FontWeight.w600 : FontWeight.w500,
              color: widget.isActive
                  ? AppColors.brand(widget.isDark)
                  : (highlighted
                      ? AppColors.ink(widget.isDark)
                      : AppColors.inkMuted(widget.isDark)),
            ),
          ),
        ),
      ),
    );
  }
}

class _ResumeNavButton extends StatefulWidget {
  final bool isDark;
  final VoidCallback onTap;

  const _ResumeNavButton({
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_ResumeNavButton> createState() => _ResumeNavButtonState();
}

class _ResumeNavButtonState extends State<_ResumeNavButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: MediaQuery.of(context).disableAnimations
              ? Duration.zero
              : const Duration(milliseconds: 160),
          height: 38,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: _isHovered
                ? AppColors.elevated(widget.isDark)
                : AppColors.card(widget.isDark),
            borderRadius: BorderRadius.circular(AppRadius.radius8),
            border: Border.all(
              color: _isHovered
                  ? AppColors.brand(widget.isDark)
                  : AppColors.hairline(widget.isDark),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.description_outlined,
                size: 15,
                color: _isHovered
                    ? AppColors.brand(widget.isDark)
                    : AppColors.inkMuted(widget.isDark),
              ),
              const Gap(6),
              AppText(
                'Resume',
                style: AppTextStyles.navItem(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  color: _isHovered
                      ? AppColors.brand(widget.isDark)
                      : AppColors.ink(widget.isDark),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ThemeToggleButton extends StatelessWidget {
  final bool isDark;

  const _ThemeToggleButton({required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(AppRadius.radius8),
        border: Border.all(color: AppColors.hairline(isDark)),
      ),
      child: IconButton(
        icon: Icon(
          isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
          size: 18,
          color: AppColors.ink(isDark),
        ),
        onPressed: () => context.read<ThemeCubit>().toggleTheme(),
        tooltip: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      ),
    );
  }
}

class _MobileMenuButton extends StatelessWidget {
  final bool isDark;
  final VoidCallback onOpen;

  const _MobileMenuButton({
    required this.isDark,
    required this.onOpen,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: AppColors.card(isDark),
        borderRadius: BorderRadius.circular(AppRadius.radius8),
        border: Border.all(color: AppColors.hairline(isDark)),
      ),
      child: IconButton(
        icon: Icon(
          Icons.menu_rounded,
          size: 19,
          color: AppColors.ink(isDark),
        ),
        onPressed: onOpen,
        tooltip: 'Open navigation menu',
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 38, minHeight: 38),
      ),
    );
  }
}

class _MobileNavItem extends StatelessWidget {
  final String label;
  final bool isActive;
  final bool isDark;
  final VoidCallback onTap;

  const _MobileNavItem({
    required this.label,
    required this.isActive,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.radius8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: isActive ? AppColors.brandTint(isDark) : AppColors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.radius8),
          ),
          child: Row(
            children: [
              Expanded(
                child: AppText(
                  label,
                  style: AppTextStyles.titleSmall.copyWith(
                    fontSize: 15.5,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w500,
                  ),
                  color: isActive
                      ? AppColors.brand(isDark)
                      : AppColors.ink(isDark),
                ),
              ),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.brand(isDark),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
