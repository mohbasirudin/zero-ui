# zero_ui — Complete Component & Usage Guide

A comprehensive developer reference for **`zero_ui`**, covering theming, design tokens, shared utilities, **all 66 pure-Flutter shadcn/ui components** in `lib/shadcn/`, and the **40 Untitled UI components** in `lib/untitled/`.

Back to overview: [README.md](README.md)

```dart
import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';
```

> **Note:** Every widget is built strictly on `package:flutter/widgets.dart` with zero Material or Cupertino runtime dependencies. Wrap your app in `ShadTheme` (optional — `ShadTheme.of(context)` automatically falls back to ambient `MediaQuery` brightness) and `ShadToaster` when using toasts.

---

## Table of Contents

- [Theming & Design Tokens](#theming--design-tokens)
  - [ShadTheme & ShadThemeData](#shadtheme--shadthemedata)
  - [ShadColorScheme](#shadcolorscheme)
  - [ShadTypographyTokens](#shadtypographytokens)
- [Shared Utilities](#shared-utilities)
  - [Responsive Breakpoints](#responsive-breakpoints)
  - [Responsive Layout Helpers](#responsive-layout-helpers)
  - [ShadInteractive & Focus Rings](#shadinteractive--focus-rings)
  - [ShadIcon & ShadIconData](#shadicon--shadicondata)
  - [ShadPortal](#shadportal)
  - [ShadScrollFade](#shadscrollfade)
  - [ShadShimmer](#shadshimmer)
- [All 66 Components (A–Z)](#all-66-components-az)
  - [1. Accordion](#1-accordion) · [2. Alert](#2-alert) · [3. Alert Dialog](#3-alert-dialog) · [4. Aspect Ratio](#4-aspect-ratio) · [5. Attachment](#5-attachment)
  - [6. Avatar](#6-avatar) · [7. Badge](#7-badge) · [8. Breadcrumb](#8-breadcrumb) · [9. Bubble](#9-bubble) · [10. Button](#10-button)
  - [11. Button Group](#11-button-group) · [12. Calendar](#12-calendar) · [13. Card](#13-card) · [14. Carousel](#14-carousel) · [15. Chart](#15-chart)
  - [16. Checkbox](#16-checkbox) · [17. Code Block](#17-code-block) · [18. Collapsible](#18-collapsible) · [19. Combobox](#19-combobox) · [20. Command](#20-command)
  - [21. Context Menu](#21-context-menu) · [22. Data Table](#22-data-table) · [23. Date Picker](#23-date-picker) · [24. Dialog](#24-dialog) · [25. Direction](#25-direction)
  - [26. Drawer](#26-drawer) · [27. Dropdown Menu](#27-dropdown-menu) · [28. Empty](#28-empty) · [29. Field](#29-field) · [30. Hover Card](#30-hover-card)
  - [31. Input](#31-input) · [32. Input Group](#32-input-group) · [33. Input OTP](#33-input-otp) · [34. Item](#34-item) · [35. Kbd](#35-kbd)
  - [36. Label](#36-label) · [37. Marker](#37-marker) · [38. Menubar](#38-menubar) · [39. Message](#39-message) · [40. Message Scroller](#40-message-scroller)
  - [41. Native Select](#41-native-select) · [42. Navigation Menu](#42-navigation-menu) · [43. Pagination](#43-pagination) · [44. Popover](#44-popover) · [45. Progress](#45-progress)
  - [46. Questionnaire](#46-questionnaire) · [47. Radio Group](#47-radio-group) · [48. Resizable](#48-resizable) · [49. Scroll Area](#49-scroll-area) · [50. Select](#50-select)
  - [51. Separator](#51-separator) · [52. Sheet](#52-sheet) · [53. Sidebar](#53-sidebar) · [54. Skeleton](#54-skeleton) · [55. Slider](#55-slider)
  - [56. Spinner](#56-spinner) · [57. Switch](#57-switch) · [58. Table](#58-table) · [59. Tabs](#59-tabs) · [60. Textarea](#60-textarea)
  - [61. Toast](#61-toast) · [62. Toggle](#62-toggle) · [63. Toggle Group](#63-toggle-group) · [64. Tooltip](#64-tooltip) · [65. Trace](#65-trace)
  - [66. Typography](#66-typography)

- [Untitled UI Components](#untitled-ui-components)
---

## Theming & Design Tokens

### ShadTheme & ShadThemeData

**Files:** [shad_theme.dart](lib/shadcn/theme/shad_theme.dart)

- **Description:** Provides design tokens (`colors`, `typography`, `radii`, `shadows`, `spacing`, `animationDuration`) down the widget tree via an `InheritedTheme`. Calling `ShadTheme.of(context)` automatically returns `ShadThemeData.light()` or `ShadThemeData.dark()` based on `MediaQuery.maybePlatformBrightnessOf(context)` even without an explicit `ShadTheme` ancestor.
- **Public API:**
  - `ShadTheme({required ShadThemeData data, required Widget child})` — static `of(context)` and `maybeOf(context)`.
  - `ShadThemeData({required colors, typography, radii, shadows, spacing = 4.0, animationDuration = 150ms})` plus named `ShadThemeData.light(...)` and `ShadThemeData.dark(...)`, `copyWith(...)`, and `ShadThemeData.lerp(a, b, t)`.
  - `ShadRadii({xs = 4.0, sm = 6.0, md = 8.0, lg = 10.0, xl = 14.0, full = 9999.0})` with `borderRadiusXs`..`borderRadiusFull` getters.
  - `ShadShadows({xs, sm, md, lg})` elevation shadow presets.

```dart
final theme = const ShadThemeData.light().copyWith(
  colors: const ShadColorScheme.light().copyWith(
    primary: const Color(0xFF0F172A),
  ),
  radii: const ShadRadii(md: 10.0),
  spacing: 4.0,
);

ShadTheme(
  data: theme,
  child: Builder(
    builder: (context) {
      final t = ShadTheme.of(context);
      return Container(
        decoration: BoxDecoration(
          color: t.colors.card,
          borderRadius: t.radii.borderRadiusMd,
          boxShadow: t.shadows.sm,
        ),
      );
    },
  ),
);
```

### ShadColorScheme

**File:** [shad_color_scheme.dart](lib/shadcn/theme/shad_color_scheme.dart)

- **Description:** Immutable 39-token semantic color palette matching shadcn/ui CSS variables (`background`, `foreground`, `card`, `popover`, `primary`, `secondary`, `muted`, `accent`, `destructive`, `border`, `input`, `ring`, `chart1`–`chart5`, `sidebar*`, `success`, `warning`, `info`).
- **Constructors & Helpers:** `ShadColorScheme.light(...)`, `ShadColorScheme.dark(...)`, `chartColors` (`[chart1..chart5]`), `copyWith(...)`, and `ShadColorScheme.lerp(a, b, t)`.

### ShadTypographyTokens

**File:** [shad_typography_tokens.dart](lib/shadcn/theme/shad_typography_tokens.dart)

- **Description:** Centralizes typography tokens (`h1`–`h4`, `p`, `blockquote`, `lead`, `large`, `small`, `muted`, `inlineCode`, `body`, `bodySm`, `bodyXs`, `label`) plus `fontFamily` / `monoFontFamily` resolution.
- **Key Method:** `theme.typography.resolve(style, color: ...)` applies fallback `fontFamily` and foreground color cleanly.

---

## Shared Utilities

### Responsive Breakpoints

**File:** [shad_breakpoints.dart](lib/shadcn/utils/shad_breakpoints.dart)

- **Description:** Tailwind / shadcn/ui breakpoints (`sm` 640, `md` 768, `lg` 1024, `xl` 1280, `2xl` 1536) that the components use to switch layouts on phones, tablets, desktop windows, and the web. Use them in your own layouts so they line up with the components.
- **Public API:** `ShadBreakpoints` (`sm`, `md`, `lg`, `xl`, `xxl`), `enum ShadScreenSize` (`xs`..`xxl`, with `fromWidth(double)`, `of(BuildContext)`, `>=`, `<`), `context.shadScreenSize`, `context.shadIsSmUp`, `context.shadIsMobile`, `shadResponsiveValue<T>(context, {required T xs, T? sm, T? md, T? lg, T? xl, T? xxl})` (mobile-first fallback), and `ShadResponsiveBuilder({required builder, bool useWindowSize = false})` (container query by default).

```dart
final columns = shadResponsiveValue(context, xs: 1, md: 2, xl: 4);

ShadResponsiveBuilder(
  builder: (context, size) => size >= ShadScreenSize.md
      ? const Row(children: [Sidebar(), Expanded(child: Body())])
      : const Body(),
)
```

### Responsive Layout Helpers

**File:** [shad_responsive_layout.dart](lib/shadcn/utils/shad_responsive_layout.dart)

- **`ShadResponsiveActions`** — shadcn's `flex flex-col-reverse gap-2 sm:flex-row sm:justify-end` footer used by dialogs: stacks full-width actions (primary on top) below `sm`, wraps instead of overflowing above it.
- **`ShadKeyboardInsets`** — lifts modal content above the on-screen keyboard (`MediaQuery.viewInsets`).
- **`ShadOverflowScroll`** — lets a row of controls scroll sideways instead of overflowing on narrow screens, without clipping focus rings while the content fits.

### How components adapt to screen size

| Behavior | Components |
| --- | --- |
| Flip to the opposite side, shift along the edge, and cap size to the visible viewport (safe areas, keyboard, 8px `collisionPadding`) | Popover, Tooltip, Hover Card, Select, Combobox, Dropdown Menu, Menubar, Navigation Menu, Native Select, Date Pickers (via `ShadPortal`) |
| Content scrolls when taller than the screen | Dialog, Alert Dialog, Sheet & Drawer (sticky header/footer), Popover, Hover Card, Dropdown/Context/Menubar menus |
| Moves above the on-screen keyboard | Dialog, Alert Dialog, Sheet, Drawer, Toaster |
| Stacked actions below `sm` | `ShadDialogFooter`, `ShadAlertDialogFooter` |
| Months stack vertically below `md` | `ShadCalendar` / `ShadDateRangePicker` with `numberOfMonths > 1` |
| Icon-only previous/next below `sm` | `ShadPaginationPrevious`, `ShadPaginationNext` (`iconOnly: null`) |
| Wrap instead of overflowing | `ShadItem` (actions wrap under content), `ShadItemActions`, `ShadCardFooter`, `ShadKbdGroup`, dialog footers |
| Horizontal scroll instead of overflowing | `ShadPagination`, `ShadButtonGroup`, `ShadToggleGroup`, `ShadMenubar`, `ShadTabsList`, `ShadNavigationMenuList`, tables |
| Scales down to fit | `ShadInputOTP` |
| Sheet below `md` | `ShadSidebar` |
| Safe-area aware | Toaster, Sheet, Drawer, Dialogs |

### ShadInteractive & Focus Rings

**File:** [shad_focus_ring.dart](lib/shadcn/utils/shad_focus_ring.dart)

- **Description:** Unified hover, focus, press, disabled, mouse cursor, semantics, and Enter/Space keyboard activation helper used across interactive widgets.
- **Public API:**
  - `ShadInteractive({required builder, onTap, onLongPress, onSecondaryTapDown, onHoverChange, onFocusChange, enabled = true, canRequestFocus = true, autofocus = false, focusNode, cursor, semanticLabel, semanticButton = false, semanticChecked, semanticSelected, activateOnSpace = true, activateOnEnter = true})`
  - `ShadInteractiveState({hovered, focused, pressed, disabled})`
  - `shadFocusRingShadows(theme, {required focused, invalid = false, baseShadows})` — appends a 3px focus ring (`ring` at 50% opacity, or `destructive` at 25% when `invalid`).

```dart
ShadInteractive(
  onTap: () {},
  semanticButton: true,
  semanticLabel: 'Custom tile',
  builder: (context, state) {
    final theme = ShadTheme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: state.hovered ? theme.colors.accent : theme.colors.card,
        borderRadius: theme.radii.borderRadiusMd,
        boxShadow: shadFocusRingShadows(theme, focused: state.focused),
      ),
      child: const Padding(
        padding: EdgeInsets.all(12),
        child: Text('Interactive Box'),
      ),
    );
  },
)
```

### ShadIcon & ShadIconData

**File:** [shad_icons.dart](lib/shadcn/utils/shad_icons.dart)

- **Description:** 46 crisp Lucide-style vector icons painted directly on `Canvas` with zero icon font dependencies.
- **Public API:** `ShadIcon(ShadIconData icon, {double? size, Color? color, double strokeWidth = 2.0, String? semanticLabel})` and `enum ShadIconData` (`check`, `minus`, `plus`, `x`, `chevronDown`, `chevronUp`, `chevronLeft`, `chevronRight`, `chevronsUpDown`, `arrowLeft`, `arrowRight`, `arrowUp`, `arrowDown`, `arrowUpRight`, `search`, `copy`, `calendar`, `clock`, `info`, `alertCircle`, `alertTriangle`, `checkCircle`, `loader`, `moreHorizontal`, `moreVertical`, `panelLeft`, `gripVertical`, `circle`, `circleDot`, `slash`, `file`, `image`, `upload`, `download`, `trash`, `paperclip`, `externalLink`, `globe`, `terminal`, `code`, `wrapText`, `eye`, `eyeOff`, `slidersHorizontal`, `arrowUpDown`).

```dart
const ShadIcon(ShadIconData.terminal, size: 18, semanticLabel: 'Terminal')
```

### ShadPortal

**File:** [shad_portal.dart](lib/shadcn/utils/shad_portal.dart)

- **Description:** Anchored `OverlayPortal` positioning floating surfaces relative to a target widget. With `avoidCollisions` (default) it flips to the opposite side when there is not enough room, shifts to stay on screen, and caps its size to the visible viewport (minus safe areas, the on-screen keyboard, and `collisionPadding`). Also supports optional `matchTargetWidth`, RTL alignment mirroring, Escape dismissal, and paired `TapRegion` outside-tap dismissal.
- **Public API:** `ShadPortal({required bool open, required Widget child, required WidgetBuilder overlayBuilder, ShadSide side = ShadSide.bottom, ShadAlign align = ShadAlign.center, double sideOffset = 4.0, double alignOffset = 0.0, VoidCallback? onDismiss, bool dismissOnTapOutside = true, bool dismissOnEscape = true, Object? groupId, bool matchTargetWidth = false, bool avoidCollisions = true, double collisionPadding = 8.0})`, `ShadSide` (`top`, `right`, `bottom`, `left`), `ShadAlign` (`start`, `center`, `end`).

### ShadScrollFade

**File:** [shad_scroll_fade.dart](lib/shadcn/utils/shad_scroll_fade.dart)

- **Description:** Overflow-aware gradient edge fade mask (`ShaderMask`) that gradually reveals fade edges as a vertical or horizontal scrollable moves away from boundaries, mirroring in RTL.
- **Public API:** `ShadScrollFade({required Widget child, ShadScrollFadeAxis axis = ShadScrollFadeAxis.vertical, bool enabled = true, bool fadeStart = true, bool fadeEnd = true, double? fadeSize, double? startFadeSize, double? endFadeSize, double revealDistance = 96.0})`.

### ShadShimmer

**File:** [shad_shimmer.dart](lib/shadcn/utils/shad_shimmer.dart)

- **Description:** Animated linear-gradient highlight sweep over text/content for in-progress states. Respects `MediaQuery.maybeDisableAnimationsOf` and automatically flips direction in RTL.
- **Public API:** `ShadShimmer({required Widget child, bool enabled = true, Duration duration = const Duration(milliseconds: 2000), double spread = 0.3, double angle = 20.0, bool reverse = false, bool once = false, Color? color})`.

---

## All 66 Components (A–Z)

### 1. Accordion

**File:** [accordion.dart](lib/shadcn/components/accordion.dart)

Vertically stacked collapsible sections with `single` or `multiple` expansion modes, controlled (`value`/`values`) or uncontrolled (`defaultValue`/`defaultValues`) state, optional `collapsible: false` lock in single mode, animated height disclosure, `maintainState`, and WAI-ARIA trigger navigation (`ArrowUp`, `ArrowDown`, `Home`, `End`, `Enter`, `Space`).

- **Widgets & Enums:** `ShadAccordion`, `ShadAccordionItem`, `ShadAccordionTrigger`, `ShadAccordionContent`, `ShadAccordionType` (`single`, `multiple`).
- **Key Props:** `type`, `collapsible = true`, `bordered = false`, `disabled`, `maintainState`, `rotateIcon = true`.

```dart
ShadAccordion(
  type: ShadAccordionType.single,
  collapsible: true,
  defaultValue: 'item-1',
  bordered: true,
  children: const [
    ShadAccordionItem(
      value: 'item-1',
      children: [
        ShadAccordionTrigger(child: Text('Is it accessible?')),
        ShadAccordionContent(
          child: Text('Yes. It supports Arrow keys, Home/End, and screen readers.'),
        ),
      ],
    ),
    ShadAccordionItem(
      value: 'item-2',
      children: [
        ShadAccordionTrigger(child: Text('Zero dependencies?')),
        ShadAccordionContent(
          child: Text('Built purely with package:flutter/widgets.dart.'),
        ),
      ],
    ),
  ],
)
```

---

### 2. Alert

**File:** [alert.dart](lib/shadcn/components/alert.dart)

Callout banner displaying an optional leading icon, title, description, and top-end action slot. Supports both named slot properties (`icon`, `title`, `description`, `action`) and composable `children`. Uses `Semantics(liveRegion: true)` by default and mirrors layout via `Row`/`AlignmentDirectional` in RTL.

- **Widgets & Enums:** `ShadAlert`, `ShadAlertTitle`, `ShadAlertDescription`, `ShadAlertAction`, `ShadAlertVariant` (`defaultVariant`, `destructive`).

```dart
ShadAlert(
  variant: ShadAlertVariant.destructive,
  icon: const ShadIcon(ShadIconData.alertCircle),
  title: const ShadAlertTitle(child: Text('Payment Failed')),
  description: const ShadAlertDescription(
    child: Text('Your session expired. Please sign in and try again.'),
  ),
  action: ShadAlertAction(
    child: ShadButton(
      size: ShadButtonSize.xs,
      variant: ShadButtonVariant.outline,
      onPressed: () {},
      child: const Text('Retry'),
    ),
  ),
)
```

---

### 3. Alert Dialog

**File:** [alert_dialog.dart](lib/shadcn/components/alert_dialog.dart)

Non-dismissible modal dialog requiring explicit user confirmation via action or cancel controls. Outside taps and Escape/back navigation are blocked (`PopScope(canPop: false)`). Available both declaratively (`ShadAlertDialog`) and imperatively (`showShadAlertDialog<T>`), with `defaultSize` (max width 512px) and centered compact `sm` (320px) layouts.

- **Widgets, Functions & Enums:** `ShadAlertDialog`, `showShadAlertDialog<T>`, `ShadAlertDialogTrigger`, `ShadAlertDialogContent`, `ShadAlertDialogHeader`, `ShadAlertDialogMedia`, `ShadAlertDialogTitle`, `ShadAlertDialogDescription`, `ShadAlertDialogFooter`, `ShadAlertDialogAction`, `ShadAlertDialogCancel`, `ShadAlertDialogScope`, `ShadAlertDialogSize` (`defaultSize`, `sm`).

```dart
// Imperative confirmation flow returning Future<bool?>
final confirmed = await showShadAlertDialog<bool>(
  context: context,
  builder: (context) => ShadAlertDialogContent(
    size: ShadAlertDialogSize.sm,
    header: const ShadAlertDialogHeader(
      media: ShadAlertDialogMedia(
        destructive: true,
        child: ShadIcon(ShadIconData.trash),
      ),
      title: ShadAlertDialogTitle(child: Text('Delete project?')),
      description: ShadAlertDialogDescription(
        child: Text('This permanently removes all deployments.'),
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

---

### 4. Aspect Ratio

**File:** [aspect_ratio.dart](lib/shadcn/components/aspect_ratio.dart)

Constrains any child widget to an exact `width / height` ratio (`ratio > 0`) with optional rounded clipping (`BorderRadiusGeometry` for RTL), background fill or custom `BoxDecoration`, and optional `width`/`maxWidth` bounds.

- **Widget:** `ShadAspectRatio({required double ratio, required Widget child, BorderRadiusGeometry? borderRadius, Color? backgroundColor, BoxDecoration? decoration, Clip clipBehavior = Clip.antiAlias, double? width, double? maxWidth, String? semanticLabel})`.

```dart
ShadAspectRatio(
  ratio: 16 / 9,
  maxWidth: 480,
  borderRadius: ShadTheme.of(context).radii.borderRadiusLg,
  backgroundColor: ShadTheme.of(context).colors.muted,
  child: const Center(child: Text('16:9 Media Container')),
)
```

---

### 5. Attachment

**File:** [attachment.dart](lib/shadcn/components/attachment.dart)

File or media attachment card with upload lifecycle styling (`idle`, `uploading`, `processing`, `error`, `done`), deterministic progress bar, shimmer title during active processing, layered action buttons over full-card tap targets, and horizontally scrollable snapping groups (`ShadAttachmentGroup`).

- **Widgets & Enums:** `ShadAttachment`, `ShadAttachmentMedia`, `ShadAttachmentContent`, `ShadAttachmentTitle`, `ShadAttachmentDescription`, `ShadAttachmentActions`, `ShadAttachmentAction`, `ShadAttachmentTrigger`, `ShadAttachmentGroup`, `ShadAttachmentScope`, `ShadAttachmentState`, `ShadAttachmentSize`, `ShadAttachmentOrientation`, `ShadAttachmentVariant`, `ShadAttachmentMediaVariant`.

```dart
ShadAttachmentGroup(
  children: [
    ShadAttachment(
      state: ShadAttachmentState.uploading,
      progress: 0.65,
      variant: ShadAttachmentVariant.outline,
      media: const ShadAttachmentMedia(
        child: ShadIcon(ShadIconData.file),
      ),
      content: const ShadAttachmentContent(
        children: [
          ShadAttachmentTitle(text: 'quarterly-report.pdf'),
          ShadAttachmentDescription(text: '65% • 2.4 MB'),
        ],
      ),
      actions: ShadAttachmentActions(
        children: [
          ShadAttachmentAction(
            semanticLabel: 'Cancel upload',
            onPressed: () {},
            child: const ShadIcon(ShadIconData.x, size: 14),
          ),
        ],
      ),
    ),
  ],
)
```

---

### 6. Avatar

**File:** [avatar.dart](lib/shadcn/components/avatar.dart)

Circular or rounded user avatar with automatic async `ImageProvider` / network image status tracking, delayed fallback initials/icons (`ShadAvatarFallback`), directional status badge (`ShadAvatarBadge`), grayscale mode, and overlapping stacked `ShadAvatarGroup` + `ShadAvatarGroupCount`.

- **Widgets & Enums:** `ShadAvatar`, `ShadAvatarImage`, `ShadAvatarFallback`, `ShadAvatarBadge`, `ShadAvatarGroup`, `ShadAvatarGroupCount`, `ShadAvatarSize` (`sm` = 24, `defaultSize` = 32, `lg` = 40), `ShadAvatarImageStatus`.

```dart
ShadAvatarGroup(
  size: ShadAvatarSize.defaultSize,
  children: [
    const ShadAvatar(
      image: ShadAvatarImage(src: 'https://example.com/avatar.png', alt: 'Ada'),
      fallback: ShadAvatarFallback(child: Text('AL')),
      badge: ShadAvatarBadge(backgroundColor: Color(0xFF16A34A)),
    ),
    const ShadAvatar(
      fallback: ShadAvatarFallback(child: Text('BK')),
    ),
    const ShadAvatarGroupCount(child: Text('+4')),
  ],
)
```

---

### 7. Badge

**File:** [badge.dart](lib/shadcn/components/badge.dart)

Compact pill badge across all 6 shadcn/ui visual variants (`defaultVariant`, `secondary`, `destructive`, `outline`, `ghost`, `link`). Non-interactive by default, or interactive (`onTap` / `onLongPress`) with hover/press states, keyboard Enter/Space activation, focus rings, and link/button semantics.

- **Widget & Enum:** `ShadBadge`, `ShadBadgeVariant`.

```dart
Wrap(
  spacing: 8,
  children: [
    const ShadBadge(child: Text('New')),
    const ShadBadge(
      variant: ShadBadgeVariant.secondary,
      leading: ShadIcon(ShadIconData.checkCircle, size: 12),
      child: Text('Verified'),
    ),
    ShadBadge(
      variant: ShadBadgeVariant.link,
      onTap: () {},
      child: const Text('Docs'),
    ),
  ],
)
```

---

### 8. Breadcrumb

**File:** [breadcrumb.dart](lib/shadcn/components/breadcrumb.dart)

Wrapping navigation landmark (`Semantics(label: 'Breadcrumb')`) with interactive link items, current-page semantic indicator (`Semantics(selected: true)`), ellipsis overflow placeholder, and automatic RTL separator chevron mirroring.

- **Widgets:** `ShadBreadcrumb`, `ShadBreadcrumbList`, `ShadBreadcrumbItem`, `ShadBreadcrumbLink`, `ShadBreadcrumbPage`, `ShadBreadcrumbSeparator`, `ShadBreadcrumbEllipsis`.

```dart
ShadBreadcrumb(
  children: [
    ShadBreadcrumbList(
      children: [
        ShadBreadcrumbItem(
          child: ShadBreadcrumbLink(onTap: () {}, child: const Text('Home')),
        ),
        const ShadBreadcrumbSeparator(),
        const ShadBreadcrumbItem(child: ShadBreadcrumbEllipsis()),
        const ShadBreadcrumbSeparator(),
        const ShadBreadcrumbItem(
          child: ShadBreadcrumbPage(child: Text('Components')),
        ),
      ],
    ),
  ],
)
```

---

### 9. Bubble

**File:** [bubble.dart](lib/shadcn/components/bubble.dart)

Conversational message bubble supporting 7 surface variants (`defaultVariant`, `secondary`, `muted`, `tinted`, `outline`, `ghost`, `destructive`), `start`/`end` alignment, `ShadBubbleGroup` consecutive-bubble corner tightening, clickable `ShadBubbleContent`, and top/bottom edge-anchored `ShadBubbleReactions`.

- **Widgets & Enums:** `ShadBubble`, `ShadBubbleContent`, `ShadBubbleGroup`, `ShadBubbleReactions`, `ShadBubbleVariant`, `ShadBubbleAlign`, `ShadBubbleReactionsSide`, `ShadBubbleReactionsAlign`.

```dart
ShadBubbleGroup(
  children: [
    ShadBubble(
      variant: ShadBubbleVariant.tinted,
      align: ShadBubbleAlign.end,
      content: const ShadBubbleContent(text: 'Shipped the v1.0 release!'),
      reactions: const ShadBubbleReactions(
        children: [Text('🚀 3'), Text('🎉 2')],
      ),
    ),
  ],
)
```

---

### 10. Button

**File:** [button.dart](lib/shadcn/components/button.dart)

Core accessible button across 6 variants (`defaultVariant`, `outline`, `secondary`, `ghost`, `destructive`, `link`) and 8 sizes (`defaultSize`, `xs`, `sm`, `lg`, `icon`, `iconXs`, `iconSm`, `iconLg`). Includes `loading` spinner replacement, `rounded` pill option, `leading`/`trailing` slots, `fullWidth`, Enter/Space keyboard activation, `ShadButtonGroupScope` integration, and standalone `shadButtonStyle(...)` / `shadButtonDecoration(...)` token builders.

- **Widgets, Functions & Enums:** `ShadButton`, `ShadButtonVariant`, `ShadButtonSize`, `ShadButtonStyle`, `shadButtonStyle`, `shadButtonDecoration`, `ShadButtonGroupScope`.

```dart
Wrap(
  spacing: 8,
  children: [
    ShadButton(
      leading: const ShadIcon(ShadIconData.plus, size: 14),
      onPressed: () {},
      child: const Text('Create'),
    ),
    ShadButton(
      variant: ShadButtonVariant.outline,
      size: ShadButtonSize.sm,
      loading: true,
      onPressed: () {},
      child: const Text('Saving'),
    ),
    ShadButton(
      variant: ShadButtonVariant.ghost,
      size: ShadButtonSize.icon,
      semanticLabel: 'Settings',
      onPressed: () {},
      child: const ShadIcon(ShadIconData.slidersHorizontal),
    ),
  ],
)
```

---

### 11. Button Group

**File:** [button_group.dart](lib/shadcn/components/button_group.dart)

Joins adjacent buttons, `ShadInput` controls, `ShadButtonGroupText` labels, and `ShadButtonGroupSeparator` dividers into connected horizontal or vertical groups with merged outer corners and 1px overlapped borders (`_ShadBorderOverlap`, RTL-aware). Nesting `ShadButtonGroup` inside another group automatically spaces sub-groups apart by `gap`.

- **Widgets & Enum:** `ShadButtonGroup`, `ShadButtonGroupSeparator`, `ShadButtonGroupText`, `ShadButtonGroupOrientation` (`horizontal`, `vertical`).

```dart
ShadButtonGroup(
  children: [
    ShadButton(
      variant: ShadButtonVariant.outline,
      onPressed: () {},
      child: const Text('Left'),
    ),
    const ShadButtonGroupSeparator(),
    ShadButton(
      variant: ShadButtonVariant.outline,
      onPressed: () {},
      child: const Text('Center'),
    ),
    const ShadButtonGroupSeparator(),
    ShadButton(
      variant: ShadButtonVariant.outline,
      onPressed: () {},
      child: const Text('Right'),
    ),
  ],
)
```

---

### 12. Calendar

**File:** [calendar.dart](lib/shadcn/components/calendar.dart)

Full interactive date grid supporting `single`, `multiple`, and `range` selection modes, controlled or uncontrolled month/selection state, month/year dropdown captions (`label`, `dropdown`, `dropdownMonths`, `dropdownYears`), multi-month display (`numberOfMonths`), quick `presets`, week numbers, `minDate`/`maxDate`, `disabledDates`/`disabledDatePredicate`, `bookedDates` strikethrough styling, custom `dayBuilder`, RTL chevron/direction mirroring, and Arrow/Home/End/PageUp/PageDown/Enter/Space keyboard grid navigation.

- **Widgets, Models & Enums:** `ShadCalendar`, `ShadCalendarDayButton`, `ShadCalendarDayState`, `ShadCalendarDayBuilder`, `ShadDateRange`, `ShadCalendarPreset`, `ShadCalendarMode` (`single`, `multiple`, `range`), `ShadCalendarCaptionLayout`.

```dart
ShadCalendar(
  mode: ShadCalendarMode.range,
  captionLayout: ShadCalendarCaptionLayout.dropdown,
  numberOfMonths: 2,
  presets: [
    ShadCalendarPreset(
      label: 'Last 7 days',
      range: ShadDateRange(
        start: DateTime.now().subtract(const Duration(days: 6)),
        end: DateTime.now(),
      ),
    ),
  ],
  onSelectRange: (range) {},
)
```

---

### 13. Card

**File:** [card.dart](lib/shadcn/components/card.dart)

Composable surface card with `defaultSize` and `sm` spacing scales propagated via `ShadCard.spacingOf(context)`, header action pinning via `AlignmentDirectional.topEnd`, edge-to-edge top media stripping (`flushTop` or automatic leading `Image`/`RawImage` detection), and bottom-flush `ShadCardFooter`.

- **Widgets & Enum:** `ShadCard`, `ShadCardHeader`, `ShadCardTitle`, `ShadCardDescription`, `ShadCardAction`, `ShadCardContent`, `ShadCardFooter`, `ShadCardSize` (`defaultSize`, `sm`).

```dart
ShadCard(
  width: 340,
  header: ShadCardHeader(
    title: const ShadCardTitle(child: Text('Monthly Usage')),
    description: const ShadCardDescription(child: Text('Billing cycle ends Oct 31')),
    action: ShadCardAction(
      child: const ShadBadge(variant: ShadBadgeVariant.outline, child: Text('Pro')),
    ),
  ),
  content: const ShadCardContent(
    child: Text('128,450 / 250,000 API requests used.'),
  ),
  footer: ShadCardFooter(
    children: [
      ShadButton(onPressed: () {}, child: const Text('Upgrade Plan')),
    ],
  ),
)
```

---

### 14. Carousel

**File:** [carousel.dart](lib/shadcn/components/carousel.dart)

Accessible horizontal or vertical slide carousel with swipe/drag scrolling, optional `loop` wrap-around, snap alignment (`start`, `center`, `end`), fractional slide sizing (`viewportFraction` or `ShadCarouselItem.basis`), Arrow-key navigation (mirrored in RTL), auto-positioned `Previous`/`Next` buttons, and programmatic `ShadCarouselController`.

- **Widgets, Controller & Enums:** `ShadCarousel`, `ShadCarouselContent`, `ShadCarouselItem`, `ShadCarouselPrevious`, `ShadCarouselNext`, `ShadCarouselOptions`, `ShadCarouselController`, `ShadCarouselOrientation`, `ShadCarouselAlign`.

```dart
final carouselController = ShadCarouselController();

ShadCarousel(
  controller: carouselController,
  opts: const ShadCarouselOptions(loop: true, viewportFraction: 0.8),
  children: [
    ShadCarouselContent(
      height: 180,
      gap: 12,
      children: [
        for (var i = 1; i <= 4; i++)
          ShadCarouselItem(
            child: ShadCard(
              content: ShadCardContent(child: Center(child: Text('Slide $i'))),
            ),
          ),
      ],
    ),
    const ShadCarouselPrevious(),
    const ShadCarouselNext(),
  ],
)
```

---

### 15. Chart

**File:** [chart.dart](lib/shadcn/components/chart.dart)

Zero-dependency `CustomPainter` chart suite (`ShadBarChart`, `ShadLineChart`, `ShadAreaChart`, `ShadPieChart`) scoped by `ShadChartContainer` series config (`lightColor`/`darkColor` resolution), interactive hover/tap tooltips, legends, stacked bar/area options, and RTL axis mirroring.

- **Widgets, Models & Enums:** `ShadChartContainer`, `ShadBarChart`, `ShadLineChart`, `ShadAreaChart`, `ShadPieChart`, `ShadChartTooltip`, `ShadChartTooltipContent`, `ShadChartLegend`, `ShadChartLegendContent`, `ShadChartSeriesConfig`, `ShadChartDataPoint`, `ShadPieChartSlice`, `ShadChartTooltipItem`, `ShadChartConfig`, `ShadChartTooltipIndicator`, `ShadChartLegendAlign`.

```dart
ShadChartContainer(
  height: 240,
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

### 16. Checkbox

**File:** [checkbox.dart](lib/shadcn/components/checkbox.dart)

Checkbox control supporting controlled (`checked`) and uncontrolled (`defaultChecked`) states, three-state cycling (`tristate: true` cycles `false -> true -> null`), forced `indeterminate: true` visual/semantic display, validation border/ring (`invalid`), and Enter/Space keyboard activation.

- **Widget:** `ShadCheckbox({bool? checked, bool defaultChecked = false, bool tristate = false, bool indeterminate = false, ValueChanged<bool?>? onChanged, bool disabled = false, bool invalid = false, double size = 16.0, BorderRadiusGeometry? borderRadius, Color? activeColor, Color? checkColor, FocusNode? focusNode, bool autofocus = false, String? semanticLabel})`.

```dart
Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [
    ShadCheckbox(
      defaultChecked: true,
      semanticLabel: 'Accept terms',
      onChanged: (value) {},
    ),
    const ShadLabel(text: 'Accept terms and conditions'),
  ],
)
```

---

### 17. Code Block

**File:** [code_block.dart](lib/shadcn/components/code_block.dart)

Syntax- and ANSI-highlighted code block with `shadHighlightCode` (supporting `dart`, `ts`/`js`, `python`, `json`, `yaml`, `bash`, `css`, `html`, `sql`, `markdown`, `diff`, `ansi`), copy-to-clipboard button with live confirmation, optional line numbers (`startLine`), `added`/`removed`/`highlighted` diff lines, wrapping (`wrap`), edge fades (`scrollFade`), selectable text region, and floating or header actions. Forces LTR for code content while mirroring header direction.

- **Widgets, Functions & Enums:** `ShadCodeBlock`, `ShadCodeBlockHeader`, `ShadCodeBlockTitle`, `ShadCodeBlockActions`, `ShadCodeBlockCopyButton`, `ShadCodeBlockContent`, `ShadCodeBlockLine`, `ShadCodeBlockFooter`, `shadHighlightCode`, `ShadCodeBlockSize`, `ShadCodeBlockVariant`, `ShadCodeBlockLineVariant`.

```dart
const snippet = '''void main() {
  print('Hello zero_ui');
}''';

ShadCodeBlock(
  header: const ShadCodeBlockHeader(
    title: ShadCodeBlockTitle(
      leading: ShadIcon(ShadIconData.code),
      text: 'main.dart',
    ),
    actions: ShadCodeBlockActions(
      children: [ShadCodeBlockCopyButton(value: snippet)],
    ),
  ),
  content: const ShadCodeBlockContent(
    code: snippet,
    language: 'dart',
    lineNumbers: true,
    maxHeight: 240,
  ),
)
```

---

### 18. Collapsible

**File:** [collapsible.dart](lib/shadcn/components/collapsible.dart)

Expandable panel with controlled (`open`) or uncontrolled (`defaultOpen`) disclosure, animated height reveal, optional offstage state retention (`maintainState`), custom `ShadCollapsibleTrigger(builder: ...)` or interactive child trigger, and `ShadCollapsibleScope` / `ShadCollapsible.of(context)` access.

- **Widgets:** `ShadCollapsible`, `ShadCollapsibleTrigger`, `ShadCollapsibleContent`, `ShadCollapsibleScope`.

```dart
ShadCollapsible(
  defaultOpen: false,
  spacing: 8,
  children: [
    ShadCollapsibleTrigger(
      builder: (context, isOpen, toggle) => ShadButton(
        variant: ShadButtonVariant.outline,
        trailing: ShadIcon(
          isOpen ? ShadIconData.chevronUp : ShadIconData.chevronDown,
          size: 14,
        ),
        onPressed: toggle,
        child: Text(isOpen ? 'Hide details' : 'Show details'),
      ),
    ),
    const ShadCollapsibleContent(
      maintainState: true,
      child: Text('Hidden expandable details stay mounted offstage.'),
    ),
  ],
)
```

---

### 19. Combobox

**File:** [combobox.dart](lib/shadcn/components/combobox.dart)

Searchable autocomplete single-select and multi-chip selector built on `ShadPortal`. Supports controlled/uncontrolled selection (`value` or `values`), controlled/uncontrolled query filtering (`filter`), popup or inline `ShadComboboxInput`, `ShadComboboxChips` + `ShadComboboxChip` (with Backspace last-chip removal), grouped items, empty fallback, keyboard navigation (`ArrowUp`/`ArrowDown`/`Enter`/`Escape`), and RTL alignment mirroring.

- **Widgets & Exports:** `ShadCombobox<T>`, `ShadComboboxInput`, `ShadComboboxTrigger`, `ShadComboboxValue<T>`, `ShadComboboxContent`, `ShadComboboxList<T>`, `ShadComboboxItem<T>`, `ShadComboboxGroup<T>`, `ShadComboboxCollection<T>`, `ShadComboboxLabel`, `ShadComboboxEmpty`, `ShadComboboxSeparator`, `ShadComboboxChips`, `ShadComboboxChip<T>`, `ShadComboboxChipsInput`, `ShadComboboxScope`, `ShadSide`, `ShadAlign`.

```dart
ShadCombobox<String>(
  items: const ['Flutter', 'Next.js', 'SvelteKit', 'Remix', 'Astro'],
  multiple: true,
  defaultValues: const ['Flutter'],
  clearable: true,
  onValuesChanged: (selected) {},
  trigger: const ShadComboboxChips(placeholder: 'Add frameworks...'),
  content: const ShadComboboxContent(
    child: ShadComboboxList<String>(),
  ),
)
```

---

### 20. Command

**File:** [command.dart](lib/shadcn/components/command.dart)

Fast filterable command palette (`ShadCommand`) and modal launcher (`ShadCommandDialog` / `showShadCommandDialog`) with built-in prefix/substring/fuzzy scoring (`shadDefaultCommandFilter`), auto-hiding empty groups and redundant separators, empty-state slot (`ShadCommandEmpty`), shortcut badges, and keyboard navigation (`ArrowUp`/`ArrowDown`, optional `loop`, `Home`/`End`, `Enter`).

- **Widgets, Functions & Typedefs:** `ShadCommand`, `ShadCommandDialog`, `showShadCommandDialog<T>`, `ShadCommandInput`, `ShadCommandList`, `ShadCommandEmpty`, `ShadCommandGroup`, `ShadCommandItem`, `ShadCommandSeparator`, `ShadCommandShortcut`, `ShadCommandFilter`, `shadDefaultCommandFilter`.

```dart
ShadCommand(
  width: 420,
  children: [
    const ShadCommandInput(placeholder: 'Type a command or search...'),
    ShadCommandList(
      children: [
        const ShadCommandEmpty(child: Text('No results found.')),
        ShadCommandGroup(
          heading: 'Suggestions',
          children: [
            ShadCommandItem(
              value: 'calendar',
              leading: const ShadIcon(ShadIconData.calendar, size: 15),
              shortcut: const ShadCommandShortcut(text: '⌘K'),
              onSelect: (v) {},
              child: const Text('Calendar'),
            ),
            ShadCommandItem(
              value: 'settings',
              leading: const ShadIcon(ShadIconData.slidersHorizontal, size: 15),
              onSelect: (v) {},
              child: const Text('Settings'),
            ),
          ],
        ),
      ],
    ),
  ],
)
```

---

### 21. Context Menu

**File:** [context_menu.dart](lib/shadcn/components/context_menu.dart)

Pointer-anchored context menu opened via right-click (`onSecondaryTapDown`) or touch long-press (`onLongPressStart`). Supports action items, `destructive` variant, `ShadContextMenuCheckboxItem`, `ShadContextMenuRadioGroup`/`ShadContextMenuRadioItem`, nested submenus (`ShadContextMenuSub`), shortcuts, Escape dismissal, outside-tap dismissal, and RTL-aware submenu arrow navigation.

- **Widgets & Enums:** `ShadContextMenu`, `ShadContextMenuTrigger`, `ShadContextMenuContent`, `ShadContextMenuGroup`, `ShadContextMenuLabel`, `ShadContextMenuItem`, `ShadContextMenuCheckboxItem`, `ShadContextMenuRadioGroup<T>`, `ShadContextMenuRadioItem<T>`, `ShadContextMenuSeparator`, `ShadContextMenuShortcut`, `ShadContextMenuSub`, `ShadContextMenuSubTrigger`, `ShadContextMenuSubContent`, `ShadContextMenuScope`, `ShadContextMenuItemVariant` (`defaultVariant`, `destructive`).

```dart
ShadContextMenu(
  trigger: ShadContextMenuTrigger(
    child: Container(
      width: 260,
      height: 120,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: ShadTheme.of(context).colors.border),
        borderRadius: ShadTheme.of(context).radii.borderRadiusMd,
      ),
      child: const Text('Right click or long press'),
    ),
  ),
  content: ShadContextMenuContent(
    children: [
      ShadContextMenuItem(
        shortcut: const ShadContextMenuShortcut(text: '⌘['),
        onSelect: () {},
        child: const Text('Back'),
      ),
      ShadContextMenuCheckboxItem(
        checked: true,
        onChanged: (v) {},
        child: const Text('Show Bookmarks'),
      ),
      const ShadContextMenuSeparator(),
      ShadContextMenuSub(
        trigger: const ShadContextMenuSubTrigger(child: Text('More Tools')),
        content: ShadContextMenuSubContent(
          children: [
            ShadContextMenuItem(onSelect: () {}, child: const Text('Save Page...')),
            ShadContextMenuItem(
              variant: ShadContextMenuItemVariant.destructive,
              onSelect: () {},
              child: const Text('Delete'),
            ),
          ],
        ),
      ),
    ],
  ),
)
```

---

### 22. Data Table

**File:** [data_table.dart](lib/shadcn/components/data_table.dart)

Complete data table suite with controlled/uncontrolled sorting (`ShadSortDirection`), search filtering, column visibility menu (`ShadDataTableViewOptions`), row selection (including per-page indeterminate select-all), custom `cellBuilder` / `headerBuilder` / `rowActionsBuilder`, and pagination (`ShadDataTablePagination`). Re-exports all base table primitives from [table.dart](lib/shadcn/components/table.dart).

- **Widgets, Models & Enums:** `ShadDataTable<T>`, `ShadDataColumn<T>`, `ShadDataTableSortState`, `ShadDataTableColumnHeader`, `ShadDataTableColumnOption`, `ShadDataTableViewOptions`, `ShadDataTablePagination`, `ShadSortDirection` (`ascending`, `descending`).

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

---

### 23. Date Picker

**File:** [date_picker.dart](lib/shadcn/components/date_picker.dart)

Four date-selection widgets combining `ShadPopover`, `ShadCalendar`, and `ShadInput`: single date (`ShadDatePicker`), multi-month date range (`ShadDateRangePicker`), combined date + HH:MM(:SS) time picker (`ShadDateTimePicker`), and natural-language / ISO editable input (`ShadDateInputPicker`) with `shadParseDate` (`"today"`, `"tomorrow"`, `"in 2 days"`, `"next monday"`, ISO, etc.).

- **Widgets & Helpers:** `ShadDatePicker`, `ShadDateRangePicker`, `ShadDateTimePicker`, `ShadDateInputPicker`, `shadFormatDate`, `shadFormatShortDate`, `shadFormatDateRange`, `shadParseDate`.

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: [
    ShadDatePicker(
      placeholder: 'Pick a date',
      clearable: true,
      onChanged: (date) {},
    ),
    ShadDateRangePicker(
      numberOfMonths: 2,
      onChanged: (range) {},
    ),
    ShadDateInputPicker(
      placeholder: 'Tomorrow or 2026-12-25',
      onChanged: (date) {},
    ),
  ],
)
```

---

### 24. Dialog

**File:** [dialog.dart](lib/shadcn/components/dialog.dart)

Modal dialog supporting both declarative `ShadDialog` (`OverlayPortal`) and imperative `showShadDialog<T>` (`showGeneralDialog`) returning a typed result. Supports scrollable middle body with sticky header/footer (`ShadDialogContent(scrollable: true)`), fade+scale animations, focus trapping, Escape/barrier dismissal, and RTL close button placement.

- **Widgets & Functions:** `ShadDialog`, `showShadDialog<T>`, `ShadDialogTrigger`, `ShadDialogContent`, `ShadDialogHeader`, `ShadDialogTitle`, `ShadDialogDescription`, `ShadDialogFooter`, `ShadDialogClose`, `ShadDialogScope`.

```dart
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
        child: Text('Make changes and save when finished.'),
      ),
    ),
    child: const ShadInput(initialValue: 'Pedro Duarte'),
    footer: ShadDialogFooter(
      children: [
        ShadDialogClose(
          result: true,
          child: ShadButton(onPressed: () {}, child: const Text('Save changes')),
        ),
      ],
    ),
  ),
)
```

---

### 25. Direction

**File:** [direction.dart](lib/shadcn/components/direction.dart)

Provides and reads LTR/RTL text direction across `zero_ui` and standard Flutter widgets, wrapping subtrees in both a shadcn inherited scope and Flutter's `Directionality`.

- **Widget & Helper:** `ShadDirectionProvider({TextDirection dir = TextDirection.ltr, required Widget child})`, `ShadDirection` (`maybeOf`, `of`, `isRtl`).

```dart
ShadDirectionProvider(
  dir: TextDirection.rtl,
  child: Builder(
    builder: (context) {
      final isRtl = ShadDirection.isRtl(context);
      return Text(isRtl ? 'مرحبا' : 'Hello');
    },
  ),
)
```

---

### 26. Drawer

**File:** [drawer.dart](lib/shadcn/components/drawer.dart)

Slide-in drawer from any viewport edge (`bottom`, `top`, `left`, `right`) with drag-to-dismiss gestures, vertical `snapPoints` (`(0, 1]` fractions or logical pixel heights), modal or non-modal (`modal: false`) behavior, optional drag handle (`ShadDrawerHandle`), and both declarative (`ShadDrawer`) and imperative (`showShadDrawer<T>`) APIs.

- **Widgets, Functions & Enums:** `ShadDrawer`, `showShadDrawer<T>`, `ShadDrawerTrigger`, `ShadDrawerContent`, `ShadDrawerHandle`, `ShadDrawerHeader`, `ShadDrawerTitle`, `ShadDrawerDescription`, `ShadDrawerFooter`, `ShadDrawerClose`, `ShadDrawerScope`, `ShadDrawerDirection` (`bottom`, `top`, `left`, `right`).

```dart
ShadDrawer(
  direction: ShadDrawerDirection.bottom,
  snapPoints: const [0.4, 0.85],
  trigger: const ShadDrawerTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Open Drawer')),
  ),
  content: ShadDrawerContent(
    header: const ShadDrawerHeader(
      title: ShadDrawerTitle(child: Text('Move Goal')),
      description: ShadDrawerDescription(child: Text('Set your daily activity target.')),
    ),
    footer: ShadDrawerFooter(
      children: [
        ShadDrawerClose(
          child: ShadButton(onPressed: () {}, child: const Text('Submit')),
        ),
      ],
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Text('Drag handle or snap between 40% and 85%.'),
    ),
  ),
)
```

---

### 27. Dropdown Menu

**File:** [dropdown_menu.dart](lib/shadcn/components/dropdown_menu.dart)

Anchored floating menu built on `ShadPortal`, supporting standard/destructive action items, leading/trailing icons, shortcut hints, checkable items (`ShadDropdownMenuCheckboxItem`), mutually exclusive radio items (`ShadDropdownMenuRadioGroup` + `ShadDropdownMenuRadioItem`), nested submenus (`ShadDropdownMenuSub`), keyboard Arrow/Home/End/Enter/Space/Escape navigation, and RTL mirroring.

- **Widgets & Enums:** `ShadDropdownMenu`, `ShadDropdownMenuTrigger`, `ShadDropdownMenuPortal`, `ShadDropdownMenuContent`, `ShadDropdownMenuGroup`, `ShadDropdownMenuLabel`, `ShadDropdownMenuItem`, `ShadDropdownMenuCheckboxItem`, `ShadDropdownMenuRadioGroup<T>`, `ShadDropdownMenuRadioItem<T>`, `ShadDropdownMenuSeparator`, `ShadDropdownMenuShortcut`, `ShadDropdownMenuSub`, `ShadDropdownMenuSubTrigger`, `ShadDropdownMenuSubContent`, `ShadDropdownMenuScope`, `ShadDropdownMenuItemVariant` (`defaultVariant`, `destructive`).

```dart
ShadDropdownMenu(
  trigger: const ShadDropdownMenuTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Menu')),
  ),
  content: ShadDropdownMenuContent(
    children: [
      const ShadDropdownMenuLabel(child: Text('Account')),
      const ShadDropdownMenuSeparator(),
      ShadDropdownMenuItem(
        shortcut: const ShadDropdownMenuShortcut(text: '⌘P'),
        onSelect: () {},
        child: const Text('Profile'),
      ),
      ShadDropdownMenuCheckboxItem(
        checked: true,
        onChanged: (checked) {},
        child: const Text('Activity Bar'),
      ),
      ShadDropdownMenuSub(
        trigger: const ShadDropdownMenuSubTrigger(child: Text('Invite')),
        content: ShadDropdownMenuSubContent(
          children: [
            ShadDropdownMenuItem(onSelect: () {}, child: const Text('Email')),
            ShadDropdownMenuItem(onSelect: () {}, child: const Text('Copy Link')),
          ],
        ),
      ),
    ],
  ),
)
```

---

### 28. Empty

**File:** [empty.dart](lib/shadcn/components/empty.dart)

Centered empty-state layout container supporting solid (`bordered: true`) or dashed (`dashed: true`) outlines, icon/avatar media headers (`ShadEmptyMediaVariant.icon` renders a 40×40 muted box), semantic titles, descriptions, and action rows/columns.

- **Widgets & Enum:** `ShadEmpty`, `ShadEmptyHeader`, `ShadEmptyMedia`, `ShadEmptyTitle`, `ShadEmptyDescription`, `ShadEmptyContent`, `ShadEmptyMediaVariant` (`defaultVariant`, `icon`).

```dart
ShadEmpty(
  dashed: true,
  children: [
    const ShadEmptyHeader(
      children: [
        ShadEmptyMedia(
          variant: ShadEmptyMediaVariant.icon,
          child: ShadIcon(ShadIconData.file),
        ),
        ShadEmptyTitle(text: 'No Projects Yet'),
        ShadEmptyDescription(
          text: 'Create your first workspace to invite collaborators.',
        ),
      ],
    ),
    ShadEmptyContent(
      direction: Axis.horizontal,
      children: [
        ShadButton(onPressed: () {}, child: const Text('Create Project')),
        ShadButton(
          variant: ShadButtonVariant.outline,
          onPressed: () {},
          child: const Text('Import'),
        ),
      ],
    ),
  ],
)
```

---

### 29. Field

**File:** [field.dart](lib/shadcn/components/field.dart)

Accessible form field composition system matching shadcn/ui `FieldSet` / `FieldGroup` / `Field`. Propagates `invalid`, `disabled`, and responsive width orientation (`vertical`, `horizontal`, or `responsive` container query at `responsiveBreakpoint = 448.0`) to child labels, titles, descriptions, separators, and deduplicated `ShadFieldError` bullet lists. Also supports **Choice Card** mode when `ShadFieldLabel` wraps a nested `ShadField`.

- **Widgets & Enums:** `ShadFieldSet`, `ShadFieldLegend`, `ShadFieldGroup`, `ShadField`, `ShadFieldContent`, `ShadFieldLabel`, `ShadFieldTitle`, `ShadFieldDescription`, `ShadFieldSeparator`, `ShadFieldError`, `ShadFieldScope`, `ShadFieldOrientation` (`vertical`, `horizontal`, `responsive`), `ShadFieldLegendVariant` (`legend`, `label`).

```dart
ShadFieldSet(
  children: [
    const ShadFieldLegend(text: 'Profile'),
    ShadFieldGroup(
      children: [
        ShadField(
          orientation: ShadFieldOrientation.responsive,
          children: [
            const ShadFieldContent(
              children: [
                ShadFieldLabel(text: 'Display Name', required: true),
                ShadFieldDescription(text: 'Shown publicly on comments.'),
              ],
            ),
            const ShadInput(placeholder: 'Ada Lovelace'),
          ],
        ),
        const ShadFieldSeparator(label: 'Notifications'),
        ShadField(
          invalid: true,
          children: const [
            ShadFieldLabel(text: 'Webhook URL'),
            ShadInput(invalid: true, placeholder: 'https://...'),
            ShadFieldError(errors: ['Must start with https://', 'Required field']),
          ],
        ),
      ],
    ),
  ],
)
```

---

### 30. Hover Card

**File:** [hover_card.dart](lib/shadcn/components/hover_card.dart)

Rich preview card anchored to a trigger via `ShadPortal`. Opens after `openDelay` (default `300ms`) on pointer hover, bridges across trigger and card (`closeDelay` default `200ms`), supports Escape and outside-tap dismissal, and mirrors RTL alignments cleanly.

- **Widgets & Exports:** `ShadHoverCard`, `ShadHoverCardTrigger`, `ShadHoverCardContent`, `ShadSide`, `ShadAlign`.

```dart
ShadHoverCard(
  side: ShadSide.bottom,
  align: ShadAlign.start,
  trigger: ShadHoverCardTrigger(
    child: ShadButton(
      variant: ShadButtonVariant.link,
      onPressed: () {},
      child: const Text('@zero_ui'),
    ),
  ),
  content: const ShadHoverCardContent(
    children: [
      Text('zero_ui'),
      Text('66 pure-Flutter shadcn/ui widgets built on flutter/widgets.dart.'),
    ],
  ),
)
```

---

### 31. Input

**File:** [input.dart](lib/shadcn/components/input.dart)

Single-line text field built directly on `EditableText` (zero Material dependency). Supports controlled (`controller`) or uncontrolled (`initialValue`) state, `leading` and `trailing` slots, `obscureText`, `inputFormatters`, `maxLength`, `invalid` ring/border, `borderless: true` for custom groups, RTL directional alignment, and unbounded width safety.

- **Widget:** `ShadInput({TextEditingController? controller, String? initialValue, String? placeholder, ValueChanged<String>? onChanged, ValueChanged<String>? onSubmitted, VoidCallback? onEditingComplete, VoidCallback? onTap, bool enabled = true, bool readOnly = false, bool invalid = false, bool obscureText = false, String obscuringCharacter = '•', TextInputType? keyboardType, TextInputAction? textInputAction, TextCapitalization textCapitalization = TextCapitalization.none, bool autocorrect = true, bool enableSuggestions = true, List<TextInputFormatter>? inputFormatters, int? maxLength, bool autofocus = false, FocusNode? focusNode, Widget? leading, Widget? trailing, double? height, double? width, EdgeInsetsGeometry? padding, BorderRadiusGeometry? borderRadius, bool borderless = false, TextAlign textAlign = TextAlign.start, TextDirection? textDirection, TextStyle? style, TextStyle? placeholderStyle, Color? backgroundColor, Color? borderColor, Color? cursorColor, Color? selectionColor, String? semanticLabel})`.

```dart
ShadInput(
  width: 280,
  placeholder: 'Search documentation...',
  leading: const ShadIcon(ShadIconData.search, size: 15),
  onSubmitted: (query) {},
)
```

---

### 32. Input Group

**File:** [input_group.dart](lib/shadcn/components/input_group.dart)

Unified bordered shell combining a `ShadInputGroupInput` or multi-line `ShadInputGroupTextarea` with inline (`inlineStart`, `inlineEnd`) and stacked (`blockStart`, `blockEnd`) addons, labels (`ShadInputGroupText`), and compact buttons (`ShadInputGroupButton`). Synchronizes focus and validation rings across the outer shell and focuses the embedded input when tapping addons.

- **Widgets & Enums:** `ShadInputGroup`, `ShadInputGroupAddon`, `ShadInputGroupButton`, `ShadInputGroupText`, `ShadInputGroupInput`, `ShadInputGroupTextarea`, `ShadInputGroupScope`, `ShadInputGroupAddonAlign` (`inlineStart`, `inlineEnd`, `blockStart`, `blockEnd`), `ShadInputGroupButtonSize` (`xs`, `sm`, `iconXs`, `iconSm`).

```dart
ShadInputGroup(
  width: 340,
  children: [
    const ShadInputGroupAddon(
      align: ShadInputGroupAddonAlign.inlineStart,
      child: ShadInputGroupText(text: 'https://'),
    ),
    const ShadInputGroupInput(placeholder: 'example.com'),
    ShadInputGroupAddon(
      align: ShadInputGroupAddonAlign.inlineEnd,
      child: ShadInputGroupButton(
        onPressed: () {},
        child: const Text('Copy'),
      ),
    ),
  ],
)
```

---

### 33. Input OTP

**File:** [input_otp.dart](lib/shadcn/components/input_otp.dart)

One-time password input backed by a hidden `EditableText` driving visual character slots (`ShadInputOTPSlot`), merged-corner groups (`ShadInputOTPGroup`), and separators (`ShadInputOTPSeparator`). Supports controlled (`value`) or uncontrolled (`defaultValue`), regex filtering (`shadOtpOnlyDigits`, `shadOtpOnlyDigitsAndChars`), `obscureText`, blinking active caret, and `onComplete` callback. Defaults to LTR digit entry even in RTL pages.

- **Widgets & Patterns:** `ShadInputOTP`, `ShadInputOTPGroup`, `ShadInputOTPSlot`, `ShadInputOTPSeparator`, `shadOtpOnlyDigits`, `shadOtpOnlyDigitsAndChars`.

```dart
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
)
```

---

### 34. Item

**File:** [item.dart](lib/shadcn/components/item.dart)

Flexible row/list item primitive with media (`icon`, `image`, `defaultVariant`), expanding title/description content, trailing actions, optional top/bottom `ShadItemHeader`/`ShadItemFooter`, separators (`ShadItemSeparator`), and group stacks (`ShadItemGroup`). Becomes focusable/clickable with Enter/Space activation when `onTap` or `onLongPress` is supplied.

- **Widgets & Enums:** `ShadItemGroup`, `ShadItemSeparator`, `ShadItem`, `ShadItemMedia`, `ShadItemContent`, `ShadItemTitle`, `ShadItemDescription`, `ShadItemActions`, `ShadItemHeader`, `ShadItemFooter`, `ShadItemVariant` (`defaultVariant`, `outline`, `muted`), `ShadItemSize` (`defaultSize`, `sm`, `xs`), `ShadItemMediaVariant` (`defaultVariant`, `icon`, `image`).

```dart
ShadItemGroup(
  children: [
    ShadItem(
      variant: ShadItemVariant.outline,
      onTap: () {},
      children: [
        const ShadItemMedia(
          variant: ShadItemMediaVariant.icon,
          child: ShadIcon(ShadIconData.file),
        ),
        const ShadItemContent(
          children: [
            ShadItemTitle(text: 'Release Notes'),
            ShadItemDescription(text: 'Updated yesterday at 4:15 PM'),
          ],
        ),
        ShadItemActions(
          children: [
            ShadButton(
              size: ShadButtonSize.sm,
              variant: ShadButtonVariant.outline,
              onPressed: () {},
              child: const Text('Open'),
            ),
          ],
        ),
      ],
    ),
  ],
)
```

---

### 35. Kbd

**File:** [kbd.dart](lib/shadcn/components/kbd.dart)

Displays keyboard shortcut keycaps (`ShadKbd`) and grouped key combinations (`ShadKbdGroup`) with optional separator widgets.

- **Widgets:** `ShadKbd({String? text, Widget? child, Color? backgroundColor, Color? foregroundColor, Color? borderColor, bool bordered = false, BorderRadiusGeometry? borderRadius, EdgeInsetsGeometry padding, double minWidth = 20.0, double minHeight = 20.0, TextStyle? style, String? semanticLabel})`, `ShadKbdGroup({required List<Widget> children, double gap = 4.0, Widget? separator, CrossAxisAlignment crossAxisAlignment = CrossAxisAlignment.center, MainAxisSize mainAxisSize = MainAxisSize.min, TextDirection? textDirection})`.

```dart
const ShadKbdGroup(
  separator: Text('+'),
  children: [
    ShadKbd(text: 'Ctrl', bordered: true),
    ShadKbd(text: 'B', bordered: true),
  ],
)
```

---

### 36. Label

**File:** [label.dart](lib/shadcn/components/label.dart)

Accessible form label with optional destructive `*` indicator (`required: true`), dimmed disabled appearance (`disabled: true`), and optional `onTap` handler (e.g., to focus or toggle an associated control).

- **Widget:** `ShadLabel({Widget? child, String? text, bool disabled = false, bool required = false, VoidCallback? onTap, TextStyle? style, TextAlign? textAlign, int? maxLines, TextOverflow? overflow, EdgeInsetsGeometry? padding, String? semanticLabel})`.

```dart
ShadLabel(
  text: 'Email Address',
  required: true,
  onTap: () => emailFocusNode.requestFocus(),
)
```

---

### 37. Marker

**File:** [marker.dart](lib/shadcn/components/marker.dart)

Inline status marker, bottom-bordered row, or horizontal labeled separator (`defaultVariant`, `border`, `separator`) with optional animated `shimmer`, live-region accessibility (`status` / `ShadMarkerRole`), and interactive tap/link support.

- **Widgets, Functions & Enums:** `ShadMarker`, `ShadMarkerIcon`, `ShadMarkerContent`, `ShadMarkerStyle`, `shadMarkerStyle`, `ShadMarkerVariant` (`defaultVariant`, `border`, `separator`), `ShadMarkerRole` (`none`, `status`, `alert`, `separator`).

```dart
const ShadMarker(
  variant: ShadMarkerVariant.separator,
  shimmer: true,
  status: true,
  icon: ShadMarkerIcon(child: ShadSpinner(size: 14)),
  content: ShadMarkerContent(text: 'Searching workspace...'),
)
```

---

### 38. Menubar

**File:** [menubar.dart](lib/shadcn/components/menubar.dart)

Desktop application horizontal menubar (`height = 36.0`) with top-level menu triggers that switch seamlessly on pointer hover once opened, supporting items, `destructive` variant, checkboxes, radio groups, nested submenus, shortcut labels, `loop` Left/Right menu cycling, Up/Down/Home/End keyboard traversal, Escape dismissal, and RTL mirroring.

- **Widgets & Enums:** `ShadMenubar`, `ShadMenubarMenu`, `ShadMenubarTrigger`, `ShadMenubarContent`, `ShadMenubarGroup`, `ShadMenubarLabel`, `ShadMenubarItem`, `ShadMenubarCheckboxItem`, `ShadMenubarRadioGroup<T>`, `ShadMenubarRadioItem<T>`, `ShadMenubarSeparator`, `ShadMenubarShortcut`, `ShadMenubarSub`, `ShadMenubarSubTrigger`, `ShadMenubarSubContent`, `ShadMenubarScope`, `ShadMenubarItemVariant`.

```dart
ShadMenubar(
  children: [
    ShadMenubarMenu(
      trigger: const ShadMenubarTrigger(child: Text('File')),
      content: ShadMenubarContent(
        children: [
          ShadMenubarItem(
            shortcut: const ShadMenubarShortcut(text: '⌘N'),
            onSelect: () {},
            child: const Text('New Tab'),
          ),
          const ShadMenubarSeparator(),
          ShadMenubarItem(onSelect: () {}, child: const Text('Print')),
        ],
      ),
    ),
    ShadMenubarMenu(
      trigger: const ShadMenubarTrigger(child: Text('View')),
      content: ShadMenubarContent(
        children: [
          ShadMenubarCheckboxItem(
            defaultChecked: true,
            onChanged: (v) {},
            child: const Text('Show Sidebar'),
          ),
        ],
      ),
    ),
  ],
)
```

---

### 39. Message

**File:** [message.dart](lib/shadcn/components/message.dart)

Chat message row layout that positions an optional `ShadMessageAvatar` next to `ShadMessageContent` (`header`, body/bubble, and `footer`). Measures `ShadMessageFooter` height post-frame so the avatar stays cleanly aligned to the bottom of the message bubble above the footer metadata, while pinning `ShadMessageHeader` to inline-start regardless of bubble alignment.

- **Widgets & Enum:** `ShadMessage`, `ShadMessageAvatar`, `ShadMessageContent`, `ShadMessageHeader`, `ShadMessageFooter`, `ShadMessageGroup`, `ShadMessageAlign` (`start`, `end`).

```dart
const ShadMessageGroup(
  children: [
    ShadMessage(
      align: ShadMessageAlign.start,
      avatar: ShadMessageAvatar(
        child: ShadAvatar(fallback: ShadAvatarFallback(child: Text('AI'))),
      ),
      content: ShadMessageContent(
        header: ShadMessageHeader(text: 'Assistant'),
        footer: ShadMessageFooter(text: 'Just now'),
        children: [
          ShadBubble(
            variant: ShadBubbleVariant.secondary,
            content: ShadBubbleContent(text: 'How can I help today?'),
          ),
        ],
      ),
    ),
  ],
)
```

---

### 40. Message Scroller

**File:** [message_scroller.dart](lib/shadcn/components/message_scroller.dart)

Purpose-built scrollable chat transcript suite with `ShadMessageScrollerController`. Handles bottom/top/last-anchor initial positioning (`ShadMessageScrollerPosition`), streaming `autoScroll` pause/resume on user scroll, history prepend scroll-offset preservation (`preserveScrollOnPrepend`), turn-anchoring with dynamic trailing spacer (`anchorTurn` + `ShadMessageScrollerItem(scrollAnchor: true)`), edge fades, keyboard scrolling, and auto-hiding scroll buttons.

- **Widgets, Controller & Enums:** `ShadMessageScroller`, `ShadMessageScrollerProvider`, `ShadMessageScrollerViewport`, `ShadMessageScrollerContent`, `ShadMessageScrollerItem`, `ShadMessageScrollerButton`, `ShadMessageScrollerController`, `ShadMessageScrollerPosition` (`start`, `end`, `lastAnchor`), `ShadMessageScrollerAlign` (`start`, `center`, `end`, `nearest`), `ShadMessageScrollerButtonDirection` (`start`, `end`).

```dart
final scrollerController = ShadMessageScrollerController(autoScroll: true);

SizedBox(
  height: 320,
  child: ShadMessageScroller(
    controller: scrollerController,
    children: [
      ShadMessageScrollerViewport(
        scrollFade: true,
        child: ShadMessageScrollerContent(
          children: const [
            ShadMessageScrollerItem(
              messageId: 'm1',
              child: Text('User prompt'),
            ),
            ShadMessageScrollerItem(
              messageId: 'm2',
              scrollAnchor: true,
              child: Text('Assistant response'),
            ),
          ],
        ),
      ),
      const ShadMessageScrollerButton(
        direction: ShadMessageScrollerButtonDirection.end,
      ),
    ],
  ),
)
```

---

### 41. Native Select

**File:** [native_select.dart](lib/shadcn/components/native_select.dart)

Lightweight single-select dropdown styled like a native form `<select>` control (`sm` 32px or `defaultSize` 36px height). Supports flat options (`ShadNativeSelectOption<T>`) and labeled option groups (`ShadNativeSelectOptGroup<T>`), disabled options/control, invalid border/ring, and Arrow/Home/End/Enter/Space/Escape keyboard navigation.

- **Widgets, Entries & Enum:** `ShadNativeSelect<T>`, `ShadNativeSelectEntry<T>`, `ShadNativeSelectOption<T>`, `ShadNativeSelectOptGroup<T>`, `ShadNativeSelectSize` (`sm`, `defaultSize`).

```dart
ShadNativeSelect<String>(
  placeholder: 'Select status...',
  width: 220,
  onChanged: (value) {},
  options: const [
    ShadNativeSelectOptGroup(
      label: 'Workflow',
      options: [
        ShadNativeSelectOption(value: 'todo', label: 'Todo'),
        ShadNativeSelectOption(value: 'doing', label: 'In Progress'),
        ShadNativeSelectOption(value: 'done', label: 'Done'),
      ],
    ),
  ],
)
```

---

### 42. Navigation Menu

**File:** [navigation_menu.dart](lib/shadcn/components/navigation_menu.dart)

Site header navigation bar with hover/tap dropdown panels, either sharing a unified anchored viewport (`viewport: true`) or rendering per-item portals (`viewport: false`). Includes `shadNavigationMenuTriggerStyle` token helper, active indicators (`ShadNavigationMenuIndicator`), configurable hover/close delays, Escape dismissal, and RTL-aware ArrowLeft/ArrowRight navigation.

- **Widgets & Functions:** `ShadNavigationMenu`, `ShadNavigationMenuList`, `ShadNavigationMenuItem`, `ShadNavigationMenuTrigger`, `ShadNavigationMenuContent`, `ShadNavigationMenuLink`, `ShadNavigationMenuIndicator`, `ShadNavigationMenuTriggerStyle`, `shadNavigationMenuTriggerStyle`.

```dart
ShadNavigationMenu(
  children: [
    ShadNavigationMenuList(
      children: [
        ShadNavigationMenuItem(
          value: 'docs',
          trigger: const ShadNavigationMenuTrigger(child: Text('Components')),
          content: ShadNavigationMenuContent(
            width: 320,
            children: [
              ShadNavigationMenuLink(
                onTap: () {},
                child: const Text('Button & Forms'),
              ),
              ShadNavigationMenuLink(
                onTap: () {},
                child: const Text('Dialogs & Overlays'),
              ),
            ],
          ),
        ),
        ShadNavigationMenuLink(
          active: true,
          onTap: () {},
          child: const Text('Documentation'),
        ),
      ],
    ),
  ],
)
```

---

### 43. Pagination

**File:** [pagination.dart](lib/shadcn/components/pagination.dart)

Horizontal page navigation landmark with active-page `outline` vs `ghost` link buttons, RTL-mirrored `Previous`/`Next` buttons (`iconOnly`; by default labels hide below the `sm` breakpoint), horizontal scrolling instead of overflow on narrow screens,, and page ellipsis marker (`ShadPaginationEllipsis`). Supports Enter/Space keyboard activation.

- **Widgets:** `ShadPagination`, `ShadPaginationContent`, `ShadPaginationItem`, `ShadPaginationLink`, `ShadPaginationPrevious`, `ShadPaginationNext`, `ShadPaginationEllipsis`.

```dart
ShadPagination(
  children: [
    ShadPaginationContent(
      children: [
        ShadPaginationItem(child: ShadPaginationPrevious(onTap: () {})),
        ShadPaginationItem(
          child: ShadPaginationLink(onTap: () {}, child: const Text('1')),
        ),
        ShadPaginationItem(
          child: ShadPaginationLink(
            isActive: true,
            onTap: () {},
            child: const Text('2'),
          ),
        ),
        const ShadPaginationItem(child: ShadPaginationEllipsis()),
        ShadPaginationItem(child: ShadPaginationNext(onTap: () {})),
      ],
    ),
  ],
)
```

---

### 44. Popover

**File:** [popover.dart](lib/shadcn/components/popover.dart)

Anchored floating overlay card (`maxWidth: 288.0` default) triggered by tap/click, with controlled (`open`) or uncontrolled (`defaultOpen`) state, `ShadPopoverHeader`/`Title`/`Description` helpers, programmatic `ShadPopoverScope`, Escape/outside-tap dismissal, and RTL alignment mirroring.

- **Widgets & Exports:** `ShadPopover`, `ShadPopoverTrigger`, `ShadPopoverContent`, `ShadPopoverHeader`, `ShadPopoverTitle`, `ShadPopoverDescription`, `ShadPopoverScope`, `ShadSide`, `ShadAlign`.

```dart
ShadPopover(
  side: ShadSide.bottom,
  align: ShadAlign.start,
  trigger: const ShadPopoverTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Dimensions')),
  ),
  content: const ShadPopoverContent(
    children: [
      ShadPopoverHeader(
        title: ShadPopoverTitle(child: Text('Dimensions')),
        description: ShadPopoverDescription(child: Text('Set the layer size.')),
      ),
      ShadInput(initialValue: '100%'),
    ],
  ),
)
```

---

### 45. Progress

**File:** [progress.dart](lib/shadcn/components/progress.dart)

Determinate or indeterminate horizontal progress bar with optional `ShadProgressLabel` and tabular-figure formatted `ShadProgressValue` header. Animates smoothly between `value / max` widths (or sweeps a 35% indicator when `indeterminate: true` / `value == null`) and mirrors in RTL.

- **Widgets:** `ShadProgress({double? value, double max = 100.0, bool indeterminate = false, double height = 8.0, Color? backgroundColor, Color? indicatorColor, BorderRadiusGeometry? borderRadius, Widget? label, Widget? valueLabel, Widget? child, List<Widget>? children, double gap = 6.0, Duration? duration, Curve curve = Curves.easeInOut, String? semanticLabel, String? semanticValue})`, `ShadProgressLabel`, `ShadProgressValue`.

```dart
const ShadProgress(
  value: 68,
  max: 100,
  label: ShadProgressLabel(text: 'Uploading build'),
  valueLabel: ShadProgressValue(),
)
```

---

### 46. Questionnaire

**File:** [questionnaire.dart](lib/shadcn/components/questionnaire.dart)

Multi-step interactive form wizard supporting single/multiple choice (`ShadQuestionnaireChoice`), freeform text input (`ShadQuestionnaireInput`), conditional step visibility (`when`), per-item/global validators (`validate` / `validators`), live error banners (`ShadQuestionnaireError`), progress indicator (`ShadQuestionnaireProgress`), explicit skip (`ShadQuestionnaireSkip`), `ShadQuestionnaireController`, and keyboard shortcuts (`1`–`9` or `A`–`Z`, `Enter`, `Escape`).

- **Widgets, Controller & Enums:** `ShadQuestionnaire`, `ShadQuestionnaireController`, `ShadQuestionnaireScope`, `ShadQuestionnaireProgress`, `ShadQuestionnaireProgressState`, `ShadQuestionnaireItem`, `ShadQuestionnaireTitle`, `ShadQuestionnaireDescription`, `ShadQuestionnaireChoices`, `ShadQuestionnaireChoice`, `ShadQuestionnaireInput`, `ShadQuestionnaireError`, `ShadQuestionnaireActions`, `ShadQuestionnairePrevious`, `ShadQuestionnaireNext`, `ShadQuestionnaireSkip`, `ShadQuestionnaireSubmit`, `ShadQuestionnaireItemStatus` (`unanswered`, `answered`, `skipped`), `ShadQuestionnaireShortcutMode` (`none`, `numbers`, `letters`).

```dart
ShadQuestionnaire(
  onSubmit: (answers) {},
  children: const [
    ShadQuestionnaireProgress(),
    ShadQuestionnaireItem(
      id: 'role',
      required: true,
      children: [
        ShadQuestionnaireTitle(text: 'Primary Role'),
        ShadQuestionnaireChoices(
          children: [
            ShadQuestionnaireChoice(value: 'dev', label: 'Engineer', shortcut: '1'),
            ShadQuestionnaireChoice(value: 'design', label: 'Designer', shortcut: '2'),
          ],
        ),
        ShadQuestionnaireError(),
      ],
    ),
    ShadQuestionnaireItem(
      id: 'notes',
      children: [
        ShadQuestionnaireTitle(text: 'Additional Notes'),
        ShadQuestionnaireInput(placeholder: 'Optional feedback...'),
      ],
    ),
    ShadQuestionnaireActions(
      children: [
        ShadQuestionnairePrevious(),
        ShadQuestionnaireSkip(),
        ShadQuestionnaireNext(),
        ShadQuestionnaireSubmit(),
      ],
    ),
  ],
)
```

---

### 47. Radio Group

**File:** [radio_group.dart](lib/shadcn/components/radio_group.dart)

Mutually exclusive radio options (`ShadRadioGroup<T>` + `ShadRadioGroupItem<T>`) supporting controlled (`value`) and uncontrolled (`defaultValue`) modes, vertical or horizontal `orientation`, group-wide `disabled`/`invalid` states, RTL-aware Arrow-key traversal + selection, Space/Enter activation, and `Semantics(inMutuallyExclusiveGroup: true)`.

- **Widgets:** `ShadRadioGroup<T>`, `ShadRadioGroupItem<T>`.

```dart
ShadRadioGroup<String>(
  defaultValue: 'comfortable',
  onChanged: (val) {},
  children: const [
    ShadRadioGroupItem<String>(value: 'default', label: 'Default'),
    ShadRadioGroupItem<String>(value: 'comfortable', label: 'Comfortable'),
    ShadRadioGroupItem<String>(value: 'compact', label: 'Compact'),
  ],
)
```

---

### 48. Resizable

**File:** [resizable.dart](lib/shadcn/components/resizable.dart)

Split-pane layout container (`horizontal` or `vertical`, nestable) with draggable `ShadResizableHandle` dividers (optional grip icon via `withHandle: true`), collapsible panels (`collapsible`, `collapsedSize`, `minSize`, `maxSize`), programmatic `ShadResizableController` (`setSizes`, `collapsePanel`, `expandPanel`, `reset`), RTL-aware horizontal resizing, and accessible keyboard stepping (Arrow keys + `2x` Shift + Home/End + Enter/Space collapse toggle).

- **Widgets, Controller & Enum:** `ShadResizablePanelGroup`, `ShadResizablePanel`, `ShadResizableHandle`, `ShadResizableController`, `ShadResizableDirection` (`horizontal`, `vertical`).

```dart
final resizableController = ShadResizableController();

SizedBox(
  height: 220,
  child: ShadResizablePanelGroup(
    controller: resizableController,
    direction: ShadResizableDirection.horizontal,
    children: const [
      ShadResizablePanel(
        defaultSize: 30,
        minSize: 15,
        collapsible: true,
        child: Center(child: Text('Sidebar')),
      ),
      ShadResizableHandle(withHandle: true),
      ShadResizablePanel(
        defaultSize: 70,
        child: Center(child: Text('Main Workspace')),
      ),
    ],
  ),
)
```

---

### 49. Scroll Area

**File:** [scroll_area.dart](lib/shadcn/components/scroll_area.dart)

Styled single-axis scroll container (`ShadScrollArea`) paired with custom `RawScrollbar` (`ShadScrollBar`) supporting vertical or horizontal scrolling, optional `fade: true` edge fade via `ShadScrollFade`, optional `bordered: true` frame, and automatic RTL scrollbar placement.

- **Widgets & Enum:** `ShadScrollArea`, `ShadScrollBar`, `ShadScrollBarOrientation` (`vertical`, `horizontal`).

```dart
ShadScrollArea(
  height: 180,
  width: 260,
  bordered: true,
  fade: true,
  thumbVisibility: true,
  padding: const EdgeInsets.all(12),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 8,
    children: [for (var i = 1; i <= 20; i++) Text('Row item #$i')],
  ),
)
```

---

### 50. Select

**File:** [select.dart](lib/shadcn/components/select.dart)

Anchored dropdown select (`ShadSelect<T>`) built on `ShadPortal` with controlled/uncontrolled selection and open state, trigger size presets (`sm`, `defaultSize`), custom `ShadSelectValue<T>` builders, grouped/labeled items (`ShadSelectGroup`, `ShadSelectLabel`, `ShadSelectItem<T>`, `ShadSelectSeparator`), keyboard navigation (`ArrowUp`/`ArrowDown`/`Home`/`End`/`Enter`/`Space`/`Escape`), and RTL alignment mirroring.

- **Widgets, Enum & Exports:** `ShadSelect<T>`, `ShadSelectTrigger`, `ShadSelectValue<T>`, `ShadSelectContent`, `ShadSelectGroup`, `ShadSelectLabel`, `ShadSelectItem<T>`, `ShadSelectSeparator`, `ShadSelectScope`, `ShadSelectSize` (`sm`, `defaultSize`), `ShadSide`, `ShadAlign`.

```dart
ShadSelect<String>(
  defaultValue: 'banana',
  onChanged: (fruit) {},
  trigger: const ShadSelectTrigger(
    width: 200,
    child: ShadSelectValue<String>(placeholder: 'Select a fruit'),
  ),
  content: const ShadSelectContent(
    children: [
      ShadSelectGroup(
        children: [
          ShadSelectLabel(text: 'Fruits'),
          ShadSelectItem<String>(value: 'apple', label: 'Apple'),
          ShadSelectItem<String>(value: 'banana', label: 'Banana'),
          ShadSelectSeparator(),
          ShadSelectItem<String>(value: 'orange', label: 'Orange'),
        ],
      ),
    ],
  ),
)
```

---

### 51. Separator

**File:** [separator.dart](lib/shadcn/components/separator.dart)

Horizontal or vertical 1px hairline divider safe in both bounded (`Row`/`Column`/`Stack`) and intrinsic/unbounded layouts (`0.0` intrinsic primary-axis length). Excluded from semantics when `decorative: true` (default) or announced as `'Separator'` when `decorative: false`.

- **Widget & Enum:** `ShadSeparator` (including `ShadSeparator.horizontal` and `ShadSeparator.vertical`), `ShadSeparatorOrientation` (`horizontal`, `vertical`).

```dart
const Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: [
    Text('Above separator'),
    ShadSeparator.horizontal(),
    Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        Text('Docs'),
        ShadSeparator.vertical(length: 16),
        Text('API'),
      ],
    ),
  ],
)
```

---

### 52. Sheet

**File:** [sheet.dart](lib/shadcn/components/sheet.dart)

Edge-anchored slide-over modal panel (`top`, `right`, `bottom`, `left`) supporting declarative (`ShadSheet`) and imperative (`showShadSheet<T>`) flows. Includes close button (`showCloseButton: true`, positioned via `PositionedDirectional`), `ShadSheetHeader`/`Title`/`Description`/`Footer`/`Close`, Escape & backdrop dismissal, and RTL inner text direction.

- **Widgets, Functions & Enum:** `ShadSheet`, `showShadSheet<T>`, `ShadSheetTrigger`, `ShadSheetContent`, `ShadSheetHeader`, `ShadSheetTitle`, `ShadSheetDescription`, `ShadSheetFooter`, `ShadSheetClose`, `ShadSheetScope`, `ShadSheetSide` (`top`, `right`, `bottom`, `left`).

```dart
ShadSheet(
  side: ShadSheetSide.right,
  trigger: const ShadSheetTrigger(
    child: ShadButton(variant: ShadButtonVariant.outline, child: Text('Open Sheet')),
  ),
  content: ShadSheetContent(
    header: const ShadSheetHeader(
      title: ShadSheetTitle(child: Text('Workspace Settings')),
      description: ShadSheetDescription(child: Text('Update preferences.')),
    ),
    footer: ShadSheetFooter(
      children: [
        ShadSheetClose(
          child: ShadButton(onPressed: () {}, child: const Text('Done')),
        ),
      ],
    ),
    child: const Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Text('Settings form fields go here.'),
    ),
  ),
)
```

---

### 53. Sidebar

**File:** [sidebar.dart](lib/shadcn/components/sidebar.dart)

Complete responsive application shell (`ShadSidebarProvider`) with desktop collapsible modes (`offcanvas`, `icon`, `none`), visual variants (`sidebar`, `floating`, `inset` with `ShadSidebarInset`), automatic mobile `ShadSheet` drawer below `mobileBreakpoint` (`768.0`), `Ctrl+B` / `Cmd+B` keyboard toggle, drag/click `ShadSidebarRail`, hover-revealed `ShadSidebarMenuAction`, badges, collapsible tooltips in `icon` mode, nested `ShadSidebarMenuSub`, skeleton loaders, and RTL mirroring.

- **Widgets, Constants & Enums:** `ShadSidebarProvider`, `ShadSidebar`, `ShadSidebarInset`, `ShadSidebarTrigger`, `ShadSidebarRail`, `ShadSidebarHeader`, `ShadSidebarFooter`, `ShadSidebarSeparator`, `ShadSidebarContent`, `ShadSidebarGroup`, `ShadSidebarGroupLabel`, `ShadSidebarGroupAction`, `ShadSidebarGroupContent`, `ShadSidebarMenu`, `ShadSidebarMenuItem`, `ShadSidebarMenuButton`, `ShadSidebarMenuAction`, `ShadSidebarMenuBadge`, `ShadSidebarMenuSkeleton`, `ShadSidebarMenuSub`, `ShadSidebarMenuSubItem`, `ShadSidebarMenuSubButton`, `ShadSidebarScope`, `shadSidebarWidth`, `shadSidebarWidthMobile`, `shadSidebarWidthIcon`, `shadSidebarMobileBreakpoint`, `ShadSidebarSide`, `ShadSidebarVariant`, `ShadSidebarCollapsible`, `ShadSidebarState`, `ShadSidebarMenuButtonVariant`, `ShadSidebarMenuButtonSize`, `ShadSidebarMenuSubButtonSize`.

```dart
ShadSidebarProvider(
  defaultOpen: true,
  children: [
    ShadSidebar(
      collapsible: ShadSidebarCollapsible.icon,
      header: const ShadSidebarHeader(child: Text('Acme App')),
      content: ShadSidebarContent(
        children: [
          ShadSidebarGroup(
            children: [
              const ShadSidebarGroupLabel(text: 'Platform'),
              ShadSidebarMenu(
                children: [
                  ShadSidebarMenuItem(
                    children: [
                      ShadSidebarMenuButton(
                        isActive: true,
                        tooltip: 'Dashboard',
                        leading: const ShadIcon(ShadIconData.terminal),
                        onPressed: () {},
                        child: const Text('Dashboard'),
                      ),
                      const ShadSidebarMenuBadge(text: '3'),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
      rail: const ShadSidebarRail(),
    ),
    const ShadSidebarInset(
      padding: EdgeInsets.all(16),
      children: [
        Row(children: [ShadSidebarTrigger(), SizedBox(width: 8), Text('Content')]),
      ],
    ),
  ],
)
```

---

### 54. Skeleton

**File:** [skeleton.dart](lib/shadcn/components/skeleton.dart)

Pulsing placeholder shape (`BoxShape.rectangle` or `BoxShape.circle`) that breathes between `1.0` and `minOpacity` (`0.5` default) over `1000ms` when `animate: true`, automatically disabling animation under reduced-motion system settings.

- **Widget:** `ShadSkeleton({double? width, double? height, BorderRadiusGeometry? borderRadius, BoxShape shape = BoxShape.rectangle, Color? color, bool animate = true, Duration duration = const Duration(milliseconds: 1000), double minOpacity = 0.5, Widget? child, String? semanticLabel})`.

```dart
const Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 12,
  children: [
    ShadSkeleton(width: 40, height: 40, shape: BoxShape.circle),
    Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ShadSkeleton(width: 180, height: 14),
        ShadSkeleton(width: 120, height: 14),
      ],
    ),
  ],
)
```

---

### 55. Slider

**File:** [slider.dart](lib/shadcn/components/slider.dart)

Single-thumb, range (2-thumb), or multi-thumb (`values`/`defaultValues` list) slider along `horizontal` or `vertical` axis. Supports `step` snapping (or continuous `step: 0`), drag and track-tap gestures, `onChangeEnd` commit callback, RTL horizontal mirroring, and per-thumb keyboard control (`Arrow` keys, `PageUp`/`PageDown`, `Home`/`End`).

- **Widget & Enum:** `ShadSlider({List<double>? values, List<double>? defaultValues, double min = 0.0, double max = 100.0, double step = 1.0, ShadSliderOrientation orientation = ShadSliderOrientation.horizontal, bool disabled = false, ValueChanged<List<double>>? onChanged, ValueChanged<List<double>>? onChangeEnd, FocusNode? focusNode, String? semanticLabel, Color? activeColor, Color? trackColor, Color? thumbColor, double thumbSize = 16.0, double trackThickness = 6.0})`, `ShadSliderOrientation` (`horizontal`, `vertical`).

```dart
ShadSlider(
  defaultValues: const [25, 75],
  min: 0,
  max: 100,
  step: 5,
  semanticLabel: 'Price range',
  onChanged: (values) {},
)
```

---

### 56. Spinner

**File:** [spinner.dart](lib/shadcn/components/spinner.dart)

Continuously rotating loading arc (or custom rotating `child`) defaulting to `size = 16.0`, `strokeWidth = 2.0`, inheriting text color cleanly, honoring `MediaQuery.maybeDisableAnimationsOf`, and exposing `Semantics(label: semanticLabel, liveRegion: true)`.

- **Widget:** `ShadSpinner({double size = 16.0, Color? color, double strokeWidth = 2.0, String? semanticLabel = 'Loading', Duration duration = const Duration(milliseconds: 1000), bool animate = true, Widget? child})`.

```dart
const Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [
    ShadSpinner(size: 16),
    Text('Syncing changes...'),
  ],
)
```

---

### 57. Switch

**File:** [switch.dart](lib/shadcn/components/switch.dart)

Two-state toggle switch (`sm` and `defaultSize`) built on `ShadInteractive`, supporting controlled (`checked`) and uncontrolled (`defaultChecked`) states, `disabled` and `invalid` styling, Space/Enter activation, `Semantics(toggled: ...)`, and RTL directional thumb animation.

- **Widget & Enum:** `ShadSwitch({bool? checked, bool defaultChecked = false, ValueChanged<bool>? onChanged, bool disabled = false, bool invalid = false, ShadSwitchSize size = ShadSwitchSize.defaultSize, FocusNode? focusNode, bool autofocus = false, Color? activeColor, Color? inactiveColor, Color? thumbColor, String? semanticLabel})`, `ShadSwitchSize` (`sm`, `defaultSize`).

```dart
Row(
  mainAxisSize: MainAxisSize.min,
  spacing: 8,
  children: [
    ShadSwitch(
      defaultChecked: true,
      semanticLabel: 'Airplane Mode',
      onChanged: (enabled) {},
    ),
    const ShadLabel(text: 'Airplane Mode'),
  ],
)
```

---

### 58. Table

**File:** [table.dart](lib/shadcn/components/table.dart)

HTML-table-style layout primitives (`ShadTable`, `Header`, `Body`, `Footer`, `Row`, `Head`, `Cell`, `Caption`) that automatically synchronize column widths across header, body, and footer rows (supporting `colSpan`), scroll horizontally when content exceeds available width, highlight hovered/selected rows, and mirror text alignment in RTL.

- **Widgets:** `ShadTable`, `ShadTableHeader`, `ShadTableBody`, `ShadTableFooter`, `ShadTableRow`, `ShadTableHead`, `ShadTableCell`, `ShadTableCaption`.

```dart
const ShadTable(
  caption: ShadTableCaption(text: 'Recent invoices.'),
  header: ShadTableHeader(
    children: [
      ShadTableRow(
        children: [
          ShadTableHead(child: Text('Invoice')),
          ShadTableHead(textAlign: TextAlign.end, child: Text('Amount')),
        ],
      ),
    ],
  ),
  body: ShadTableBody(
    children: [
      ShadTableRow(
        children: [
          ShadTableCell(child: Text('INV001')),
          ShadTableCell(textAlign: TextAlign.end, child: Text('\$250.00')),
        ],
      ),
    ],
  ),
)
```

---

### 59. Tabs

**File:** [tabs.dart](lib/shadcn/components/tabs.dart)

Accessible tabbed views (`horizontal` or `vertical`) with segmented pill (`defaultVariant`) or underline (`line`) trigger bars, controlled (`value`) and uncontrolled (`defaultValue`) modes, optional `maintainState: true` offstage panel preservation, scrollable vs expanded triggers (`expandTriggers`), and Arrow/Home/End keyboard navigation (RTL-aware).

- **Widgets & Enums:** `ShadTabs`, `ShadTabsList`, `ShadTabsTrigger`, `ShadTabsContent`, `ShadTabsScope`, `ShadTabsOrientation` (`horizontal`, `vertical`), `ShadTabsListVariant` (`defaultVariant`, `line`).

```dart
const ShadTabs(
  defaultValue: 'overview',
  children: [
    ShadTabsList(
      variant: ShadTabsListVariant.line,
      children: [
        ShadTabsTrigger(value: 'overview', child: Text('Overview')),
        ShadTabsTrigger(value: 'analytics', child: Text('Analytics')),
      ],
    ),
    ShadTabsContent(
      value: 'overview',
      child: Text('Overview metrics panel'),
    ),
    ShadTabsContent(
      value: 'analytics',
      maintainState: true,
      child: Text('Analytics metrics panel'),
    ),
  ],
)
```

---

### 60. Textarea

**File:** [textarea.dart](lib/shadcn/components/textarea.dart)

Multi-line text input built directly on `EditableText`, supporting `minLines`/`maxLines`, `maxLength` limiting, `inputFormatters`, controlled (`controller`) or uncontrolled (`initialValue`) text, `invalid` focus/border ring, `borderless: true` mode for `ShadInputGroup`, `readOnly`, and RTL text alignment.

- **Widget:** `ShadTextarea({TextEditingController? controller, String? initialValue, String? placeholder, ValueChanged<String>? onChanged, ValueChanged<String>? onSubmitted, int? minLines = 3, int? maxLines, bool disabled = false, bool readOnly = false, bool invalid = false, int? maxLength, bool autofocus = false, FocusNode? focusNode, EdgeInsetsGeometry? padding, BorderRadiusGeometry? borderRadius, bool borderless = false, TextStyle? style, TextStyle? placeholderStyle, TextAlign textAlign = TextAlign.start, TextDirection? textDirection, TextInputType? keyboardType, TextInputAction? textInputAction, List<TextInputFormatter>? inputFormatters, ScrollController? scrollController, String? semanticLabel})`.

```dart
ShadTextarea(
  placeholder: 'Type your message here...',
  minLines: 4,
  maxLength: 500,
  onChanged: (text) {},
)
```

---

### 61. Toast

**File:** [toast.dart](lib/shadcn/components/toast.dart)

Imperative notification queue (`ShadToastManager` + global singleton `shadToast`) and overlay host (`ShadToaster`). Supports 6 toast types (`defaultType`, `success`, `info`, `warning`, `error`, `loading`), 6 viewport positions, `limit` cap, `ShadToastAction` buttons, `update`/`close`/`dismissAll`, persistent loading toasts, and `shadToast.promise<T>(...)` async lifecycle tracking.

- **Widgets, Manager & Enums:** `ShadToaster`, `ShadToastManager`, `shadToast`, `ShadToastData`, `ShadToastAction`, `ShadToastType`, `ShadToastPriority`, `ShadToastPosition`.

```dart
// Wrap app root with ShadToaster, then trigger anywhere:
shadToast.add(
  type: ShadToastType.success,
  title: 'Deployment complete',
  description: 'Production is now live.',
  action: ShadToastAction(
    label: 'View',
    onPressed: () {},
  ),
);

await shadToast.promise<String>(
  Future.delayed(const Duration(seconds: 1), () => 'Report.pdf'),
  loading: 'Exporting report...',
  success: (file) => '$file ready to download.',
  error: (err) => 'Export failed: $err',
);
```

---

### 62. Toggle

**File:** [toggle.dart](lib/shadcn/components/toggle.dart)

Two-state pressable button (`defaultVariant` and `outline`, `sm`/`defaultSize`/`lg`) supporting controlled (`pressed`) and uncontrolled (`defaultPressed`) modes, `leading`/`trailing` slots, `shadToggleStyle(...)` helper, Enter/Space activation, `Semantics(toggled: ...)`, and safe animated non-uniform border interpolation (for grouped outline toggles across RTL switches).

- **Widgets, Functions & Enums:** `ShadToggle`, `ShadToggleStyle`, `shadToggleStyle`, `ShadToggleVariant` (`defaultVariant`, `outline`), `ShadToggleSize` (`sm`, `defaultSize`, `lg`).

```dart
ShadToggle(
  variant: ShadToggleVariant.outline,
  defaultPressed: false,
  semanticLabel: 'Bold',
  onPressedChange: (pressed) {},
  child: const Text('B'),
)
```

---

### 63. Toggle Group

**File:** [toggle_group.dart](lib/shadcn/components/toggle_group.dart)

Single- or multi-selection group of `ShadToggleGroupItem<T>` controls sharing `variant`, `size`, `disabled`, and `orientation` (`horizontal`/`vertical`). Seamlessly merges outer corner radii and collapses shared inner borders on `outline` when `spacing == 0.0`, or renders spaced buttons when `spacing > 0.0`. Supports RTL-aware Arrow/Home/End keyboard navigation.

- **Widgets & Enums:** `ShadToggleGroup<T>`, `ShadToggleGroupItem<T>`, `ShadToggleGroupType` (`single`, `multiple`), `ShadToggleGroupOrientation` (`horizontal`, `vertical`).

```dart
ShadToggleGroup<String>(
  type: ShadToggleGroupType.single,
  variant: ShadToggleVariant.outline,
  defaultValue: 'center',
  onChanged: (align) {},
  children: const [
    ShadToggleGroupItem(value: 'left', child: Text('Left')),
    ShadToggleGroupItem(value: 'center', child: Text('Center')),
    ShadToggleGroupItem(value: 'right', child: Text('Right')),
  ],
)
```

---

### 64. Tooltip

**File:** [tooltip.dart](lib/shadcn/components/tooltip.dart)

Hover- and focus-triggered floating tooltip built on `ShadPortal` with a custom-painted directional arrow (`ShadTooltipArrow`). Supports shared skip-delay behavior across tooltips inside `ShadTooltipProvider`, controlled/uncontrolled open state, configurable `delayDuration`, Escape dismissal, RTL alignment mirroring, and `Semantics(tooltip: ...)` accessibility.

- **Widgets & Exports:** `ShadTooltipProvider`, `ShadTooltip`, `ShadTooltipTrigger`, `ShadTooltipContent`, `ShadTooltipArrow`, `ShadSide`, `ShadAlign`.

```dart
ShadTooltipProvider(
  delayDuration: const Duration(milliseconds: 250),
  child: ShadTooltip(
    message: 'Add to favorites',
    side: ShadSide.top,
    child: ShadButton(
      variant: ShadButtonVariant.outline,
      size: ShadButtonSize.icon,
      onPressed: () {},
      child: const ShadIcon(ShadIconData.plus),
    ),
  ),
)
```

---

### 65. Trace

**File:** [trace.dart](lib/shadcn/components/trace.dart)

Execution timeline / workflow trace list (`ShadTrace`) with status-styled lines (`none`, `running` with shimmer title, `error` destructive coloring, `pending` muted), optional tap actions, and expandable collapsible trace rows (`ShadTraceCollapsible`, `Trigger`, `Content`) with directional vertical guide lines (`BorderDirectional`) and RTL-mirrored chevron rotation.

- **Widgets & Enum:** `ShadTrace`, `ShadTraceLine`, `ShadTraceIcon`, `ShadTraceTitle`, `ShadTraceDescription`, `ShadTraceCollapsible`, `ShadTraceCollapsibleTrigger`, `ShadTraceCollapsibleContent`, `ShadTraceStatus` (`none`, `running`, `error`, `pending`).

```dart
const ShadTrace(
  children: [
    ShadTraceLine(
      status: ShadTraceStatus.running,
      icon: ShadTraceIcon(child: ShadSpinner(size: 14)),
      title: ShadTraceTitle(text: 'Analyzing repository'),
      description: ShadTraceDescription(text: '32 files scanned'),
    ),
    ShadTraceCollapsible(
      trigger: ShadTraceCollapsibleTrigger(
        child: ShadTraceLine(
          icon: ShadTraceIcon(child: ShadIcon(ShadIconData.terminal)),
          title: ShadTraceTitle(text: 'Ran unit tests'),
          description: ShadTraceDescription(text: '1.8s', monospace: true),
        ),
      ),
      content: ShadTraceCollapsibleContent(
        child: Text('345 passed, 0 failed'),
      ),
    ),
  ],
)
```

---

### 66. Typography

**File:** [typography.dart](lib/shadcn/components/typography.dart)

Complete prose and article typography widget set backed by `theme.typography`: headings `ShadH1`–`ShadH4` (with `Semantics(header: true)`, and bottom border option on `ShadH2`), `ShadP`, `ShadBlockquote` (start border, `.rich` and `.child` constructors), `ShadList` (`unordered` bullets or `ordered` tabular numbers, plus `.ordered` and `.text` factories), `ShadInlineCode`, `ShadLead`, `ShadLarge`, `ShadSmall`, `ShadMuted`, and `ShadTypographyTable` (striped prose table with `.text` factory and optional `scrollable: true`).

- **Widgets & Enum:** `ShadH1`, `ShadH2`, `ShadH3`, `ShadH4`, `ShadP`, `ShadBlockquote`, `ShadList`, `ShadListType` (`unordered`, `ordered`), `ShadInlineCode`, `ShadLead`, `ShadLarge`, `ShadSmall`, `ShadMuted`, `ShadTypographyTable`.

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: [
    const ShadH1('Design System'),
    const ShadLead('Typography primitives matching shadcn/ui scales.'),
    const ShadH2('Highlights'),
    const ShadBlockquote('Pure Flutter widgets with full dark mode & RTL support.'),
    ShadList.text(
      type: ShadListType.unordered,
      items: const ['No Material dependency', 'Accessible semantics'],
    ),
    ShadTypographyTable.text(
      headers: const ['Token', 'Size'],
      rows: const [
        ['H1', '36px'],
        ['Body', '14px'],
      ],
    ),
  ],
)
```

---

## Untitled UI Components

An unofficial Flutter port of the 40 free components of [Untitled UI React](https://github.com/untitleduico/react) (MIT), in `lib/untitled/`. Every class is prefixed with `Uui` and is exported from `package:zero_ui/zero_ui.dart`; you can also import `package:zero_ui/untitled/untitled.dart` on its own.

[Theme & icons](#theme--icons) · [Avatars](#avatars) · [Badges & badge groups](#badges--badge-groups) · [Buttons & utility buttons](#buttons--utility-buttons) · [Button groups](#button-groups) · [Checkboxes, radio buttons & toggles](#checkboxes-radio-buttons--toggles) · [Context menus & dropdowns](#context-menus--dropdowns) · [Credit cards](#credit-cards) · [Featured icons & illustrations](#featured-icons--illustrations) · [Inputs, textareas & verification codes](#inputs-textareas--verification-codes) · [Mobile app store buttons & social buttons](#mobile-app-store-buttons--social-buttons) · [Progress & loading indicators](#progress--loading-indicators) · [QR codes](#qr-codes) · [Rating badge & stars](#rating-badge--stars) · [Select & multi-select](#select--multi-select) · [Sliders](#sliders) · [Tags](#tags) · [Tooltips](#tooltips) · [Activity gauges, pie & radar charts](#activity-gauges-pie--radar-charts) · [Line & bar charts](#line--bar-charts) · [Carousels](#carousels) · [Date pickers](#date-pickers) · [File uploaders](#file-uploaders) · [Sidebar & header navigation](#sidebar--header-navigation) · [Paginations](#paginations) · [Tables](#tables) · [Tabs](#tabs)

### Theme & icons

`UuiTheme` is optional; without it `UuiTheme.of(context)` follows the platform brightness. Colors come from `UuiTheme.of(context).colors`, and 84 line icons are available as `UuiIcons.*`. Typography uses **Inter**, which is not bundled; add it to your app's fonts for pixel-accurate text.

```dart
UuiTheme(
  data: UuiThemeData.dark(), // UuiThemeData.light() is the default
  child: Builder(
    builder: (context) {
      final c = UuiTheme.of(context).colors;
      return ColoredBox(
        color: c.bgPrimary,
        child: const UuiIcon(UuiIcons.homeLine, size: 20),
      );
    },
  ),
)
```

### Avatars

```dart
Wrap(
  spacing: 12,
  children: [
    const UuiAvatar(initials: 'OR', status: UuiAvatarStatus.online),
    const UuiAvatar(size: UuiAvatarSize.lg, initials: 'PB', verified: true),
    const UuiAvatarLabelGroup(
      title: 'Olivia Rhye',
      subtitle: 'olivia@untitledui.com',
      initials: 'OR',
    ),
    UuiAvatarGroup(
      avatars: const [
        UuiAvatar(initials: 'A'),
        UuiAvatar(initials: 'B'),
        UuiAvatar(initials: 'C'),
        UuiAvatar(initials: 'D'),
      ],
      max: 3,
      onAdd: () {},
    ),
  ],
)
```

### Badges & badge groups

```dart
Wrap(
  spacing: 8,
  children: [
    const UuiBadge(color: UuiColor.brand, child: Text('Label')),
    const UuiBadge.dot(color: UuiColor.success, child: Text('Online')),
    const UuiBadge.icon(
      type: UuiBadgeType.color,
      iconLeading: UuiIcon(UuiIcons.arrowUp),
      child: Text('12%'),
    ),
    UuiBadge.button(onButtonPressed: () {}, child: const Text('Removable')),
    UuiBadgeGroup(
      addonText: 'New feature',
      onPressed: () {},
      child: const Text('We just released something'),
    ),
  ],
)
```

### Buttons & utility buttons

```dart
Wrap(
  spacing: 8,
  children: [
    UuiButton(
      iconLeading: const UuiIcon(UuiIcons.plus),
      onPressed: () {},
      child: const Text('New project'),
    ),
    UuiButton(
      color: UuiButtonColor.secondary,
      size: UuiButtonSize.lg,
      onPressed: () {},
      child: const Text('Cancel'),
    ),
    const UuiButton(isLoading: true, child: Text('Saving')),
    UuiUtilityButton(
      icon: const UuiIcon(UuiIcons.copy01),
      tooltip: 'Copy',
      onPressed: () {},
    ),
  ],
)
```

### Button groups

```dart
UuiButtonGroup(
  items: const [
    UuiButtonGroupItem(id: 'day', label: Text('Day')),
    UuiButtonGroupItem(id: 'week', label: Text('Week')),
    UuiButtonGroupItem(id: 'month', label: Text('Month')),
  ],
  selectedKeys: const {'week'},
  onSelectionChange: (keys) {},
)
```

### Checkboxes, radio buttons & toggles

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  spacing: 12,
  children: [
    UuiCheckbox(
      value: true, // null renders the indeterminate state
      onChanged: (v) {},
      label: const Text('Remember me'),
      hint: const Text('Save my login details for next time.'),
    ),
    UuiRadioGroup<String>(
      value: 'basic',
      onChanged: (v) {},
      items: const [
        UuiRadioItem(value: 'basic', label: Text('Basic plan')),
        UuiRadioItem(value: 'pro', label: Text('Business plan')),
      ],
    ),
    UuiToggle(value: true, onChanged: (v) {}, label: const Text('Notifications')),
  ],
)
```

### Context menus & dropdowns

Overlays (dropdowns, selects, tooltips, date pickers, context menus) need an `Overlay` ancestor, which `WidgetsApp` provides.

```dart
Wrap(
  spacing: 12,
  children: [
    UuiDropdown(
      triggerBuilder: (context, toggle, open) =>
          UuiDropdownDotsButton(onPressed: toggle),
      entries: [
        const UuiMenuHeader('Account'),
        UuiMenuItem(
          label: 'View profile',
          icon: const UuiIcon(UuiIcons.user01),
          addon: '⌘P',
          onSelected: () {},
        ),
        const UuiMenuSeparator(),
        UuiMenuItem(
          label: 'Log out',
          icon: const UuiIcon(UuiIcons.logOut01),
          onSelected: () {},
        ),
      ],
    ),
    UuiContextMenu(
      entries: [UuiMenuItem(label: 'Copy', onSelected: () {})],
      child: const Text('Right-click or long-press me'),
    ),
  ],
)
```

### Credit cards

```dart
const UuiCreditCard(
  type: UuiCreditCardType.gradientStrip,
  cardHolder: 'OLIVIA RHYE',
  cardNumber: '1234 1234 1234 1234',
  cardExpiration: '06/28',
)
```

### Featured icons & illustrations

```dart
Wrap(
  spacing: 12,
  children: const [
    UuiFeaturedIcon(
      icon: UuiIcon(UuiIcons.checkCircle),
      color: UuiFeaturedIconColor.success,
      theme: UuiFeaturedIconTheme.light,
    ),
    UuiIllustration(type: UuiIllustrationType.cloud),
  ],
)
```

### Inputs, textareas & verification codes

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 16,
  children: [
    UuiInput(
      label: 'Email',
      placeholder: 'olivia@untitledui.com',
      hint: 'This is a hint text to help user.',
      icon: const UuiIcon(UuiIcons.mail01),
      isRequired: true,
      onChanged: (value) {},
    ),
    const UuiInput(label: 'Password', isPassword: true),
    const UuiTextarea(label: 'Description', placeholder: 'Enter a description...'),
    UuiVerificationCodeInput(
      length: 6,
      separatorAfter: const {2},
      onChanged: (code) {},
    ),
  ],
)
```

### Mobile app store buttons & social buttons

```dart
Wrap(
  spacing: 8,
  children: [
    UuiAppStoreButton(store: UuiAppStore.appStore, onPressed: () {}),
    UuiAppStoreButton(
      store: UuiAppStore.googlePlay,
      outline: true,
      onPressed: () {},
    ),
    UuiSocialButton(
      social: UuiSocialProvider.google,
      theme: UuiSocialButtonTheme.gray,
      onPressed: () {},
      child: const Text('Sign in with Google'),
    ),
  ],
)
```

### Progress & loading indicators

```dart
Wrap(
  spacing: 16,
  children: const [
    SizedBox(
      width: 240,
      child: UuiProgressBar(
        value: 40,
        labelPosition: UuiProgressLabelPosition.right,
      ),
    ),
    UuiProgressCircle(value: 60, size: UuiProgressCircleSize.sm),
    UuiProgressHalfCircle(value: 60),
    UuiLoadingIndicator(
      type: UuiLoadingIndicatorType.dotCircle,
      label: 'Loading...',
    ),
  ],
)
```

### QR codes

```dart
const UuiQrCode(
  value: 'https://untitledui.com',
  size: UuiQrCodeSize.lg,
  errorCorrection: UuiQrErrorCorrection.high,
  scanning: true,
)
```

### Rating badge & stars

```dart
Wrap(
  spacing: 16,
  children: const [UuiRatingStars(rating: 4.5), UuiRatingBadge()],
)
```

### Select & multi-select

```dart
Column(
  crossAxisAlignment: CrossAxisAlignment.stretch,
  spacing: 16,
  children: [
    UuiSelect<int>(
      label: 'Team member',
      value: 1,
      onChanged: (v) {},
      items: const [
        UuiSelectItem(value: 1, label: 'Olivia Rhye', supportingText: '@olivia'),
        UuiSelectItem(value: 2, label: 'Phoenix Baker'),
      ],
    ),
    UuiMultiSelect<int>(
      values: const {1, 2},
      onChanged: (values) {},
      items: const [
        UuiSelectItem(value: 1, label: 'Design'),
        UuiSelectItem(value: 2, label: 'Product'),
        UuiSelectItem(value: 3, label: 'Engineering'),
      ],
    ),
  ],
)
```

### Sliders

```dart
UuiSlider(
  values: const [20, 80], // one value = single thumb, two = range
  onChanged: (values) {},
  labelPosition: UuiSliderLabelPosition.bottom,
)
```

### Tags

```dart
Wrap(
  spacing: 8,
  children: [
    UuiTag(label: 'Label', onClose: () {}),
    const UuiTag(label: 'Count', count: 5, dot: true),
    UuiTag(
      label: 'Selectable',
      selectable: true,
      isSelected: true,
      onSelectedChange: (selected) {},
    ),
  ],
)
```

### Tooltips

```dart
const UuiTooltip(
  title: 'This is a tooltip',
  description: 'Tooltips are used to describe or identify an element.',
  arrow: true,
  child: UuiIcon(UuiIcons.helpCircle),
)
```

### Activity gauges, pie & radar charts

```dart
Wrap(
  spacing: 24,
  children: [
    const UuiPieChart(
      data: [
        UuiChartDatum(name: 'Desktop', value: 200),
        UuiChartDatum(name: 'Mobile', value: 350),
        UuiChartDatum(name: 'Tablet', value: 100),
      ],
    ),
    const UuiActivityGauge(
      title: '1,000',
      subtitle: 'Active users',
      data: [
        UuiChartDatum(name: 'Series 1', value: 800),
        UuiChartDatum(name: 'Series 2', value: 600),
      ],
    ),
    UuiRadarChart(
      axes: const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
      series: const [
        UuiChartSeries(name: 'This week', values: [80, 60, 90, 70, 50]),
      ],
    ),
  ],
)
```

### Line & bar charts

```dart
Column(
  spacing: 24,
  children: const [
    UuiLineChart(
      labels: ['Jan', 'Feb', 'Mar', 'Apr'],
      yAxisLabel: 'Active users',
      series: [
        UuiChartSeries(name: 'Users', values: [600, 640, 700, 760], fillArea: true),
      ],
    ),
    UuiBarChart(
      labels: ['Jan', 'Feb', 'Mar', 'Apr'],
      layout: UuiBarChartLayout.grouped,
      series: [
        UuiChartSeries(name: '2025', values: [300, 320, 340, 360]),
        UuiChartSeries(name: '2026', values: [380, 350, 400, 420]),
      ],
    ),
  ],
)
```

### Carousels

Use a `GlobalKey<UuiCarouselState>` to call `scrollPrev()`, `scrollNext()` or `scrollTo(i)`.

```dart
UuiCarousel(
  loop: true,
  onIndexChanged: (index) {},
  children: const [
    ColoredBox(color: Color(0xFF7F56D9)),
    ColoredBox(color: Color(0xFF155EEF)),
    ColoredBox(color: Color(0xFF079455)),
  ],
)
```

### Date pickers

`UuiDatePicker` and `UuiDateRangePicker` keep the selection as a draft until **Apply**, which calls `onChanged`; **Cancel** discards it. The range picker shows a presets sidebar from 1024px and two months from 768px.

```dart
Wrap(
  spacing: 16,
  children: [
    UuiDatePicker(value: DateTime(2026, 1, 10), onChanged: (date) {}),
    UuiDateRangePicker(
      value: UuiDateRange(DateTime(2026, 1, 10), DateTime(2026, 1, 16)),
      onChanged: (range) {},
    ),
    UuiCalendar(value: DateTime(2026, 1, 10), onChanged: (date) {}),
  ],
)
```

### File uploaders

The package has no platform plugins. Connect `onUploadPressed` / `isDraggingOver` to the file picker and drag-and-drop package of your choice. `uuiReadableFileSize` and `uuiIsFileTypeAccepted` help with validation.

```dart
UuiFileUpload(
  dropZone: UuiFileUploadDropZone(
    hint: 'SVG, PNG, JPG or GIF (max. 800x400px)',
    onUploadPressed: () {/* open your file picker */},
  ),
  files: [
    UuiFileListItem(
      name: 'Tech design requirements.pdf',
      size: 200 * 1024,
      progress: 40,
      onDelete: () {},
    ),
    UuiFileListItem(
      name: 'Prototype recording.fig',
      size: 4 * 1024 * 1024,
      progress: 80,
      failed: true,
      onRetry: () {},
    ),
  ],
)
```

### Sidebar & header navigation

Other sidebar variants: `.sectionDividers`, `.sectionSubheadings(sections:)`, `.dualTier` and `.slim`. Below 1024px, both navigations collapse into a `UuiMobileNavigationHeader` with a slide-in drawer. Pass a `UuiNavAccountCard` / `UuiNavAccountAvatarButton` as `account` to show the account menu.

```dart
UuiSidebarLayout(
  mobileLogo: const Text('Untitled'),
  sidebar: UuiSidebarNavigation.simple(
    logo: const Text('Untitled'),
    activeId: '/dashboard',
    onNavigate: (id) {},
    items: const [
      UuiNavItem(id: '/', label: 'Home', icon: UuiIcon(UuiIcons.homeLine)),
      UuiNavItem(
        id: '/dashboard',
        label: 'Dashboard',
        icon: UuiIcon(UuiIcons.barChartSquare02),
        badge: 10,
      ),
    ],
  ),
  body: UuiHeaderNavigation(
    logo: const Text('Untitled'),
    activeId: '/',
    onNavigate: (id) {},
    items: const [
      UuiNavItem(id: '/', label: 'Home'),
      UuiNavItem(id: '/projects', label: 'Projects'),
    ],
  ),
)
```

### Paginations

```dart
Column(
  spacing: 16,
  children: [
    UuiPagination(page: 5, total: 10, onPageChange: (page) {}),
    UuiPaginationCardMinimal(
      page: 1,
      total: 10,
      onPageChange: (page) {},
      onPageSizeChange: (size) {},
    ),
    UuiPaginationDot(page: 2, total: 4, onPageChange: (page) {}),
  ],
)
```

### Tables

When the columns' minimum widths don't fit, the table scrolls horizontally.

```dart
UuiTableCard(
  title: 'Team members',
  badge: '2 users',
  child: UuiTable<(int, String, String)>(
    rows: const [(1, 'Olivia Rhye', 'Designer'), (2, 'Phoenix Baker', 'PM')],
    rowKey: (r) => r.$1,
    selectionMode: UuiTableSelectionMode.multiple,
    selectedKeys: const {2},
    onSelectionChange: (keys) {},
    sort: const UuiTableSort('name', UuiSortDirection.ascending),
    onSortChange: (sort) {},
    columns: [
      UuiTableColumn(
        id: 'name',
        label: 'Name',
        allowsSorting: true,
        flex: 2,
        cellBuilder: (context, r) => Text(r.$2),
      ),
      UuiTableColumn(
        id: 'role',
        label: 'Role',
        cellBuilder: (context, r) => Text(r.$3),
      ),
      UuiTableColumn(
        id: 'actions',
        width: 72,
        cellBuilder: (context, r) => const UuiTableRowActionsDropdown(),
      ),
    ],
  ),
)
```

### Tabs

```dart
UuiTabs(
  type: UuiTabsType.underline,
  items: const [
    UuiTabItem(id: 'details', label: 'My details', icon: UuiIcon(UuiIcons.user01)),
    UuiTabItem(id: 'team', label: 'Team', badge: '4'),
    UuiTabItem(id: 'billing', label: 'Billing', isDisabled: true),
  ],
  panelBuilder: (context, id) => Text('Panel $id'),
)
```
