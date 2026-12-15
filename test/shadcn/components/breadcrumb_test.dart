import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/breadcrumb.dart';
import 'package:zero_ui/shadcn/components/button.dart';
import 'package:zero_ui/shadcn/components/dropdown_menu.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadBreadcrumb', () {
    testWidgets('renders full composition with default chevron separators', (
      tester,
    ) async {
      var homeTapped = false;
      var componentsTapped = false;

      await pumpShadApp(
        tester,
        Center(
          child: ShadBreadcrumb(
            child: ShadBreadcrumbList(
              children: [
                ShadBreadcrumbItem(
                  child: ShadBreadcrumbLink(
                    onTap: () => homeTapped = true,
                    child: const Text('Home'),
                  ),
                ),
                const ShadBreadcrumbSeparator(),
                ShadBreadcrumbItem(
                  child: ShadBreadcrumbLink(
                    onTap: () => componentsTapped = true,
                    child: const Text('Components'),
                  ),
                ),
                const ShadBreadcrumbSeparator(),
                const ShadBreadcrumbItem(
                  child: ShadBreadcrumbPage(child: Text('Breadcrumb')),
                ),
              ],
            ),
          ),
        ),
      );

      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Components'), findsOneWidget);
      expect(find.text('Breadcrumb'), findsOneWidget);

      final icons = tester.widgetList<ShadIcon>(find.byType(ShadIcon)).toList();
      expect(icons.length, 2);
      expect(icons.every((i) => i.icon == ShadIconData.chevronRight), isTrue);

      await tester.tap(find.text('Home'));
      await tester.pump();
      expect(homeTapped, isTrue);

      await tester.tap(find.text('Components'));
      await tester.pump();
      expect(componentsTapped, isTrue);
    });

    testWidgets('supports convenience children prop and custom separator', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        const Center(
          child: ShadBreadcrumb(
            children: [
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(child: Text('Docs')),
              ),
              ShadBreadcrumbSeparator(child: Text('/')),
              ShadBreadcrumbItem(
                child: ShadBreadcrumbPage(child: Text('Guide')),
              ),
            ],
          ),
        ),
      );

      expect(find.text('Docs'), findsOneWidget);
      expect(find.text('/'), findsOneWidget);
      expect(find.text('Guide'), findsOneWidget);
      expect(find.byType(ShadIcon), findsNothing);
    });

    testWidgets('disabled link ignores taps and keyboard activation works', (
      tester,
    ) async {
      var enabledCount = 0;
      var disabledCount = 0;
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await pumpShadApp(
        tester,
        Center(
          child: ShadBreadcrumb(
            children: [
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(
                  focusNode: focusNode,
                  onTap: () => enabledCount++,
                  child: const Text('Active Link'),
                ),
              ),
              const ShadBreadcrumbSeparator(),
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(
                  disabled: true,
                  onTap: () => disabledCount++,
                  child: const Text('Disabled Link'),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Disabled Link'));
      await tester.pump();
      expect(disabledCount, 0);

      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pump();
      expect(enabledCount, 1);
    });

    testWidgets('hovering link transitions color to foreground', (
      tester,
    ) async {
      const theme = ShadThemeData.light();
      await pumpShadApp(
        tester,
        theme: theme,
        Center(
          child: ShadBreadcrumb(
            children: [
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(
                  onTap: () {},
                  child: const Text('Hover Me'),
                ),
              ),
            ],
          ),
        ),
      );

      final gesture = await tester.createGesture(kind: PointerDeviceKind.mouse);
      addTearDown(gesture.removePointer);
      await gesture.addPointer(location: Offset.zero);
      await tester.pump();

      await gesture.moveTo(tester.getCenter(find.text('Hover Me')));
      await tester.pumpAndSettle();

      final textStyle = DefaultTextStyle.of(
        tester.element(find.text('Hover Me')),
      ).style;
      expect(textStyle.color, theme.colors.foreground);
    });

    testWidgets('renders ShadBreadcrumbEllipsis and composes with dropdown', (
      tester,
    ) async {
      var selectedItem = '';

      await pumpShadApp(
        tester,
        Center(
          child: ShadBreadcrumb(
            children: [
              const ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(child: Text('Home')),
              ),
              const ShadBreadcrumbSeparator(),
              ShadBreadcrumbItem(
                child: ShadDropdownMenu(
                  trigger: const ShadDropdownMenuTrigger(
                    child: ShadButton(
                      variant: ShadButtonVariant.ghost,
                      size: ShadButtonSize.iconSm,
                      child: ShadBreadcrumbEllipsis(),
                    ),
                  ),
                  content: ShadDropdownMenuContent(
                    children: [
                      ShadDropdownMenuItem(
                        onSelect: () => selectedItem = 'Themes',
                        child: const Text('Themes'),
                      ),
                    ],
                  ),
                ),
              ),
              const ShadBreadcrumbSeparator(),
              const ShadBreadcrumbItem(
                child: ShadBreadcrumbPage(child: Text('Current')),
              ),
            ],
          ),
        ),
      );

      expect(find.byType(ShadBreadcrumbEllipsis), findsOneWidget);
      final ellipsisIcon = tester.widget<ShadIcon>(
        find.descendant(
          of: find.byType(ShadBreadcrumbEllipsis),
          matching: find.byType(ShadIcon),
        ),
      );
      expect(ellipsisIcon.icon, ShadIconData.moreHorizontal);

      await tester.tap(find.byType(ShadBreadcrumbEllipsis));
      await tester.pumpAndSettle();
      expect(find.text('Themes'), findsOneWidget);

      await tester.tap(find.text('Themes'));
      await tester.pumpAndSettle();
      expect(selectedItem, 'Themes');
    });

    testWidgets('mirrors default chevron and layout order in RTL', (
      tester,
    ) async {
      await pumpShadApp(
        tester,
        textDirection: TextDirection.rtl,
        const Center(
          child: ShadBreadcrumb(
            children: [
              ShadBreadcrumbItem(
                child: ShadBreadcrumbLink(child: Text('الرئيسية')),
              ),
              ShadBreadcrumbSeparator(),
              ShadBreadcrumbItem(
                child: ShadBreadcrumbPage(child: Text('مسار التنقل')),
              ),
            ],
          ),
        ),
      );

      final icon = tester.widget<ShadIcon>(find.byType(ShadIcon));
      expect(icon.icon, ShadIconData.chevronLeft);

      final homeX = tester.getCenter(find.text('الرئيسية')).dx;
      final pageX = tester.getCenter(find.text('مسار التنقل')).dx;
      expect(homeX, greaterThan(pageX));
    });
  });
}
