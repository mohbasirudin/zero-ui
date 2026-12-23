import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_color_utils.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';

/// Badge shape and treatment.
enum UuiBadgeType {
  /// Fully rounded, tinted (`pill-color`).
  pillColor,

  /// Rounded rectangle, tinted (`color`).
  color,

  /// White badge with a border and subtle shadow (`modern`).
  modern,
}

/// Badge sizes.
enum UuiBadgeSize { sm, md, lg }

/// Untitled UI status dot (`Dot`), `sm` = 8px box, `md` = 10px box.
class UuiDot extends StatelessWidget {
  const UuiDot({super.key, this.color, this.small = false});

  /// Defaults to the [IconTheme] color.
  final Color? color;
  final bool small;

  @override
  Widget build(BuildContext context) {
    final box = small ? 8.0 : 10.0;
    // `r` plus the 1px stroke, as in the SVG.
    final diameter = small ? 6.0 : 9.0;
    return SizedBox.square(
      dimension: box,
      child: Center(
        child: Container(
          width: diameter,
          height: diameter,
          decoration: BoxDecoration(
            color:
                color ?? IconTheme.of(context).color ?? const Color(0xFF000000),
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _BadgeStyle {
  const _BadgeStyle(this.bg, this.fg, this.ring, this.addon, this.button);

  final Color bg;
  final Color fg;
  final Color ring;
  final Color addon;

  /// Addon button `(idle, hover, hoverBg)` colors.
  final (Color, Color, Color) button;

  static _BadgeStyle of(UuiColorScheme c, UuiBadgeType type, UuiColor color) {
    final u = c.utility;
    final button = (
      u.shade(color, 400),
      u.shade(color, 500),
      u.shade(color, 100),
    );
    if (type == UuiBadgeType.modern) {
      return _BadgeStyle(
        c.bgPrimary,
        c.textSecondary,
        c.borderPrimary,
        color == UuiColor.gray ? u.neutral500 : u.shade(color, 500),
        (u.neutral400, u.neutral500, u.neutral100),
      );
    }
    return _BadgeStyle(
      u.shade(color, 50),
      u.shade(color, 700),
      u.shade(color, 200),
      u.shade(color, 500),
      button,
    );
  }
}

enum _BadgeKind { plain, dot, icon, image, button }

/// Untitled UI `Badge` and its variants.
///
/// * `UuiBadge(child: Text('Label'))`: text only.
/// * [UuiBadge.dot]: a leading status dot.
/// * [UuiBadge.icon]: a leading or trailing icon.
/// * [UuiBadge.image]: a leading circular image, such as an avatar or flag.
/// * [UuiBadge.button]: a trailing dismiss button.
class UuiBadge extends StatelessWidget {
  const UuiBadge({
    super.key,
    required this.child,
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
  }) : _kind = _BadgeKind.plain,
       iconLeading = null,
       iconTrailing = null,
       image = null,
       onButtonPressed = null,
       buttonIcon = null,
       buttonLabel = null;

  /// Badge with a leading dot (`BadgeWithDot`).
  const UuiBadge.dot({
    super.key,
    required this.child,
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
  }) : _kind = _BadgeKind.dot,
       iconLeading = null,
       iconTrailing = null,
       image = null,
       onButtonPressed = null,
       buttonIcon = null,
       buttonLabel = null;

  /// Badge with a leading and/or trailing icon (`BadgeWithIcon`).
  const UuiBadge.icon({
    super.key,
    required this.child,
    this.iconLeading,
    this.iconTrailing,
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
  }) : _kind = _BadgeKind.icon,
       image = null,
       onButtonPressed = null,
       buttonIcon = null,
       buttonLabel = null;

  /// Badge with a leading 16px circular image (`BadgeWithImage` and
  /// `BadgeWithFlag`).
  const UuiBadge.image({
    super.key,
    required this.child,
    required ImageProvider this.image,
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
  }) : _kind = _BadgeKind.image,
       iconLeading = null,
       iconTrailing = null,
       onButtonPressed = null,
       buttonIcon = null,
       buttonLabel = null;

  /// Badge with a trailing button, usually to dismiss (`BadgeWithButton`).
  const UuiBadge.button({
    super.key,
    required this.child,
    required this.onButtonPressed,
    this.buttonIcon,
    this.buttonLabel = 'Remove',
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
  }) : _kind = _BadgeKind.button,
       iconLeading = null,
       iconTrailing = null,
       image = null;

  final Widget child;
  final UuiBadgeType type;
  final UuiBadgeSize size;

  /// Palette for background, text, and ring. With [UuiBadgeType.modern]
  /// only the dot or icons are colored.
  final UuiColor color;
  final Widget? iconLeading;
  final Widget? iconTrailing;
  final ImageProvider? image;
  final VoidCallback? onButtonPressed;

  /// Icon of the trailing button; defaults to an "X".
  final Widget? buttonIcon;
  final String? buttonLabel;
  final _BadgeKind _kind;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final style = _BadgeStyle.of(theme.colors, type, color);
    final pill = type == UuiBadgeType.pillColor;
    final sm = size == UuiBadgeSize.sm;
    final lg = size == UuiBadgeSize.lg;
    final vertical = lg ? 4.0 : 2.0;

    // (left, right, gap) per variant, from the Untitled UI size tables.
    final (double l, double r, double gap) = switch (_kind) {
      _BadgeKind.plain => switch (size) {
        UuiBadgeSize.sm => pill ? (8, 8, 0) : (6, 6, 0),
        UuiBadgeSize.md => pill ? (10, 10, 0) : (8, 8, 0),
        UuiBadgeSize.lg => pill ? (12, 12, 0) : (10, 10, 0),
      },
      _BadgeKind.dot => switch (size) {
        UuiBadgeSize.sm => pill ? (6, 8, 4) : (6, 6, 4),
        UuiBadgeSize.md => pill ? (8, 10, 6) : (8, 8, 6),
        UuiBadgeSize.lg => pill ? (10, 12, 6) : (10, 10, 6),
      },
      _BadgeKind.icon => () {
        final (double outer, double inner, double g) = switch (size) {
          UuiBadgeSize.sm => (8.0, 6.0, 2.0),
          UuiBadgeSize.md => pill ? (10.0, 8.0, 4.0) : (8.0, 6.0, 4.0),
          UuiBadgeSize.lg => pill ? (12.0, 10.0, 4.0) : (10.0, 8.0, 4.0),
        };
        return iconLeading != null ? (inner, outer, g) : (outer, inner, g);
      }(),
      _BadgeKind.image => switch (size) {
        UuiBadgeSize.sm => pill ? (3, 8, 4) : (4, 6, 4),
        UuiBadgeSize.md => pill ? (4, 10, 6) : (6, 8, 6),
        UuiBadgeSize.lg => pill ? (6, 12, 6) : (8, 10, 6),
      },
      _BadgeKind.button => switch (size) {
        UuiBadgeSize.sm => pill ? (8, 3, 2) : (6, 3, 2),
        UuiBadgeSize.md => pill ? (10, 4, 2) : (8, 4, 2),
        UuiBadgeSize.lg => pill ? (12, 6, 2) : (10, 6, 2),
      },
    };

    Widget icon(Widget w) => IconTheme.merge(
      data: IconThemeData(size: 12, color: style.addon),
      child: _ThickIcon(child: w),
    );

    final label = DefaultTextStyle.merge(
      style: (sm ? theme.typography.xs : theme.typography.sm).medium.withColor(
        style.fg,
      ),
      maxLines: 1,
      softWrap: false,
      overflow: TextOverflow.ellipsis,
      child: child,
    );

    final children = <Widget>[
      if (_kind == _BadgeKind.dot) UuiDot(color: style.addon, small: true),
      if (_kind == _BadgeKind.image)
        ClipOval(
          child: Image(image: image!, width: 16, height: 16, fit: BoxFit.cover),
        ),
      if (iconLeading != null) icon(iconLeading!),
      Flexible(child: label),
      if (iconTrailing != null) icon(iconTrailing!),
      if (_kind == _BadgeKind.button)
        _BadgeButton(
          onPressed: onButtonPressed,
          label: buttonLabel,
          colors: style.button,
          radius: pill ? 999 : 3,
          icon: buttonIcon ?? const UuiIcon(UuiIcons.xClose),
        ),
    ];

    return _BadgeShell(
      style: style,
      type: type,
      size: size,
      padding: EdgeInsets.fromLTRB(l, vertical, r, vertical),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: gap,
        children: children,
      ),
    );
  }
}

/// Untitled UI `BadgeIcon`: a badge containing only an icon.
class UuiBadgeIcon extends StatelessWidget {
  const UuiBadgeIcon({
    super.key,
    required this.icon,
    this.type = UuiBadgeType.pillColor,
    this.size = UuiBadgeSize.md,
    this.color = UuiColor.gray,
    this.semanticLabel,
  });

  final Widget icon;
  final UuiBadgeType type;
  final UuiBadgeSize size;
  final UuiColor color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final style = _BadgeStyle.of(UuiTheme.of(context).colors, type, color);
    final p = switch (size) {
      UuiBadgeSize.sm => 5.0,
      UuiBadgeSize.md => 6.0,
      UuiBadgeSize.lg => 8.0,
    };
    return Semantics(
      label: semanticLabel,
      child: _BadgeShell(
        style: style,
        type: type,
        size: size,
        padding: EdgeInsets.all(p),
        child: IconTheme.merge(
          data: IconThemeData(size: 12, color: style.addon),
          child: _ThickIcon(child: icon),
        ),
      ),
    );
  }
}

class _BadgeShell extends StatelessWidget {
  const _BadgeShell({
    required this.style,
    required this.type,
    required this.size,
    required this.padding,
    required this.child,
  });

  final _BadgeStyle style;
  final UuiBadgeType type;
  final UuiBadgeSize size;
  final EdgeInsets padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(
      type == UuiBadgeType.pillColor
          ? 999
          : size == UuiBadgeSize.lg
          ? 8
          : 6,
    );
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: style.bg,
        borderRadius: radius,
        boxShadow: type == UuiBadgeType.modern ? UuiShadows.xs : null,
      ),
      // `ring-1 ring-inset` does not take layout space.
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: style.ring),
      ),
      child: child,
    );
  }
}

