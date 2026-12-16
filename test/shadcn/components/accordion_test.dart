import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/accordion.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadAccordion', () {
    testWidgets(
      'single mode opens one item at a time and respects collapsible flag',
      (tester) async {
        String? lastValue;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 400,
              child: ShadAccordion(
                type: ShadAccordionType.single,
                collapsible: true,
                defaultValue: 'shipping',
                onValueChange: (v) => lastValue = v,
                children: const [
                  ShadAccordionItem(
                    value: 'shipping',
                    children: [
                      ShadAccordionTrigger(child: Text('Shipping')),
                      ShadAccordionContent(child: Text('Standard 5-7 days')),
                    ],
                  ),
                  ShadAccordionItem(
                    value: 'returns',
                    children: [
                      ShadAccordionTrigger(child: Text('Returns')),
                      ShadAccordionContent(
                        child: Text('Accepted within 30 days'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Standard 5-7 days'), findsOneWidget);
        expect(find.text('Accepted within 30 days'), findsNothing);

        // Opening Returns closes Shipping
        await tester.tap(find.text('Returns'));
        await tester.pumpAndSettle();
        expect(lastValue, 'returns');
        expect(find.text('Standard 5-7 days'), findsNothing);
        expect(find.text('Accepted within 30 days'), findsOneWidget);

        // Clicking Returns again collapses it (collapsible: true)
        await tester.tap(find.text('Returns'));
        await tester.pumpAndSettle();
        expect(lastValue, isNull);
        expect(find.text('Accepted within 30 days'), findsNothing);

        // Non-collapsible single accordion cannot close active item
        String? nonCollapsibleLast = 'a';
        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 400,
              child: ShadAccordion(
                type: ShadAccordionType.single,
                collapsible: false,
                defaultValue: 'a',
                onValueChange: (v) => nonCollapsibleLast = v,
                children: const [
                  ShadAccordionItem(
                    value: 'a',
                    children: [
                      ShadAccordionTrigger(child: Text('Item A')),
                      ShadAccordionContent(child: Text('Body A')),
                    ],
                  ),
                  ShadAccordionItem(
                    value: 'b',
                    children: [
                      ShadAccordionTrigger(child: Text('Item B')),
                      ShadAccordionContent(child: Text('Body B')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('Item A'));
        await tester.pumpAndSettle();
        expect(nonCollapsibleLast, 'a');
        expect(find.text('Body A'), findsOneWidget);
      },
    );

    testWidgets(
      'multiple mode supports simultaneous open items (controlled & uncontrolled)',
      (tester) async {
        Set<String> openValues = {'notifications'};

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: SizedBox(
                  width: 400,
                  child: ShadAccordion(
                    type: ShadAccordionType.multiple,
                    values: openValues,
                    onValuesChange: (next) => setState(() => openValues = next),
                    children: const [
                      ShadAccordionItem(
                        value: 'notifications',
                        children: [
                          ShadAccordionTrigger(child: Text('Notifications')),
                          ShadAccordionContent(
                            child: Text('Email & push alerts'),
                          ),
                        ],
                      ),
                      ShadAccordionItem(
                        value: 'privacy',
                        children: [
                          ShadAccordionTrigger(child: Text('Privacy')),
                          ShadAccordionContent(child: Text('2FA and sessions')),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        expect(find.text('Email & push alerts'), findsOneWidget);
        expect(find.text('2FA and sessions'), findsNothing);

        await tester.tap(find.text('Privacy'));
        await tester.pumpAndSettle();
        expect(openValues, {'notifications', 'privacy'});
        expect(find.text('Email & push alerts'), findsOneWidget);
        expect(find.text('2FA and sessions'), findsOneWidget);

        await tester.tap(find.text('Notifications'));
        await tester.pumpAndSettle();
        expect(openValues, {'privacy'});
        expect(find.text('Email & push alerts'), findsNothing);
        expect(find.text('2FA and sessions'), findsOneWidget);
      },
    );

    testWidgets(
      'renders bordered style, rotating chevron icon, and custom icon',
      (tester) async {
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 400,
              child: ShadAccordion(
                bordered: true,
                defaultValue: 'billing',
                children: const [
                  ShadAccordionItem(
                    value: 'billing',
                    children: [
                      ShadAccordionTrigger(child: Text('Billing')),
                      ShadAccordionContent(
                        padding: EdgeInsets.only(bottom: 20),
                        child: Text('Monthly plans'),
                      ),
                    ],
                  ),
                  ShadAccordionItem(
                    value: 'security',
                    children: [
                      ShadAccordionTrigger(
                        icon: ShadIcon(
                          ShadIconData.plus,
                          key: ValueKey('plus'),
                        ),
                        child: Text('Security'),
                      ),
                      ShadAccordionContent(child: Text('SOC 2 Type II')),
                    ],
                  ),
                ],
              ),
            ),
          ),
          theme: theme,
        );

        // Rotating chevron: first item is open (0.5 turns), second closed (0.0 turns)
        final rotations = tester
            .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
            .toList();
        expect(rotations.length, 2);
        expect(rotations[0].turns, 0.5);
        expect(rotations[1].turns, 0.0);
        expect(find.byKey(const ValueKey('plus')), findsOneWidget);

        // Outer container has rounded border
        final outerContainer = tester.widget<Container>(
          find
              .descendant(
                of: find.byType(ShadAccordion),
                matching: find.byType(Container),
              )
              .first,
        );
        final deco = outerContainer.decoration! as BoxDecoration;
        expect(deco.borderRadius, theme.radii.borderRadiusLg);
        expect(deco.border, isNotNull);
      },
    );

    testWidgets(
      'supports disabled items, disabled accordion, and WAI-ARIA keyboard navigation',
      (tester) async {
        final f1 = FocusNode();
        final f2 = FocusNode();
        final f3 = FocusNode();
        addTearDown(f1.dispose);
        addTearDown(f2.dispose);
        addTearDown(f3.dispose);

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 400,
              child: ShadAccordion(
                children: [
                  ShadAccordionItem(
                    value: 'item-1',
                    children: [
                      ShadAccordionTrigger(
                        focusNode: f1,
                        child: const Text('First'),
                      ),
                      const ShadAccordionContent(child: Text('Body 1')),
                    ],
                  ),
                  ShadAccordionItem(
                    value: 'item-2',
                    disabled: true,
                    children: [
                      ShadAccordionTrigger(
                        focusNode: f2,
                        child: const Text('Disabled Second'),
                      ),
                      const ShadAccordionContent(child: Text('Body 2')),
                    ],
                  ),
                  ShadAccordionItem(
                    value: 'item-3',
                    children: [
                      ShadAccordionTrigger(
                        focusNode: f3,
                        child: const Text('Third'),
                      ),
                      const ShadAccordionContent(child: Text('Body 3')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Tapping disabled item does nothing
        await tester.tap(find.text('Disabled Second'));
        await tester.pumpAndSettle();
        expect(find.text('Body 2'), findsNothing);

        // Keyboard navigation skips disabled item
        f1.requestFocus();
        await tester.pump();
        expect(f1.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        expect(f3.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('Body 3'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(f1.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(f3.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        expect(f1.hasFocus, isTrue);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(find.text('Body 1'), findsOneWidget);
        expect(find.text('Body 3'), findsNothing);
      },
    );

    testWidgets('supports dark theme and RTL mirroring', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 360,
            child: ShadAccordion(
              defaultValue: 'item-1',
              children: [
                ShadAccordionItem(
                  value: 'item-1',
                  children: [
                    ShadAccordionTrigger(
                      child: Text('كيف يمكنني إعادة تعيين كلمة المرور؟'),
                    ),
                    ShadAccordionContent(
                      child: Text('انقر على نسيت كلمة المرور'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        theme: const ShadThemeData.dark(),
        textDirection: TextDirection.rtl,
      );

      expect(find.text('انقر على نسيت كلمة المرور'), findsOneWidget);
      // In RTL, trigger text is to the right of the trailing chevron icon
      final textDx = tester
          .getCenter(find.text('كيف يمكنني إعادة تعيين كلمة المرور؟'))
          .dx;
      final iconDx = tester.getCenter(find.byType(ShadIcon)).dx;
      expect(textDx, greaterThan(iconDx));
    });
  });
}
