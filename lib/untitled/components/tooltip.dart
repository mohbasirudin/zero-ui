import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_portal.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

/// Where a [UuiTooltip] appears relative to its trigger.
enum UuiTooltipPlacement {
  top(ShadSide.top, ShadAlign.center),
  topStart(ShadSide.top, ShadAlign.start),
  topEnd(ShadSide.top, ShadAlign.end),
  bottom(ShadSide.bottom, ShadAlign.center),
  bottomStart(ShadSide.bottom, ShadAlign.start),
  bottomEnd(ShadSide.bottom, ShadAlign.end),
  left(ShadSide.left, ShadAlign.center),
  right(ShadSide.right, ShadAlign.center);

  const UuiTooltipPlacement(this.side, this.align);

  final ShadSide side;
  final ShadAlign align;
}

/// Untitled UI `Tooltip`.
///
/// Opens after [delay] on hover, immediately on keyboard focus, and on long
/// press for touch input. Closes on pointer exit, blur, or Escape.
///
/// ```dart
/// UuiTooltip(
///   title: 'This is a tooltip',
///   description: 'Tooltips are used to describe or identify an element.',
///   arrow: true,
///   child: const UuiIcon(UuiIcons.helpCircle),
/// )
/// ```
class UuiTooltip extends StatefulWidget {
  const UuiTooltip({
    super.key,
    required this.title,
    required this.child,
    this.description,
    this.arrow = false,
    this.delay = const Duration(milliseconds: 300),
    this.placement = UuiTooltipPlacement.top,
    this.offset = 6,
    this.isDisabled = false,
    this.isOpen,
    this.onOpenChange,
  });

  final String title;
  final String? description;

  /// Shows the small pointer arrow towards the trigger.
  final bool arrow;
  final Duration delay;
  final UuiTooltipPlacement placement;

  /// Gap between the trigger and the tooltip.
  final double offset;
  final bool isDisabled;

  /// Controlled open state; `null` lets the tooltip manage itself.
  final bool? isOpen;
  final ValueChanged<bool>? onOpenChange;
  final Widget child;

  @override
  State<UuiTooltip> createState() => _UuiTooltipState();
}

class _UuiTooltipState extends State<UuiTooltip> {
  bool _open = false;
  bool _hovered = false;
  bool _focused = false;
  Timer? _timer;

  bool get _isOpen => !widget.isDisabled && (widget.isOpen ?? _open);

  void _set(bool next) {
    _timer?.cancel();
    if (_open == next) return;
    if (next) {
      HardwareKeyboard.instance.addHandler(_onKey);
    } else {
      HardwareKeyboard.instance.removeHandler(_onKey);
    }
    setState(() => _open = next);
    widget.onOpenChange?.call(next);
  }

  bool _onKey(KeyEvent event) {
    if (event is KeyDownEvent &&
        event.logicalKey == LogicalKeyboardKey.escape &&
        _open) {
      _set(false);
      return true;
    }
    return false;
  }

  void _hover(bool hovered) {
    _hovered = hovered;
    _timer?.cancel();
    if (hovered) {
      _timer = Timer(widget.delay, () {
        if (mounted && _hovered) _set(true);
      });
    } else if (!_focused) {
      _set(false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = widget.placement.side;
    final align = widget.placement.align;
    final alignOffset = switch ((side, align)) {
      (ShadSide.top || ShadSide.bottom, ShadAlign.start) => -12.0,
      (ShadSide.top || ShadSide.bottom, ShadAlign.end) => 12.0,
      _ => 0.0,
    };
    return ShadPortal(
      open: _isOpen,
      side: side,
      align: align,
      sideOffset: widget.offset,
      alignOffset: alignOffset,
      dismissOnTapOutside: true,
      onDismiss: () => _set(false),
      dismissOnEscape: false,
      overlayBuilder: (context) => IgnorePointer(
        child: UuiTooltipContent(
          title: widget.title,
          description: widget.description,
          arrowSide: widget.arrow ? side : null,
        ),
      ),
      child: Semantics(
        tooltip: widget.description == null
            ? widget.title
            : '${widget.title}\n${widget.description}',
        child: MouseRegion(
          onEnter: (_) => _hover(true),
          onExit: (_) => _hover(false),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onFocusChange: (focused) {
              _focused = focused;
              if (focused &&
                  FocusManager.instance.highlightMode ==
                      FocusHighlightMode.traditional) {
                _set(true);
              } else if (!focused && !_hovered) {
                _set(false);
              }
            },
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onLongPress: () => _set(true),
              onLongPressEnd: (_) =>
                  _timer = Timer(const Duration(milliseconds: 1500), () {
                    if (mounted) _set(false);
                  }),
              child: widget.child,
            ),
          ),
        ),
      ),
    );
  }
}

/// The visual body of a [UuiTooltip]; usable on its own for static
/// previews.
class UuiTooltipContent extends StatefulWidget {
  const UuiTooltipContent({
    super.key,
    required this.title,
    this.description,
    this.arrowSide,
  });

  final String title;
  final String? description;

  /// Side of the trigger the tooltip is on; draws the arrow on the
  /// opposite edge. `null` hides the arrow.
  final ShadSide? arrowSide;

  @override
  State<UuiTooltipContent> createState() => _UuiTooltipContentState();
}

class _UuiTooltipContentState extends State<UuiTooltipContent>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 150),
  )..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final hasDescription = widget.description != null;
    Widget body = Container(
      constraints: const BoxConstraints(maxWidth: 320),
      padding: EdgeInsets.symmetric(
        horizontal: 12,
        vertical: hasDescription ? 12 : 8,
      ),
      decoration: BoxDecoration(
        color: c.bgPrimarySolid,
        borderRadius: BorderRadius.circular(8),
        boxShadow: UuiShadows.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Text(
            widget.title,
            style: t.xs.semibold.withColor(const Color(0xFFFFFFFF)),
          ),
          if (hasDescription)
            Text(
              widget.description!,
              style: t.xs.medium.withColor(c.tooltipSupportingText),
            ),
        ],
      ),
    );

    final side = widget.arrowSide;
    if (side != null) {
      final arrow = CustomPaint(
        size: const Size(10, 5),
        painter: _ArrowPainter(c.bgPrimarySolid),
      );
      final turns = switch (side) {
        ShadSide.top => 0,
        ShadSide.bottom => 2,
        ShadSide.left => 3,
        ShadSide.right => 1,
      };
      final rotated = RotatedBox(quarterTurns: turns, child: arrow);
      body = switch (side) {
        ShadSide.top => Column(
          mainAxisSize: MainAxisSize.min,
          children: [body, rotated],
        ),
        ShadSide.bottom => Column(
          mainAxisSize: MainAxisSize.min,
          children: [rotated, body],
        ),
        ShadSide.left => Row(
          mainAxisSize: MainAxisSize.min,
          children: [body, rotated],
        ),
        ShadSide.right => Row(
          mainAxisSize: MainAxisSize.min,
          children: [rotated, body],
        ),
      };
    }

    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce) return body;
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeOut);
    return FadeTransition(
      opacity: curve,
      child: ScaleTransition(
        scale: Tween<double>(begin: 0.95, end: 1).animate(curve),
        child: body,
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  _ArrowPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // `M0,0 L35.858,35.858 Q50,50 64.142,35.858 L100,0 Z` in a 100 box.
    final s = size.width / 100;
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(35.858 * s, 35.858 * s)
      ..quadraticBezierTo(50 * s, 50 * s, 64.142 * s, 35.858 * s)
      ..lineTo(100 * s, 0)
      ..close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_ArrowPainter old) => old.color != color;
}
