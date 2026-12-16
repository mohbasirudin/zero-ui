import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/collapsible.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

class _StatefulCounter extends StatefulWidget {
  const _StatefulCounter();

  @override
  State<_StatefulCounter> createState() => _StatefulCounterState();
}

class _StatefulCounterState extends State<_StatefulCounter> {
  int count = 0;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => setState(() => count++),
      child: Text('Count: $count'),
    );
  }
}

void main() {
  group('ShadCollapsible', () {
    testWidgets(
      'uncontrolled expand/collapse animates and unmounts by default',
      (tester) async {
        final changes = <bool>[];

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 320,
              child: ShadCollapsible(
                defaultOpen: false,
                onOpenChange: changes.add,
                children: const [
                  ShadCollapsibleTrigger(child: Text('Toggle Details')),
                  ShadCollapsibleContent(child: Text('Hidden Panel Content')),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Toggle Details'), findsOneWidget);
        expect(find.text('Hidden Panel Content'), findsNothing);

        // Expand
        await tester.tap(find.text('Toggle Details'));
        await tester.pumpAndSettle();

        expect(changes, [true]);
        expect(find.text('Hidden Panel Content'), findsOneWidget);

        // Collapse
        await tester.tap(find.text('Toggle Details'));
        await tester.pumpAndSettle();

        expect(changes, [true, false]);
        expect(find.text('Hidden Panel Content'), findsNothing);
      },
    );

    testWidgets('supports controlled mode and ShadCollapsibleTrigger.builder', (
      tester,
    ) async {
      var open = false;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: SizedBox(
                width: 350,
                child: ShadCollapsible(
                  open: open,
                  onOpenChange: (v) => setState(() => open = v),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ShadCollapsibleTrigger(
                        builder: (context, isOpen, toggle) {
                          return ShadButton(
                            variant: ShadButtonVariant.outline,
                            onPressed: toggle,
                            child: Text(isOpen ? 'Hide' : 'Show'),
                          );
                        },
                      ),
                      const ShadCollapsibleContent(
                        child: Text('Order #4189 details'),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );

      expect(find.text('Show'), findsOneWidget);
      expect(find.text('Order #4189 details'), findsNothing);

      await tester.tap(find.text('Show'));
      await tester.pumpAndSettle();

      expect(open, isTrue);
      expect(find.text('Hide'), findsOneWidget);
      expect(find.text('Order #4189 details'), findsOneWidget);
    });

    testWidgets('maintainState: true preserves child state while collapsed', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: SizedBox(
            width: 300,
            child: ShadCollapsible(
              defaultOpen: true,
              children: [
                ShadCollapsibleTrigger(child: Text('Toggle')),
                ShadCollapsibleContent(
                  maintainState: true,
                  child: _StatefulCounter(),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Count: 0'), findsOneWidget);
      await tester.tap(find.text('Count: 0'));
      await tester.pump();
      expect(find.text('Count: 1'), findsOneWidget);

      // Collapse (offstage)
      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.text('Count: 1'), findsNothing); // skipOffstage: true default
      expect(find.text('Count: 1', skipOffstage: false), findsOneWidget);

      // Expand again -> count preserved!
      await tester.tap(find.text('Toggle'));
      await tester.pumpAndSettle();
      expect(find.text('Count: 1'), findsOneWidget);
    });

    testWidgets(
      'ShadCollapsible.of(context) exposes state and controls, plus nested collapsibles',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadCollapsible(
              defaultOpen: false,
              child: Builder(
                builder: (context) {
                  final scope = ShadCollapsible.of(context);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => scope.setOpen(true),
                        child: Text('Parent open: ${scope.isOpen}'),
                      ),
                      const ShadCollapsibleContent(
                        child: ShadCollapsible(
                          defaultOpen: false,
                          children: [
                            ShadCollapsibleTrigger(child: Text('Child folder')),
                            ShadCollapsibleContent(child: Text('button.tsx')),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );

        expect(find.text('Parent open: false'), findsOneWidget);
        expect(find.text('Child folder'), findsNothing);

        await tester.tap(find.text('Parent open: false'));
        await tester.pumpAndSettle();
        expect(find.text('Parent open: true'), findsOneWidget);
        expect(find.text('Child folder'), findsOneWidget);
        expect(find.text('button.tsx'), findsNothing);

        await tester.tap(find.text('Child folder'));
        await tester.pumpAndSettle();
        expect(find.text('button.tsx'), findsOneWidget);
      },
    );

    testWidgets(
      'supports keyboard Enter/Space, disabled state, dark theme, and RTL',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        var disabledChanged = false;

        await pumpShadApp(
          tester,
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ShadCollapsible(
                children: [
                  ShadCollapsibleTrigger(
                    focusNode: focusNode,
                    child: const Text('الطلب #4189'),
                  ),
                  const ShadCollapsibleContent(child: Text('عنوان الشحن')),
                ],
              ),
              ShadCollapsible(
                disabled: true,
                onOpenChange: (_) => disabledChanged = true,
                children: const [
                  ShadCollapsibleTrigger(child: Text('Disabled Trigger')),
                  ShadCollapsibleContent(child: Text('Never Visible')),
                ],
              ),
            ],
          ),
          theme: const ShadThemeData.dark(),
          textDirection: TextDirection.rtl,
        );

        focusNode.requestFocus();
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(find.text('عنوان الشحن'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.space);
        await tester.pumpAndSettle();
        expect(find.text('عنوان الشحن'), findsNothing);

        await tester.tap(find.text('Disabled Trigger'));
        await tester.pumpAndSettle();
        expect(find.text('Never Visible'), findsNothing);
        expect(disabledChanged, isFalse);
      },
    );
  });
}
