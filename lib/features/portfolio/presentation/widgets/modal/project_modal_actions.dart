import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_button.dart';
import 'package:portfolio/core/design_system/widgets/media/app_icon.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';
import 'package:portfolio/core/utils/external_url_launcher.dart';
import 'package:portfolio/features/portfolio/data/models/project_model.dart';

class _ModalActionSpec {
  const _ModalActionSpec({
    required this.label,
    required this.icon,
    required this.iconSize,
    required this.url,
  });

  final String label;
  final AppIconData icon;
  final double iconSize;
  final String url;
}

class ProjectModalActions extends StatelessWidget {
  const ProjectModalActions({super.key, required this.project});

  final ProjectModel project;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final actions = <_ModalActionSpec>[
      if (project.appStoreUrl != null)
        _ModalActionSpec(
          label: 'Open on App Store',
          icon: const AppIconData.fa(FontAwesomeIcons.appStoreIos),
          iconSize: 16,
          url: project.appStoreUrl!,
        ),
      if (project.playStoreUrl != null)
        _ModalActionSpec(
          label: 'Open on Google Play',
          icon: const AppIconData.fa(FontAwesomeIcons.googlePlay),
          iconSize: 15,
          url: project.playStoreUrl!,
        ),
      if (project.htmlUrl.isNotEmpty)
        _ModalActionSpec(
          label: 'View Source on GitHub',
          icon: const AppIconData.fa(FontAwesomeIcons.github),
          iconSize: 16,
          url: project.htmlUrl,
        ),
    ];

    if (actions.isEmpty) return const SizedBox.shrink();

    Widget buildButton(_ModalActionSpec spec, {required bool isPrimary}) {
      return AppButton(
        text: spec.label,
        height: 46,
        variant:
            isPrimary ? AppButtonVariant.primary : AppButtonVariant.outlined,
        leading: AppIcon(
          spec.icon,
          size: spec.iconSize,
          color: isPrimary ? studio.onBrand : studio.ink,
        ),
        onPressed: () => openExternalUrl(spec.url),
      );
    }

    if (actions.length == 1) {
      return buildButton(actions.first, isPrimary: true);
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final stackVertically = actions.length >= 3
            ? constraints.maxWidth < 580
            : constraints.maxWidth < 420;

        if (stackVertically) {
          return Column(
            children: [
              for (int i = 0; i < actions.length; i++) ...[
                if (i > 0) const Gap(AppSpacing.space8),
                buildButton(actions[i], isPrimary: i == 0),
              ],
            ],
          );
        }

        return Row(
          children: [
            for (int i = 0; i < actions.length; i++) ...[
              if (i > 0) const Gap(AppSpacing.space12),
              Expanded(child: buildButton(actions[i], isPrimary: i == 0)),
            ],
          ],
        );
      },
    );
  }
}
