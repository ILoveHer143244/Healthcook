import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Phone layout or web (desktop) layout.
///
/// The same screens run on the phone and in the browser. From [kWideBreakpoint] pixels wide, the app uses the
/// Figma web layout: the sidebar instead of the bottom bar, and wider pages (grids instead of lists).
/// Below it (phones, a narrow browser window) everything stays exactly as on the phone.
const kWideBreakpoint = 900.0;

bool isWide(BuildContext context) => MediaQuery.sizeOf(context).width >= kWideBreakpoint;

/// A scrolling page. On the phone it is a ListView with [padding]. On a wide window the content is
/// centered and at most [maxWidth] wide, with more space around it.
class PageList extends StatelessWidget {
  const PageList({
    super.key,
    required this.padding,
    required this.children,
    this.maxWidth = 1100,
  });

  final EdgeInsets padding;
  final List<Widget> children;
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    if (!isWide(context)) return ListView(padding: padding, children: children);
    return LayoutBuilder(builder: (context, constraints) {
      final side = math.max(32.0, (constraints.maxWidth - maxWidth) / 2);
      return ListView(
        padding: EdgeInsets.fromLTRB(side, math.max(padding.top, 32), side, math.max(padding.bottom, 40)),
        children: children,
      );
    });
  }
}

/// Cards side by side on a wide window ([columns] per row, fewer when there is not enough room),
/// one under the other on the phone.
class CardGrid extends StatelessWidget {
  const CardGrid({
    super.key,
    required this.children,
    this.columns = 3,
    this.spacing = 20,
    this.minCardWidth = 240,
    this.phoneGap = 16,
  });

  final List<Widget> children;
  final int columns;
  final double spacing;
  final double minCardWidth;

  /// Space under each card on the phone.
  final double phoneGap;

  @override
  Widget build(BuildContext context) {
    if (!isWide(context)) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final c in children) Padding(padding: EdgeInsets.only(bottom: phoneGap), child: c),
        ],
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      final fit = ((constraints.maxWidth + spacing) / (minCardWidth + spacing)).floor();
      final perRow = fit.clamp(1, columns);
      final width = (constraints.maxWidth - spacing * (perRow - 1)) / perRow;
      return Padding(
        padding: EdgeInsets.only(bottom: spacing),
        child: Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [for (final c in children) SizedBox(width: width, child: c)],
        ),
      );
    });
  }
}
