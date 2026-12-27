import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

import 'package:portfolio/core/design_system/colors/app_colors.dart';
import 'package:portfolio/core/design_system/motion/motion_tokens.dart';
import 'package:portfolio/core/design_system/motion/studio_interactions.dart';
import 'package:portfolio/core/design_system/spacing/app_radius.dart';
import 'package:portfolio/core/design_system/spacing/app_spacing.dart';
import 'package:portfolio/core/design_system/typography/app_text_styles.dart';
import 'package:portfolio/core/design_system/widgets/layout/studio_layout.dart';
import 'package:portfolio/core/design_system/widgets/text/app_text.dart';
import 'package:portfolio/core/extensions/theme_context_extension.dart';

class SlidingNavGroup extends StatefulWidget {
  const SlidingNavGroup({
    super.key,
    required this.activeSection,
    required this.onSectionTap,
  });

  final PortfolioSection activeSection;
  final ValueChanged<PortfolioSection> onSectionTap;

  @override
  State<SlidingNavGroup> createState() => _SlidingNavGroupState();
}

class _SlidingNavGroupState extends State<SlidingNavGroup> {
  static const _items = [
    (section: PortfolioSection.projects, label: 'Work'),
    (section: PortfolioSection.about, label: 'About'),
    (section: PortfolioSection.skills, label: 'Stack'),
    (section: PortfolioSection.contact, label: 'Contact'),
  ];

  final GlobalKey _rowKey = GlobalKey();
  late final Map<PortfolioSection, GlobalKey> _itemKeys = {
    for (final item in _items) item.section: GlobalKey(),
  };

  double _pillLeft = 0;
  double _pillWidth = 0;
  bool _hasPill = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _measureActivePill());
  }

  @override
  void didUpdateWidget(covariant SlidingNavGroup oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.activeSection != widget.activeSection) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _measureActivePill());
    }
  }

  void _measureActivePill() {
    if (!mounted) return;
    final activeKey = _itemKeys[widget.activeSection];
    if (activeKey == null) {
      if (_hasPill) setState(() => _hasPill = false);
      return;
    }

    final rowBox = _rowKey.currentContext?.findRenderObject() as RenderBox?;
    final itemBox = activeKey.currentContext?.findRenderObject() as RenderBox?;
    if (rowBox == null ||
        itemBox == null ||
        !rowBox.hasSize ||
        !itemBox.hasSize) {
      return;
    }

    final offset = itemBox.localToGlobal(Offset.zero, ancestor: rowBox);
    final nextWidth = itemBox.size.width;
    if (!_hasPill ||
        (offset.dx - _pillLeft).abs() > 0.5 ||
        (nextWidth - _pillWidth).abs() > 0.5) {
      setState(() {
        _pillLeft = offset.dx;
        _pillWidth = nextWidth;
        _hasPill = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final pillDuration = StudioMotion.duration(context, StudioMotion.normal);

    return Stack(
      alignment: Alignment.centerLeft,
      children: [
        AnimatedPositioned(
          duration: pillDuration,
          curve: StudioMotion.easeOut,
          left: _pillLeft,
          top: 0,
          bottom: 0,
          width: _pillWidth,
          child: IgnorePointer(
            child: AnimatedOpacity(
              duration: StudioMotion.duration(context, StudioMotion.fast),
              opacity: _hasPill ? 1.0 : 0.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: studio.brandTint,
                  borderRadius: BorderRadius.circular(AppRadius.radius8),
                ),
              ),
            ),
          ),
        ),
        Row(
          key: _rowKey,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (int i = 0; i < _items.length; i++) ...[
              if (i > 0) const Gap(AppSpacing.space4),
              _NavLink(
                key: _itemKeys[_items[i].section],
                label: _items[i].label,
                isActive: widget.activeSection == _items[i].section,
                showOwnActiveFill: !_hasPill,
                onTap: () => widget.onSectionTap(_items[i].section),
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _NavLink extends StatefulWidget {
  const _NavLink({
    super.key,
    required this.label,
    required this.isActive,
    required this.showOwnActiveFill,
    required this.onTap,
  });

  final String label;
  final bool isActive;
  final bool showOwnActiveFill;
  final VoidCallback onTap;

  @override
  State<_NavLink> createState() => _NavLinkState();
}

class _NavLinkState extends State<_NavLink> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final studio = context.studio;
    final highlighted = widget.isActive || _isHovered;

    return StudioPressScale(
      pressedScale: 0.96,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: StudioMotion.duration(context, StudioMotion.fast),
            curve: StudioMotion.easeOut,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: widget.isActive && widget.showOwnActiveFill
                  ? studio.brandTint
                  : (!widget.isActive && _isHovered
                      ? studio.elevated
                      : AppColors.transparent),
              borderRadius: BorderRadius.circular(AppRadius.radius8),
            ),
            child: AppText(
              widget.label,
              style: AppTextStyles.navItem(
                fontSize: 14.5,
                fontWeight:
                    widget.isActive ? FontWeight.w600 : FontWeight.w500,
                color: widget.isActive
                    ? studio.brand
                    : (highlighted ? studio.ink : studio.inkMuted),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
