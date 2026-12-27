import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/viewport_reveal.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/chips/studio_badges.dart';
import 'package:portfolio/core/design_system/widgets/layout/app_card.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/catalog/portfolio_catalog.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/contact_invitation_panel.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/contact_tile.dart';
import 'package:portfolio/features/portfolio/presentation/sections/contact/portfolio_footer.dart';

export 'contact_tile.dart' show ContactTile;

class ContactSection extends StatelessWidget {
  const ContactSection({super.key, this.onBackToTop});

  final VoidCallback? onBackToTop;

  @override
  Widget build(BuildContext context) {
    final width = context.viewportWidth;
    final isMobile = StudioLayout.isMobile(width);
    final studio = context.studio;
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return Container(
      width: double.infinity,
      color: studio.canvas,
      padding: EdgeInsets.only(
        top: verticalPad,
        bottom: isMobile ? AppSpacing.space32 : AppSpacing.space48,
      ),
      child: StudioContainer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            StudioScrollReveal(
              offsetY: 16,
              child: AppCard(
                borderRadius: AppRadius.radius20,
                boxShadow: studio.cardShadow(blurRadius: 16, offsetY: 6),
                padding: EdgeInsets.all(
                  isMobile ? AppSpacing.space20 : AppSpacing.space40,
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final leftColumn =
                        ContactInvitationPanel(isMobile: isMobile);
                    final rightColumn = _buildDirectory(context);

                    if (constraints.maxWidth >= 780) {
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
                        const StudioDividerLine(),
                        const Gap(AppSpacing.space24),
                        rightColumn,
                      ],
                    );
                  },
                ),
              ),
            ),
            Gap(isMobile ? AppSpacing.space32 : AppSpacing.space48),
            PortfolioFooter(isMobile: isMobile, onBackToTop: onBackToTop),
          ],
        ),
      ),
    );
  }

  Widget _buildDirectory(BuildContext context) {
    final studio = context.studio;
    final channels = PortfolioCatalog.profile.contactChannels;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const StudioSectionLabel(label: 'Direct channels'),
        const Gap(AppSpacing.space12),
        Container(
          decoration: BoxDecoration(
            color: studio.panel,
            borderRadius: BorderRadius.circular(AppRadius.radius12),
            border: Border.all(color: studio.hairline),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (int i = 0; i < channels.length; i++) ...[
                if (i > 0) const StudioDividerLine(),
                ContactTile(
                  icon: channels[i].icon,
                  label: channels[i].label,
                  value: channels[i].value,
                  onTap: () => openExternalUrl(channels[i].url),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
