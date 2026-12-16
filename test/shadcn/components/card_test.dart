import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/card.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadCard', () {
    testWidgets(
      'renders full composition (Header, Title, Description, Action, Content, Footer)',
      (tester) async {
        var signUpTapped = false;
        var loginTapped = false;

        await pumpShadApp(
          tester,
          Center(
            child: ShadCard(
              maxWidth: 360,
              semanticLabel: 'Login card',
              children: [
                ShadCardHeader(
                  children: [
                    const ShadCardTitle(child: Text('Login to your account')),
                    const ShadCardDescription(
                      child: Text('Enter your email below to login'),
                    ),
                    ShadCardAction(
                      child: ShadButton(
                        variant: ShadButtonVariant.link,
                        onPressed: () => signUpTapped = true,
                        child: const Text('Sign Up'),
                      ),
                    ),
                  ],
                ),
                const ShadCardContent(child: Text('Form body')),
                ShadCardFooter(
                  direction: Axis.vertical,
                  gap: 8,
                  children: [
                    ShadButton(
                      fullWidth: true,
                      onPressed: () => loginTapped = true,
                      child: const Text('Login'),
                    ),
                    ShadButton(
                      variant: ShadButtonVariant.outline,
                      fullWidth: true,
                      onPressed: () {},
                      child: const Text('Login with Google'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        expect(find.text('Login to your account'), findsOneWidget);
        expect(find.text('Enter your email below to login'), findsOneWidget);
        expect(find.text('Sign Up'), findsOneWidget);
        expect(find.text('Form body'), findsOneWidget);
        expect(find.text('Login'), findsOneWidget);
        expect(find.text('Login with Google'), findsOneWidget);

        await tester.tap(find.text('Sign Up'));
        await tester.tap(find.text('Login'));
        await tester.pump();
        expect(signUpTapped, isTrue);
        expect(loginTapped, isTrue);

        // Footer sits flush at the bottom of the card (no extra card bottom padding)
        final cardBottom = tester.getBottomLeft(find.byType(ShadCard)).dy;
        final footerBottom = tester
            .getBottomLeft(find.byType(ShadCardFooter))
            .dy;
        // 1px card border accounts for the tiny delta
        expect((cardBottom - footerBottom).abs(), lessThanOrEqualTo(1.5));
      },
    );

    testWidgets(
      'positions ShadCardAction at top-right in LTR and top-left in RTL even when listed first',
      (tester) async {
        Future<void> pumpCard(TextDirection dir) async {
          await pumpShadApp(
            tester,
            const Center(
              child: ShadCard(
                width: 320,
                children: [
                  ShadCardHeader(
                    children: [
                      // Action placed BEFORE title (matches CardImage example)
                      ShadCardAction(
                        key: ValueKey('action'),
                        child: Text('Featured'),
                      ),
                      ShadCardTitle(
                        key: ValueKey('title'),
                        child: Text('Design systems meetup'),
                      ),
                      ShadCardDescription(
                        child: Text('A practical talk on component APIs.'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            textDirection: dir,
          );
        }

        await pumpCard(TextDirection.ltr);
        final titleLtr = tester.getTopLeft(find.byKey(const ValueKey('title')));
        final actionLtr = tester.getTopLeft(
          find.byKey(const ValueKey('action')),
        );
        expect(actionLtr.dx, greaterThan(titleLtr.dx));
        expect((actionLtr.dy - titleLtr.dy).abs(), lessThanOrEqualTo(4.0));

        await pumpCard(TextDirection.rtl);
        final titleRtl = tester.getTopLeft(find.byKey(const ValueKey('title')));
        final actionRtl = tester.getTopLeft(
          find.byKey(const ValueKey('action')),
        );
        expect(actionRtl.dx, lessThan(titleRtl.dx));
        expect((actionRtl.dy - titleRtl.dy).abs(), lessThanOrEqualTo(4.0));
      },
    );

    testWidgets(
      'exposes size (defaultSize, sm) and custom spacing via ShadCard.spacingOf / sizeOf',
      (tester) async {
        late double defaultSpacing;
        late ShadCardSize defaultSize;
        late double smSpacing;
        late ShadCardSize smSize;
        late double customSpacing;

        await pumpShadApp(
          tester,
          SingleChildScrollView(
            child: Column(
              children: [
                ShadCard(
                  size: ShadCardSize.defaultSize,
                  child: Builder(
                    builder: (context) {
                      defaultSpacing = ShadCard.spacingOf(context);
                      defaultSize = ShadCard.sizeOf(context);
                      return const ShadCardContent(child: Text('Default'));
                    },
                  ),
                ),
                ShadCard(
                  size: ShadCardSize.sm,
                  child: Builder(
                    builder: (context) {
                      smSpacing = ShadCard.spacingOf(context);
                      smSize = ShadCard.sizeOf(context);
                      return const ShadCardContent(child: Text('Small'));
                    },
                  ),
                ),
                ShadCard(
                  spacing: 24.0,
                  child: Builder(
                    builder: (context) {
                      customSpacing = ShadCard.spacingOf(context);
                      return const ShadCardContent(child: Text('Custom'));
                    },
                  ),
                ),
              ],
            ),
          ),
        );

        expect(defaultSpacing, 16.0);
        expect(defaultSize, ShadCardSize.defaultSize);
        expect(smSpacing, 12.0);
        expect(smSize, ShadCardSize.sm);
        expect(customSpacing, 24.0);
      },
    );

    testWidgets(
      'supports named slots, flushTop, edgeToEdge, removeBottomGap, header border, and dark theme',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadCard(
              width: 320,
              flushTop: true,
              header: const ShadCardHeader(
                showBorder: true,
                title: ShadCardTitle(child: Text('Terms of Service')),
                description: ShadCardDescription(
                  child: Text('Review before accepting.'),
                ),
              ),
              content: const ShadCardContent(
                edgeToEdge: true,
                removeBottomGap: true,
                child: ColoredBox(
                  key: ValueKey('edge-content'),
                  color: Color(0xFF262626),
                  child: SizedBox(
                    height: 60,
                    child: Center(child: Text('Body')),
                  ),
                ),
              ),
              footer: ShadCardFooter(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  ShadButton(
                    variant: ShadButtonVariant.outline,
                    onPressed: () {},
                    child: const Text('Decline'),
                  ),
                  ShadButton(onPressed: () {}, child: const Text('Accept')),
                ],
              ),
            ),
          ),
          theme: const ShadThemeData.dark(),
        );

        expect(find.text('Terms of Service'), findsOneWidget);
        expect(find.text('Body'), findsOneWidget);
        expect(find.text('Decline'), findsOneWidget);
        expect(find.text('Accept'), findsOneWidget);

        // Edge-to-edge content spans full card inner width (320 - 2px borders = 318)
        final edgeSize = tester.getSize(
          find.byKey(const ValueKey('edge-content')),
        );
        expect(edgeSize.width, closeTo(318.0, 2.0));

        // removeBottomGap eliminates the 16px section gap above the footer
        final edgeBottom = tester
            .getBottomLeft(find.byKey(const ValueKey('edge-content')))
            .dy;
        final footerTop = tester.getTopLeft(find.byType(ShadCardFooter)).dy;
        expect((footerTop - edgeBottom).abs(), lessThanOrEqualTo(1.0));
      },
    );
  });
}
