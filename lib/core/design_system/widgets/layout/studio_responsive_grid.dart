import 'package:flutter/material.dart';
import 'package:gap/gap.dart';

/// Lightweight, zero-`shrinkWrap` responsive multi-column grid builder.
///
/// Pass [fixedColumns] when the column count is already known (e.g. inside an
/// [IntrinsicHeight] ancestor where [LayoutBuilder] is unsupported).
class StudioResponsiveGrid extends StatelessWidget {
  const StudioResponsiveGrid({
    super.key,
    required this.itemCount,
    required this.itemBuilder,
    this.columnsForWidth,
    this.fixedColumns,
    this.spacingForWidth,
    this.runSpacingForWidth,
    this.spacing = 16.0,
    this.runSpacing = 16.0,
    this.rowCrossAxisAlignment = CrossAxisAlignment.start,
  }) : assert(
          columnsForWidth != null || fixedColumns != null,
          'Provide either columnsForWidth or fixedColumns.',
        );

  final int itemCount;
  final int Function(double maxWidth)? columnsForWidth;
  final int? fixedColumns;
  final double Function(double maxWidth)? spacingForWidth;
  final double Function(double maxWidth)? runSpacingForWidth;
  final double spacing;
  final double runSpacing;
  final CrossAxisAlignment rowCrossAxisAlignment;
  final Widget Function(
    BuildContext context,
    int index,
    int column,
    int columns,
  ) itemBuilder;

  Widget _buildGrid(
    BuildContext context, {
    required int columns,
    required double colGap,
    required double rowGap,
  }) {
    final effectiveCols = columns.clamp(1, itemCount);
    if (effectiveCols == 1) {
      return Column(
        children: [
          for (int i = 0; i < itemCount; i++) ...[
            if (i > 0) Gap(rowGap),
            itemBuilder(context, i, 0, 1),
          ],
        ],
      );
    }

    final rows = <Widget>[];
    for (int i = 0; i < itemCount; i += effectiveCols) {
      if (i > 0) rows.add(Gap(rowGap));
      rows.add(
        Row(
          crossAxisAlignment: rowCrossAxisAlignment,
          children: [
            for (int col = 0; col < effectiveCols; col++) ...[
              if (col > 0) Gap(colGap),
              Expanded(
                child: (i + col) < itemCount
                    ? itemBuilder(context, i + col, col, effectiveCols)
                    : const SizedBox.shrink(),
              ),
            ],
          ],
        ),
      );
    }

    return Column(children: rows);
  }

  @override
  Widget build(BuildContext context) {
    if (itemCount <= 0) return const SizedBox.shrink();

    if (fixedColumns != null) {
      return _buildGrid(
        context,
        columns: fixedColumns!,
        colGap: spacing,
        rowGap: runSpacing,
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        return _buildGrid(
          context,
          columns: columnsForWidth!(maxWidth),
          colGap: spacingForWidth?.call(maxWidth) ?? spacing,
          rowGap: runSpacingForWidth?.call(maxWidth) ?? runSpacing,
        );
      },
    );
  }
}
