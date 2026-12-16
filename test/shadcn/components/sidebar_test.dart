import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/collapsible.dart';
import 'package:zero_ui/shadcn/components/sidebar.dart';
import 'package:zero_ui/shadcn/components/skeleton.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';
import 'package:zero_ui/shadcn/utils/shad_icons.dart';

import '../test_helpers.dart';

void main() {
  group('ShadSidebar', () {
    testWidgets('renders full composition with all sidebar subcomponents', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1280, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      var groupActionTapped = false;
      var homeTapped = false;
      var itemActionTapped = false;
      var subItemTapped = false;

      await pumpShadApp(
        tester,
        ShadSidebarProvider(
          children: [
            ShadSidebar(
              children: [
                const ShadSidebarHeader(child: Text('Acme Workspace')),
                const ShadSidebarSeparator(),
                ShadSidebarContent(
                  children: [
                    ShadSidebarGroup(
                      children: [
                        const ShadSidebarGroupLabel(text: 'Application'),
                        ShadSidebarGroupAction(
                          semanticLabel: 'Add Project',
                          onPressed: () => groupActionTapped = true,
                          child: const ShadIcon(ShadIconData.plus),
                        ),
                        ShadSidebarGroupContent(
                          child: ShadSidebarMenu(
                            children: [
                              ShadSidebarMenuItem(
                                children: [
                                  ShadSidebarMenuButton(
                                    isActive: true,
                                    leading: const ShadIcon(ShadIconData.globe),
                                    onPressed: () => homeTapped = true,
                                    child: const Text('Dashboard'),
                                  ),
                                  const ShadSidebarMenuBadge(text: '24'),
                                ],
                              ),
                              ShadSidebarMenuItem(
                                children: [
                                  ShadSidebarMenuButton(
                                    variant:
                                        ShadSidebarMenuButtonVariant.outline,
                                    size: ShadSidebarMenuButtonSize.sm,
                                    leading: const ShadIcon(ShadIconData.code),
                                    onPressed: () {},
                                    child: const Text('Playground'),
                                  ),
                                  ShadSidebarMenuAction(
                                    semanticLabel: 'More options',
                                    onPressed: () => itemActionTapped = true,
                                    child: const ShadIcon(
                                      ShadIconData.moreHorizontal,
                                    ),
                                  ),
                                  ShadSidebarMenuSub(
                                    children: [
                                      ShadSidebarMenuSubItem(
                                        child: ShadSidebarMenuSubButton(
                                          isActive: true,
                                          size: ShadSidebarMenuSubButtonSize.md,
                                          onPressed: () => subItemTapped = true,
                                          child: const Text('History'),
                                        ),
                                      ),
                                      ShadSidebarMenuSubItem(
                                        child: ShadSidebarMenuSubButton(
                                          size: ShadSidebarMenuSubButtonSize.sm,
                                          onPressed: () {},
                                          child: const Text('Starred'),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const ShadSidebarMenuItem(
                                child: ShadSidebarMenuSkeleton(showIcon: true),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const ShadSidebarFooter(child: Text('user@acme.dev')),
                const ShadSidebarRail(),
              ],
            ),
            const ShadSidebarInset(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [ShadSidebarTrigger(), Text('Main Content')],
              ),
            ),
          ],
        ),
      );

      expect(find.text('Acme Workspace'), findsOneWidget);
      expect(find.text('Application'), findsOneWidget);
      expect(find.text('Dashboard'), findsOneWidget);
      expect(find.text('24'), findsOneWidget);
      expect(find.text('Playground'), findsOneWidget);
      expect(find.text('History'), findsOneWidget);
      expect(find.text('Starred'), findsOneWidget);
      expect(find.text('user@acme.dev'), findsOneWidget);
      expect(find.text('Main Content'), findsOneWidget);
      expect(find.byType(ShadSidebarSeparator), findsOneWidget);
      expect(find.byType(ShadSidebarRail), findsOneWidget);
      expect(find.byType(ShadSkeleton), findsNWidgets(2));

      await tester.tap(find.byType(ShadSidebarGroupAction));
      await tester.tap(find.text('Dashboard'));
      await tester.tap(find.byType(ShadSidebarMenuAction));
      await tester.tap(find.text('History'));
      await tester.pump();

      expect(groupActionTapped, isTrue);
      expect(homeTapped, isTrue);
      expect(itemActionTapped, isTrue);
      expect(subItemTapped, isTrue);
    });

    testWidgets('ShadSidebar.of and maybeOf expose scope and handle missing', (
      tester,
    ) async {
      ShadSidebarScope? outsideScope;
      await pumpShadApp(
        tester,
        Builder(
          builder: (context) {
            outsideScope = ShadSidebar.maybeOf(context);
            return const SizedBox.shrink();
          },
        ),
      );
      expect(outsideScope, isNull);

      ShadSidebarScope? insideScope;
      await pumpShadApp(
        tester,
        ShadSidebarProvider(
          defaultOpen: false,
          child: Builder(
            builder: (context) {
              insideScope = ShadSidebar.of(context);
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(insideScope, isNotNull);
      expect(insideScope!.open, isFalse);
      expect(insideScope!.state, ShadSidebarState.collapsed);
    });

    testWidgets(
      'toggles desktop sidebar via trigger, rail, Ctrl+B, and Cmd+B',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        final changes = <bool>[];
        late ShadSidebarScope scope;

        await pumpShadApp(
          tester,
          ShadSidebarProvider(
            defaultOpen: true,
            onOpenChange: changes.add,
            children: [
              const ShadSidebar(
                collapsible: ShadSidebarCollapsible.offcanvas,
                children: [
                  ShadSidebarContent(child: Text('Sidebar Body')),
                  ShadSidebarRail(),
                ],
              ),
              ShadSidebarInset(
                child: Builder(
                  builder: (context) {
                    scope = ShadSidebar.of(context);
                    return const Align(
                      alignment: Alignment.topLeft,
                      child: ShadSidebarTrigger(),
                    );
                  },
                ),
              ),
            ],
          ),
        );

        expect(scope.open, isTrue);
        expect(scope.state, ShadSidebarState.expanded);
        expect(find.text('Sidebar Body'), findsOneWidget);

        // 1. Toggle off via ShadSidebarRail while expanded
        await tester.tap(find.byType(ShadSidebarRail));
        await tester.pumpAndSettle();
        expect(scope.open, isFalse);
        expect(scope.state, ShadSidebarState.collapsed);
        expect(find.text('Sidebar Body'), findsNothing);
        expect(changes, [false]);

        // 2. Toggle on via Ctrl+B
        await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
        await tester.pumpAndSettle();
        expect(scope.open, isTrue);
        expect(find.text('Sidebar Body'), findsOneWidget);
        expect(changes, [false, true]);

        // 3. Toggle off via Cmd+B (Meta+B)
        await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
        await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
        await tester.pumpAndSettle();
        expect(scope.open, isFalse);
        expect(changes, [false, true, false]);

        // 4. Toggle on via ShadSidebarTrigger
        await tester.tap(find.byType(ShadSidebarTrigger));
        await tester.pumpAndSettle();
        expect(scope.open, isTrue);
        expect(changes, [false, true, false, true]);
      },
    );

    testWidgets(
      'supports controlled open state and icon collapse with tooltips',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        var open = true;
        late StateSetter hostSetState;

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              hostSetState = setState;
              return ShadSidebarProvider(
                open: open,
                onOpenChange: (next) => setState(() => open = next),
                children: [
                  ShadSidebar(
                    collapsible: ShadSidebarCollapsible.icon,
                    children: [
                      ShadSidebarContent(
                        children: [
                          ShadSidebarGroup(
                            children: [
                              const ShadSidebarGroupLabel(text: 'Platform'),
                              ShadSidebarMenu(
                                children: [
                                  ShadSidebarMenuItem(
                                    children: [
                                      ShadSidebarMenuButton(
                                        tooltip: 'Home Tooltip',
                                        leading: const ShadIcon(
                                          ShadIconData.globe,
                                        ),
                                        onPressed: () {},
                                        child: const Text('Home Label'),
                                      ),
                                      const ShadSidebarMenuBadge(text: '9'),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const ShadSidebarGroup(
                            hideWhenCollapsed: true,
                            children: [
                              ShadSidebarGroupLabel(text: 'Hidden Group'),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const ShadSidebarInset(child: ShadSidebarTrigger()),
                ],
              );
            },
          ),
        );

        // Expanded: width 256, labels/badges/hidden group visible.
        expect(
          tester.getSize(find.byType(ShadSidebar)).width,
          shadSidebarWidth,
        );
        expect(find.text('Platform'), findsOneWidget);
        expect(find.text('Home Label'), findsOneWidget);
        expect(find.text('9'), findsOneWidget);
        expect(find.text('Hidden Group'), findsOneWidget);

        // Collapse to icon rail
        hostSetState(() => open = false);
        await tester.pumpAndSettle();

        expect(
          tester.getSize(find.byType(ShadSidebar)).width,
          shadSidebarWidthIcon,
        );
        expect(find.text('Platform'), findsNothing);
        expect(find.text('Home Label'), findsNothing);
        expect(find.text('9'), findsNothing);
        expect(find.text('Hidden Group'), findsNothing);
        expect(find.byType(ShadIcon), findsAtLeastNWidgets(1));

        // Hover icon button to show collapsed-only tooltip
        final gesture = await tester.createGesture(
          kind: PointerDeviceKind.mouse,
        );
        await gesture.addPointer(location: Offset.zero);
        addTearDown(gesture.removePointer);
        await gesture.moveTo(
          tester.getCenter(find.byType(ShadSidebarMenuButton)),
        );
        await tester.pump(const Duration(milliseconds: 350));
        expect(find.text('Home Tooltip'), findsOneWidget);

        await gesture.moveTo(Offset.zero);
        await tester.pumpAndSettle();

        // Expand back smoothly without overflow
        hostSetState(() => open = true);
        await tester.pump(const Duration(milliseconds: 50));
        await tester.pumpAndSettle();
        expect(
          tester.getSize(find.byType(ShadSidebar)).width,
          shadSidebarWidth,
        );
        expect(find.text('Home Label'), findsOneWidget);
      },
    );

    testWidgets('supports mobile sheet mode below mobileBreakpoint', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(500, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      late ShadSidebarScope scope;

      await pumpShadApp(
        tester,
        ShadSidebarProvider(
          mobileBreakpoint: 768.0,
          children: [
            const ShadSidebar(
              children: [
                ShadSidebarHeader(child: Text('Mobile Nav Header')),
                ShadSidebarContent(
                  child: ShadSidebarMenu(
                    children: [
                      ShadSidebarMenuItem(
                        child: ShadSidebarMenuButton(
                          child: Text('Mobile Link'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ShadSidebarInset(
              child: Builder(
                builder: (context) {
                  scope = ShadSidebar.of(context);
                  return const Align(
                    alignment: Alignment.topLeft,
                    child: ShadSidebarTrigger(),
                  );
                },
              ),
            ),
          ],
        ),
      );

      expect(scope.isMobile, isTrue);
      expect(scope.openMobile, isFalse);
      expect(find.text('Mobile Nav Header'), findsNothing);
      expect(tester.getSize(find.byType(ShadSidebarInset)).width, 500.0);

      // Open mobile sheet via trigger
      await tester.tap(find.byType(ShadSidebarTrigger));
      await tester.pumpAndSettle();

      expect(scope.openMobile, isTrue);
      expect(find.text('Mobile Nav Header'), findsOneWidget);
      expect(find.text('Mobile Link'), findsOneWidget);

      // Dismiss mobile sheet with Escape
      await tester.sendKeyEvent(LogicalKeyboardKey.escape);
      await tester.pumpAndSettle();

      expect(scope.openMobile, isFalse);
      expect(find.text('Mobile Nav Header'), findsNothing);
    });

    testWidgets(
      'renders all variants, sides, sizes, none-collapsible, and hover actions',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        // Floating + right side + collapsible none + menu button sizes + hover action
        await pumpShadApp(
          tester,
          ShadSidebarProvider(
            defaultOpen: false,
            children: [
              const ShadSidebarInset(child: Text('Center Area')),
              ShadSidebar(
                side: ShadSidebarSide.right,
                variant: ShadSidebarVariant.floating,
                collapsible: ShadSidebarCollapsible.none,
                children: [
                  ShadSidebarContent(
                    child: ShadSidebarMenu(
                      children: [
                        ShadSidebarMenuItem(
                          children: [
                            ShadSidebarMenuButton(
                              size: ShadSidebarMenuButtonSize.lg,
                              onPressed: () {},
                              child: const Text('Large Item'),
                            ),
                            ShadSidebarMenuAction(
                              showOnHover: true,
                              onPressed: () {},
                              child: const ShadIcon(
                                ShadIconData.moreHorizontal,
                              ),
                            ),
                          ],
                        ),
                        const ShadSidebarMenuItem(
                          child: ShadSidebarMenuButton(
                            size: ShadSidebarMenuButtonSize.sm,
                            child: Text('Small Item'),
                          ),
                        ),
                        const ShadSidebarMenuItem(
                          child: ShadSidebarMenuSkeleton(showIcon: false),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        );

        // Even with defaultOpen: false, collapsible.none stays expanded at 256px
        final sidebarRect = tester.getRect(find.byType(ShadSidebar));
        final insetRect = tester.getRect(find.byType(ShadSidebarInset));
        expect(sidebarRect.width, shadSidebarWidth);
        expect(sidebarRect.left, greaterThanOrEqualTo(insetRect.right - 0.1));

        // Button heights match lg (48) and sm (28)
        expect(
          tester.getSize(find.byType(ShadSidebarMenuButton).at(0)).height,
          48.0,
        );
        expect(
          tester.getSize(find.byType(ShadSidebarMenuButton).at(1)).height,
          28.0,
        );

        // showOnHover action starts hidden (opacity 0) and becomes visible on hover
        final opacityBefore = tester.widget<AnimatedOpacity>(
          find.byType(AnimatedOpacity),
        );
        expect(opacityBefore.opacity, 0.0);

        final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
        await mouse.addPointer(location: Offset.zero);
        addTearDown(mouse.removePointer);
        await mouse.moveTo(tester.getCenter(find.text('Large Item')));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));

        final opacityAfter = tester.widget<AnimatedOpacity>(
          find.byType(AnimatedOpacity),
        );
        expect(opacityAfter.opacity, 1.0);
      },
    );

    testWidgets(
      'supports inset variant, collapsible submenu, and RTL mirroring',
      (tester) async {
        tester.view.physicalSize = const Size(1280, 800);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          theme: theme,
          textDirection: TextDirection.rtl,
          ShadSidebarProvider(
            children: [
              ShadSidebar(
                dir: TextDirection.rtl,
                side: ShadSidebarSide.right,
                variant: ShadSidebarVariant.inset,
                children: [
                  ShadSidebarContent(
                    child: ShadSidebarGroup(
                      child: ShadSidebarMenu(
                        children: [
                          ShadCollapsible(
                            defaultOpen: true,
                            child: ShadSidebarMenuItem(
                              children: [
                                ShadCollapsibleTrigger(
                                  builder: (context, isOpen, toggle) {
                                    return ShadSidebarMenuButton(
                                      onPressed: toggle,
                                      child: const Text('القائمة'),
                                    );
                                  },
                                ),
                                const ShadCollapsibleContent(
                                  child: ShadSidebarMenuSub(
                                    children: [
                                      ShadSidebarMenuSubItem(
                                        child: ShadSidebarMenuSubButton(
                                          child: Text('فرعي'),
                                        ),
                                      ),
                                    ],
                                  ),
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
              const ShadSidebarInset(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: ShadSidebarTrigger(),
                ),
              ),
            ],
          ),
        );

        // Right sidebar sits to the physical right of inset
        final sidebarRect = tester.getRect(find.byType(ShadSidebar));
        final insetRect = tester.getRect(find.byType(ShadSidebarInset));
        expect(sidebarRect.left, greaterThanOrEqualTo(insetRect.right - 0.1));

        // Trigger icon is rotated 180° in RTL
        final triggerTransforms = find.descendant(
          of: find.byType(ShadSidebarTrigger),
          matching: find.byType(Transform),
        );
        expect(triggerTransforms, findsOneWidget);

        // Collapsible submenu closes on tap
        expect(find.text('فرعي'), findsOneWidget);
        await tester.tap(find.text('القائمة'));
        await tester.pumpAndSettle();
        expect(find.text('فرعي'), findsNothing);
      },
    );
  });
}