/// Applies the 3px badge icon stroke (`stroke-[3px]`) to [UuiIcon]s.
class _ThickIcon extends StatelessWidget {
  const _ThickIcon({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final c = child;
    if (c is UuiIcon) {
      return UuiIcon(
        c.icon,
        size: c.size,
        color: c.color,
        strokeWidth: 3,
        semanticLabel: c.semanticLabel,
      );
    }
    return c;
  }
}

class _BadgeButton extends StatelessWidget {
  const _BadgeButton({
    required this.onPressed,
    required this.label,
    required this.colors,
    required this.radius,
    required this.icon,
  });

  final VoidCallback? onPressed;
  final String? label;
  final (Color, Color, Color) colors;
  final double radius;
  final Widget icon;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: true,
      semanticLabel: label,
      builder: (context, state) {
        final r = BorderRadius.circular(radius);
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: r,
          color: c.focusRing,
          offset: 0,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 100),
            padding: const EdgeInsets.all(2),
            decoration: BoxDecoration(
              color: state.hovered ? colors.$3 : const Color(0x00000000),
              borderRadius: r,
            ),
            child: IconTheme.merge(
              data: IconThemeData(
                size: 12,
                color: state.hovered ? colors.$2 : colors.$1,
              ),
              child: _ThickIcon(child: icon),
            ),
          ),
        );
      },
    );
  }
}

