import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/menubar.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadMenubar', () {
    testWidgets('opens on click and switches sibling menus on hover', (
      tester,
    ) async {
      var printSelected = false;

      await pumpShadApp(
        tester,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: ShadMenubar(
              children: [
                ShadMenubarMenu(
                  children: [
                    const ShadMenubarTrigger(child: Text('File')),
                    ShadMenubarContent(
                      children: [
                        ShadMenubarGroup(
                          children: [
                            const ShadMenubarLabel(child: Text('Document')),
                            ShadMenubarItem(
                              shortcut: const ShadMenubarShortcut(text: '⌘T'),
                              onSelect: () {},
                              child: const Text('New Tab'),
                            ),
                            ShadMenubarItem(
                              shortcut: const ShadMenubarShortcut(text: '⌘P'),
                              onSelect: () => printSelected = true,
                              child: const Text('Print...'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                ShadMenubarMenu(
                  children: [
                    const ShadMenubarTrigger(child: Text('Edit')),
                    ShadMenubarContent(
                      children: const [
                        ShadMenubarItem(child: Text('Undo')),
                        ShadMenubarItem(child: Text('Redo')),
                      ],
                    ),
                  ],
                ),
                ShadMenubarMenu(
                  children: [
                    const ShadMenubarTrigger(child: Text('View')),
                    ShadMenubarContent(
                      children: const [
                        ShadMenubarItem(
                          variant: ShadMenubarItemVariant.destructive,
                          child: Text('Reset View'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();

      // Hovering before any menu is open does NOT open a menu.
      await gesture.moveTo(tester.getCenter(find.text('File')));
      await tester.pumpAndSettle();
      expect(find.text('New Tab'), findsNothing);

      // Clicking File opens File menu.
      await tester.tap(find.text('File'));
      await tester.pumpAndSettle();
      expect(find.text('New Tab'), findsOneWidget);
      expect(find.text('Undo'), findsNothing);

      // Hovering Edit while File is open immediately switches to Edit.
      await gesture.moveTo(tester.getCenter(find.text('Edit')));
      await tester.pumpAndSettle();
      expect(find.text('New Tab'), findsNothing);
      expect(find.text('Undo'), findsOneWidget);

      // Hovering View switches to View and shows destructive styling.
      await gesture.moveTo(tester.getCenter(find.text('View')));
      await tester.pumpAndSettle();
      expect(find.text('Undo'), findsNothing);
      expect(find.text('Reset View'), findsOneWidget);
      final resetStyle = DefaultTextStyle.of(
        tester.element(find.text('Reset View')),
      ).style;
      expect(resetStyle.color, const ShadThemeData.light().colors.destructive);

      // Hover back to File and select Print...
      await gesture.moveTo(tester.getCenter(find.text('File')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Print...'));
      await tester.pumpAndSettle();
      expect(printSelected, isTrue);
      expect(find.text('Print...'), findsNothing);
    });

    testWidgets(
      'switches sibling menus with Left/Right arrows and closes on Escape',
      (tester) async {
        await pumpShadApp(
          tester,
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 24),
              child: ShadMenubar(
                children: [
                  ShadMenubarMenu(
                    trigger: const ShadMenubarTrigger(child: Text('File')),
                    content: const ShadMenubarContent(
                      children: [ShadMenubarItem(child: Text('New File'))],
                    ),
                  ),
                  ShadMenubarMenu(
                    trigger: const ShadMenubarTrigger(child: Text('Edit')),
                    content: const ShadMenubarContent(
                      children: [ShadMenubarItem(child: Text('Cut'))],
                    ),
                  ),
                  ShadMenubarMenu(
                    trigger: const ShadMenubarTrigger(child: Text('Help')),
                    content: const ShadMenubarContent(
                      children: [ShadMenubarItem(child: Text('Docs'))],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
        expect(find.text('New File'), findsOneWidget);

        // Right arrow moves File -> Edit.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('New File'), findsNothing);
        expect(find.text('Cut'), findsOneWidget);

        // Right arrow moves Edit -> Help.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('Docs'), findsOneWidget);

        // Right arrow wraps Help -> File.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('New File'), findsOneWidget);

        // Left arrow wraps File -> Help.
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text('Docs'), findsOneWidget);

        // Escape dismisses.
        await tester.sendKeyEvent(LogicalKeyboardKey.escape);
        await tester.pumpAndSettle();
        expect(find.text('Docs'), findsNothing);
      },
    );

    testWidgets(
      'supports checkbox, radio group, disabled, and nested submenu',
      (tester) async {
        var fullUrls = true;
        var profile = 'benoit';
        var shareEmailCalled = false;
        var disabledCalled = false;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: ShadMenubar(
                    children: [
                      ShadMenubarMenu(
                        trigger: const ShadMenubarTrigger(child: Text('File')),
                        content: ShadMenubarContent(
                          children: [
                            ShadMenubarSub(
                              children: [
                                const ShadMenubarSubTrigger(
                                  child: Text('Share'),
                                ),
                                ShadMenubarSubContent(
                                  children: [
                                    ShadMenubarItem(
                                      onSelect: () => shareEmailCalled = true,
                                      child: const Text('Email link'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const ShadMenubarSeparator(),
                            ShadMenubarItem(
                              disabled: true,
                              inset: true,
                              onSelect: () => disabledCalled = true,
                              child: const Text('Disabled Action'),
                            ),
                          ],
                        ),
                      ),
                      ShadMenubarMenu(
                        trigger: const ShadMenubarTrigger(child: Text('View')),
                        content: ShadMenubarContent(
                          children: [
                            ShadMenubarCheckboxItem(
                              checked: fullUrls,
                              onChanged: (v) => setState(() => fullUrls = v),
                              child: const Text('Full URLs'),
                            ),
                            const ShadMenubarSeparator(),
                            ShadMenubarRadioGroup<String>(
                              value: profile,
                              onValueChange: (v) => setState(() => profile = v),
                              children: const [
                                ShadMenubarRadioItem(
                                  value: 'andy',
                                  child: Text('Andy'),
                                ),
                                ShadMenubarRadioItem(
                                  value: 'benoit',
                                  child: Text('Benoit'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        // Open View -> toggle checkbox and radio.
        await tester.tap(find.text('View'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Full URLs'));
        await tester.pumpAndSettle();
        expect(fullUrls, isFalse);

        await tester.tap(find.text('Andy'));
        await tester.pumpAndSettle();
        expect(profile, 'andy');

        // Switch to File -> test disabled item and nested submenu.
        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Disabled Action'));
        await tester.pumpAndSettle();
        expect(disabledCalled, isFalse);

        await tester.tap(find.text('Share'));
        await tester.pumpAndSettle();
        expect(find.text('Email link'), findsOneWidget);

        await tester.tap(find.text('Email link'));
        await tester.pumpAndSettle();
        expect(shareEmailCalled, isTrue);
        expect(find.text('Share'), findsNothing);
      },
    );

    testWidgets('mirrors arrow navigation and subtrigger chevron in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        Align(
          alignment: Alignment.topCenter,
          child: Padding(
            padding: const EdgeInsets.only(top: 24),
            child: ShadMenubar(
              children: [
                ShadMenubarMenu(
                  trigger: const ShadMenubarTrigger(child: Text('ملف')),
                  content: const ShadMenubarContent(
                    children: [
                      ShadMenubarSub(
                        children: [
                          ShadMenubarSubTrigger(child: Text('مشاركة')),
                          ShadMenubarSubContent(
                            children: [ShadMenubarItem(child: Text('بريد'))],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                ShadMenubarMenu(
                  trigger: const ShadMenubarTrigger(child: Text('تعديل')),
                  content: const ShadMenubarContent(
                    children: [ShadMenubarItem(child: Text('تراجع'))],
                  ),
                ),
              ],
            ),
          ),
        ),
      );

      final fileX = tester.getCenter(find.text('ملف')).dx;
      final editX = tester.getCenter(find.text('تعديل')).dx;
      expect(fileX, greaterThan(editX));

      await tester.tap(find.text('ملف'));
      await tester.pumpAndSettle();

      final chevron = tester.widget<ShadIcon>(find.byType(ShadIcon));
      expect(chevron.icon, ShadIconData.chevronLeft);

      // In RTL, ArrowLeft advances to the next menu ('تعديل').
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.pumpAndSettle();
      expect(find.text('تراجع'), findsOneWidget);
    });

    testWidgets(
      'dismisses on outside tap and toggles closed on trigger re-tap',
      (tester) async {
        await pumpShadApp(
          tester,
          Stack(
            children: [
              const Positioned(
                bottom: 16,
                left: 16,
                child: Text('Outside Area'),
              ),
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 24),
                  child: ShadMenubar(
                    children: [
                      ShadMenubarMenu(
                        trigger: const ShadMenubarTrigger(child: Text('File')),
                        content: const ShadMenubarContent(
                          children: [
                            ShadMenubarSub(
                              children: [
                                ShadMenubarSubTrigger(child: Text('Export')),
                                ShadMenubarSubContent(
                                  children: [
                                    ShadMenubarItem(child: Text('Export PDF')),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );

        // Open via tap, open submenu via keyboard ArrowDown + ArrowRight, close via ArrowLeft.
        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
        expect(find.text('Export'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
        await tester.pump();
        await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
        await tester.pumpAndSettle();
        expect(find.text('Export PDF'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
        await tester.pumpAndSettle();
        expect(find.text('Export PDF'), findsNothing);
        expect(find.text('Export'), findsOneWidget);

        // Tap outside dismisses.
        await tester.tap(find.text('Outside Area'));
        await tester.pumpAndSettle();
        expect(find.text('Export'), findsNothing);

        // Open and re-tap same trigger toggles closed.
        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
        expect(find.text('Export'), findsOneWidget);

        await tester.tap(find.text('File'));
        await tester.pumpAndSettle();
        expect(find.text('Export'), findsNothing);
      },
    );
  });
}
