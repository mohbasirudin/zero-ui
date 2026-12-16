import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/badge.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadBadge', () {
    testWidgets('renders all 6 variants in light and dark themes', (
      tester,
    ) async {
      for (final theme in const [ShadThemeData.light(), ShadThemeData.dark()]) {
        await pumpShadApp(
          tester,
          Wrap(
            spacing: 8,
            children: [
              for (final variant in ShadBadgeVariant.values)
                ShadBadge(variant: variant, child: Text(variant.name)),
            ],
          ),
          theme: theme,
        );

        for (final variant in ShadBadgeVariant.values) {
          expect(find.text(variant.name), findsOneWidget);
        }
        expect(
          find.byType(ShadBadge),
          findsNWidgets(ShadBadgeVariant.values.length),
        );
      }
    });

    testWidgets('renders leading and trailing icons and mirrors them in RTL', (
      tester,
    ) async {
      Future<void> pumpBadge(TextDirection dir) async {
        await pumpShadApp(
          tester,
          const Center(
            child: ShadBadge(
              variant: ShadBadgeVariant.secondary,
              leading: ShadIcon(
                ShadIconData.checkCircle,
                key: ValueKey('lead'),
              ),
              trailing: ShadIcon(
                ShadIconData.arrowUpRight,
                key: ValueKey('trail'),
              ),
              child: Text('Verified'),
            ),
          ),
          textDirection: dir,
        );
      }

      await pumpBadge(TextDirection.ltr);
      final leadLtr = tester.getCenter(find.byKey(const ValueKey('lead')));
      final trailLtr = tester.getCenter(find.byKey(const ValueKey('trail')));
      expect(leadLtr.dx, lessThan(trailLtr.dx));

      await pumpBadge(TextDirection.rtl);
      final leadRtl = tester.getCenter(find.byKey(const ValueKey('lead')));
      final trailRtl = tester.getCenter(find.byKey(const ValueKey('trail')));
      expect(leadRtl.dx, greaterThan(trailRtl.dx));
    });

    testWidgets(
      'handles onTap, onLongPress, hover underline on link, and keyboard activation',
      (tester) async {
        var taps = 0;
        var longPresses = 0;
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: ShadBadge(
              variant: ShadBadgeVariant.link,
              focusNode: focusNode,
              onTap: () => taps++,
              onLongPress: () => longPresses++,
              semanticLabel: 'Open Link',
              child: const Text('Open Link'),
            ),
          ),
        );

        await tester.tap(find.text('Open Link'));
        await tester.pump();
        expect(taps, 1);

        await tester.longPress(find.text('Open Link'));
        await tester.pump();
        expect(longPresses, 1);

        // Focus + Enter activation
        focusNode.requestFocus();
        await tester.pump();
        expect(focusNode.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(taps, 2);

        // Hover over link badge triggers underline
        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.byType(ShadBadge)));
        await tester.pumpAndSettle();

        final defaultText = tester.widget<DefaultTextStyle>(
          find
              .descendant(
                of: find.byType(ShadBadge),
                matching: find.byType(DefaultTextStyle),
              )
              .last,
        );
        expect(defaultText.style.decoration, TextDecoration.underline);
      },
    );

    testWidgets('supports custom colors, borderRadius, and semanticLabel', (
      tester,
    ) async {
      const customBg = Color(0xFFEFF6FF);
      const customFg = Color(0xFF1D4ED8);
      const customBorder = Color(0xFF93C5FD);
      const customRadius = BorderRadius.all(Radius.circular(6));

      await pumpShadApp(
        tester,
        const Center(
          child: ShadBadge(
            backgroundColor: customBg,
            foregroundColor: customFg,
            borderColor: customBorder,
            borderRadius: customRadius,
            semanticLabel: 'Blue status',
            child: Text('Blue'),
          ),
        ),
      );

      final container = tester.widget<AnimatedContainer>(
        find.descendant(
          of: find.byType(ShadBadge),
          matching: find.byType(AnimatedContainer),
        ),
      );
      final deco = container.decoration! as BoxDecoration;
      expect(deco.color, customBg);
      expect(deco.borderRadius, customRadius);
      expect((deco.border! as Border).top.color, customBorder);

      final semantics = tester.getSemantics(find.byType(ShadBadge));
      expect(semantics.label, contains('Blue status'));
    });
  });
}