/// Badge group themes.
enum UuiBadgeGroupTheme {
  /// Tinted group whose addon has its own ring.
  light,

  /// White, shadowed group with a colored status dot.
  modern,
}

/// Where the addon sits inside a [UuiBadgeGroup].
enum UuiBadgeGroupAlign { leading, trailing }

/// Badge group sizes.
enum UuiBadgeGroupSize { md, lg }

/// Untitled UI `BadgeGroup`: a pill with an inner addon badge, used for
/// announcements such as "New feature · Check out the team dashboard →".
class UuiBadgeGroup extends StatelessWidget {
  const UuiBadgeGroup({
    super.key,
    required this.addonText,
    this.child,
    this.size = UuiBadgeGroupSize.md,
    this.color = UuiColor.brand,
    this.theme = UuiBadgeGroupTheme.light,
    this.align = UuiBadgeGroupAlign.leading,
    this.iconTrailing = const UuiIcon(UuiIcons.arrowRight),
    this.onPressed,
  });

  /// Text of the inner addon badge.
  final String addonText;

  /// Main text of the group.
  final Widget? child;
  final UuiBadgeGroupSize size;

  /// One of gray, brand, error, warning, or success.
  final UuiColor color;
  final UuiBadgeGroupTheme theme;
  final UuiBadgeGroupAlign align;

