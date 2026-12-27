import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/widgets/buttons/app_icon_button.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

/// Opens a full-screen pinch-to-zoom viewer for profile photos and project screenshots.
Future<void> showAppImageViewer(
  BuildContext context, {
  Uint8List? bytes,
  String? imageUrl,
  String? imageAsset,
  Map<String, String>? httpHeaders,
}) {
  final disableAnimations = context.disableAnimations;

  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close image',
    barrierColor: Colors.black87,
    transitionDuration:
        disableAnimations ? Duration.zero : StudioMotion.normal,
    transitionBuilder: (context, animation, secondaryAnimation, child) {
      if (disableAnimations) return child;
      final curved = CurvedAnimation(
        parent: animation,
        curve: StudioMotion.easeOut,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: Transform.scale(
          scale: 0.94 + (curved.value * 0.06),
          child: child,
        ),
      );
    },
    pageBuilder: (context, animation, secondaryAnimation) {
      final screenSize = MediaQuery.sizeOf(context);
      final Widget image;

      if (bytes != null) {
        image = Image.memory(bytes, fit: BoxFit.contain);
      } else if (imageAsset != null) {
        image = Image.asset(
          imageAsset,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: AppColors.white,
            size: 64,
          ),
        );
      } else {
        image = Image.network(
          imageUrl ?? '',
          headers: httpHeaders,
          fit: BoxFit.contain,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image_outlined,
            color: AppColors.white,
            size: 64,
          ),
        );
      }

      return Dialog(
        backgroundColor: AppColors.transparent,
        insetPadding: const EdgeInsets.all(AppSpacing.space24),
        child: Stack(
          alignment: Alignment.center,
          children: [
            InteractiveViewer(
              minScale: 0.8,
              maxScale: 4,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: screenSize.width - 48.0,
                  maxHeight: screenSize.height - 48.0,
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.radius16),
                  child: image,
                ),
              ),
            ),
            Positioned(
              top: 0,
              right: 0,
              child: AppIconButton(
                variant: AppIconButtonVariant.ghost,
                backgroundColor: Colors.black.withValues(alpha: 0.55),
                foregroundColor: AppColors.white,
                borderColor: Colors.white.withValues(alpha: 0.22),
                size: 42,
                iconSize: 20,
                tooltip: 'Close image',
                onPressed: () => Navigator.of(context).pop(),
                icon: Icons.close_rounded,
              ),
            ),
          ],
        ),
      );
    },
  );
}
