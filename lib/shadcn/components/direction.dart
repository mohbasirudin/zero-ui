import 'package:flutter/widgets.dart';

/// Provides a [TextDirection] (`ltr` or `rtl`) to descendant shadcn/ui and
/// Flutter widgets, matching the shadcn/ui `DirectionProvider` component.
///
/// Wraps [child] in both an inherited direction scope (queried via
/// [ShadDirection.of] / [ShadDirection.maybeOf]) and Flutter's [Directionality]
/// so layout, text alignment, and directional insets mirror automatically.
class ShadDirectionProvider extends StatelessWidget {
  const ShadDirectionProvider({
    super.key,
    this.dir = TextDirection.ltr,
    required this.child,
  });

  /// The text direction to apply to the subtree.
  final TextDirection dir;

  /// The widget subtree that receives [dir].
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return _ShadDirectionScope(
      dir: dir,
      child: Directionality(
        textDirection: dir,
        child: child,
      ),
    );
  }
}

class _ShadDirectionScope extends InheritedTheme {
  const _ShadDirectionScope({
    required this.dir,
    required super.child,
  });

  final TextDirection dir;

  @override
  bool updateShouldNotify(_ShadDirectionScope oldWidget) => dir != oldWidget.dir;

  @override
  Widget wrap(BuildContext context, Widget child) {
    return ShadDirectionProvider(dir: dir, child: child);
  }
}

/// Accessors for reading the active [TextDirection], equivalent to shadcn/ui's
/// `useDirection` hook.
abstract final class ShadDirection {
  /// Returns the [TextDirection] from the nearest ancestor
  /// [ShadDirectionProvider], or `null` if none is present.
  static TextDirection? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadDirectionScope>()
        ?.dir;
  }

  /// Returns the effective [TextDirection] for [context], checking the nearest
  /// [ShadDirectionProvider] first, then falling back to ambient
  /// [Directionality], and finally [TextDirection.ltr].
  static TextDirection of(BuildContext context) {
    return maybeOf(context) ??
        Directionality.maybeOf(context) ??
        TextDirection.ltr;
  }

  /// Returns `true` when the effective direction for [context] is
  /// [TextDirection.rtl].
  static bool isRtl(BuildContext context) => of(context) == TextDirection.rtl;
}
