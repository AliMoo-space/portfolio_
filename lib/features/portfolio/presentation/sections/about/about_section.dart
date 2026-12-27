import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/motion/viewport_reveal.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about/bio_pillars_card.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about/credentials_card.dart';
import 'package:portfolio/features/portfolio/presentation/sections/about/experience_card.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final width = context.viewportWidth;
    final isMobile = StudioLayout.isMobile(width);
    final verticalPad = StudioLayout.sectionVerticalPadding(width);

    return Container(
      width: double.infinity,
      color: context.studio.canvas,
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
            StudioScrollReveal(
              offsetY: 16,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth >= 900) {
                    return const IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 7,
                            child: BioPillarsCard(
                              isMobile: false,
                              twoColumnPillars: true,
                            ),
                          ),
                          Gap(AppSpacing.space24),
                          Expanded(
                            flex: 5,
                            child: CredentialsCard(isMobile: false),
                          ),
                        ],
                      ),
                    );
                  }

                  return Column(
                    children: [
                      BioPillarsCard(
                        isMobile: isMobile,
                        twoColumnPillars: constraints.maxWidth >= 540,
                      ),
                      const Gap(AppSpacing.space20),
                      CredentialsCard(isMobile: isMobile),
                    ],
                  );
                },
              ),
            ),
            Gap(isMobile ? AppSpacing.space24 : AppSpacing.space32),
            StudioScrollReveal(
              offsetY: 16,
              delay: const Duration(milliseconds: 60),
              child: ExperienceSection(isMobile: isMobile),
            ),
          ],
        ),
      ),
    );
  }
}
