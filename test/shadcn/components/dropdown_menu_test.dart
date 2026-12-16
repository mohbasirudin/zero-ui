import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/dropdown_menu.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadDropdownMenu', () {
    testWidgets('opens on trigger tap, selects item, and closes', (
      tester,
    ) async {
      var profileTapped = false;
      var disabledTapped = false;

      await pumpShadApp(
        tester,
        Center(
          child: ShadDropdownMenu(
            children: [
              const ShadDropdownMenuTrigger(
                child: ShadButton(
                  variant: ShadButtonVariant.outline,
                  child: Text('Open Menu'),
                ),
              ),
              ShadDropdownMenuContent(
                children: [
                  ShadDropdownMenuGroup(
                    children: [
                      const ShadDropdownMenuLabel(child: Text('My Account')),
                      ShadDropdownMenuItem(
                        leading: const ShadIcon(ShadIconData.file),
                        shortcut: const ShadDropdownMenuShortcut(text: '⇧⌘P'),
                        onSelect: () => profileTapped = true,
                        child: const Text('Profile'),
                      ),
                      ShadDropdownMenuItem(
                        disabled: true,
                        onSelect: () => disabledTapped = true,
                        child: const Text('API'),
                      ),
                    ],
                  ),
                  const ShadDropdownMenuSeparator(),
                  ShadDropdownMenuItem(
                    inset: true,
                    variant: ShadDropdownMenuItemVariant.destructive,
                    onSelect: () {},
                    child: const Text('Log out'),
                  ),
                ],
              ),
            ],
          ),
        ),
      );

      expect(find.text('Profile'), findsNothing);

      await tester.tap(find.text('Open Menu'));
      await tester.pumpAndSettle();

      expect(find.text('My Account'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('⇧⌘P'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);

      // Verify destructive item uses destructive color.
      final logoutStyle = DefaultTextStyle.of(
        tester.element(find.text('Log out')),
      ).style;
      expect(logoutStyle.color, const ShadThemeData.light().colors.destructive);

      // Disabled item does not fire or close menu.
      await tester.tap(find.text('API'));
      await tester.pumpAndSettle();
      expect(disabledTapped, isFalse);
      expect(find.text('Profile'), findsOneWidget);

      // Selecting enabled item invokes callback and closes menu.
      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(profileTapped, isTrue);
      expect(find.text('Profile'), findsNothing);
    });

    testWidgets('dismisses on Escape key and outside tap', (tester) async {
      final openChanges = <bool>[];

      await pumpShadApp(
        tester,
        Stack(
          children: [
            const Positioned(top: 8, left: 8, child: Text('Outside Target')),
            Center(
              child: ShadDropdownMenu(
                onOpenChange: openChanges.add,
                trigger: const ShadButton(child: Text('Trigger')),
                content: ShadDropdownMenuContent(
                  children: [
                    ShadDropdownMenuItem(
                      onSelect: () {},
                      child: const Text('Action A'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );

      // Open and dismiss with Escape.
      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();
      expect(find.text('Action A'), findsOneWidget);

      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();
      expect(find.text('Action A'), findsNothing);
      expect(openChanges, [true, false]);

      // Reopen and dismiss with outside tap.
      await tester.tap(find.text('Trigger'));
      await tester.pumpAndSettle();
      expect(find.text('Action A'), findsOneWidget);

      await tester.tap(find.text('Outside Target'));
      await tester.pumpAndSettle();
      expect(find.text('Action A'), findsNothing);
    });

    testWidgets('supports checkbox items and radio groups', (tester) async {
      var statusBar = true;
      var activityBar = false;
      var position = 'bottom';

      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return Center(
              child: ShadDropdownMenu(
                defaultOpen: true,
                trigger: const ShadButton(child: Text('Preferences')),
                content: ShadDropdownMenuContent(
                  children: [
                    ShadDropdownMenuCheckboxItem(
                      checked: statusBar,
                      onChanged: (v) => setState(() => statusBar = v),
                      child: const Text('Status Bar'),
                    ),
                    ShadDropdownMenuCheckboxItem(
                      checked: activityBar,
                      disabled: true,
                      onChanged: (v) => setState(() => activityBar = v),
                      child: const Text('Activity Bar'),
                    ),
                    const ShadDropdownMenuSeparator(),
                    ShadDropdownMenuRadioGroup<String>(
                      value: position,
                      onValueChange: (v) => setState(() => position = v),
                      children: const [
                        ShadDropdownMenuRadioItem(
                          value: 'top',
                          child: Text('Top'),
                        ),
                        ShadDropdownMenuRadioItem(
                          value: 'bottom',
                          child: Text('Bottom'),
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
      await tester.pumpAndSettle();

      // Initially 1 checkmark (Status Bar).
      expect(
        find.byWidgetPredicate(
          (w) => w is ShadIcon && w.icon == ShadIconData.check,
        ),
        findsOneWidget,
      );

      // Toggle Status Bar off.
      await tester.tap(find.text('Status Bar'));
      await tester.pumpAndSettle();
      expect(statusBar, isFalse);
      expect(
        find.byWidgetPredicate(
          (w) => w is ShadIcon && w.icon == ShadIconData.check,
        ),
        findsNothing,
      );

      // Disabled checkbox does not toggle.
      await tester.tap(find.text('Activity Bar'));
      await tester.pumpAndSettle();
      expect(activityBar, isFalse);

      // Select 'Top' radio item.
      await tester.tap(find.text('Top'));
      await tester.pumpAndSettle();
      expect(position, 'top');
    });

    testWidgets('opens nested submenus via tap/hover and selects leaf item', (
      tester,
    ) async {
      var emailSelected = false;

      await pumpShadApp(
        tester,
        Center(
          child: ShadDropdownMenu(
            defaultOpen: true,
            trigger: const ShadButton(child: Text('Share Menu')),
            content: ShadDropdownMenuContent(
              children: [
                ShadDropdownMenuSub(
                  children: [
                    const ShadDropdownMenuSubTrigger(
                      child: Text('Invite users'),
                    ),
                    ShadDropdownMenuPortal(
                      child: ShadDropdownMenuSubContent(
                        children: [
                          ShadDropdownMenuItem(
                            onSelect: () => emailSelected = true,
                            child: const Text('Email'),
                          ),
                          const ShadDropdownMenuItem(child: Text('Message')),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsNothing);

      // Hovering subtrigger opens submenu.
      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();
      await gesture.moveTo(tester.getCenter(find.text('Invite users')));
      await tester.pumpAndSettle();

      expect(find.text('Email'), findsOneWidget);

      // Tapping submenu leaf invokes onSelect and closes menu tree cleanly.
      await tester.tap(find.text('Email'));
      await tester.pumpAndSettle();
      expect(emailSelected, isTrue);
      expect(find.text('Invite users'), findsNothing);
      expect(find.text('Email'), findsNothing);
    });

    testWidgets('mirrors subtrigger chevron and submenu side in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        Center(
          child: ShadDropdownMenu(
            defaultOpen: true,
            trigger: const ShadButton(child: Text('افتح القائمة')),
            content: ShadDropdownMenuContent(
              children: [
                ShadDropdownMenuSub(
                  defaultOpen: true,
                  children: [
                    const ShadDropdownMenuSubTrigger(
                      child: Text('دعوة المستخدمين'),
                    ),
                    ShadDropdownMenuPortal(
                      child: ShadDropdownMenuSubContent(
                        children: const [
                          ShadDropdownMenuItem(child: Text('البريد')),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final chevron = tester.widget<ShadIcon>(find.byType(ShadIcon));
      expect(chevron.icon, ShadIconData.chevronLeft);

      final triggerX = tester.getCenter(find.text('دعوة المستخدمين')).dx;
      final subItemX = tester.getCenter(find.text('البريد')).dx;
      expect(subItemX, lessThan(triggerX));
    });

    testWidgets(
      'supports keyboard ArrowDown/Up/Right/Left and controlled open',
      (tester) async {
        var controlledOpen = false;
        var secondSelected = false;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: ShadDropdownMenu(
                  open: controlledOpen,
                  onOpenChange: (next) => setState(() => controlledOpen = next),
                  side: ShadSide.bottom,
                  align: ShadAlign.end,
                  sideOffset: 8.0,
                  trigger: const ShadButton(child: Text('Controlled')),
                  content: ShadDropdownMenuContent(
                    children: [
                      ShadDropdownMenuItem(
                        onSelect: () {},
                        child: const Text('First'),
                      ),
                      ShadDropdownMenuItem(
                        onSelect: () => secondSelected = true,
                        child: const Text('Second'),
                      ),
                      ShadDropdownMenuSub(
                        children: const [
                          ShadDropdownMenuSubTrigger(child: Text('Sub Item')),
                          ShadDropdownMenuSubContent(
                            children: [
                              ShadDropdownMenuItem(child: Text('Nested Child')),
                            ],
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

        await tester.tap(find.text('Controlled'));
        await tester.pumpAndSettle();
        expect(controlledOpen, isTrue);

        // ArrowDown focuses First, second ArrowDown focuses Second, third focuses Sub Item.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();

        // ArrowRight opens submenu from focused SubTrigger.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('Nested Child'), findsOneWidget);

        // ArrowLeft closes submenu back to parent trigger.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text('Nested Child'), findsNothing);

        // ArrowUp moves back to Second; Enter selects it and closes menu.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.enter);
        await tester.pumpAndSettle();
        expect(secondSelected, isTrue);
        expect(controlledOpen, isFalse);
      },
    );
  });
}
