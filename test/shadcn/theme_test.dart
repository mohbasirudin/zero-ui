import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/theme/shad_color_scheme.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/theme/shad_typography_tokens.dart';
import 'package:zero_ui/shadcn/utils/shad_focus_ring.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';
import 'package:zero_ui/shadcn/utils/shad_portal.dart';
import 'package:zero_ui/shadcn/utils/shad_scroll_fade.dart';
import 'package:zero_ui/shadcn/utils/shad_shimmer.dart';

import 'test_helpers.dart';

void main() {
  group('ShadTheme & Tokens', () {
    testWidgets('falls back to light/dark automatically from MediaQuery',
        (tester) async {
      late ShadThemeData lightTheme;
      late ShadThemeData darkTheme;

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.light),
          child: Builder(
            builder: (context) {
              lightTheme = ShadTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(lightTheme.brightness, Brightness.light);
      expect(lightTheme.colors, const ShadColorScheme.light());

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(platformBrightness: Brightness.dark),
          child: Builder(
            builder: (context) {
              darkTheme = ShadTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(darkTheme.brightness, Brightness.dark);
      expect(darkTheme.colors, const ShadColorScheme.dark());
    });

    testWidgets('explicit ShadTheme overrides ambient brightness',
        (tester) async {
      final custom = const ShadThemeData.dark().copyWith(
        colors: const ShadColorScheme.dark().copyWith(
          primary: const Color(0xFF123456),
        ),
      );
      late ShadThemeData resolved;

      await pumpShadApp(
        tester,
        Builder(
          builder: (context) {
            resolved = ShadTheme.of(context);
            return const SizedBox();
          },
        ),
        theme: custom,
      );

      expect(resolved.colors.primary, const Color(0xFF123456));
      expect(resolved.brightness, Brightness.dark);
    });

    test('lerp and copyWith work on scheme, radii, typography, and theme', () {
      const a = ShadThemeData.light();
      const b = ShadThemeData.dark();
      final mid = ShadThemeData.lerp(a, b, 0.5);
      expect(mid.colors.background, isNot(a.colors.background));
      expect(a.colors.chartColors.length, 5);
      expect(const ShadRadii().copyWith(md: 12).md, 12);
      expect(
        const ShadTypographyTokens().copyWith(fontFamily: 'Inter').fontFamily,
        'Inter',
      );
    });
  });

  group('ShadPortal', () {
    testWidgets('shows, hides, dismisses on outside tap and Escape',
        (tester) async {
      var open = false;
      var dismissedCount = 0;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadPortal(
                open: open,
                onDismiss: () {
                  dismissedCount++;
                  setState(() => open = false);
                },
                overlayBuilder: (_) => const SizedBox(
                  width: 120,
                  height: 40,
                  child: Text('Portal Content'),
                ),
                child: GestureDetector(
                  onTap: () => setState(() => open = !open),
                  child: const SizedBox(
                    width: 80,
                    height: 36,
                    child: Center(child: Text('Toggle')),
                  ),
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Portal Content'), findsNothing);

      await tester.tap(find.text('Toggle'));
      await tester.pump();
      expect(find.text('Portal Content'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pump();
      expect(find.text('Portal Content'), findsNothing);
      expect(dismissedCount, 1);

      await tester.tap(find.text('Toggle'));
      await tester.pump();
      expect(find.text('Portal Content'), findsOneWidget);

      await tester.tapAt(const Offset(5, 5));
      await tester.pump();
      expect(find.text('Portal Content'), findsNothing);
      expect(dismissedCount, 2);
    });
  });

  group('ShadInteractive', () {
    testWidgets('fires tap and respects disabled state', (tester) async {
      var taps = 0;

      await pumpShadApp(
        tester,
        Column(
          children: [
            ShadInteractive(
              onTap: () => taps++,
              builder: (_, state) => Text(
                state.disabled ? 'Disabled' : 'Enabled',
              ),
            ),
            ShadInteractive(
              enabled: false,
              onTap: () => taps++,
              builder: (_, state) => Text(
                state.disabled ? 'Off' : 'On',
              ),
            ),
          ],
        ),
      );

      await tester.tap(find.text('Enabled'));
      await tester.pump();
      expect(taps, 1);

      await tester.tap(find.text('Off'));
      await tester.pump();
      expect(taps, 1);
    });
  });

  group('ShadIcons, ShadShimmer & ShadScrollFade', () {
    testWidgets('renders all built-in ShadIconData icons cleanly',
        (tester) async {
      await pumpShadApp(
        tester,
        Wrap(
          children: [
            for (final icon in ShadIconData.values) ShadIcon(icon, size: 16),
          ],
        ),
      );
      expect(find.byType(ShadIcon), findsNWidgets(ShadIconData.values.length));
    });

    testWidgets('ShadShimmer renders enabled, disabled, and once modes',
        (tester) async {
      await pumpShadApp(
        tester,
        const Column(
          children: [
            ShadShimmer(child: Text('Loading...')),
            ShadShimmer(enabled: false, child: Text('Static')),
            ShadShimmer(once: true, child: Text('Once')),
          ],
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text('Loading...'), findsOneWidget);
      expect(find.text('Static'), findsOneWidget);
      expect(find.text('Once'), findsOneWidget);
    });

    testWidgets('ShadScrollFade tracks vertical scrolling without errors',
        (tester) async {
      await pumpShadApp(
        tester,
        SizedBox(
          height: 150,
          child: ShadScrollFade(
            child: ListView.builder(
              itemCount: 30,
              itemBuilder: (_, i) => SizedBox(
                height: 40,
                child: Text('Row $i'),
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      await tester.drag(find.byType(ListView), const Offset(0, -200));
      await tester.pumpAndSettle();
      expect(find.byType(ShadScrollFade), findsOneWidget);
    });
  });
}
