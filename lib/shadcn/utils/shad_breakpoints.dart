import 'package:flutter/widgets.dart';

/// Tailwind / shadcn/ui responsive breakpoints in logical pixels.
///
/// shadcn/ui components switch layouts at these widths (for example
/// `sm:flex-row` in dialog footers or `md:` for the sidebar). `zero_ui`
/// widgets use the same values so the layouts match on every platform, from
/// phones and tablets to desktop windows and the web.
abstract final class ShadBreakpoints {
  /// `sm` — 640px. Small tablets and large phones in landscape.
  static const double sm = 640.0;

  /// `md` — 768px. Tablets. Below this the sidebar becomes a sheet.
  static const double md = 768.0;

  /// `lg` — 1024px. Small laptops and desktop windows.
  static const double lg = 1024.0;

  /// `xl` — 1280px.
  static const double xl = 1280.0;

  /// `2xl` — 1536px.
  static const double xxl = 1536.0;
}

/// Named window size class resolved from [ShadBreakpoints].
enum ShadScreenSize {
  /// Narrower than [ShadBreakpoints.sm] (phones in portrait).
  xs,

  /// At least [ShadBreakpoints.sm].
  sm,

  /// At least [ShadBreakpoints.md].
  md,

  /// At least [ShadBreakpoints.lg].
  lg,

  /// At least [ShadBreakpoints.xl].
  xl,

  /// At least [ShadBreakpoints.xxl].
  xxl;

  /// Resolves the size class for a given logical [width].
  static ShadScreenSize fromWidth(double width) {
    if (width >= ShadBreakpoints.xxl) return ShadScreenSize.xxl;
    if (width >= ShadBreakpoints.xl) return ShadScreenSize.xl;
    if (width >= ShadBreakpoints.lg) return ShadScreenSize.lg;
    if (width >= ShadBreakpoints.md) return ShadScreenSize.md;
    if (width >= ShadBreakpoints.sm) return ShadScreenSize.sm;
    return ShadScreenSize.xs;
  }

  /// Resolves the size class of the current window via [MediaQuery].
  ///
  /// Falls back to [ShadScreenSize.lg] when no [MediaQuery] is available.
  static ShadScreenSize of(BuildContext context) {
    final width = MediaQuery.maybeSizeOf(context)?.width;
    if (width == null) return ShadScreenSize.lg;
    return fromWidth(width);
  }

  /// Whether this size class is at least [other].
  bool operator >=(ShadScreenSize other) => index >= other.index;

  /// Whether this size class is strictly smaller than [other].
  bool operator <(ShadScreenSize other) => index < other.index;
}

/// Convenience responsive helpers on [BuildContext].
extension ShadResponsiveContext on BuildContext {
  /// The current [ShadScreenSize] of the window.
  ShadScreenSize get shadScreenSize => ShadScreenSize.of(this);

  /// Whether the window is at least [ShadBreakpoints.sm] wide.
  bool get shadIsSmUp => shadScreenSize >= ShadScreenSize.sm;

  /// Whether the window is narrower than [ShadBreakpoints.md] (phone-sized).
  bool get shadIsMobile => shadScreenSize < ShadScreenSize.md;
}

/// Picks a value per [ShadScreenSize], falling back to the closest smaller
/// size that was provided (mobile-first, like Tailwind's `sm:` / `md:`).
///
/// ```dart
/// final columns = shadResponsiveValue(context, xs: 1, md: 2, xl: 4);
/// ```
T shadResponsiveValue<T>(
  BuildContext context, {
  required T xs,
  T? sm,
  T? md,
  T? lg,
  T? xl,
  T? xxl,
}) {
  return shadResponsiveValueFor<T>(
    ShadScreenSize.of(context),
    xs: xs,
    sm: sm,
    md: md,
    lg: lg,
    xl: xl,
    xxl: xxl,
  );
}

/// Same as [shadResponsiveValue] but for an explicit [size].
T shadResponsiveValueFor<T>(
  ShadScreenSize size, {
  required T xs,
  T? sm,
  T? md,
  T? lg,
  T? xl,
  T? xxl,
}) {
  final values = <T?>[xs, sm, md, lg, xl, xxl];
  for (var i = size.index; i >= 0; i--) {
    final value = values[i];
    if (value != null) return value;
  }
  return xs;
}

/// Builds different widgets based on the width available to it.
///
/// By default the size class comes from the parent's constraints (container
/// queries, like Tailwind's `@container`). Set [useWindowSize] to `true` to
/// use the window width instead.
class ShadResponsiveBuilder extends StatelessWidget {
  const ShadResponsiveBuilder({
    super.key,
    required this.builder,
    this.useWindowSize = false,
  });

  final Widget Function(BuildContext context, ShadScreenSize size) builder;
  final bool useWindowSize;

  @override
  Widget build(BuildContext context) {
    if (useWindowSize) {
      return builder(context, ShadScreenSize.of(context));
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.hasBoundedWidth
            ? constraints.maxWidth
            : (MediaQuery.maybeSizeOf(context)?.width ?? ShadBreakpoints.lg);
        return builder(context, ShadScreenSize.fromWidth(width));
      },
    );
  }
}
