import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_button.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';

Future<void> showMobileNavSheet(
  BuildContext context, {
  required PortfolioSection activeSection,
  required ValueChanged<PortfolioSection> onSectionTap,
}) {
  final disableAnimations = context.disableAnimations;

  return showModalBottomSheet<void>(
    context: context,
    backgroundColor: AppColors.transparent,
    isScrollControlled: true,
    sheetAnimationStyle: AnimationStyle(
      duration: disableAnimations ? Duration.zero : StudioMotion.modal,
      reverseDuration: disableAnimations ? Duration.zero : StudioMotion.fast,
      curve: StudioMotion.easeOut,
    ),
    builder: (modalContext) {
      final studio = modalContext.studio;
      const items = [
        (section: PortfolioSection.hero, label: 'Overview'),
        (section: PortfolioSection.projects, label: 'Selected Work'),
        (section: PortfolioSection.about, label: 'About & Experience'),
        (section: PortfolioSection.skills, label: 'Technical Stack'),
        (section: PortfolioSection.contact, label: 'Contact'),
      ];

      return Container(
        decoration: BoxDecoration(
          color: studio.card,
          borderRadius: const BorderRadius.vertical(
            top: Radius.circular(AppRadius.radius20),
          ),
          border: Border(top: BorderSide(color: studio.hairline)),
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
                    color: studio.hairlineStrong,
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
                    color: studio.ink,
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close_rounded,
                      size: 20,
                      color: studio.inkMuted,
                    ),
                    onPressed: () => Navigator.of(modalContext).pop(),
                    tooltip: 'Close menu',
                  ),
                ],
              ),
              const Gap(AppSpacing.space8),
              for (final item in items)
                _MobileNavItem(
                  label: item.label,
                  isActive: activeSection == item.section,
                  onTap: () {
                    Navigator.of(modalContext).pop();
                    onSectionTap(item.section);
                  },
                ),
              const Gap(AppSpacing.space12),
              const StudioDividerLine(),
              const Gap(AppSpacing.space12),
              AppButton(
                text: 'Download CV',
                variant: AppButtonVariant.outlined,
                height: 46,
                leading: Icon(
                  Icons.download_rounded,
                  size: 18,
                  color: studio.ink,
                ),
                onPressed: () {
                  Navigator.of(modalContext).pop();
                  openExternalUrl(PortfolioCatalog.profile.cvUrl);
                },
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MobileNavItem extends StatelessWidget {
  const _MobileNavItem({
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    return Material(
      color: AppColors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.radius8),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 13),
          decoration: BoxDecoration(
            color: isActive ? studio.brandTint : AppColors.transparent,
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
                  color: isActive ? studio.brand : studio.ink,
                ),
              ),
              if (isActive)
                Container(
                  width: 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: studio.brand,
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
