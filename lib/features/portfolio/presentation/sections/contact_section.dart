import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/buttons/app_button.dart';
import '../../../../core/design_system/widgets/layout/app_card.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../widgets/studio_layout.dart';
import '../widgets/studio_motion.dart';

const String _contactEmail = 'ali5553754@gmail.com';

class ContactSection extends StatefulWidget {
  final VoidCallback? onBackToTop;

  const ContactSection({super.key, this.onBackToTop});

  @override
  State<ContactSection> createState() => _ContactSectionState();
}

class _ContactSectionState extends State<ContactSection> {
  bool _emailCopied = false;
  bool _backToTopHovered = false;

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      debugPrint('Could not launch $url');
    }
  }

  Future<void> _copyEmail() async {
    await Clipboard.setData(const ClipboardData(text: _contactEmail));
    if (!mounted) return;
    setState(() => _emailCopied = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _emailCopied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = StudioLayout.isMobile(width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return Container(
      width: double.infinity,
      color: AppColors.canvas(isDark),
      padding: EdgeInsets.only(
        top: verticalPad,
        bottom: isMobile ? AppSpacing.space32 : AppSpacing.space48,
      ),
      child: StudioContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Main 2-Column Studio Contact Panel
            StudioScrollReveal(
              offsetY: 16,
              child: AppCard(
                backgroundColor: AppColors.card(isDark),
                borderRadius: AppRadius.radius20,
                border: Border.all(color: AppColors.hairline(isDark)),
                boxShadow: isDark
                    ? const []
                    : [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.04),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                padding: EdgeInsets.all(
                  isMobile ? AppSpacing.space20 : AppSpacing.space40,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final bool isTwoColumn = constraints.maxWidth >= 780;

                    final leftColumn = _buildLeftInvitation(isDark, isMobile);
                    final rightColumn = _buildDirectory(isDark);

                    if (isTwoColumn) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(flex: 5, child: leftColumn),
                          const Gap(AppSpacing.space48),
                          Expanded(flex: 5, child: rightColumn),
                        ],
                      );
                    }

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        leftColumn,
                        const Gap(AppSpacing.space32),
                        Container(height: 1, color: AppColors.hairline(isDark)),
                        const Gap(AppSpacing.space24),
                        rightColumn,
                      ],
                    );
                  },
                ),
              ),
            ),

            Gap(isMobile ? AppSpacing.space32 : AppSpacing.space48),

            // Minimal Editorial Footer
            _buildFooter(isDark, isMobile),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftInvitation(bool isDark, bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const StudioLiveDot(color: AppColors.liveIndicator),
            const Gap(AppSpacing.space8),
            Flexible(
              child: AppText(
                'Available for full-time & freelance roles',
                style: AppTextStyles.labelMedium.copyWith(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w500,
                ),
                color: AppColors.inkMuted(isDark),
              ),
            ),
          ],
        ),
        const Gap(AppSpacing.space16),
        AppText(
          "Let's build your next mobile product.",
          style: AppTextStyles.sectionTitle(
            context,
            color: AppColors.ink(isDark),
          ),
        ),
        const Gap(AppSpacing.space16),
        AppText(
          'Looking for a Flutter engineer to join your team or take a mobile application from architecture to production on Google Play & the App Store? Reach out directly and I will respond promptly.',
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: isMobile ? 14.5 : 15.5,
            height: 1.65,
          ),
          color: AppColors.inkMuted(isDark),
        ),
        const Gap(AppSpacing.space24),
        Wrap(
          spacing: AppSpacing.space12,
          runSpacing: AppSpacing.space12,
          children: [
            AppButton(
              text: 'Send an Email',
              width: isMobile ? double.infinity : 176,
              height: 48,
              leading: Icon(
                Icons.mail_outline_rounded,
                size: 18,
                color: AppColors.onBrand(isDark),
              ),
              onPressed: () => _launchURL('mailto:$_contactEmail'),
            ),
            AppButton(
              text: 'WhatsApp',
              variant: AppButtonVariant.outlined,
              width: isMobile ? double.infinity : 154,
              height: 48,
              leading: const FaIcon(
                FontAwesomeIcons.whatsapp,
                size: 17,
                color: AppColors.whatsAppGreen,
              ),
              onPressed: () => _launchURL('https://wa.me/201551713043'),
            ),
          ],
        ),
        const Gap(AppSpacing.space16),
        StudioPressScale(
          pressedScale: 0.96,
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: _copyEmail,
              child: AnimatedContainer(
                duration: StudioMotion.duration(context, StudioMotion.fast),
                curve: StudioMotion.easeOut,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: _emailCopied
                      ? AppColors.liveIndicator.withValues(
                          alpha: isDark ? 0.14 : 0.10,
                        )
                      : AppColors.panel(isDark),
                  borderRadius: BorderRadius.circular(AppRadius.radius8),
                  border: Border.all(
                    color: _emailCopied
                        ? AppColors.liveIndicator.withValues(alpha: 0.4)
                        : AppColors.hairline(isDark),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedSwitcher(
                      duration: StudioMotion.duration(context, StudioMotion.fast),
                      switchInCurve: StudioMotion.easeOut,
                      transitionBuilder: (child, animation) => ScaleTransition(
                        scale: Tween<double>(begin: 0.72, end: 1.0)
                            .animate(animation),
                        child: FadeTransition(opacity: animation, child: child),
                      ),
                      child: Icon(
                        _emailCopied
                            ? Icons.check_rounded
                            : Icons.content_copy_rounded,
                        key: ValueKey<bool>(_emailCopied),
                        size: 14,
                        color: _emailCopied
                            ? AppColors.liveIndicator
                            : AppColors.inkMuted(isDark),
                      ),
                    ),
                    const Gap(8),
                    Flexible(
                      child: AnimatedSwitcher(
                        duration: StudioMotion.duration(
                          context,
                          StudioMotion.fast,
                        ),
                        transitionBuilder: (child, animation) =>
                            FadeTransition(opacity: animation, child: child),
                        child: AppText(
                          _emailCopied
                              ? 'Copied $_contactEmail'
                              : 'Copy $_contactEmail',
                          key: ValueKey<bool>(_emailCopied),
                          style: AppTextStyles.monoMeta(
                            fontSize: 12.2,
                            color: _emailCopied
                                ? AppColors.liveIndicator
                                : AppColors.inkMuted(isDark),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDirectory(bool isDark) {
    final tiles = [
      ContactTile(
        icon: FontAwesomeIcons.envelope,
        label: 'Email',
        value: _contactEmail,
        onTap: () => _launchURL('mailto:$_contactEmail'),
      ),
      ContactTile(
        icon: FontAwesomeIcons.phone,
        label: 'Phone',
        value: '+20 155 171 3043',
        onTap: () => _launchURL('tel:+201551713043'),
      ),
      ContactTile(
        icon: FontAwesomeIcons.locationDot,
        label: 'Location',
        value: 'Cairo, Egypt',
        onTap: () => _launchURL('https://maps.google.com/?q=Cairo,Egypt'),
      ),
      ContactTile(
        icon: FontAwesomeIcons.linkedinIn,
        label: 'LinkedIn',
        value: 'ali-flutter-dev',
        onTap: () =>
            _launchURL('https://www.linkedin.com/in/ali-flutter-dev/'),
      ),
      ContactTile(
        icon: FontAwesomeIcons.github,
        label: 'GitHub',
        value: 'AliMoo-space',
        onTap: () => _launchURL('https://github.com/AliMoo-space'),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppText(
          'Direct channels',
          style: AppTextStyles.monoMeta(
            fontSize: 12.0,
            color: AppColors.brand(isDark),
          ),
        ),
        const Gap(AppSpacing.space12),
        Container(
          decoration: BoxDecoration(
            color: AppColors.panel(isDark),
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(color: AppColors.hairline(isDark)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: tiles.asMap().entries.map((entry) {
              final isLast = entry.key == tiles.length - 1;
              return Column(
                children: [
                  entry.value,
                  if (!isLast)
                    Container(height: 1, color: AppColors.hairline(isDark)),
                ],
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildFooter(bool isDark, bool isMobile) {
    final copyright = AppText(
      '© 2026 Ali Mohamed. Built with Flutter.',
      style: AppTextStyles.bodySmall.copyWith(fontSize: 13.0),
      color: AppColors.inkSubtle(isDark),
    );

    final backToTop = widget.onBackToTop == null
        ? const SizedBox.shrink()
        : StudioPressScale(
            pressedScale: 0.96,
            child: MouseRegion(
              cursor: SystemMouseCursors.click,
              onEnter: (_) => setState(() => _backToTopHovered = true),
              onExit: (_) => setState(() => _backToTopHovered = false),
              child: GestureDetector(
                onTap: widget.onBackToTop,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      'Back to top',
                      style: AppTextStyles.labelMedium.copyWith(
                        fontSize: 13.0,
                        fontWeight: FontWeight.w500,
                      ),
                      color: _backToTopHovered
                          ? AppColors.brand(isDark)
                          : AppColors.inkMuted(isDark),
                    ),
                    const Gap(6),
                    StudioIconNudge(
                      active: _backToTopHovered,
                      offset: const Offset(0, -2.5),
                      child: Icon(
                        Icons.north_rounded,
                        size: 14,
                        color: _backToTopHovered
                            ? AppColors.brand(isDark)
                            : AppColors.inkMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );

    if (isMobile) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          copyright,
          if (widget.onBackToTop != null) ...[
            const Gap(AppSpacing.space12),
            backToTop,
          ],
        ],
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        copyright,
        backToTop,
      ],
    );
  }
}

class ContactTile extends StatefulWidget {
  final dynamic icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const ContactTile({
    super.key,
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  State<ContactTile> createState() => _ContactTileState();
}

class _ContactTileState extends State<ContactTile> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;

    return StudioPressScale(
      pressedScale: 0.99,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: Material(
          color: AppColors.transparent,
          child: InkWell(
            onTap: widget.onTap,
            hoverColor: AppColors.transparent,
            child: AnimatedContainer(
              duration: StudioMotion.duration(
                context,
                const Duration(milliseconds: 150),
              ),
              color: _isHovered
                  ? AppColors.elevated(isDark)
                  : AppColors.transparent,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
              child: Row(
                children: [
                  AnimatedScale(
                    scale: (_isHovered && !disableAnimations) ? 1.06 : 1.0,
                    duration: StudioMotion.duration(context, StudioMotion.fast),
                    curve: StudioMotion.easeOut,
                    child: AnimatedContainer(
                      duration: StudioMotion.duration(
                        context,
                        const Duration(milliseconds: 150),
                      ),
                      width: 36,
                      height: 36,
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
                      child: Center(
                        child: FaIcon(
                          widget.icon,
                          size: 14.5,
                          color: _isHovered
                              ? AppColors.brand(isDark)
                              : AppColors.inkMuted(isDark),
                        ),
                      ),
                    ),
                  ),
                  const Gap(AppSpacing.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppText(
                          widget.label,
                          style: AppTextStyles.labelSmall.copyWith(
                            fontSize: 11.5,
                          ),
                          color: AppColors.inkSubtle(isDark),
                        ),
                        const Gap(2),
                        AppText(
                          widget.value,
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: 14.2,
                            fontWeight: FontWeight.w600,
                          ),
                          color: _isHovered
                              ? AppColors.brand(isDark)
                              : AppColors.ink(isDark),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const Gap(AppSpacing.space8),
                  StudioIconNudge(
                    active: _isHovered,
                    offset: const Offset(2.0, -2.0),
                    child: Icon(
                      Icons.north_east_rounded,
                      size: 15,
                      color: _isHovered
                          ? AppColors.brand(isDark)
                          : AppColors.inkSubtle(isDark),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
