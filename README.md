# Zero UI

A zero-dependency Flutter UI component library that recreates **all 66 shadcn/ui components** as pure, composable, reusable Flutter widgets in `lib/shadcn/`, plus **40 Untitled UI components** in `lib/untitled/`.

Built strictly on `package:flutter/widgets.dart` with **no external runtime packages** and **no Material or Cupertino dependency**, `zero_ui` works seamlessly inside `WidgetsApp`, `MaterialApp`, or `CupertinoApp` with full light/dark theming, keyboard navigation, accessibility semantics, and RTL mirroring.

> **Disclaimer:** `zero_ui` is an **unofficial** package and is not affiliated with, maintained by, or endorsed by [shadcn/ui](https://ui.shadcn.com/), [Untitled UI](https://www.untitledui.com/), or the Flutter team.

---

## Highlights

- **66 Complete shadcn/ui Components** — Core primitives, form controls, overlays, menus, sidebar shell, data tables, calendars, charts, code blocks, chat scrollers, traces, and multi-step questionnaires.
- **Zero External Dependencies** — Only relies on the Flutter SDK (`flutter/widgets.dart`, `flutter/services.dart`, `flutter/rendering.dart`, `flutter/gestures.dart`).
- **Built-in Light & Dark Design Tokens** — `ShadTheme`, `ShadColorScheme`, `ShadTypographyTokens`, `ShadRadii`, and `ShadShadows` automatically follow ambient brightness or explicit overrides.
- **Accessible & Keyboard-First** — Focus rings, Arrow/Home/End/Enter/Space/Escape navigation, `Ctrl+B` / `Cmd+B` sidebar shortcut, and semantic labels.
- **Responsive on Every Platform** — Overlays flip, shift and size to the visible viewport; dialogs, sheets and drawers scroll and avoid the on-screen keyboard; footers, calendars, pagination and rows adapt at shadcn's Tailwind breakpoints (`ShadBreakpoints`, `ShadScreenSize`, `ShadResponsiveBuilder`) so the same widgets work on Android, iOS, desktop and web.
- **RTL-Ready Out of the Box** — Logical directional padding, corner merging, icon mirroring, and `ShadDirectionProvider`.
- **40 Untitled UI Components** — The free base and application components of [Untitled UI React](https://github.com/untitleduico/react) (MIT), prefixed `Uui`, with their own `UuiTheme` tokens. See [Untitled UI Components](#untitled-ui-components).
- **Clean Modular Structure** — shadcn widgets live under `lib/shadcn/` and Untitled UI widgets under `lib/untitled/`; both are exported from `package:zero_ui/zero_ui.dart`.

> **Full Component Guide:** Looking for detailed descriptions, public APIs, and runnable usage snippets for **every single widget**? Read **[how_to_use.md](how_to_use.md)**!

---

## Table of Contents

- [Full 66-Component & Utility Guide (`how_to_use.md`)](how_to_use.md)
- [Getting Started](#getting-started)
- [Theming & App Setup](#theming--app-setup)
- [Tutorials by Category](#tutorials-by-category)
  - [1. Buttons, Badges, Cards & Typography](#1-buttons-badges-cards--typography)
  - [2. Forms, Inputs & Selection Controls](#2-forms-inputs--selection-controls)
  - [3. Dialogs, Sheets, Drawers, Popovers & Toasts](#3-dialogs-sheets-drawers-popovers--toasts)
  - [4. Menus, Tabs, Navigation & App Shell](#4-menus-tabs-navigation--app-shell)
  - [5. Calendar, Date Pickers, Tables & Charts](#5-calendar-date-pickers-tables--charts)
  - [6. AI, Chat, Code Blocks, Traces & Questionnaires](#6-ai-chat-code-blocks-traces--questionnaires)
  - [7. Shared Utilities & Icons](#7-shared-utilities--icons)
- [Complete 66-Component Reference](#complete-66-component-reference)
- [Untitled UI Components](#untitled-ui-components)
- [Package Folder Structure](#package-folder-structure)
- [Running Analysis & Tests](#running-analysis--tests)

---

## Getting Started

### Prerequisites

- **Dart SDK**: `^3.14.0`
- **Flutter**: `>=1.17.0`

### Installation

Add `zero_ui` to your `pubspec.yaml`:

```yaml
dependencies:
  zero_ui:
    path: ../zero-ui # or your git / pub dependency
```

Then import the library anywhere in your Dart code:

```dart
import 'package:zero_ui/zero_ui.dart';
```

> **Tip:** You can also import only the shadcn barrel directly (`import 'package:zero_ui/shadcn/shadcn.dart';`) or an individual component file (e.g. `import 'package:zero_ui/shadcn/components/button.dart';`).

---

## Theming & App Setup

`ShadTheme.of(context)` automatically picks `ShadThemeData.light()` or `ShadThemeData.dark()` based on `MediaQuery.maybePlatformBrightnessOf(context)`. Wrap your app in `ShadTheme` when you want explicit light/dark control or custom design tokens, and wrap with `ShadToaster` if you use `shadToast` notifications.

```dart
import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final customTheme = const ShadThemeData.light().copyWith(
      colors: const ShadColorScheme.light().copyWith(
        primary: const Color(0xFF0F172A),
      ),
      radii: const ShadRadii(md: 10.0),
    );

    return ShadTheme(
      data: customTheme,
      child: WidgetsApp(
        color: customTheme.colors.primary,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) {
          final theme = ShadTheme.of(context);
          return DefaultTextStyle(
            style: theme.typography.resolve(
              theme.typography.body,
              color: theme.colors.foreground,
            ),
            child: ColoredBox(
              color: theme.colors.background,
              child: ShadToaster(
                position: ShadToastPosition.bottomRight,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          );
        },
        home: const HomeScreen(),
      ),
    );
  }
}
```

### RTL & Directionality

Use `ShadDirectionProvider` (equivalent to shadcn's `DirectionProvider`) around any subtree and inspect it via `ShadDirection.of(context)` or `ShadDirection.isRtl(context)`:

```dart
ShadDirectionProvider(
  dir: TextDirection.rtl,
  child: Builder(
    builder: (context) {
      final isRtl = ShadDirection.isRtl(context); // true
      return ShadButton(
        onPressed: () {},
        trailing: const ShadIcon(ShadIconData.arrowRight),
        child: Text(isRtl ? 'إرسال' : 'Submit'),
      );
    },
  ),
)
```

---

## Tutorials by Category

### 1. Buttons, Badges, Cards & Typography

#### `ShadButton` & `ShadButtonGroup`

Supports all 6 shadcn variants (`defaultVariant`, `outline`, `secondary`, `ghost`, `destructive`, `link`) and all 8 sizes (`defaultSize`, `xs`, `sm`, `lg`, `icon`, `iconXs`, `iconSm`, `iconLg`), plus `loading`, `disabled`, `rounded`, `leading`, `trailing`, and `shadButtonStyle(...)` for custom styled widgets.

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Wrap(
      spacing: 8,
      children: [
        ShadButton(
          onPressed: () {},
          child: const Text('Save Changes'),
        ),
        ShadButton(
          variant: ShadButtonVariant.outline,
          size: ShadButtonSize.sm,
          leading: const ShadIcon(ShadIconData.plus, size: 14),
          onPressed: () {},
          child: const Text('New Branch'),
        ),
        ShadButton(
          variant: ShadButtonVariant.destructive,
          loading: true,
          onPressed: () {},
          child: const Text('Deleting...'),
        ),
        ShadButton(
          variant: ShadButtonVariant.outline,
          size: ShadButtonSize.icon,
          semanticLabel: 'Upload',
          onPressed: () {},
          child: const ShadIcon(ShadIconData.upload),
        ),
      ],
    ),
    const SizedBox(height: 12),
    // Connected group with merged corners & 1px shared borders
    ShadButtonGroup(
      children: [
        ShadButton(
          variant: ShadButtonVariant.outline,
          onPressed: () {},
          child: const Text('Archive'),
        ),
        const ShadButtonGroupSeparator(),
        ShadButton(
          variant: ShadButtonVariant.outline,
          onPressed: () {},
          child: const Text('Report'),
        ),
      ],
    ),
  ],
)
```

#### `ShadCard`, `ShadBadge` & `ShadAvatar`

```dart
ShadCard(
  size: ShadCardSize.defaultSize,
  header: ShadCardHeader(
    title: const ShadCardTitle(child: Text('Deployment Ready')),
    description: const ShadCardDescription(
      child: Text('Production preview built cleanly.'),
    ),
    action: ShadCardAction(
      child: ShadBadge(
        variant: ShadBadgeVariant.secondary,
        leading: const ShadIcon(ShadIconData.checkCircle, size: 12),
        child: const Text('Live'),
      ),
    ),
  ),
  content: ShadCardContent(
    child: ShadAvatarGroup(
      children: const [
        ShadAvatar(
          size: ShadAvatarSize.sm,
          fallback: ShadAvatarFallback(child: Text('AL')),
        ),
        ShadAvatar(
          size: ShadAvatarSize.sm,
          fallback: ShadAvatarFallback(child: Text('BK')),
        ),
        ShadAvatarGroupCount(size: ShadAvatarSize.sm, child: Text('+3')),
      ],
    ),
  ),
  footer: ShadCardFooter(
    children: [
      ShadButton(onPressed: () {}, child: const Text('Inspect')),
    ],
  ),
)
```

#### `ShadTypography`, `ShadEmpty`, `ShadSkeleton` & `ShadSpinner`

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    const ShadH1('Documentation'),
    const ShadLead('Consistent typographic hierarchy with zero setup.'),
    const ShadP('Use '),
    const ShadInlineCode('ShadTheme.of(context)'),
    const ShadBlockquote('Design tokens adapt seamlessly between light and dark mode.'),
    const ShadList(
      type: ShadListType.unordered,
      children: [Text('Pure widgets.dart'), Text('Full RTL support')],
    ),
    const SizedBox(height: 16),
    const ShadEmpty(
      bordered: true,
      children: [
        ShadEmptyHeader(
          children: [
            ShadEmptyMedia(
              variant: ShadEmptyMediaVariant.icon,
              child: ShadIcon(ShadIconData.file),
            ),
            ShadEmptyTitle(text: 'No Projects Yet'),
            ShadEmptyDescription(
              text: 'Create your first project to get started.',
            ),
          ],
        ),
      ],
    ),
  ],
)
```

---

### 2. Forms, Inputs & Selection Controls

#### `ShadField`, `ShadInput`, `ShadInputGroup` & `ShadTextarea`

Compose accessible forms with `ShadFieldSet`, `ShadFieldGroup`, `ShadField`, `ShadFieldLabel`, `ShadFieldDescription`, and `ShadFieldError`.

```dart
ShadFieldSet(
  children: [
    const ShadFieldLegend(text: 'Account Details'),
    ShadFieldGroup(
      children: [
        ShadField(
          children: [
            const ShadFieldLabel(text: 'Username', required: true),
            ShadInputGroup(
              children: [
                const ShadInputGroupAddon(
                  align: ShadInputGroupAddonAlign.inlineStart,
                  child: ShadInputGroupText(text: '@'),
                ),
                ShadInputGroupInput(
                  placeholder: 'shadcn',
                  onChanged: (value) {},
                ),
              ],
            ),
            const ShadFieldDescription(
              text: 'Your public profile handle.',
            ),
          ],
        ),
        ShadField(
          invalid: true,
          children: [
            const ShadFieldLabel(text: 'Bio'),
            ShadTextarea(
              placeholder: 'Tell us about yourself...',
              minLines: 3,
              invalid: true,
              onChanged: (value) {},
            ),
            const ShadFieldError(message: 'Bio must be at least 10 characters.'),
          ],
        ),
      ],
    ),
  ],
)
```

#### `ShadCheckbox`, `ShadSwitch`, `ShadRadioGroup`, `ShadSlider` & `ShadInputOTP`

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    ShadCheckbox(
      defaultChecked: true,
      onChanged: (checked) {},
    ),
    const SizedBox(height: 12),
    ShadSwitch(
      defaultChecked: true,
      size: ShadSwitchSize.defaultSize,
      onChanged: (checked) {},
    ),
    const SizedBox(height: 12),
    ShadRadioGroup<String>(
      defaultValue: 'comfortable',
      onChanged: (val) {},
      children: const [
        ShadRadioGroupItem<String>(value: 'default', label: 'Default'),
        ShadRadioGroupItem<String>(value: 'comfortable', label: 'Comfortable'),
        ShadRadioGroupItem<String>(value: 'compact', label: 'Compact'),
      ],
    ),
    const SizedBox(height: 12),
    // Range slider (2 thumbs; supports 1, 2, or N thumbs!)
    ShadSlider(
      defaultValues: const [25, 75],
      min: 0,
      max: 100,
      step: 5,
      onChanged: (values) {},
    ),
    const SizedBox(height: 12),
    ShadInputOTP(
      maxLength: 6,
      pattern: shadOtpOnlyDigits,
      onComplete: (code) {},
      children: const [
        ShadInputOTPGroup(
          children: [
            ShadInputOTPSlot(index: 0),
            ShadInputOTPSlot(index: 1),
            ShadInputOTPSlot(index: 2),
          ],
        ),
        ShadInputOTPSeparator(),
        ShadInputOTPGroup(
          children: [
            ShadInputOTPSlot(index: 3),
            ShadInputOTPSlot(index: 4),
            ShadInputOTPSlot(index: 5),
          ],
        ),
      ],
    ),
  ],
)
```

#### `ShadSelect`, `ShadNativeSelect`, `ShadCombobox` & `ShadToggleGroup`

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    ShadSelect<String>(
      defaultValue: 'apple',
      onChanged: (val) {},
      trigger: const ShadSelectTrigger(
        child: ShadSelectValue<String>(placeholder: 'Select a fruit'),
      ),
      content: const ShadSelectContent(
        children: [
          ShadSelectGroup(
            children: [
              ShadSelectLabel(child: Text('Fruits')),
              ShadSelectItem<String>(value: 'apple', label: 'Apple'),
              ShadSelectItem<String>(value: 'banana', label: 'Banana'),
              ShadSelectItem<String>(value: 'orange', label: 'Orange'),
            ],
          ),
        ],
      ),
    ),
    const SizedBox(height: 12),
    // Searchable multi-chip Combobox
    ShadCombobox<String>(
      items: const ['Next.js', 'Flutter', 'SvelteKit', 'Remix'],
      multiple: true,
      defaultValues: const ['Flutter'],
      onValuesChanged: (selected) {},
      content: const ShadComboboxContent(
        child: ShadComboboxList<String>(),
      ),
    ),
    const SizedBox(height: 12),
    ShadToggleGroup<String>(
      type: ShadToggleGroupType.multiple,
      variant: ShadToggleVariant.outline,
      defaultValues: const {'bold'},
      onValuesChanged: (values) {},
      children: const [
        ShadToggleGroupItem<String>(value: 'bold', child: Text('B')),
        ShadToggleGroupItem<String>(value: 'italic', child: Text('I')),
        ShadToggleGroupItem<String>(value: 'underline', child: Text('U')),
      ],
    ),
  ],
)
```

---

### 3. Dialogs, Sheets, Drawers, Popovers & Toasts

Every modal component supports **both declarative composition** (wrapping a trigger + content) and **imperative helpers** (`showShadDialog`, `showShadAlertDialog`, `showShadSheet`, `showShadDrawer`).

#### `ShadDialog` & `ShadAlertDialog`

```dart
// Declarative Dialog
ShadDialog(
  trigger: const ShadDialogTrigger(
    child: ShadButton(
      variant: ShadButtonVariant.outline,
      child: Text('Edit Profile'),
    ),
  ),
  content: ShadDialogContent(
    header: const ShadDialogHeader(
      title: ShadDialogTitle(child: Text('Edit profile')),
      description: ShadDialogDescription(
        child: Text('Make changes to your profile here.'),
      ),
    ),
    child: const ShadInput(initialValue: 'Pedro Duarte'),
    footer: ShadDialogFooter(
      children: [
        ShadDialogClose(
          child: ShadButton(onPressed: () {}, child: const Text('Save changes')),
        ),
      ],
    ),
  ),
)

// Or imperative AlertDialog (non-dismissible barrier)
await showShadAlertDialog<bool>(
  context: context,
  builder: (context) => ShadAlertDialogContent(
    size: ShadAlertDialogSize.sm,
    header: const ShadAlertDialogHeader(
      title: ShadAlertDialogTitle(child: Text('Delete project?')),
      description: ShadAlertDialogDescription(
        child: Text('This action cannot be undone.'),
      ),
    ),
    footer: ShadAlertDialogFooter(
      children: [
        ShadAlertDialogCancel(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ShadAlertDialogAction(
          variant: ShadButtonVariant.destructive,
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Delete'),
        ),
      ],
    ),
  ),
);
```

#### `ShadSheet`, `ShadDrawer`, `ShadPopover`, `ShadTooltip` & `ShadHoverCard`

```dart
// Edge Sheet (left/right/top/bottom)
ShadSheet(
  side: ShadSheetSide.right,
  trigger: const ShadSheetTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Open Sheet')),
  ),
  content: const ShadSheetContent(
    header: ShadSheetHeader(
      title: ShadSheetTitle(child: Text('Settings')),
      description: ShadSheetDescription(child: Text('Manage preferences.')),
    ),
    child: Text('Sheet body content'),
  ),
)

// Draggable Drawer with Snap Points
ShadDrawer(
  direction: ShadDrawerDirection.bottom,
  snapPoints: const [0.4, 0.85],
  trigger: const ShadDrawerTrigger(
    child: ShadButton(child: Text('Open Drawer')),
  ),
  content: const ShadDrawerContent(
    header: ShadDrawerHeader(
      title: ShadDrawerTitle(child: Text('Quick Actions')),
    ),
    child: Text('Swipe down to dismiss or snap.'),
  ),
)

// Tooltip (hover & focus) + Popover
ShadTooltipProvider(
  delayDuration: const Duration(milliseconds: 250),
  child: ShadTooltip(
    message: 'Add to library',
    child: ShadPopover(
      side: ShadSide.bottom,
      trigger: const ShadPopoverTrigger(
        child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Filter')),
      ),
      content: const ShadPopoverContent(
        child: ShadPopoverHeader(
          title: ShadPopoverTitle(child: Text('Dimensions')),
          description: ShadPopoverDescription(child: Text('Set width & height.')),
        ),
      ),
    ),
  ),
)
```

#### `ShadToast` (`shadToast` & `ShadToaster`) & `ShadAlert`

```dart
// Show a toast from anywhere inside ShadToaster
shadToast.add(
  type: ShadToastType.success,
  title: 'Event created',
  description: 'Sunday, December 3 at 9:00 AM',
  action: ShadToastAction(
    label: 'Undo',
    onPressed: () {},
  ),
);

// Track an async Future automatically (loading -> success / error)
await shadToast.promise<String>(
  Future.delayed(const Duration(seconds: 2), () => 'Profile'),
  loading: 'Saving changes...',
  success: (name) => '$name saved.',
  error: (err) => 'Failed: $err',
);
```

---

### 4. Menus, Tabs, Navigation & App Shell

#### `ShadTabs`, `ShadAccordion` & `ShadCollapsible`

```dart
ShadTabs(
  defaultValue: 'account',
  children: [
    const ShadTabsList(
      variant: ShadTabsListVariant.line,
      children: [
        ShadTabsTrigger(value: 'account', child: Text('Account')),
        ShadTabsTrigger(value: 'password', child: Text('Password')),
      ],
    ),
    const ShadTabsContent(
      value: 'account',
      child: Text('Make changes to your account here.'),
    ),
    const ShadTabsContent(
      value: 'password',
      child: Text('Change your password here.'),
    ),
  ],
)
```

#### `ShadDropdownMenu`, `ShadContextMenu`, `ShadMenubar` & `ShadCommand`

```dart
// DropdownMenu with checkbox, radio group, and nested submenu
ShadDropdownMenu(
  trigger: const ShadDropdownMenuTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Options')),
  ),
  content: ShadDropdownMenuContent(
    children: [
      const ShadDropdownMenuLabel(child: Text('My Account')),
      const ShadDropdownMenuSeparator(),
      ShadDropdownMenuItem(
        shortcut: const ShadDropdownMenuShortcut(text: '⌘P'),
        onSelect: () {},
        child: const Text('Profile'),
      ),
      ShadDropdownMenuCheckboxItem(
        checked: true,
        onChanged: (val) {},
        child: const Text('Show Status Bar'),
      ),
      ShadDropdownMenuSub(
        trigger: const ShadDropdownMenuSubTrigger(child: Text('Invite Users')),
        content: ShadDropdownMenuSubContent(
          children: [
            ShadDropdownMenuItem(onSelect: () {}, child: const Text('Email')),
            ShadDropdownMenuItem(onSelect: () {}, child: const Text('Link')),
          ],
        ),
      ),
    ],
  ),
)
```

#### `ShadSidebarProvider` & `ShadSidebar`

Supports `offcanvas`, `icon`, and `none` collapse modes, `sidebar` / `floating` / `inset` variants, responsive mobile `ShadSheet` drawer below `768px`, and `Ctrl+B` / `Cmd+B` shortcut toggling.

```dart
ShadSidebarProvider(
  defaultOpen: true,
  children: [
    ShadSidebar(
      collapsible: ShadSidebarCollapsible.icon,
      header: const ShadSidebarHeader(child: Text('Acme Inc')),
      content: ShadSidebarContent(
        children: [
          ShadSidebarGroup(
            children: [
              const ShadSidebarGroupLabel(text: 'Platform'),
              ShadSidebarMenu(
                children: [
                  ShadSidebarMenuItem(
                    child: ShadSidebarMenuButton(
                      isActive: true,
                      tooltip: 'Playground',
                      leading: const ShadIcon(ShadIconData.terminal),
                      onPressed: () {},
                      child: const Text('Playground'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    ShadSidebarInset(
      child: Column(
        children: [
          Row(
            children: const [
              ShadSidebarTrigger(),
              SizedBox(width: 8),
              Text('Dashboard'),
            ],
          ),
        ],
      ),
    ),
  ],
)
```

---

### 5. Calendar, Date Pickers, Tables & Charts

#### `ShadCalendar` & `ShadDatePicker` / `ShadDateRangePicker`

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    ShadDatePicker(
      placeholder: 'Pick a date',
      onChanged: (date) {},
    ),
    const SizedBox(height: 12),
    ShadDateRangePicker(
      numberOfMonths: 2,
      onChanged: (range) {},
    ),
    const SizedBox(height: 12),
    ShadDateInputPicker(
      placeholder: 'Tomorrow or 2026-12-25',
      onChanged: (date) {},
    ),
  ],
)
```

#### `ShadDataTable`

Full client-side sorting, text filtering, column visibility menu, row selection (including indeterminate select-all), custom cell/header builders, and pagination.

```dart
ShadDataTable<Map<String, Object>>(
  data: const [
    {'id': '1', 'email': 'ken@example.com', 'amount': 316.0},
    {'id': '2', 'email': 'abe@example.com', 'amount': 242.0},
  ],
  selectable: true,
  filterable: true,
  showColumnVisibility: true,
  showPagination: true,
  defaultPageSize: 10,
  columns: [
    ShadDataColumn<Map<String, Object>>(
      id: 'email',
      header: 'Email',
      sortable: true,
      accessor: (row) => row['email'],
    ),
    ShadDataColumn<Map<String, Object>>(
      id: 'amount',
      header: 'Amount',
      sortable: true,
      alignment: AlignmentDirectional.centerEnd,
      accessor: (row) => row['amount'],
      cellBuilder: (_, row) => Text('\$${row['amount']}'),
    ),
  ],
)
```

#### `ShadChartContainer` + `ShadBarChart`, `ShadLineChart`, `ShadAreaChart`, `ShadPieChart`

```dart
ShadChartContainer(
  height: 260,
  config: const {
    'desktop': ShadChartSeriesConfig(
      label: 'Desktop',
      lightColor: Color(0xFF2563EB),
      darkColor: Color(0xFF60A5FA),
    ),
    'mobile': ShadChartSeriesConfig(
      label: 'Mobile',
      color: Color(0xFF10B981),
    ),
  },
  child: const ShadBarChart(
    data: [
      ShadChartDataPoint(label: 'Jan', values: {'desktop': 186, 'mobile': 80}),
      ShadChartDataPoint(label: 'Feb', values: {'desktop': 305, 'mobile': 200}),
      ShadChartDataPoint(label: 'Mar', values: {'desktop': 237, 'mobile': 120}),
    ],
    showGrid: true,
    showTooltip: true,
    showLegend: true,
  ),
)
```

---

### 6. AI, Chat, Code Blocks, Traces & Questionnaires

#### `ShadCodeBlock`

Includes built-in syntax/ANSI highlighting via `shadHighlightCode`, copy-to-clipboard button with live confirmation, line numbers, diff markers (`added` / `removed`), line wrapping, and edge fades.

```dart
const code = '''void main() {
  print('Hello zero_ui');
}''';

ShadCodeBlock(
  children: [
    const ShadCodeBlockHeader(
      title: ShadCodeBlockTitle(
        leading: ShadIcon(ShadIconData.code),
        child: Text('main.dart'),
      ),
      actions: ShadCodeBlockActions(
        children: [ShadCodeBlockCopyButton(value: code)],
      ),
    ),
    const ShadCodeBlockContent(
      code: code,
      language: 'dart',
      lineNumbers: true,
    ),
  ],
)
```

#### `ShadTrace`, `ShadMessage`, `ShadBubble`, `ShadMarker`, `ShadAttachment` & `ShadMessageScroller`

```dart
const ShadTrace(
  children: [
    ShadTraceLine(
      status: ShadTraceStatus.running,
      icon: ShadTraceIcon(child: ShadSpinner(size: 14)),
      title: ShadTraceTitle(text: 'Running flutter test'),
    ),
    ShadTraceCollapsible(
      trigger: ShadTraceCollapsibleTrigger(
        child: ShadTraceLine(
          icon: ShadTraceIcon(child: ShadIcon(ShadIconData.terminal)),
          title: ShadTraceTitle(text: 'Ran flutter analyze'),
          description: ShadTraceDescription(text: '2.1s'),
        ),
      ),
      content: ShadTraceCollapsibleContent(
        child: Text('No issues found!'),
      ),
    ),
  ],
)
```

#### `ShadQuestionnaire`

Multi-step interactive flow supporting single-choice, multiple-choice, freeform `ShadQuestionnaireInput`, conditional `when` predicates, custom `validate`, keyboard shortcuts (`1`-`9`, `Enter`, `Escape`), and explicit skip.

```dart
ShadQuestionnaire(
  onSubmit: (answers) {},
  children: [
    const ShadQuestionnaireProgress(),
    ShadQuestionnaireItem(
      id: 'role',
      required: true,
      children: const [
        ShadQuestionnaireTitle(text: 'What is your primary role?'),
        ShadQuestionnaireChoices(
          children: [
            ShadQuestionnaireChoice(value: 'dev', label: 'Developer', shortcut: '1'),
            ShadQuestionnaireChoice(value: 'design', label: 'Designer', shortcut: '2'),
          ],
        ),
      ],
    ),
    const ShadQuestionnaireActions(
      children: [
        ShadQuestionnairePrevious(),
        ShadQuestionnaireNext(),
        ShadQuestionnaireSubmit(),
      ],
    ),
  ],
)
```

---

### 7. Shared Utilities & Icons

| Utility | File | Purpose |
| --- | --- | --- |
| `ShadIcon` / `ShadIconData` | [shad_icons.dart](lib/shadcn/utils/shad_icons.dart) | 40+ crisp custom-painted Lucide-style vector icons (zero icon font required). |
| `ShadPortal` | [shad_portal.dart](lib/shadcn/utils/shad_portal.dart) | Anchored overlay portal with `ShadSide`, `ShadAlign`, viewport collision handling (flip / shift / size), Escape, and outside-tap dismissal. |
| `ShadBreakpoints` / `ShadScreenSize` / `ShadResponsiveBuilder` | [shad_breakpoints.dart](lib/shadcn/utils/shad_breakpoints.dart) | Tailwind breakpoints, size classes, `shadResponsiveValue(...)`, and container-query builder. |
| `ShadResponsiveActions` / `ShadKeyboardInsets` / `ShadOverflowScroll` | [shad_responsive_layout.dart](lib/shadcn/utils/shad_responsive_layout.dart) | Responsive footer actions, keyboard-aware modals, and overflow-safe horizontal rows. |
| `ShadInteractive` | [shad_focus_ring.dart](lib/shadcn/utils/shad_focus_ring.dart) | Hover/focus/press/disabled state wrapper with `shadFocusRingShadows(...)` & keyboard activation. |
| `ShadShimmer` | [shad_shimmer.dart](lib/shadcn/utils/shad_shimmer.dart) | Animated text sweep shimmer honoring reduced motion and RTL direction. |
| `ShadScrollFade` | [shad_scroll_fade.dart](lib/shadcn/utils/shad_scroll_fade.dart) | Overflow-aware linear edge fade mask for vertical and horizontal scrollers. |

---

## Complete 66-Component Reference

> For step-by-step descriptions, constructor APIs, enums, keyboard/RTL notes, and examples for every component and utility below, see **[how_to_use.md](how_to_use.md)**.

| Component | Source File | Primary Exports |
| --- | --- | --- |
| Accordion | [accordion.dart](lib/shadcn/components/accordion.dart) | `ShadAccordion`, `ShadAccordionItem`, `ShadAccordionTrigger`, `ShadAccordionContent` |
| Alert | [alert.dart](lib/shadcn/components/alert.dart) | `ShadAlert`, `ShadAlertTitle`, `ShadAlertDescription`, `ShadAlertAction` |
| Alert Dialog | [alert_dialog.dart](lib/shadcn/components/alert_dialog.dart) | `ShadAlertDialog`, `showShadAlertDialog`, `ShadAlertDialogContent`, `ShadAlertDialogAction`, `ShadAlertDialogCancel` |
| Aspect Ratio | [aspect_ratio.dart](lib/shadcn/components/aspect_ratio.dart) | `ShadAspectRatio` |
| Attachment | [attachment.dart](lib/shadcn/components/attachment.dart) | `ShadAttachment`, `ShadAttachmentMedia`, `ShadAttachmentGroup`, `ShadAttachmentTrigger` |
| Avatar | [avatar.dart](lib/shadcn/components/avatar.dart) | `ShadAvatar`, `ShadAvatarImage`, `ShadAvatarFallback`, `ShadAvatarBadge`, `ShadAvatarGroup`, `ShadAvatarGroupCount` |
| Badge | [badge.dart](lib/shadcn/components/badge.dart) | `ShadBadge`, `ShadBadgeVariant` |
| Breadcrumb | [breadcrumb.dart](lib/shadcn/components/breadcrumb.dart) | `ShadBreadcrumb`, `ShadBreadcrumbList`, `ShadBreadcrumbItem`, `ShadBreadcrumbLink`, `ShadBreadcrumbPage`, `ShadBreadcrumbSeparator`, `ShadBreadcrumbEllipsis` |
| Bubble | [bubble.dart](lib/shadcn/components/bubble.dart) | `ShadBubble`, `ShadBubbleContent`, `ShadBubbleGroup`, `ShadBubbleReactions` |
| Button | [button.dart](lib/shadcn/components/button.dart) | `ShadButton`, `ShadButtonVariant`, `ShadButtonSize`, `ShadButtonStyle`, `shadButtonStyle` |
| Button Group | [button_group.dart](lib/shadcn/components/button_group.dart) | `ShadButtonGroup`, `ShadButtonGroupSeparator`, `ShadButtonGroupText` |
| Calendar | [calendar.dart](lib/shadcn/components/calendar.dart) | `ShadCalendar`, `ShadCalendarDayButton`, `ShadDateRange`, `ShadCalendarPreset` |
| Card | [card.dart](lib/shadcn/components/card.dart) | `ShadCard`, `ShadCardHeader`, `ShadCardTitle`, `ShadCardDescription`, `ShadCardAction`, `ShadCardContent`, `ShadCardFooter` |
| Carousel | [carousel.dart](lib/shadcn/components/carousel.dart) | `ShadCarousel`, `ShadCarouselController`, `ShadCarouselContent`, `ShadCarouselItem`, `ShadCarouselPrevious`, `ShadCarouselNext` |
| Chart | [chart.dart](lib/shadcn/components/chart.dart) | `ShadChartContainer`, `ShadBarChart`, `ShadLineChart`, `ShadAreaChart`, `ShadPieChart`, `ShadChartTooltip`, `ShadChartLegend` |
| Checkbox | [checkbox.dart](lib/shadcn/components/checkbox.dart) | `ShadCheckbox` |
| Code Block | [code_block.dart](lib/shadcn/components/code_block.dart) | `ShadCodeBlock`, `ShadCodeBlockHeader`, `ShadCodeBlockContent`, `ShadCodeBlockCopyButton`, `ShadCodeBlockLine`, `shadHighlightCode` |
| Collapsible | [collapsible.dart](lib/shadcn/components/collapsible.dart) | `ShadCollapsible`, `ShadCollapsibleTrigger`, `ShadCollapsibleContent` |
| Combobox | [combobox.dart](lib/shadcn/components/combobox.dart) | `ShadCombobox`, `ShadComboboxInput`, `ShadComboboxContent`, `ShadComboboxItem`, `ShadComboboxChips`, `ShadComboboxChip` |
| Command | [command.dart](lib/shadcn/components/command.dart) | `ShadCommand`, `ShadCommandDialog`, `showShadCommandDialog`, `ShadCommandInput`, `ShadCommandList`, `ShadCommandGroup`, `ShadCommandItem` |
| Context Menu | [context_menu.dart](lib/shadcn/components/context_menu.dart) | `ShadContextMenu`, `ShadContextMenuTrigger`, `ShadContextMenuContent`, `ShadContextMenuItem`, `ShadContextMenuSub` |
| Data Table | [data_table.dart](lib/shadcn/components/data_table.dart) | `ShadDataTable`, `ShadDataColumn`, `ShadDataTableColumnHeader`, `ShadDataTablePagination`, `ShadDataTableViewOptions` |
| Date Picker | [date_picker.dart](lib/shadcn/components/date_picker.dart) | `ShadDatePicker`, `ShadDateRangePicker`, `ShadDateTimePicker`, `ShadDateInputPicker`, `shadParseDate` |
| Dialog | [dialog.dart](lib/shadcn/components/dialog.dart) | `ShadDialog`, `showShadDialog`, `ShadDialogTrigger`, `ShadDialogContent`, `ShadDialogHeader`, `ShadDialogFooter`, `ShadDialogClose` |
| Direction | [direction.dart](lib/shadcn/components/direction.dart) | `ShadDirectionProvider`, `ShadDirection` |
| Drawer | [drawer.dart](lib/shadcn/components/drawer.dart) | `ShadDrawer`, `showShadDrawer`, `ShadDrawerContent`, `ShadDrawerHeader`, `ShadDrawerFooter`, `ShadDrawerHandle` |
| Dropdown Menu | [dropdown_menu.dart](lib/shadcn/components/dropdown_menu.dart) | `ShadDropdownMenu`, `ShadDropdownMenuTrigger`, `ShadDropdownMenuContent`, `ShadDropdownMenuItem`, `ShadDropdownMenuSub` |
| Empty | [empty.dart](lib/shadcn/components/empty.dart) | `ShadEmpty`, `ShadEmptyHeader`, `ShadEmptyMedia`, `ShadEmptyTitle`, `ShadEmptyDescription`, `ShadEmptyContent` |
| Field | [field.dart](lib/shadcn/components/field.dart) | `ShadFieldSet`, `ShadFieldLegend`, `ShadFieldGroup`, `ShadField`, `ShadFieldLabel`, `ShadFieldDescription`, `ShadFieldError` |
| Hover Card | [hover_card.dart](lib/shadcn/components/hover_card.dart) | `ShadHoverCard`, `ShadHoverCardTrigger`, `ShadHoverCardContent` |
| Input | [input.dart](lib/shadcn/components/input.dart) | `ShadInput` |
| Input Group | [input_group.dart](lib/shadcn/components/input_group.dart) | `ShadInputGroup`, `ShadInputGroupAddon`, `ShadInputGroupButton`, `ShadInputGroupText`, `ShadInputGroupInput`, `ShadInputGroupTextarea` |
| Input OTP | [input_otp.dart](lib/shadcn/components/input_otp.dart) | `ShadInputOTP`, `ShadInputOTPGroup`, `ShadInputOTPSlot`, `ShadInputOTPSeparator`, `shadOtpOnlyDigits`, `shadOtpOnlyDigitsAndChars` |
| Item | [item.dart](lib/shadcn/components/item.dart) | `ShadItemGroup`, `ShadItem`, `ShadItemMedia`, `ShadItemContent`, `ShadItemTitle`, `ShadItemDescription`, `ShadItemActions` |
| Kbd | [kbd.dart](lib/shadcn/components/kbd.dart) | `ShadKbd`, `ShadKbdGroup` |
| Label | [label.dart](lib/shadcn/components/label.dart) | `ShadLabel` |
| Marker | [marker.dart](lib/shadcn/components/marker.dart) | `ShadMarker`, `ShadMarkerIcon`, `ShadMarkerContent` |
| Menubar | [menubar.dart](lib/shadcn/components/menubar.dart) | `ShadMenubar`, `ShadMenubarMenu`, `ShadMenubarTrigger`, `ShadMenubarContent`, `ShadMenubarItem`, `ShadMenubarSub` |
| Message | [message.dart](lib/shadcn/components/message.dart) | `ShadMessage`, `ShadMessageAvatar`, `ShadMessageContent`, `ShadMessageHeader`, `ShadMessageFooter`, `ShadMessageGroup` |
| Message Scroller | [message_scroller.dart](lib/shadcn/components/message_scroller.dart) | `ShadMessageScroller`, `ShadMessageScrollerController`, `ShadMessageScrollerViewport`, `ShadMessageScrollerItem`, `ShadMessageScrollerButton` |
| Native Select | [native_select.dart](lib/shadcn/components/native_select.dart) | `ShadNativeSelect`, `ShadNativeSelectOption`, `ShadNativeSelectOptGroup` |
| Navigation Menu | [navigation_menu.dart](lib/shadcn/components/navigation_menu.dart) | `ShadNavigationMenu`, `ShadNavigationMenuList`, `ShadNavigationMenuItem`, `ShadNavigationMenuTrigger`, `ShadNavigationMenuContent`, `ShadNavigationMenuLink` |
| Pagination | [pagination.dart](lib/shadcn/components/pagination.dart) | `ShadPagination`, `ShadPaginationContent`, `ShadPaginationItem`, `ShadPaginationLink`, `ShadPaginationPrevious`, `ShadPaginationNext`, `ShadPaginationEllipsis` |
| Popover | [popover.dart](lib/shadcn/components/popover.dart) | `ShadPopover`, `ShadPopoverTrigger`, `ShadPopoverContent`, `ShadPopoverHeader`, `ShadPopoverTitle`, `ShadPopoverDescription` |
| Progress | [progress.dart](lib/shadcn/components/progress.dart) | `ShadProgress`, `ShadProgressLabel`, `ShadProgressValue` |
| Questionnaire | [questionnaire.dart](lib/shadcn/components/questionnaire.dart) | `ShadQuestionnaire`, `ShadQuestionnaireController`, `ShadQuestionnaireProgress`, `ShadQuestionnaireItem`, `ShadQuestionnaireChoice`, `ShadQuestionnaireInput` |
| Radio Group | [radio_group.dart](lib/shadcn/components/radio_group.dart) | `ShadRadioGroup`, `ShadRadioGroupItem` |
| Resizable | [resizable.dart](lib/shadcn/components/resizable.dart) | `ShadResizablePanelGroup`, `ShadResizablePanel`, `ShadResizableHandle`, `ShadResizableController` |
| Scroll Area | [scroll_area.dart](lib/shadcn/components/scroll_area.dart) | `ShadScrollArea`, `ShadScrollBar` |
| Select | [select.dart](lib/shadcn/components/select.dart) | `ShadSelect`, `ShadSelectTrigger`, `ShadSelectValue`, `ShadSelectContent`, `ShadSelectGroup`, `ShadSelectItem` |
| Separator | [separator.dart](lib/shadcn/components/separator.dart) | `ShadSeparator`, `ShadSeparatorOrientation` |
| Sheet | [sheet.dart](lib/shadcn/components/sheet.dart) | `ShadSheet`, `showShadSheet`, `ShadSheetTrigger`, `ShadSheetContent`, `ShadSheetHeader`, `ShadSheetFooter`, `ShadSheetClose` |
| Sidebar | [sidebar.dart](lib/shadcn/components/sidebar.dart) | `ShadSidebarProvider`, `ShadSidebar`, `ShadSidebarInset`, `ShadSidebarTrigger`, `ShadSidebarMenu`, `ShadSidebarMenuButton` |
| Skeleton | [skeleton.dart](lib/shadcn/components/skeleton.dart) | `ShadSkeleton` |
| Slider | [slider.dart](lib/shadcn/components/slider.dart) | `ShadSlider`, `ShadSliderOrientation` |
| Spinner | [spinner.dart](lib/shadcn/components/spinner.dart) | `ShadSpinner` |
| Switch | [switch.dart](lib/shadcn/components/switch.dart) | `ShadSwitch`, `ShadSwitchSize` |
| Table | [table.dart](lib/shadcn/components/table.dart) | `ShadTable`, `ShadTableHeader`, `ShadTableBody`, `ShadTableFooter`, `ShadTableRow`, `ShadTableHead`, `ShadTableCell`, `ShadTableCaption` |
| Tabs | [tabs.dart](lib/shadcn/components/tabs.dart) | `ShadTabs`, `ShadTabsList`, `ShadTabsTrigger`, `ShadTabsContent` |
| Textarea | [textarea.dart](lib/shadcn/components/textarea.dart) | `ShadTextarea` |
| Toast | [toast.dart](lib/shadcn/components/toast.dart) | `ShadToaster`, `ShadToastManager`, `shadToast`, `ShadToastData`, `ShadToastAction`, `ShadToastType` |
| Toggle | [toggle.dart](lib/shadcn/components/toggle.dart) | `ShadToggle`, `ShadToggleVariant`, `ShadToggleSize` |
| Toggle Group | [toggle_group.dart](lib/shadcn/components/toggle_group.dart) | `ShadToggleGroup`, `ShadToggleGroupItem`, `ShadToggleGroupType` |
| Tooltip | [tooltip.dart](lib/shadcn/components/tooltip.dart) | `ShadTooltipProvider`, `ShadTooltip`, `ShadTooltipTrigger`, `ShadTooltipContent` |
| Trace | [trace.dart](lib/shadcn/components/trace.dart) | `ShadTrace`, `ShadTraceLine`, `ShadTraceIcon`, `ShadTraceTitle`, `ShadTraceDescription`, `ShadTraceCollapsible` |
| Typography | [typography.dart](lib/shadcn/components/typography.dart) | `ShadH1`..`ShadH4`, `ShadP`, `ShadBlockquote`, `ShadList`, `ShadInlineCode`, `ShadLead`, `ShadLarge`, `ShadSmall`, `ShadMuted`, `ShadTypographyTable` |

---

## Untitled UI Components

`lib/untitled/` is an unofficial Flutter port of the **40 free components** of [Untitled UI React](https://github.com/untitleduico/react) (MIT license). Every class is prefixed with `Uui`, uses only `flutter/widgets.dart`, and follows Untitled UI's own design tokens, so it can be used alongside the shadcn widgets or on its own.

```dart
import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart'; // or 'package:zero_ui/untitled/untitled.dart'

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return UuiTheme(
      data: UuiThemeData.light(), // or UuiThemeData.dark()
      child: Column(
        children: [
          UuiButton(
            color: UuiButtonColor.primary,
            iconLeading: const UuiIcon(UuiIcons.plus),
            onPressed: () {},
            child: const Text('New project'),
          ),
          UuiBadge.dot(color: UuiColor.success, child: const Text('Online')),
          UuiInput(label: 'Email', placeholder: 'olivia@untitledui.com'),
        ],
      ),
    );
  }
}
```

`UuiTheme` is optional: without it `UuiTheme.of(context)` follows the platform brightness. Typography uses the **Inter** font family, which is not bundled. Add Inter to your app's `pubspec.yaml` fonts, or the platform fallback fonts are used.

| Group | Components |
| --- | --- |
| Base | `UuiAvatar` (+ label group, group, profile photo), `UuiBadge` & `UuiBadgeGroup`, `UuiButton`, `UuiButtonGroup`, `UuiCheckbox`, `UuiContextMenu`, `UuiCreditCard`, `UuiDropdown` / `UuiMenu`, `UuiFeaturedIcon`, `UuiIllustration`, `UuiInput`, `UuiAppStoreButton`, `UuiProgressBar` / `UuiProgressCircle` / `UuiProgressHalfCircle`, `UuiQrCode`, `UuiRadioGroup`, `UuiRatingBadge` & `UuiRatingStars`, `UuiSelect`, `UuiMultiSelect`, `UuiSlider`, `UuiSocialButton`, `UuiTag` & `UuiTagGroup`, `UuiTextarea`, `UuiToggle`, `UuiTooltip`, `UuiUtilityButton`, `UuiVerificationCodeInput` |
| Application | `UuiActivityGauge`, `UuiCarousel`, `UuiCalendar` / `UuiRangeCalendar` / `UuiDatePicker` / `UuiDateRangePicker`, `UuiFileUpload` (drop zone & file list items), `UuiHeaderNavigation`, `UuiLineChart` & `UuiBarChart`, `UuiLoadingIndicator`, `UuiPagination` (+ card, button group, dot & line variants), `UuiPieChart`, `UuiRadarChart`, `UuiSidebarNavigation` (simple, section dividers, section subheadings, dual-tier, slim) & `UuiSidebarLayout`, `UuiTable` & `UuiTableCard`, `UuiTabs` / `UuiTabList` |

Notes:

- **No platform plugins.** `UuiFileUploadDropZone` exposes `onUploadPressed` and `isDraggingOver`; connect them to the file picker and drag-and-drop package of your choice. `UuiQrCode` includes a pure-Dart QR encoder.
- **Responsive.** Navigation switches to a mobile header with a slide-in drawer below 1024px. Paginations, tables, file uploaders and range pickers switch to compact layouts on narrow screens.
- **Assets.** Logos, illustrations, credit-card art and the 84 bundled `UuiIcons` are converted from the Untitled UI sources into vector paths. App-specific logos (e.g. in navigation) are passed in as widgets.

See [how_to_use.md › Untitled UI Components](how_to_use.md#untitled-ui-components) for usage snippets of every component.

---

## Package Folder Structure

```text
lib/
├── zero_ui.dart                     # Package entrypoint (re-exports shadcn/ and untitled/)
├── untitled/
│   ├── untitled.dart                # Untitled UI barrel export
│   ├── theme/                       # UuiTheme, color scheme, palettes, typography
│   ├── foundations/                 # UuiIcon / UuiIcons and the UuiSvg renderer
│   ├── utils/                       # Focus outline, surfaces, text field core
│   └── components/                  # 40 Untitled UI components
└── shadcn/
    ├── shadcn.dart                  # Shadcn barrel export
    ├── theme/
    │   ├── shad_color_scheme.dart   # Light & dark semantic color tokens
    │   ├── shad_theme.dart          # ShadTheme, ShadThemeData, ShadRadii, ShadShadows
    │   └── shad_typography_tokens.dart
    ├── utils/
    │   ├── shad_breakpoints.dart    # Tailwind breakpoints & responsive helpers
    │   ├── shad_focus_ring.dart     # ShadInteractive + focus/validation ring shadows
    │   ├── shad_icons.dart          # Built-in vector icons (ShadIcon / ShadIconData)
    │   ├── shad_portal.dart         # Anchored, collision-aware overlay portal
    │   ├── shad_responsive_layout.dart # Responsive actions, keyboard insets, overflow scroll
    │   ├── shad_scroll_fade.dart    # Scroll-aware edge fade mask
    │   └── shad_shimmer.dart        # Shimmer highlight animation
    └── components/                  # 66 standalone shadcn widget modules

test/
├── zero_ui_test.dart                # Barrel integration test
└── shadcn/
    ├── test_helpers.dart            # Pure WidgetsApp test harness (pumpShadApp)
    ├── theme_test.dart              # Theme & utility unit/widget tests
    ├── responsive_test.dart         # Overlays & modals on phone / landscape / desktop sizes
    ├── responsive_stress_test.dart  # Long labels & many items at 320px / 390px widths
    └── components/                  # 66 dedicated component widget test suites
└── untitled/
    ├── untitled_smoke_test.dart          # Buttons, social, store, illustration & card artwork
    ├── untitled_base_components_test.dart # Base components (light/dark, phone/desktop)
    └── untitled_app_components_test.dart  # Application components & interactions
```

---

## Running Analysis & Tests

Verify formatting, static analysis, and all unit & widget tests locally. The example app also renders all 66 showcases at phone, landscape, tablet, and desktop sizes (`example/test/responsive_matrix_test.dart`):

```bash
flutter analyze
flutter test
cd example && flutter test
```
