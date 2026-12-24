import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/design_system/colors/app_colors.dart';
import '../../../../core/design_system/spacing/app_radius.dart';
import '../../../../core/design_system/spacing/app_spacing.dart';
import '../../../../core/design_system/typography/app_text_styles.dart';
import '../../../../core/design_system/widgets/media/profile_photo_viewer.dart';
import '../../../../core/design_system/widgets/text/app_text.dart';
import '../widgets/studio_layout.dart';

import '../widgets/studio_fade_image.dart';
import '../widgets/studio_motion.dart';

const String _formalPortraitAsset = 'assets/portrait_formal.webp';
const String _cvUrl =
    'https://drive.google.com/drive/folders/1axHapRU2vwj_838B8KlsThV3VgEh1oTa?usp=sharing';

class HeroSection extends StatelessWidget {
  final VoidCallback onCheckOutTap;
  final Widget? navBar;
  final double topOffset;
  final bool introReleased;

  const HeroSection({
    super.key,
    required this.onCheckOutTap,
    this.navBar,
    this.topOffset = 0,
    this.introReleased = true,
  });

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      debugPrint('Could not launch $url');
    }
  }

  Widget _stagger({
    required Widget child,
    required bool shouldAnimate,
    required bool released,
    required Duration delay,
    double offsetY = 16.0,
    double startScale = 1.0,
  }) {
    if (!shouldAnimate) return child;
    final animated = child
        .animate(target: released ? 1.0 : 0.0)
        .fadeIn(
          delay: delay,
          duration: StudioMotion.reveal,
          curve: StudioMotion.easeOut,
        )
        .moveY(
          begin: offsetY,
          end: 0,
          delay: delay,
          duration: StudioMotion.reveal,
          curve: StudioMotion.easeOut,
        );
    if (startScale == 1.0) return animated;
    return animated.scaleXY(
      begin: startScale,
      end: 1.0,
      delay: delay,
      duration: StudioMotion.reveal,
      curve: StudioMotion.easeOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final isMobile = StudioLayout.isMobile(size.width);
    final isDesktop = StudioLayout.isDesktop(size.width);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final disableAnimations = MediaQuery.of(context).disableAnimations;
    final reduceAmbient = StudioMotion.shouldReduceAmbient(context);
    final scrollOffset = StudioScrollScope.maybeOf(context)?.scrollOffset;

    final topInset = topOffset +
        (navBar != null
            ? (isMobile ? 16.0 : 32.0)
            : (isMobile ? 20.0 : 32.0));
    final bottomInset = isMobile ? 44.0 : 56.0;
    final double desktopMinHeight =
        isDesktop ? size.height.clamp(620.0, 960.0) : 0.0;

    final radialBackdrop = DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: const Alignment(-0.75, -0.85),
          radius: 1.15,
          colors: [
            AppColors.brand(isDark).withValues(alpha: isDark ? 0.065 : 0.045),
            AppColors.canvas(isDark),
          ],
        ),
      ),
    );

    return Container(
      width: double.infinity,
      constraints: BoxConstraints(minHeight: desktopMinHeight),
      color: AppColors.canvas(isDark),
      child: Stack(
        alignment: isDesktop ? Alignment.center : Alignment.topCenter,
        children: [
          Positioned.fill(
            child: ClipRect(
              child: IgnorePointer(
                child: (isDesktop && scrollOffset != null && !reduceAmbient)
                    ? ValueListenableBuilder<double>(
                        valueListenable: scrollOffset,
                        builder: (context, offset, child) {
                          final shift = (offset * 0.08).clamp(0.0, 28.0);
                          return Transform.translate(
                            offset: Offset(0, -shift),
                            child: child,
                          );
                        },
                        child: radialBackdrop,
                      )
                    : radialBackdrop,
              ),
            ),
          ),
          Column(
            mainAxisAlignment:
                isDesktop ? MainAxisAlignment.center : MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ?navBar,
              StudioContainer(
                padding: EdgeInsets.fromLTRB(
                  StudioLayout.horizontalPadding(size.width),
                  topInset,
                  StudioLayout.horizontalPadding(size.width),
                  bottomInset,
                ),
                child: isDesktop
                    ? _buildDesktopLayout(
                        context,
                        size,
                        isDark,
                        disableAnimations,
                        reduceAmbient,
                        scrollOffset,
                      )
                    : _buildCompactLayout(
                        context,
                        size,
                        isMobile,
                        isDark,
                        disableAnimations,
                        reduceAmbient,
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDesktopLayout(
    BuildContext context,
    Size size,
    bool isDark,
    bool disableAnimations,
    bool reduceAmbient,
    ValueListenable<double>? scrollOffset,
  ) {
    final shouldAnimate = !reduceAmbient;
    final released = introReleased || reduceAmbient;

    final leftColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: Duration.zero,
          offsetY: 12,
          child: _buildAvailabilityRow(isDark, disableAnimations),
        ),
        const Gap(AppSpacing.space24),
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: const Duration(milliseconds: 70),
          offsetY: 20,
          child: AppText(
            'Ali Mohamed',
            style: AppTextStyles.heroName(
              fontSize: size.width >= 1400
                  ? 72.0
                  : (size.width >= 1200 ? 64.0 : 54.0),
              color: AppColors.ink(isDark),
            ),
          ),
        ),
        const Gap(AppSpacing.space12),
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: const Duration(milliseconds: 130),
          offsetY: 18,
          child: AppText(
            'Flutter & Mobile Product Engineer',
            style: AppTextStyles.heroSubtitle(
              fontSize: size.width >= 1400
                  ? 34.0
                  : (size.width >= 1200 ? 30.0 : 26.0),
              color: AppColors.inkMuted(isDark),
            ),
          ),
        ),
        const Gap(AppSpacing.space24),
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: const Duration(milliseconds: 190),
          offsetY: 16,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: AppText(
              'I architect and ship production Flutter applications using Clean Architecture, BLoC/Cubit, and reliable REST & Firebase integrations — engineered to feel native on every screen.',
              style: AppTextStyles.heroBio(
                fontSize: size.width >= 1400 ? 17.5 : 16.5,
                color: AppColors.inkMuted(isDark),
              ),
            ),
          ),
        ),
        const Gap(AppSpacing.space32),
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: const Duration(milliseconds: 250),
          offsetY: 14,
          child: _buildActionButtons(
            context: context,
            isMobile: false,
            isDark: isDark,
            disableAnimations: disableAnimations,
          ),
        ),
        const Gap(AppSpacing.space40),
        _stagger(
          shouldAnimate: shouldAnimate,
          released: released,
          delay: const Duration(milliseconds: 310),
          offsetY: 12,
          child: _buildProofStrip(isDark, isMobile: false),
        ),
      ],
    );

    final heroPhoto = ProfilePhotoHero(
      size: size,
      isMobile: false,
      isDarkMode: isDark,
      disableAnimations: disableAnimations,
      onSocialTap: _launchURL,
    );

    final rightColumn = Align(
      alignment: Alignment.centerRight,
      child: _stagger(
        shouldAnimate: shouldAnimate,
        released: released,
        delay: const Duration(milliseconds: 110),
        offsetY: 16,
        startScale: 0.97,
        child: (scrollOffset != null && !reduceAmbient)
            ? ValueListenableBuilder<double>(
                valueListenable: scrollOffset,
                builder: (context, offset, child) {
                  final shift = (offset * 0.05).clamp(0.0, 20.0);
                  return Transform.translate(
                    offset: Offset(0, -shift),
                    child: child,
                  );
                },
                child: heroPhoto,
              )
            : heroPhoto,
      ),
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 7, child: leftColumn),
        const Gap(AppSpacing.space48),
        Expanded(flex: 5, child: rightColumn),
      ],
    );
  }

  Widget _buildCompactLayout(
    BuildContext context,
    Size size,
    bool isMobile,
    bool isDark,
    bool disableAnimations,
    bool reduceAmbient,
  ) {
    final bool isTablet = !isMobile;
    final double nameSize = size.width < 360
        ? 34.0
        : (isMobile ? 40.0 : 48.0);
    final double roleSize = size.width < 360
        ? 19.0
        : (isMobile ? 21.0 : 25.0);

    final Widget content = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isTablet)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvailabilityRow(isDark, disableAnimations),
                    const Gap(AppSpacing.space20),
                    AppText(
                      'Ali Mohamed',
                      style: AppTextStyles.heroName(
                        fontSize: nameSize,
                        color: AppColors.ink(isDark),
                      ),
                    ),
                    const Gap(AppSpacing.space8),
                    AppText(
                      'Flutter & Mobile Product Engineer',
                      style: AppTextStyles.heroSubtitle(
                        fontSize: roleSize,
                        color: AppColors.inkMuted(isDark),
                      ),
                    ),
                  ],
                ),
              ),
              const Gap(AppSpacing.space24),
              ProfilePhotoHero(
                size: size,
                isMobile: false,
                isDarkMode: isDark,
                disableAnimations: disableAnimations,
                onSocialTap: _launchURL,
              ),
            ],
          )
        else ...[
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              ProfilePhotoHero(
                size: size,
                isMobile: true,
                isDarkMode: isDark,
                disableAnimations: disableAnimations,
                onSocialTap: _launchURL,
              ),
              const Gap(AppSpacing.space16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAvailabilityRow(isDark, disableAnimations),
                    const Gap(AppSpacing.space12),
                    _buildCompactSocials(isDark),
                  ],
                ),
              ),
            ],
          ),
          const Gap(AppSpacing.space24),
          AppText(
            'Ali Mohamed',
            style: AppTextStyles.heroName(
              fontSize: nameSize,
              color: AppColors.ink(isDark),
            ),
          ),
          const Gap(AppSpacing.space8),
          AppText(
            'Flutter & Mobile Product Engineer',
            style: AppTextStyles.heroSubtitle(
              fontSize: roleSize,
              color: AppColors.inkMuted(isDark),
            ),
          ),
        ],
        const Gap(AppSpacing.space16),
        AppText(
          'I architect and ship production Flutter applications using Clean Architecture, BLoC/Cubit, and reliable REST & Firebase integrations — engineered to feel native on every screen.',
          style: AppTextStyles.heroBio(
            fontSize: isMobile ? 14.5 : 16.0,
            color: AppColors.inkMuted(isDark),
          ),
        ),
        const Gap(AppSpacing.space24),
        _buildActionButtons(
          context: context,
          isMobile: isMobile,
          isDark: isDark,
          disableAnimations: disableAnimations,
        ),
        const Gap(AppSpacing.space32),
        _buildProofStrip(isDark, isMobile: isMobile),
      ],
    );

    if (reduceAmbient) return content;

    final released = introReleased;
    return content
        .animate(target: released ? 1.0 : 0.0)
        .fadeIn(duration: StudioMotion.reveal, curve: StudioMotion.easeOut)
        .moveY(begin: 14, end: 0, duration: StudioMotion.reveal, curve: StudioMotion.easeOut);
  }

  Widget _buildAvailabilityRow(bool isDark, bool disableAnimations) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        StudioLiveDot(
          disableAnimations: disableAnimations,
          color: AppColors.liveIndicator,
        ),
        const Gap(AppSpacing.space8),
        Flexible(
          child: AppText(
            'Available for full-time & freelance roles',
            style: AppTextStyles.labelMedium.copyWith(
              fontSize: 13.0,
              fontWeight: FontWeight.w500,
            ),
            color: AppColors.inkMuted(isDark),
            maxLines: 2,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons({
    required BuildContext context,
    required bool isMobile,
    required bool isDark,
    required bool disableAnimations,
  }) {
    final double height = isMobile ? 48.0 : 54.0;

    return Wrap(
      spacing: AppSpacing.space12,
      runSpacing: AppSpacing.space12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        _PrimaryWorkButton(
          height: height,
          isMobile: isMobile,
          isDark: isDark,
          onTap: onCheckOutTap,
        ),
        DownloadCvButton(
          onTap: () => _launchURL(_cvUrl),
          isMobile: isMobile,
          isDarkMode: isDark,
          disableAnimations: disableAnimations,
        ),
      ],
    );
  }

  Widget _buildProofStrip(bool isDark, {required bool isMobile}) {
    final items = const [
      (label: 'Current Role', value: 'Flutter Dev at Serv5'),
      (label: 'Published Apps', value: 'Google Play & App Store'),
      (label: 'Location', value: 'Cairo, Egypt'),
    ];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.only(top: AppSpacing.space20),
      decoration: BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.hairline(isDark)),
        ),
      ),
      child: Wrap(
        spacing: isMobile ? AppSpacing.space20 : AppSpacing.space40,
        runSpacing: AppSpacing.space16,
        children: items.map((item) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              AppText(
                item.label,
                style: AppTextStyles.labelSmall.copyWith(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w500,
                ),
                color: AppColors.inkSubtle(isDark),
              ),
              const Gap(4),
              AppText(
                item.value,
                style: AppTextStyles.titleSmall.copyWith(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w600,
                ),
                color: AppColors.ink(isDark),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCompactSocials(bool isDark) {
    return Wrap(
      spacing: AppSpacing.space8,
      runSpacing: AppSpacing.space8,
      children: [
        _SocialMiniButton(
          icon: FontAwesomeIcons.github,
          tooltip: 'GitHub',
          isDark: isDark,
          onTap: () => _launchURL('https://github.com/AliMoo-space'),
        ),
        _SocialMiniButton(
          icon: FontAwesomeIcons.linkedinIn,
          tooltip: 'LinkedIn',
          isDark: isDark,
          onTap: () =>
              _launchURL('https://www.linkedin.com/in/ali-flutter-dev/'),
        ),
        _SocialMiniButton(
          icon: FontAwesomeIcons.whatsapp,
          tooltip: 'WhatsApp',
          isDark: isDark,
          onTap: () => _launchURL('https://wa.me/201551713043'),
        ),
      ],
    );
  }
}

class _PrimaryWorkButton extends StatefulWidget {
  final double height;
  final bool isMobile;
  final bool isDark;
  final VoidCallback onTap;

  const _PrimaryWorkButton({
    required this.height,
    required this.isMobile,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_PrimaryWorkButton> createState() => _PrimaryWorkButtonState();
}

class _PrimaryWorkButtonState extends State<_PrimaryWorkButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final bg = AppColors.brand(widget.isDark);
    final fg = AppColors.onBrand(widget.isDark);

    return StudioPressScale(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: AnimatedContainer(
          duration: StudioMotion.duration(context, StudioMotion.fast),
          curve: StudioMotion.easeOut,
          height: widget.height,
          decoration: BoxDecoration(
            color: _isHovered ? bg.withValues(alpha: 0.9) : bg,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
          ),
          child: Material(
            color: AppColors.transparent,
            child: InkWell(
              onTap: widget.onTap,
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: widget.isMobile ? 18.0 : 24.0,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppText(
                      'Selected Work',
                      style: AppTextStyles.titleSmall.copyWith(
                        fontSize: widget.isMobile ? 14.5 : 15.5,
                        fontWeight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    const Gap(AppSpacing.space8),
                    StudioIconNudge(
                      active: _isHovered,
                      offset: const Offset(0, 2.5),
                      child: Icon(
                        Icons.south_rounded,
                        size: 16,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Download CV button engineered to preserve identical dimensions across
/// light theme, dark theme, and hover states without layout shift.
class DownloadCvButton extends StatefulWidget {
  final VoidCallback onTap;
  final bool? isMobile;
  final bool? isDarkMode;
  final bool? disableAnimations;

  const DownloadCvButton({
    super.key,
    required this.onTap,
    this.isMobile,
    this.isDarkMode,
    this.disableAnimations,
  });

  @override
  State<DownloadCvButton> createState() => _DownloadCvButtonState();
}

class _DownloadCvButtonState extends State<DownloadCvButton> {
  bool _isHovered = false;
  bool _isFocused = false;

  @override
  Widget build(BuildContext context) {
    final isDark =
        widget.isDarkMode ?? (Theme.of(context).brightness == Brightness.dark);
    final isMobile =
        widget.isMobile ?? StudioLayout.isMobile(MediaQuery.sizeOf(context).width);
    final disableAnimations =
        widget.disableAnimations ?? MediaQuery.of(context).disableAnimations;
    final active = _isHovered || _isFocused;

    final double height = isMobile ? 48.0 : 54.0;
    final Color backgroundColor =
        active ? AppColors.elevated(isDark) : AppColors.card(isDark);
    final Color borderColor =
        active ? AppColors.brand(isDark) : AppColors.hairlineStrong(isDark);
    final Color foregroundColor =
        active ? AppColors.brand(isDark) : AppColors.ink(isDark);

    return Semantics(
      button: true,
      label: 'Download CV',
      enabled: true,
      child: StudioPressScale(
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: Focus(
            onFocusChange: (focused) => setState(() => _isFocused = focused),
            child: AnimatedContainer(
              duration: disableAnimations
                  ? Duration.zero
                  : const Duration(milliseconds: 180),
              curve: Curves.easeOutCubic,
              height: height,
              decoration: BoxDecoration(
                color: backgroundColor,
                borderRadius: BorderRadius.circular(AppRadius.radius12),
                border: Border.all(color: borderColor, width: 1.2),
              ),
              child: Material(
                color: AppColors.transparent,
                child: InkWell(
                  onTap: widget.onTap,
                  borderRadius: BorderRadius.circular(AppRadius.radius12),
                  hoverColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  child: Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isMobile ? 18.0 : 24.0,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        StudioIconNudge(
                          active: active,
                          offset: const Offset(0, 1.8),
                          child: Icon(
                            Icons.download_rounded,
                            size: isMobile ? 16.0 : 17.5,
                            color: foregroundColor,
                          ),
                        ),
                        const Gap(AppSpacing.space8),
                        AppText(
                          'Download CV',
                          style: AppTextStyles.titleSmall.copyWith(
                            fontSize: isMobile ? 14.5 : 15.5,
                            fontWeight: FontWeight.w600,
                            color: foregroundColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Editorial studio portrait frame showcasing the formal portrait with
/// clean architectural bezel and integrated social quick-links on desktop.
class ProfilePhotoHero extends StatefulWidget {
  final Size size;
  final bool isMobile;
  final bool isDarkMode;
  final bool disableAnimations;
  final ValueChanged<String>? onSocialTap;

  const ProfilePhotoHero({
    super.key,
    required this.size,
    required this.isMobile,
    required this.isDarkMode,
    required this.disableAnimations,
    this.onSocialTap,
  });

  @override
  State<ProfilePhotoHero> createState() => _ProfilePhotoHeroState();
}

class _ProfilePhotoHeroState extends State<ProfilePhotoHero> {
  bool _isHovered = false;

  Future<void> _openUrl(String url) async {
    if (widget.onSocialTap != null) {
      widget.onSocialTap!(url);
      return;
    }
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.platformDefault);
    } catch (e) {
      debugPrint('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = widget.isMobile;
    final isDark = widget.isDarkMode;
    final isDesktop = StudioLayout.isDesktop(widget.size.width);

    if (isMobile) {
      final double w = widget.size.width < 360 ? 102.0 : 112.0;
      final double h = widget.size.width < 360 ? 124.0 : 136.0;

      return MouseRegion(
        cursor: SystemMouseCursors.click,
        child: GestureDetector(
          onTap: () => showProfilePhotoViewer(
            context,
            imageAsset: _formalPortraitAsset,
          ),
          child: Container(
            width: w,
            height: h,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: AppColors.card(isDark),
              borderRadius: BorderRadius.circular(AppRadius.radius16),
              border: Border.all(color: AppColors.hairline(isDark)),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.radius12),
              child: const StudioFadeAssetImage(
                assetPath: _formalPortraitAsset,
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                cacheWidth: 360,
              ),
            ),
          ),
        ),
      );
    }

    final double frameWidth = isDesktop
        ? (widget.size.width * 0.28).clamp(350.0, 440.0)
        : 240.0;
    final double photoHeight = isDesktop
        ? (frameWidth * 1.12).clamp(390.0, 485.0)
        : 278.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppRadius.radius20),
      child: StudioCursorSheen(
        sheenColor: isDark ? Colors.white : AppColors.brand(isDark),
        maxAlpha: isDark ? 0.06 : 0.05,
        radius: 260,
        child: Container(
          width: frameWidth,
          padding: const EdgeInsets.all(AppSpacing.space12),
          decoration: BoxDecoration(
            color: AppColors.card(isDark),
            borderRadius: BorderRadius.circular(AppRadius.radius20),
            border: Border.all(
              color: _isHovered
                  ? AppColors.hairlineStrong(isDark)
                  : AppColors.hairline(isDark),
            ),
            boxShadow: isDark
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.32),
                      blurRadius: 28,
                      offset: const Offset(0, 14),
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.06),
                      blurRadius: 24,
                      offset: const Offset(0, 10),
                    ),
                  ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              MouseRegion(
                cursor: SystemMouseCursors.click,
                onEnter: (_) => setState(() => _isHovered = true),
                onExit: (_) => setState(() => _isHovered = false),
                child: GestureDetector(
                  onTap: () => showProfilePhotoViewer(
                    context,
                    imageAsset: _formalPortraitAsset,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    height: photoHeight,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.radius12),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          AnimatedScale(
                            scale: (_isHovered && !widget.disableAnimations)
                                ? 1.028
                                : 1.0,
                            duration: StudioMotion.duration(
                              context,
                              const Duration(milliseconds: 300),
                            ),
                            curve: StudioMotion.easeOut,
                            child: const StudioFadeAssetImage(
                              assetPath: _formalPortraitAsset,
                              fit: BoxFit.cover,
                              alignment: Alignment(0, -0.35),
                              cacheWidth: 880,
                            ),
                          ),
                          Positioned(
                            top: 10,
                            right: 10,
                            child: AnimatedOpacity(
                              opacity: _isHovered ? 1.0 : 0.0,
                              duration: StudioMotion.duration(
                                context,
                                StudioMotion.fast,
                              ),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.58),
                                  borderRadius:
                                      BorderRadius.circular(AppRadius.radius8),
                                  border: Border.all(
                                    color: Colors.white.withValues(alpha: 0.2),
                                  ),
                                ),
                                child: const Icon(
                                  Icons.open_in_full_rounded,
                                  size: 15,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              if (isDesktop) ...[
                const Gap(AppSpacing.space12),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AppText(
                              'B.Sc. Computer Science',
                              style: AppTextStyles.labelMedium.copyWith(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w600,
                              ),
                              color: AppColors.ink(isDark),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const Gap(2),
                            AppText(
                              'Flutter & Clean Architecture',
                              style: AppTextStyles.labelSmall.copyWith(
                                fontSize: 12.0,
                              ),
                              color: AppColors.inkSubtle(isDark),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const Gap(AppSpacing.space8),
                      _SocialMiniButton(
                        icon: FontAwesomeIcons.github,
                        tooltip: 'GitHub',
                        isDark: isDark,
                        onTap: () => _openUrl('https://github.com/AliMoo-space'),
                      ),
                      const Gap(6),
                      _SocialMiniButton(
                        icon: FontAwesomeIcons.linkedinIn,
                        tooltip: 'LinkedIn',
                        isDark: isDark,
                        onTap: () => _openUrl(
                          'https://www.linkedin.com/in/ali-flutter-dev/',
                        ),
                      ),
                      const Gap(6),
                      _SocialMiniButton(
                        icon: FontAwesomeIcons.whatsapp,
                        tooltip: 'WhatsApp',
                        isDark: isDark,
                        onTap: () => _openUrl('https://wa.me/201551713043'),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SocialMiniButton extends StatefulWidget {
  final dynamic icon;
  final String tooltip;
  final bool isDark;
  final VoidCallback onTap;

  const _SocialMiniButton({
    required this.icon,
    required this.tooltip,
    required this.isDark,
    required this.onTap,
  });

  @override
  State<_SocialMiniButton> createState() => _SocialMiniButtonState();
}

class _SocialMiniButtonState extends State<_SocialMiniButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: widget.tooltip,
      child: StudioPressScale(
        pressedScale: 0.94,
        child: MouseRegion(
          cursor: SystemMouseCursors.click,
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          child: GestureDetector(
            onTap: widget.onTap,
            child: AnimatedContainer(
              duration: StudioMotion.duration(context, StudioMotion.fast),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: _isHovered
                    ? AppColors.brandTint(widget.isDark)
                    : AppColors.panel(widget.isDark),
                borderRadius: BorderRadius.circular(AppRadius.radius8),
                border: Border.all(
                  color: _isHovered
                      ? AppColors.brandBorder(widget.isDark)
                      : AppColors.hairline(widget.isDark),
                ),
              ),
              child: Center(
                child: FaIcon(
                  widget.icon,
                  size: 14.5,
                  color: _isHovered
                      ? AppColors.brand(widget.isDark)
                      : AppColors.inkMuted(widget.isDark),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
