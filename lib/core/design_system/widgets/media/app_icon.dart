import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

/// Strongly typed icon descriptor supporting both Material [IconData] and
/// FontAwesome [FaIconData] without falling back to `dynamic`.
@immutable
sealed class AppIconData {
  const AppIconData();

  const factory AppIconData.material(IconData icon) = MaterialAppIconData;
  const factory AppIconData.fa(FaIconData icon) = FontAwesomeAppIconData;
}

final class MaterialAppIconData extends AppIconData {
  const MaterialAppIconData(this.icon);

  final IconData icon;
}

final class FontAwesomeAppIconData extends AppIconData {
  const FontAwesomeAppIconData(this.icon);

  final FaIconData icon;
}

/// Renders either a Material [Icon] or a FontAwesome [FaIcon] from [AppIconData].
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
  });

  final AppIconData icon;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return switch (icon) {
      MaterialAppIconData(:final icon) => Icon(icon, size: size, color: color),
      FontAwesomeAppIconData(:final icon) =>
        FaIcon(icon, size: size, color: color),
    };
  }
}
