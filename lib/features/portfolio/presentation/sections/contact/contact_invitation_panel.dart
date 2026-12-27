import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_button.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';

class ContactInvitationPanel extends StatefulWidget {
  const ContactInvitationPanel({super.key, required this.isMobile});

  final bool isMobile;

  @override
  State<ContactInvitationPanel> createState() => _ContactInvitationPanelState();
}

class _ContactInvitationPanelState extends State<ContactInvitationPanel> {
  bool _emailCopied = false;
  Timer? _copiedResetTimer;

  Future<void> _copyEmail() async {
    await Clipboard.setData(
      ClipboardData(text: PortfolioCatalog.profile.email),
    );
    if (!mounted) return;
    _copiedResetTimer?.cancel();
    setState(() => _emailCopied = true);
    _copiedResetTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) {
        setState(() => _emailCopied = false);
      }
    });
  }

  @override
  void dispose() {
    _copiedResetTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    const profile = PortfolioCatalog.profile;
    final isMobile = widget.isMobile;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        StudioAvailabilityBadge(label: profile.availabilityLabel),
        const Gap(AppSpacing.space16),
        Semantics(
          header: true,
          child: AppText(
            profile.contactHeadline,
            style: AppTextStyles.sectionTitle(context, color: studio.ink),
          ),
        ),
        const Gap(AppSpacing.space16),
        AppText(
          profile.contactDescription,
          style: AppTextStyles.bodyMedium.copyWith(
            fontSize: isMobile ? 14.5 : 15.5,
            height: 1.65,
          ),
          color: studio.inkMuted,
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
                color: studio.onBrand,
              ),
              onPressed: () => openExternalUrl(profile.mailtoUrl),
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
              onPressed: () => openExternalUrl(profile.whatsAppUrl),
            ),
          ],
        ),
        const Gap(AppSpacing.space16),
        _buildCopyEmailPill(context, profile.email),
      ],
    );
  }

  Widget _buildCopyEmailPill(BuildContext context, String email) {
    final studio = context.studio;

    return StudioPressScale(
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
                      alpha: studio.isDark ? 0.14 : 0.10,
                    )
                  : studio.panel,
              borderRadius: BorderRadius.circular(AppRadius.radius8),
              border: Border.all(
                color: _emailCopied
                    ? AppColors.liveIndicator.withValues(alpha: 0.4)
                    : studio.hairline,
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
                        : studio.inkMuted,
                  ),
                ),
                const Gap(8),
                Flexible(
                  child: AnimatedSwitcher(
                    duration: StudioMotion.duration(context, StudioMotion.fast),
                    transitionBuilder: (child, animation) =>
                        FadeTransition(opacity: animation, child: child),
                    child: AppText(
                      _emailCopied ? 'Copied $email' : 'Copy $email',
                      key: ValueKey<bool>(_emailCopied),
                      style: AppTextStyles.monoMeta(
                        fontSize: 12.2,
                        color: _emailCopied
                            ? AppColors.liveIndicator
                            : studio.inkMuted,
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
    );
  }
}
