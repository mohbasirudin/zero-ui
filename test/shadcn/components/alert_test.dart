import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/alert.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadAlert', () {
    testWidgets(
      'renders default composition with children and action callback',
      (tester) async {
        var actionTapped = false;

        await pumpShadApp(
          tester,
          Center(
            child: ShadAlert(
              maxWidth: 420,
              children: [
                const ShadIcon(ShadIconData.info),
                const ShadAlertTitle(child: Text('Heads up!')),
                const ShadAlertDescription(
                  child: Text('You can add components using the CLI.'),
                ),
                ShadAlertAction(
                  child: ShadButton(
                    size: ShadButtonSize.xs,
                    onPressed: () => actionTapped = true,
                    child: const Text('Enable'),
                  ),
                ),
              ],
            ),
          ),
        );

        expect(find.byType(ShadIcon), findsOneWidget);
        expect(find.text('Heads up!'), findsOneWidget);
        expect(
          find.text('You can add components using the CLI.'),
          findsOneWidget,
        );
        expect(find.text('Enable'), findsOneWidget);

        await tester.tap(find.text('Enable'));
        await tester.pump();
        expect(actionTapped, isTrue);
      },
    );

    testWidgets('supports named slots (icon, title, description, action)', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        Center(
          child: ShadAlert(
            width: 380,
            icon: const ShadIcon(ShadIconData.checkCircle),
            title: const ShadAlertTitle(child: Text('Payment successful')),
            description: const ShadAlertDescription(
              child: Text('Your payment of \$29.99 has been processed.'),
            ),
            action: ShadAlertAction(
              child: ShadButton(
                size: ShadButtonSize.xs,
                variant: ShadButtonVariant.outline,
                onPressed: () {},
                child: const Text('Receipt'),
              ),
            ),
          ),
        ),
      );

      expect(find.text('Payment successful'), findsOneWidget);
      expect(
        find.text('Your payment of \$29.99 has been processed.'),
        findsOneWidget,
      );
      expect(find.text('Receipt'), findsOneWidget);
    });

    testWidgets('applies destructive variant and custom color overrides', (
      tester,
    ) async {
      const lightTheme = ShadThemeData.light();

      await pumpShadApp(
        tester,
        const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ShadAlert(
              key: ValueKey('destructive-alert'),
              variant: ShadAlertVariant.destructive,
              icon: ShadIcon(ShadIconData.alertCircle),
              title: ShadAlertTitle(child: Text('Payment failed')),
              description: ShadAlertDescription(
                child: Text('Please check your payment method.'),
              ),
            ),
            SizedBox(height: 12),
            ShadAlert(
              key: ValueKey('custom-alert'),
              backgroundColor: Color(0xFFFFFBEB),
              borderColor: Color(0xFFFDE68A),
              foregroundColor: Color(0xFF78350F),
              borderRadius: BorderRadius.all(Radius.circular(16)),
              padding: EdgeInsets.all(20),
              icon: ShadIcon(ShadIconData.alertTriangle),
              title: ShadAlertTitle(child: Text('Expiring soon')),
              description: ShadAlertDescription(child: Text('Renew now.')),
            ),
          ],
        ),
        theme: lightTheme,
      );

      final destructiveDecorated = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byKey(const ValueKey('destructive-alert')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final destructiveBox = destructiveDecorated.decoration as BoxDecoration;
      expect(destructiveBox.color, lightTheme.colors.card);
      expect(
        (destructiveBox.border! as Border).top.color,
        lightTheme.colors.destructive.withValues(alpha: 0.5),
      );

      final customDecorated = tester.widget<DecoratedBox>(
        find
            .descendant(
              of: find.byKey(const ValueKey('custom-alert')),
              matching: find.byType(DecoratedBox),
            )
            .first,
      );
      final customBox = customDecorated.decoration as BoxDecoration;
      expect(customBox.color, const Color(0xFFFFFBEB));
      expect((customBox.border! as Border).top.color, const Color(0xFFFDE68A));
      expect(
        customBox.borderRadius,
        const BorderRadius.all(Radius.circular(16)),
      );
    });

    testWidgets('mirrors icon and action positions in RTL', (tester) async {
      Future<void> pumpDirectional(TextDirection dir) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadAlert(
              width: 380,
              icon: const ShadIcon(
                ShadIconData.info,
                key: ValueKey('alert-icon'),
              ),
              title: const ShadAlertTitle(
                key: ValueKey('alert-title'),
                child: Text('Alert Title'),
              ),
              description: const ShadAlertDescription(
                child: Text('Alert description body'),
              ),
              action: ShadAlertAction(
                key: const ValueKey('alert-action'),
                child: ShadButton(
                  size: ShadButtonSize.xs,
                  onPressed: () {},
                  child: const Text('Act'),
                ),
              ),
            ),
          ),
          textDirection: dir,
        );
      }

      await pumpDirectional(TextDirection.ltr);
      final iconLtr = tester.getTopLeft(
        find.byKey(const ValueKey('alert-icon')),
      );
      final titleLtr = tester.getTopLeft(
        find.byKey(const ValueKey('alert-title')),
      );
      final actionLtr = tester.getTopLeft(
        find.byKey(const ValueKey('alert-action')),
      );
      expect(iconLtr.dx, lessThan(titleLtr.dx));
      expect(actionLtr.dx, greaterThan(titleLtr.dx));

      await pumpDirectional(TextDirection.rtl);
      final iconRtl = tester.getTopLeft(
        find.byKey(const ValueKey('alert-icon')),
      );
      final titleRtl = tester.getTopLeft(
        find.byKey(const ValueKey('alert-title')),
      );
      final actionRtl = tester.getTopLeft(
        find.byKey(const ValueKey('alert-action')),
      );
      expect(iconRtl.dx, greaterThan(titleRtl.dx));
      expect(actionRtl.dx, lessThan(titleRtl.dx));
    });

    testWidgets('exposes live-region semantics and supports dark theme', (
      tester,
    ) async {
      final semanticsHandle = tester.ensureSemantics();
      try {
        await pumpShadApp(
          tester,
          const ShadAlert(
            semanticLabel: 'System warning',
            title: ShadAlertTitle(child: Text('Dark mode alert')),
            description: ShadAlertDescription(child: Text('Looks crisp.')),
          ),
          theme: const ShadThemeData.dark(),
        );

        final node = tester.getSemantics(find.byType(ShadAlert));
        expect(node.label, contains('System warning'));
      } finally {
        semanticsHandle.dispose();
      }
    });
  });
}
