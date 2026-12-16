import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/navigation_menu.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadNavigationMenu', () {
    testWidgets(
      'opens, switches panels, rotates chevron, and closes on link tap',
      (tester) async {
        String? clickedLink;
        String? lastValue;

        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Builder(
                builder: (context) {
                  final theme = ShadTheme.of(context);
                  return ShadNavigationMenu(
                    onValueChange: (v) => lastValue = v,
                    child: ShadNavigationMenuList(
                      children: [
                        ShadNavigationMenuItem(
                          value: 'getting-started',
                          children: [
                            const ShadNavigationMenuTrigger(
                              child: Text('Getting started'),
                            ),
                            ShadNavigationMenuContent(
                              width: 300,
                              children: [
                                ShadNavigationMenuLink(
                                  onTap: () => clickedLink = 'intro',
                                  child: const Text('Introduction'),
                                ),
                                ShadNavigationMenuLink(
                                  active: true,
                                  onTap: () => clickedLink = 'install',
                                  child: const Text('Installation'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ShadNavigationMenuItem(
                          value: 'components',
                          children: [
                            const ShadNavigationMenuTrigger(
                              child: Text('Components'),
                            ),
                            ShadNavigationMenuContent(
                              width: 320,
                              children: [
                                ShadNavigationMenuLink(
                                  onTap: () => clickedLink = 'dialog',
                                  child: const Text('Alert Dialog'),
                                ),
                              ],
                            ),
                          ],
                        ),
                        ShadNavigationMenuItem(
                          value: 'docs',
                          child: ShadNavigationMenuLink(
                            style: shadNavigationMenuTriggerStyle(theme),
                            onTap: () => clickedLink = 'docs',
                            child: const Text('Docs'),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ),
        );

        // Initially closed.
        expect(find.text('Introduction'), findsNothing);
        expect(find.text('Alert Dialog'), findsNothing);

        // Open first panel via tap.
        await tester.tap(find.text('Getting started'));
        await tester.pumpAndSettle();

        expect(lastValue, 'getting-started');
        expect(find.text('Introduction'), findsOneWidget);
        expect(find.text('Installation'), findsOneWidget);

        // Verify first trigger chevron rotated to 0.5 turns while second is 0.0.
        final rotations = tester
            .widgetList<AnimatedRotation>(find.byType(AnimatedRotation))
            .toList();
        expect(rotations.length, 2);
        expect(rotations[0].turns, 0.5);
        expect(rotations[1].turns, 0.0);

        // Switch directly to second panel without needing to close first.
        await tester.tap(find.text('Components'));
        await tester.pumpAndSettle();

        expect(lastValue, 'components');
        expect(find.text('Introduction'), findsNothing);
        expect(find.text('Alert Dialog'), findsOneWidget);

        // Tapping link inside content triggers onTap and closes menu.
        await tester.tap(find.text('Alert Dialog'));
        await tester.pumpAndSettle();

        expect(clickedLink, 'dialog');
        expect(lastValue, isNull);
        expect(find.text('Alert Dialog'), findsNothing);

        // Tapping standalone top-level Docs link works.
        await tester.tap(find.text('Docs'));
        await tester.pump();
        expect(clickedLink, 'docs');
      },
    );

    testWidgets(
      'supports viewport: false per-item portal mode and Escape dismissal',
      (tester) async {
        await pumpShadApp(
          tester,
          const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 24),
              child: ShadNavigationMenu(
                viewport: false,
                defaultValue: 'item-a',
                child: ShadNavigationMenuList(
                  children: [
                    ShadNavigationMenuItem(
                      value: 'item-a',
                      children: [
                        ShadNavigationMenuTrigger(child: Text('Item A')),
                        ShadNavigationMenuContent(
                          width: 200,
                          child: Text('Panel A Content'),
                        ),
                      ],
                    ),
                    ShadNavigationMenuItem(
                      value: 'item-b',
                      children: [
                        ShadNavigationMenuTrigger(child: Text('Item B')),
                        ShadNavigationMenuContent(
                          width: 200,
                          child: Text('Panel B Content'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        // defaultValue opens Panel A immediately.
        expect(find.text('Panel A Content'), findsOneWidget);
        expect(find.text('Panel B Content'), findsNothing);

        // Switch to Panel B.
        await tester.tap(find.text('Item B'));
        await tester.pumpAndSettle();
        expect(find.text('Panel A Content'), findsNothing);
        expect(find.text('Panel B Content'), findsOneWidget);

        // Escape dismisses Panel B.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Panel B Content'), findsNothing);
      },
    );

    testWidgets(
      'supports hover opening, instant panel switching, and close delay',
      (tester) async {
        await pumpShadApp(
          tester,
          const Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: EdgeInsets.only(top: 24),
              child: ShadNavigationMenu(
                hoverDelay: Duration(milliseconds: 50),
                closeDelay: Duration(milliseconds: 100),
                child: ShadNavigationMenuList(
                  children: [
                    ShadNavigationMenuItem(
                      value: 'one',
                      children: [
                        ShadNavigationMenuTrigger(child: Text('Trigger One')),
                        ShadNavigationMenuContent(
                          width: 200,
                          child: Text('Content One'),
                        ),
                      ],
                    ),
                    ShadNavigationMenuItem(
                      value: 'two',
                      children: [
                        ShadNavigationMenuTrigger(child: Text('Trigger Two')),
                        ShadNavigationMenuContent(
                          width: 200,
                          child: Text('Content Two'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);

        // Hover over Trigger One.
        await mouse.moveTo(tester.getCenter(find.text('Trigger One')));
        await tester.pump(const Duration(milliseconds: 60));
        expect(find.text('Content One'), findsOneWidget);

        // Move to Trigger Two -> switches immediately.
        await mouse.moveTo(tester.getCenter(find.text('Trigger Two')));
        await tester.pump();
        expect(find.text('Content Two'), findsOneWidget);
        expect(find.text('Content One'), findsNothing);

        // Move mouse away -> closes after closeDelay.
        await mouse.moveTo(const Offset(5, 5));
        await tester.pump(const Duration(milliseconds: 120));
        expect(find.text('Content Two'), findsNothing);
      },
    );

    testWidgets('supports keyboard arrow focus traversal and RTL mirroring', (
      tester,
    ) async {
      final node1 = FocusNode();
      final node2 = FocusNode();
      addTearDown(() {
        node1.dispose();
        node2.dispose();
      });

      await pumpShadApp(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: ShadNavigationMenu(
              child: ShadNavigationMenuList(
                children: [
                  ShadNavigationMenuItem(
                    value: 'start',
                    children: [
                      ShadNavigationMenuTrigger(
                        focusNode: node1,
                        child: const Text('البدء'),
                      ),
                      const ShadNavigationMenuContent(
                        width: 220,
                        child: Text('مقدمة'),
                      ),
                    ],
                  ),
                  ShadNavigationMenuItem(
                    value: 'comps',
                    children: [
                      ShadNavigationMenuTrigger(
                        focusNode: node2,
                        child: const Text('المكونات'),
                      ),
                      const ShadNavigationMenuContent(
                        width: 220,
                        child: Text('حوار'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        textDirection: TextDirection.rtl,
      );

      // In RTL, first trigger is on the right of second trigger.
      expect(
        tester.getRect(find.text('البدء')).left,
        greaterThan(tester.getRect(find.text('المكونات')).left),
      );

      // Focus node1, press ArrowLeft in RTL moves to node2.
      node1.requestFocus();
      await tester.pump();
      expect(node1.hasFocus, isTrue);

      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pump();
      expect(node2.hasFocus, isTrue);

      // ArrowDown opens focused trigger's panel.
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
      await tester.pumpAndSettle();
      expect(find.text('حوار'), findsOneWidget);
    });
  });
}
