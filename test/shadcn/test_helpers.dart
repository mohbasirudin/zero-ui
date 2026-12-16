import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

/// Wraps [child] in a pure [WidgetsApp] with [ShadTheme] and [Directionality]
/// (zero Material dependency, full Overlay & Navigator support) for widget tests.
Widget buildShadTestApp(
  Widget child, {
  ShadThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) {
  final effectiveTheme = theme ?? const ShadThemeData.light();
  return Directionality(
    textDirection: textDirection,
    child: ShadTheme(
      data: effectiveTheme,
      child: WidgetsApp(
        color: effectiveTheme.colors.primary,
        pageRouteBuilder: <T>(RouteSettings settings, WidgetBuilder builder) {
          return PageRouteBuilder<T>(
            settings: settings,
            pageBuilder: (context, _, _) => builder(context),
          );
        },
        builder: (context, widget) {
          return DefaultTextStyle(
            style: effectiveTheme.typography.resolve(
              effectiveTheme.typography.body,
              color: effectiveTheme.colors.foreground,
            ),
            child: ColoredBox(
              color: effectiveTheme.colors.background,
              child: widget ?? const SizedBox.shrink(),
            ),
          );
        },
        home: Directionality(
          textDirection: textDirection,
          child: child,
        ),
      ),
    ),
  );
}

Future<void> pumpShadApp(
  WidgetTester tester,
  Widget child, {
  ShadThemeData? theme,
  TextDirection textDirection = TextDirection.ltr,
}) async {
  await tester.pumpWidget(
    buildShadTestApp(
      child,
      theme: theme,
      textDirection: textDirection,
    ),
  );
}
