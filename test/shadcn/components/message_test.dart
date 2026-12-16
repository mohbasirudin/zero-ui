import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/avatar.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/message.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadMessage', () {
    testWidgets(
      'renders start-aligned message with avatar, header, body, footer',
      (tester) async {
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 400,
            child: ShadMessage(
              align: ShadMessageAlign.start,
              children: [
                ShadMessageAvatar(
                  child: ShadAvatar(
                    fallback: ShadAvatarFallback(child: Text('OL')),
                  ),
                ),
                ShadMessageContent(
                  children: [
                    ShadMessageHeader(text: 'Olivia'),
                    Text('I already checked the logs.'),
                    ShadMessageFooter(text: 'Delivered'),
                  ],
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('OL'), findsOneWidget);
        expect(find.text('Olivia'), findsOneWidget);
        expect(find.text('I already checked the logs.'), findsOneWidget);
        expect(find.text('Delivered'), findsOneWidget);

        final avatarRect = tester.getRect(find.byType(ShadAvatar));
        final bodyRect = tester.getRect(
          find.text('I already checked the logs.'),
        );
        final footerRect = tester.getRect(find.text('Delivered'));

        // Start alignment: avatar is on the left of content
        expect(avatarRect.right, lessThanOrEqualTo(bodyRect.left));
        // Avatar stays clear of the footer (shifted above footer top)
        expect(avatarRect.bottom, lessThanOrEqualTo(footerRect.top));
      },
    );

    testWidgets(
      'end-aligned message places avatar at end and keeps header at start',
      (tester) async {
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 400,
            child: ShadMessage(
              align: ShadMessageAlign.end,
              children: [
                ShadMessageAvatar(
                  child: ShadAvatar(
                    fallback: ShadAvatarFallback(child: Text('ME')),
                  ),
                ),
                ShadMessageContent(
                  children: [
                    ShadMessageHeader(text: 'Me'),
                    SizedBox(width: 220, child: Text('Deploying to prod.')),
                    ShadMessageFooter(text: 'Read'),
                  ],
                ),
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        final avatarRect = tester.getRect(find.byType(ShadMessageAvatar));
        final contentRect = tester.getRect(find.byType(ShadMessageContent));
        final headerRect = tester.getRect(find.byType(ShadMessageHeader));
        final footerRect = tester.getRect(find.byType(ShadMessageFooter));

        // End alignment: avatar sits to the right of content
        expect(avatarRect.left, greaterThanOrEqualTo(contentRect.right));
        // Header stays pinned to inline-start of content even on align=end
        expect(headerRect.left, closeTo(contentRect.left, 1.0));
        // Footer aligns to inline-end of content
        expect(footerRect.right, closeTo(contentRect.right, 1.0));
      },
    );

    testWidgets(
      'ShadMessageGroup stacks messages with empty avatar spacer alignment',
      (tester) async {
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 400,
            child: ShadMessageGroup(
              children: [
                ShadMessage(
                  children: [
                    ShadMessageAvatar(),
                    ShadMessageContent(child: Text('First message')),
                  ],
                ),
                ShadMessage(
                  children: [
                    ShadMessageAvatar(
                      child: ShadAvatar(
                        fallback: ShadAvatarFallback(child: Text('CN')),
                      ),
                    ),
                    ShadMessageContent(child: Text('Second message')),
                  ],
                ),
              ],
            ),
          ),
        );

        final firstContentLeft = tester
            .getRect(find.text('First message'))
            .left;
        final secondContentLeft = tester
            .getRect(find.text('Second message'))
            .left;

        expect(firstContentLeft, closeTo(secondContentLeft, 0.5));
      },
    );

    testWidgets('supports action buttons inside ShadMessageFooter', (
      tester,
    ) async {
      var retried = false;
      await pumpShadApp(
        tester,
        SizedBox(
          width: 360,
          child: ShadMessage(
            align: ShadMessageAlign.end,
            content: ShadMessageContent(
              footer: ShadMessageFooter(
                children: [
                  const Text('Failed to send'),
                  ShadButton(
                    variant: ShadButtonVariant.ghost,
                    size: ShadButtonSize.iconXs,
                    semanticLabel: 'Retry',
                    onPressed: () => retried = true,
                    child: const ShadIcon(ShadIconData.arrowUpRight),
                  ),
                ],
              ),
              child: const Text('Okay drop me a link.'),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(ShadButton));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('mirrors layout in RTL directionality', (tester) async {
      await pumpShadApp(
        tester,
        const SizedBox(
          width: 400,
          child: ShadMessage(
            align: ShadMessageAlign.start,
            avatar: ShadMessageAvatar(
              child: ShadAvatar(fallback: ShadAvatarFallback(child: Text('R'))),
            ),
            content: ShadMessageContent(child: Text('مرحبا')),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      final avatarRect = tester.getRect(find.byType(ShadMessageAvatar));
      final bodyRect = tester.getRect(find.text('مرحبا'));
      // In RTL, inline-start avatar is on the right of the content
      expect(avatarRect.left, greaterThanOrEqualTo(bodyRect.right));
    });
  });
}
