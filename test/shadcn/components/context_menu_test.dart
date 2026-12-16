import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/context_menu.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadContextMenu', () {
    testWidgets('opens at right-click pointer position and dismisses cleanly', (
      tester,
    ) async {
      var reloadTapped = false;
      var forwardTapped = false;

      await pumpShadApp(
        tester,
        Center(
          child: ShadContextMenu(
            children: [
              ShadContextMenuTrigger(
                child: Container(
                  width: 300,
                  height: 180,
                  alignment: Alignment.center,
                  child: const Text('Right click here'),
                ),
              ),
              ShadContextMenuContent(
                width: 192,
                children: [
                  ShadContextMenuGroup(
                    children: [
                      const ShadContextMenuLabel(child: Text('Navigation')),
                      ShadContextMenuItem(
                        shortcut: const ShadContextMenuShortcut(text: '⌘['),
                        onSelect: () {},
                        child: const Text('Back'),
                      ),
                      ShadContextMenuItem(
                        disabled: true,
                        onSelect: () => forwardTapped = true,
                        child: const Text('Forward'),
                      ),
                      ShadContextMenuItem(
                        leading: const ShadIcon(ShadIconData.file),
                        shortcut: const ShadContextMenuShortcut(text: '⌘R'),
                        onSelect: () => reloadTapped = true,
                        child: const Text('Reload'),
                      ),
                    ],
                  ),
                  const ShadContextMenuSeparator(),
                  ShadContextMenuItem(
                    inset: true,
                    variant: ShadContextMenuItemVariant.destructive,
                    onSelect: () {},
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Reload'), findsNothing);

      // Secondary click (right click) at a specific point inside the trigger.
      const rightClickPos = Offset(320, 260);
      await tester.tapAt(rightClickPos, buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();

      expect(find.text('Navigation'), findsOneWidget);
      expect(find.text('Reload'), findsOneWidget);
      expect(find.text('⌘R'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      // Menu top-left sits near the right-click global coordinates.
      final menuTopLeft = tester.getTopLeft(
        find.byType(ShadContextMenuContent),
      );
      expect(menuTopLeft.dx, closeTo(rightClickPos.dx, 10.0));
      expect(menuTopLeft.dy, closeTo(rightClickPos.dy, 10.0));

      // Verify destructive item color.
      final deleteStyle = DefaultTextStyle.of(
        tester.element(find.text('Delete')),
      ).style;
      expect(deleteStyle.color, const ShadThemeData.light().colors.destructive);

      // Disabled item does nothing.
      await tester.tap(find.text('Forward'));
      await tester.pumpAndSettle();
      expect(forwardTapped, isFalse);
      expect(find.text('Reload'), findsOneWidget);

      // Selecting item invokes callback and closes menu.
      await tester.tap(find.text('Reload'));
      await tester.pumpAndSettle();
      expect(reloadTapped, isTrue);
      expect(find.text('Reload'), findsNothing);
    });

    testWidgets('opens on long press and dismisses on Escape and outside tap', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        Stack(
          children: [
            const Positioned(top: 10, left: 10, child: Text('Outside')),
            Center(
              child: ShadContextMenu(
                trigger: const SizedBox(
                  width: 220,
                  height: 120,
                  child: Center(child: Text('Long press target')),
                ),
                content: ShadContextMenuContent(
                  children: const [ShadContextMenuItem(child: Text('Inspect'))],
                ),
              ),
            ),
          ],
        ),
      );

      await tester.longPress(find.text('Long press target'));
      await tester.pumpAndSettle();
      expect(find.text('Inspect'), findsOneWidget);

      // Escape dismisses.
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Inspect'), findsNothing);

      // Reopen via right-click and dismiss via outside tap.
      await tester.tap(
        find.text('Long press target'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();
      expect(find.text('Inspect'), findsOneWidget);

      await tester.tap(find.text('Outside'));
      await tester.pumpAndSettle();
      expect(find.text('Inspect'), findsNothing);
    });

    testWidgets('supports checkbox items, radio group, and nested submenu', (
      tester,
    ) async {
      var showBookmarks = true;
      var person = 'pedro';
      var devToolsSelected = false;

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadContextMenu(
                trigger: const SizedBox(
                  width: 240,
                  height: 140,
                  child: Center(child: Text('Context Zone')),
                ),
                content: ShadContextMenuContent(
                  children: [
                    ShadContextMenuSub(
                      children: [
                        const ShadContextMenuSubTrigger(
                          child: Text('More Tools'),
                        ),
                        ShadContextMenuSubContent(
                          children: [
                            ShadContextMenuItem(
                              onSelect: () => devToolsSelected = true,
                              child: const Text('Developer Tools'),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const ShadContextMenuSeparator(),
                    ShadContextMenuCheckboxItem(
                      checked: showBookmarks,
                      onChanged: (v) => setState(() => showBookmarks = v),
                      child: const Text('Show Bookmarks'),
                    ),
                    const ShadContextMenuSeparator(),
                    ShadContextMenuRadioGroup<String>(
                      value: person,
                      onValueChange: (v) => setState(() => person = v),
                      children: const [
                        ShadContextMenuLabel(child: Text('People')),
                        ShadContextMenuRadioItem(
                          value: 'pedro',
                          child: Text('Pedro Duarte'),
                        ),
                        ShadContextMenuRadioItem(
                          value: 'colm',
                          child: Text('Colm Tuite'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );

      await tester.tap(
        find.text('Context Zone'),
        buttons: kSecondaryMouseButton,
      );
      await tester.pumpAndSettle();

      // Toggle checkbox.
      await tester.tap(find.text('Show Bookmarks'));
      await tester.pumpAndSettle();
      expect(showBookmarks, isFalse);

      // Select radio option.
      await tester.tap(find.text('Colm Tuite'));
      await tester.pumpAndSettle();
      expect(person, 'colm');

      // Open submenu via tap and select nested item.
      await tester.tap(find.text('More Tools'));
      await tester.pumpAndSettle();
      expect(find.text('Developer Tools'), findsOneWidget);

      await tester.tap(find.text('Developer Tools'));
      await tester.pumpAndSettle();
      expect(devToolsSelected, isTrue);
      expect(find.text('More Tools'), findsNothing);
    });

    testWidgets('clamps to viewport edges and mirrors in RTL', (tester) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        Align(
          alignment: Alignment.bottomRight,
          child: ShadContextMenu(
            trigger: const SizedBox(
              width: 120,
              height: 120,
              child: Center(child: Text('Corner')),
            ),
            content: ShadContextMenuContent(
              width: 180,
              children: const [
                ShadContextMenuSub(
                  children: [
                    ShadContextMenuSubTrigger(child: Text('أدوات')),
                    ShadContextMenuSubContent(
                      children: [ShadContextMenuItem(child: Text('حذف'))],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.text('Corner'), buttons: kSecondaryMouseButton);
      await tester.pumpAndSettle();

      final rect = tester.getRect(find.byType(ShadContextMenuContent));
      expect(rect.right, lessThanOrEqualTo(800.0));
      expect(rect.bottom, lessThanOrEqualTo(600.0));

      final chevron = tester.widget<ShadIcon>(find.byType(ShadIcon));
      expect(chevron.icon, ShadIconData.chevronLeft);
    });

    testWidgets(
      'repositions on second right-click and respects explicit side',
      (tester) async {
        await pumpShadApp(
          tester,
          Center(
            child: ShadContextMenu(
              trigger: const SizedBox(
                width: 400,
                height: 300,
                child: Center(child: Text('Canvas')),
              ),
              content: const ShadContextMenuContent(
                side: ShadSide.top,
                width: 160,
                children: [
                  ShadContextMenuItem(child: Text('Copy')),
                  ShadContextMenuItem(child: Text('Paste')),
                ],
              ),
            ),
          ),
        );

        // First right-click opens above click Y because side == ShadSide.top.
        const firstPos = Offset(300, 300);
        await tester.tapAt(firstPos, buttons: kSecondaryMouseButton);
        await tester.pumpAndSettle();

        final firstRect = tester.getRect(find.byType(ShadContextMenuContent));
        expect(firstRect.bottom, lessThanOrEqualTo(firstPos.dy));

        // Second right-click inside trigger repositions menu without closing.
        const secondPos = Offset(450, 340);
        await tester.tapAt(secondPos, buttons: kSecondaryMouseButton);
        await tester.pumpAndSettle();

        final secondRect = tester.getRect(find.byType(ShadContextMenuContent));
        expect(secondRect.left, greaterThan(firstRect.left));
        expect(secondRect.bottom, lessThanOrEqualTo(secondPos.dy));
      },
    );
  });
}
