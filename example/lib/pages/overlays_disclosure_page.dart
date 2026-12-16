import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildOverlaysDisclosureEntries() {
  return [
    ShowcaseEntry(
      id: 'accordion',
      title: 'Accordion',
      category: 'Overlays & Disclosure',
      description:
          'Vertically stacked collapsible sections with rotating chevrons.',
      builder: (_) => const ShadAccordion(
        defaultValue: 'item-1',
        children: [
          ShadAccordionItem(
            value: 'item-1',
            children: [
              ShadAccordionTrigger(child: Text('Is it pure Flutter?')),
              ShadAccordionContent(
                child: Text(
                  'Yes — built strictly on package:flutter/widgets.dart.',
                ),
              ),
            ],
          ),
          ShadAccordionItem(
            value: 'item-2',
            children: [
              ShadAccordionTrigger(
                child: Text('Does it support RTL & Dark Mode?'),
              ),
              ShadAccordionContent(
                child: Text(
                  'Yes, every component mirrors directionally and adapts tokens.',
                ),
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'alert',
      title: 'Alert',
      category: 'Overlays & Disclosure',
      description:
          'Callouts in default and destructive variants with optional action.',
      builder: (_) => Column(
        spacing: 10,
        children: [
          ShadAlert(
            icon: const ShadIcon(ShadIconData.info),
            title: const ShadAlertTitle(child: Text('Heads up!')),
            description: const ShadAlertDescription(
              child: Text('You can switch Light/Dark or RTL from the top bar.'),
            ),
            action: ShadAlertAction(
              child: ShadButton(
                variant: ShadButtonVariant.outline,
                size: ShadButtonSize.xs,
                onPressed: () {},
                child: const Text('Got it'),
              ),
            ),
          ),
          const ShadAlert(
            variant: ShadAlertVariant.destructive,
            icon: ShadIcon(ShadIconData.alertCircle),
            title: ShadAlertTitle(child: Text('Error')),
            description: ShadAlertDescription(
              child: Text('Your session expired. Please sign in again.'),
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'alert-dialog',
      title: 'Alert Dialog',
      category: 'Overlays & Disclosure',
      description:
          'Interruptive confirmation modal requiring explicit user action.',
      builder: (context) => ShadButton(
        variant: ShadButtonVariant.outline,
        onPressed: () {
          showShadAlertDialog<void>(
            context: context,
            builder: (dialogCtx) => ShadAlertDialogContent(
              size: ShadAlertDialogSize.sm,
              header: const ShadAlertDialogHeader(
                media: ShadAlertDialogMedia(
                  destructive: true,
                  child: ShadIcon(ShadIconData.trash),
                ),
                title: ShadAlertDialogTitle(child: Text('Delete project?')),
                description: ShadAlertDialogDescription(
                  child: Text('This permanently removes all associated data.'),
                ),
              ),
              footer: ShadAlertDialogFooter(
                children: [
                  ShadAlertDialogCancel(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Cancel'),
                  ),
                  ShadAlertDialogAction(
                    variant: ShadButtonVariant.destructive,
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Delete'),
                  ),
                ],
              ),
            ),
          );
        },
        child: const Text('Open Alert Dialog'),
      ),
    ),
    ShowcaseEntry(
      id: 'collapsible',
      title: 'Collapsible',
      category: 'Overlays & Disclosure',
      description: 'Interactive expand/collapse disclosure panel.',
      builder: (_) => ShadCollapsible(
        defaultOpen: false,
        children: [
          ShadCollapsibleTrigger(
            builder: (context, isOpen, toggle) => ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.sm,
              trailing: ShadIcon(
                isOpen ? ShadIconData.chevronUp : ShadIconData.chevronDown,
                size: 14,
              ),
              onPressed: toggle,
              child: Text(
                isOpen ? 'Hide 2 repositories' : 'Show 2 repositories',
              ),
            ),
          ),
          const ShadCollapsibleContent(
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 6,
                children: [Text('@zero_ui/core'), Text('@zero_ui/shadcn')],
              ),
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'dialog',
      title: 'Dialog',
      category: 'Overlays & Disclosure',
      description: 'Modal dialog with close button, Escape support, and barrier dismiss.',
      builder: (context) => ShadButton(
        variant: ShadButtonVariant.outline,
        onPressed: () {
          showShadDialog<void>(
            context: context,
            builder: (dialogCtx) => ShadDialogContent(
              header: const ShadDialogHeader(
                title: ShadDialogTitle(child: Text('Edit profile')),
                description: ShadDialogDescription(
                  child: Text('Update your profile details below.'),
                ),
              ),
              footer: ShadDialogFooter(
                children: [
                  ShadButton(
                    onPressed: () => Navigator.of(dialogCtx).pop(),
                    child: const Text('Save changes'),
                  ),
                ],
              ),
              child: const ShadInput(initialValue: 'Pedro Duarte'),
            ),
          );
        },
        child: const Text('Open Dialog'),
      ),
    ),
    ShowcaseEntry(
      id: 'drawer',
      title: 'Drawer',
      category: 'Overlays & Disclosure',
      description: 'Swipeable edge drawer with optional snap points.',
      builder: (context) => ShadButton(
        variant: ShadButtonVariant.outline,
        onPressed: () {
          showShadDrawer<void>(
            context: context,
            snapPoints: const [0.45, 0.85],
            builder: (drawerCtx) => ShadDrawerContent(
              header: const ShadDrawerHeader(
                title: ShadDrawerTitle(child: Text('Move Goal')),
                description: ShadDrawerDescription(
                  child: Text('Drag handle down to dismiss or snap.'),
                ),
              ),
              footer: ShadDrawerFooter(
                children: [
                  ShadButton(
                    onPressed: () => Navigator.of(drawerCtx).pop(),
                    child: const Text('Done'),
                  ),
                ],
              ),
              child: const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(child: ShadH2('350 cal/day')),
              ),
            ),
          );
        },
        child: const Text('Open Drawer'),
      ),
    ),
    ShowcaseEntry(
      id: 'hover-card',
      title: 'Hover Card',
      category: 'Overlays & Disclosure',
      description: 'Preview card revealed when hovering over a link or badge.',
      builder: (_) => const ShadHoverCard(
        trigger: ShadHoverCardTrigger(
          child: ShadBadge(
            variant: ShadBadgeVariant.outline,
            child: Text('Hover @zero_ui'),
          ),
        ),
        content: ShadHoverCardContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              ShadSmall('@zero_ui'),
              ShadMuted('66 shadcn/ui components built in pure Flutter.'),
            ],
          ),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'popover',
      title: 'Popover',
      category: 'Overlays & Disclosure',
      description: 'Floating rich content panel anchored to a trigger button.',
      builder: (_) => const ShadPopover(
        trigger: ShadPopoverTrigger(
          child: ShadButton(
            variant: ShadButtonVariant.outline,
            child: Text('Open Popover'),
          ),
        ),
        content: ShadPopoverContent(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              ShadPopoverHeader(
                title: ShadPopoverTitle(child: Text('Dimensions')),
                description: ShadPopoverDescription(
                  child: Text('Set the dimensions for the layer.'),
                ),
              ),
              ShadInput(initialValue: '100%'),
            ],
          ),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'sheet',
      title: 'Sheet',
      category: 'Overlays & Disclosure',
      description:
          'Side-anchored overlay panel from left, right, top, or bottom.',
      builder: (context) => Wrap(
        spacing: 8,
        children: [
          ShadButton(
            variant: ShadButtonVariant.outline,
            onPressed: () {
              showShadSheet<void>(
                context: context,
                side: ShadSheetSide.right,
                builder: (sheetCtx) => ShadSheetContent(
                  side: ShadSheetSide.right,
                  header: const ShadSheetHeader(
                    title: ShadSheetTitle(child: Text('Sheet Panel')),
                    description: ShadSheetDescription(
                      child: Text('Slide-in side panel complementing main UI.'),
                    ),
                  ),
                  footer: ShadSheetFooter(
                    children: [
                      ShadButton(
                        onPressed: () => Navigator.of(sheetCtx).pop(),
                        child: const Text('Close'),
                      ),
                    ],
                  ),
                  child: const Text('Place filters, details, or forms here.'),
                ),
              );
            },
            child: const Text('Open Right Sheet'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'tabs',
      title: 'Tabs',
      category: 'Overlays & Disclosure',
      description: 'Layered tab panels in default pill or line variants.',
      builder: (_) => const ShadTabs(
        defaultValue: 'account',
        children: [
          ShadTabsList(
            variant: ShadTabsListVariant.line,
            children: [
              ShadTabsTrigger(value: 'account', child: Text('Account')),
              ShadTabsTrigger(value: 'password', child: Text('Password')),
            ],
          ),
          ShadTabsContent(
            value: 'account',
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Manage your public account info here.'),
            ),
          ),
          ShadTabsContent(
            value: 'password',
            child: Padding(
              padding: EdgeInsets.only(top: 8),
              child: Text('Rotate your credentials regularly.'),
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'toast',
      title: 'Toast',
      category: 'Overlays & Disclosure',
      description: 'Temporary notifications with status types, actions, and promise tracking.',
      builder: (_) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            onPressed: () {
              shadToast.add(
                type: ShadToastType.success,
                title: 'Saved!',
                description: 'Settings updated cleanly.',
                action: ShadToastAction(label: 'Undo', onPressed: () {}),
              );
            },
            child: const Text('Success Toast'),
          ),
          ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            onPressed: () {
              shadToast.promise<String>(
                Future.delayed(
                  const Duration(milliseconds: 900),
                  () => 'Export',
                ),
                loading: 'Generating export...',
                success: (name) => '$name ready!',
              );
            },
            child: const Text('Promise Toast'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'tooltip',
      title: 'Tooltip',
      category: 'Overlays & Disclosure',
      description: 'Hover and keyboard focus popup with directional arrow.',
      builder: (_) => const ShadTooltipProvider(
        delayDuration: Duration(milliseconds: 200),
        child: ShadTooltip(
          message: 'Add to library (⌘S)',
          child: ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            child: Text('Hover for Tooltip'),
          ),
        ),
      ),
    ),
  ];
}