  /// Trailing icon; pass `null` to hide it.
  final Widget? iconTrailing;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final uui = UuiTheme.of(context);
    final c = uui.colors;
    final u = c.utility;
    final modern = theme == UuiBadgeGroupTheme.modern;
    final lg = size == UuiBadgeGroupSize.lg;
    final leading = align == UuiBadgeGroupAlign.leading;
    final hasText = child != null;
    final hasIcon = iconTrailing != null;
    final text = (lg ? uui.typography.sm : uui.typography.xs).medium;

    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      semanticButton: onPressed != null,
      cursor: SystemMouseCursors.click,
      builder: (context, state) {
        final hovered = state.hovered;
        final Color rootBg;
        final Color rootFg;
        final Color rootRing;
        final Color iconColor;
        if (modern) {
          rootBg = hovered ? c.bgSecondary : c.bgPrimary;
          rootFg = c.textSecondary;
          rootRing = c.borderPrimary;
          iconColor = u.neutral500;
        } else {
          rootBg = u.shade(color, hovered ? 100 : 50);
          rootFg = u.shade(color, 700);
          rootRing = u.shade(color, 200);
          iconColor = u.shade(color, 500);
        }

        Widget dot() => Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: u.shade(color, 500),
            shape: BoxShape.circle,
            border: Border.all(
              color: u.shade(color, 100),
              width: 2,
              strokeAlign: BorderSide.strokeAlignOutside,
            ),
          ),
        );

        Widget icon({required bool small}) => IconTheme.merge(
          data: IconThemeData(size: small ? 12 : 16, color: iconColor),
          child: small ? _ThickIcon(child: iconTrailing!) : iconTrailing!,
        );

        final addonPadding = leading
            ? EdgeInsets.symmetric(
                horizontal: modern ? (lg ? 8 : 6) : (lg ? 10 : 8),
                vertical: 2,
              )
            : EdgeInsets.fromLTRB(
                modern ? 8 : (lg ? 10 : 8),
                2,
                modern ? 6 : (lg ? 8 : 6),
                2,
              );

        final addon = Container(
          padding: addonPadding,
          decoration: BoxDecoration(
            color: c.bgPrimary,
            borderRadius: BorderRadius.circular(modern ? 6 : 999),
            boxShadow: modern ? UuiShadows.xs : null,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(modern ? 6 : 999),
            border: Border.all(color: modern ? c.borderPrimary : rootRing),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: modern ? (lg ? 6 : 4) : 0,
            children: [
              if (modern && leading) dot(),
              Text(addonText),
              if (!leading && hasIcon)
                Padding(
                  padding: EdgeInsets.only(left: lg ? 4 : 2),
                  child: icon(small: true),
                ),
            ],
          ),
        );

        final rootPadding = leading
            ? EdgeInsets.fromLTRB(4, 4, !hasText && !hasIcon ? 4 : 8, 4)
            : EdgeInsets.fromLTRB(modern && !lg ? 10 : 12, 4, 4, 4);

        final row = Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!leading && modern)
              Padding(
                padding: EdgeInsets.only(right: lg ? 8 : 6),
                child: dot(),
              ),
            if (leading) addon,
            if (hasText)
              Flexible(
                child: Padding(
                  padding: EdgeInsets.only(
                    left: leading ? 8 : 0,
                    right: leading ? 0 : 8,
                  ),
                  child: DefaultTextStyle.merge(
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: child!,
                  ),
                ),
              ),
            if (leading && hasIcon)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: icon(small: false),
              ),
            if (!leading) addon,
          ],
        );

        final radius = BorderRadius.circular(modern ? 10 : 999);
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: AnimatedContainer(
            duration: uui.animationDuration,
            padding: rootPadding,
            decoration: BoxDecoration(
              color: rootBg,
              borderRadius: radius,
              boxShadow: modern ? UuiShadows.xs : null,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(color: rootRing),
            ),
            child: DefaultTextStyle.merge(
              style: text.withColor(rootFg),
              child: row,
            ),
          ),
        );
      },
    );
  }
}
