import 'package:flutter/widgets.dart';

import 'shad_breakpoints.dart';

/// Pads [child] by the on-screen keyboard height (`MediaQuery.viewInsets`)
/// so centered modals, sheets, and drawers move above the keyboard on
/// Android and iOS instead of being covered by it.
class ShadKeyboardInsets extends StatelessWidget {
  const ShadKeyboardInsets({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 120),
  });

  final Widget child;
  final Duration duration;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.maybeViewInsetsOf(context) ?? EdgeInsets.zero;
    return AnimatedPadding(
      duration: duration,
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: insets.bottom),
      child: MediaQuery.removeViewInsets(
        context: context,
        removeBottom: true,
        child: child,
      ),
    );
  }
}

/// Footer action row used by dialogs and alert dialogs, matching shadcn/ui's
/// `flex flex-col-reverse gap-2 sm:flex-row sm:justify-end`.
///
/// When the window is narrower than [breakpoint] (phones), the actions are
/// stacked vertically, stretched to full width, and in reverse order so the
/// primary action sits on top. On wider windows they render in a row with
/// [mainAxisAlignment]. If a row still does not fit (for example long
/// labels on a narrow desktop window), the actions wrap onto a new line
/// instead of overflowing.
class ShadResponsiveActions extends StatelessWidget {
  const ShadResponsiveActions({
    super.key,
    required this.children,
    this.gap = 8.0,
    this.mainAxisAlignment = MainAxisAlignment.end,
    this.breakpoint = ShadBreakpoints.sm,
    this.stackOnMobile = true,
    this.expandInRow = false,
  });

  final List<Widget> children;
  final double gap;
  final MainAxisAlignment mainAxisAlignment;

  /// Window width below which the actions stack vertically.
  final double breakpoint;

  /// Set to `false` to always keep a row layout (it still stacks if the row
  /// cannot fit).
  final bool stackOnMobile;

  /// Gives every action an equal share of the row (`grid-cols-2`).
  final bool expandInRow;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final windowWidth = MediaQuery.maybeSizeOf(context)?.width;
    final stack =
        stackOnMobile && windowWidth != null && windowWidth < breakpoint;
    if (stack) return _buildColumn();

    if (expandInRow) {
      return Row(
        spacing: gap,
        children: [for (final child in children) Expanded(child: child)],
      );
    }

    // A Wrap behaves like a row but moves actions to a new line instead of
    // overflowing when the labels do not fit (narrow desktop windows).
    return Wrap(
      alignment: switch (mainAxisAlignment) {
        MainAxisAlignment.start => WrapAlignment.start,
        MainAxisAlignment.end => WrapAlignment.end,
        MainAxisAlignment.center => WrapAlignment.center,
        MainAxisAlignment.spaceBetween => WrapAlignment.spaceBetween,
        MainAxisAlignment.spaceAround => WrapAlignment.spaceAround,
        MainAxisAlignment.spaceEvenly => WrapAlignment.spaceEvenly,
      },
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: gap,
      runSpacing: gap,
      children: children,
    );
  }

  Widget _buildColumn() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: gap,
      children: children.reversed.toList(growable: false),
    );
  }
}

/// Lets a horizontal row of controls (button groups, toggle groups, tabs,
/// pagination) scroll sideways instead of overflowing when it is wider than
/// the screen, e.g. on 320px phones.
///
/// Unlike a bare [SingleChildScrollView], it does not clip while the content
/// fits, so focus rings and shadows that extend past the row stay visible.
class ShadOverflowScroll extends StatefulWidget {
  const ShadOverflowScroll({
    super.key,
    required this.child,
    this.scrollDirection = Axis.horizontal,
    this.controller,
  });

  final Widget child;
  final Axis scrollDirection;
  final ScrollController? controller;

  @override
  State<ShadOverflowScroll> createState() => _ShadOverflowScrollState();
}

class _ShadOverflowScrollState extends State<ShadOverflowScroll> {
  bool _overflowing = false;

  bool _handleMetrics(ScrollMetricsNotification notification) {
    final overflowing = notification.metrics.maxScrollExtent > 0.0;
    if (overflowing != _overflowing) {
      setState(() => _overflowing = overflowing);
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    return NotificationListener<ScrollMetricsNotification>(
      onNotification: _handleMetrics,
      child: SingleChildScrollView(
        scrollDirection: widget.scrollDirection,
        controller: widget.controller,
        clipBehavior: _overflowing ? Clip.hardEdge : Clip.none,
        child: widget.child,
      ),
    );
  }
}
