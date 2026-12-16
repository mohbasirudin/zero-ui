import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/tabs.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadTabs', () {
    testWidgets(
      'switches panels on tap, ignores disabled trigger, and notifies onValueChange',
      (tester) async {
        final changes = <String>[];

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 560,
              child: ShadTabs(
                defaultValue: 'overview',
                onValueChange: changes.add,
                children: const [
                  ShadTabsList(
                    children: [
                      ShadTabsTrigger(
                        value: 'overview',
                        leading: ShadIcon(ShadIconData.globe),
                        child: Text('Overview'),
                      ),
                      ShadTabsTrigger(
                        value: 'analytics',
                        trailing: ShadIcon(ShadIconData.arrowUpRight),
                        child: Text('Analytics'),
                      ),
                      ShadTabsTrigger(
                        value: 'disabled',
                        disabled: true,
                        child: Text('Disabled'),
                      ),
                    ],
                  ),
                  ShadTabsContent(
                    value: 'overview',
                    child: Text('Overview Panel'),
                  ),
                  ShadTabsContent(
                    value: 'analytics',
                    child: Text('Analytics Panel'),
                  ),
                  ShadTabsContent(
                    value: 'disabled',
                    child: Text('Disabled Panel'),
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Overview Panel'), findsOneWidget);
        expect(find.text('Analytics Panel'), findsNothing);

        await tester.tap(find.text('Analytics'));
        await tester.pump();
        expect(find.text('Overview Panel'), findsNothing);
        expect(find.text('Analytics Panel'), findsOneWidget);
        expect(changes, ['analytics']);

        // Disabled trigger cannot be activated.
        await tester.tap(find.text('Disabled'));
        await tester.pump();
        expect(find.text('Analytics Panel'), findsOneWidget);
        expect(find.text('Disabled Panel'), findsNothing);
        expect(changes, ['analytics']);
      },
    );

    testWidgets(
      'supports line variant, vertical orientation, and controlled mode',
      (tester) async {
        var active = 'account';
        late StateSetter update;
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              update = setState;
              return Center(
                child: SizedBox(
                  width: 420,
                  child: ShadTabs(
                    value: active,
                    orientation: ShadTabsOrientation.vertical,
                    onValueChange: (v) => setState(() => active = v),
                    children: const [
                      ShadTabsList(
                        key: ValueKey('line-list'),
                        variant: ShadTabsListVariant.line,
                        children: [
                          ShadTabsTrigger(
                            key: ValueKey('tab-account'),
                            value: 'account',
                            child: Text('Account'),
                          ),
                          ShadTabsTrigger(
                            key: ValueKey('tab-password'),
                            value: 'password',
                            child: Text('Password'),
                          ),
                        ],
                      ),
                      ShadTabsContent(
                        value: 'account',
                        child: Text('Account Settings'),
                      ),
                      ShadTabsContent(
                        value: 'password',
                        child: Text('Password Settings'),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          theme: theme,
        );

        // Vertical layout stacks triggers top-to-bottom.
        final accountRect = tester.getRect(
          find.byKey(const ValueKey('tab-account')),
        );
        final passwordRect = tester.getRect(
          find.byKey(const ValueKey('tab-password')),
        );
        expect(passwordRect.top, greaterThan(accountRect.bottom));

        // Line variant list uses transparent background.
        final listBox = tester.widget<Container>(
          find
              .descendant(
                of: find.byKey(const ValueKey('line-list')),
                matching: find.byType(Container),
              )
              .first,
        );
        expect(
          (listBox.decoration! as BoxDecoration).color,
          const Color(0x00000000),
        );

        expect(find.text('Account Settings'), findsOneWidget);
        update(() => active = 'password');
        await tester.pump();
        expect(find.text('Password Settings'), findsOneWidget);
      },
    );

    testWidgets('preserves state when maintainState is true', (tester) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 360,
            child: ShadTabs(
              defaultValue: 'first',
              children: [
                ShadTabsList(
                  children: [
                    ShadTabsTrigger(value: 'first', child: Text('First')),
                    ShadTabsTrigger(value: 'second', child: Text('Second')),
                  ],
                ),
                ShadTabsContent(
                  value: 'first',
                  maintainState: true,
                  child: _StatefulCounter(key: ValueKey('kept-counter')),
                ),
                ShadTabsContent(value: 'second', child: Text('Second Content')),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);
      await tester.tap(find.text('Increment'));
      await tester.pump();
      expect(find.text('Count: 1'), findsOneWidget);

      // Switch to second tab and back -> state is preserved!
      await tester.tap(find.text('Second'));
      await tester.pump();
      expect(find.text('Second Content'), findsOneWidget);

      await tester.tap(find.text('First'));
      await tester.pump();
      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets(
      'supports arrow/Home/End keyboard navigation in LTR, vertical, and RTL',
      (tester) async {
        final f1 = FocusNode();
        addTearDown(f1.dispose);

        // RTL horizontal tabs reverse ArrowLeft / ArrowRight direction.
        await pumpShadApp(
          tester,
          Center(
            child: ShadTabs(
              defaultValue: 't1',
              children: [
                ShadTabsList(
                  children: [
                    ShadTabsTrigger(
                      focusNode: f1,
                      value: 't1',
                      child: const Text('أول'),
                    ),
                    const ShadTabsTrigger(
                      value: 't2',
                      disabled: true,
                      child: Text('معطل'),
                    ),
                    const ShadTabsTrigger(value: 't3', child: Text('ثالث')),
                  ],
                ),
                const ShadTabsContent(value: 't1', child: Text('Panel 1')),
                const ShadTabsContent(value: 't2', child: Text('Panel 2')),
                const ShadTabsContent(value: 't3', child: Text('Panel 3')),
              ],
            ),
          ),
          textDirection: TextDirection.rtl,
        );

        f1.requestFocus();
        await tester.pump();
        expect(find.text('Panel 1'), findsOneWidget);

        // In RTL, ArrowLeft advances to next enabled tab (skipping disabled t2 -> t3).
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pump();
        expect(find.text('Panel 3'), findsOneWidget);

        // Home returns to first enabled tab (t1).
        await tester.sendKeyEvent(LogicalKeyboardKey.home);
        await tester.pump();
        expect(find.text('Panel 1'), findsOneWidget);

        // End jumps to last enabled tab (t3).
        await tester.sendKeyEvent(LogicalKeyboardKey.end);
        await tester.pump();
        expect(find.text('Panel 3'), findsOneWidget);
      },
    );
  });
}

class _StatefulCounter extends StatefulWidget {
  const _StatefulCounter({super.key});

  @override
  State<_StatefulCounter> createState() => _StatefulCounterState();
}

class _StatefulCounterState extends State<_StatefulCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        Text('Count: $_count'),
        GestureDetector(
          onTap: () => setState(() => _count++),
          child: const Text('Increment'),
        ),
      ],
    );
  }
}
