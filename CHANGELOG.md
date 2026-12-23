## 0.0.3

* **New Untitled UI collection** in `lib/untitled/`: an unofficial port of the 40 free components of [Untitled UI React](https://github.com/untitleduico/react) (MIT), prefixed `Uui`. `package:zero_ui/zero_ui.dart` now also exports `untitled/untitled.dart`.
  * Base components: avatars, badges & badge groups, buttons, button groups, checkboxes, context menus, credit cards, dropdowns, featured icons, illustrations, inputs, mobile app store buttons, progress indicators, QR codes, radio buttons, rating badge & stars, select, multi-select, sliders, social buttons, tags, textareas, toggles, tooltips, utility buttons, and verification code inputs.
  * Application components: activity gauges, carousels, date & date-range pickers, file uploaders, header navigations, line & bar charts, loading indicators, paginations, pie charts, radar charts, sidebar navigations (simple, section dividers, section subheadings, dual-tier, slim), tables, and tabs.
  * `UuiTheme` / `UuiThemeData` with light and dark Untitled UI color tokens, palettes, and Inter-based typography (the font is not bundled), plus 84 `UuiIcons` line icons.
  * Pure-Dart QR code encoder (`UuiQrMatrix`), with no plugins or extra dependencies.
  * Navigation collapses into a mobile header with a slide-in drawer below 1024px; tables, paginations, file uploaders, and range pickers adapt to narrow screens.

* **Responsive layouts across Android, iOS, desktop, and web.**
* Added `ShadBreakpoints`, `ShadScreenSize`, `shadResponsiveValue`, `ShadResponsiveBuilder`, and `BuildContext` helpers (`shadScreenSize`, `shadIsSmUp`, `shadIsMobile`).
* Added `ShadResponsiveActions`, `ShadKeyboardInsets`, and `ShadOverflowScroll` layout helpers.
* `ShadPortal` now avoids viewport collisions: it flips sides, shifts to stay on screen, and caps its size to the visible area (safe areas, on-screen keyboard). New `avoidCollisions` and `collisionPadding` options.
* Popover, Hover Card, and Dropdown / Context / Menubar menus scroll when taller than the screen.
* Dialog, Alert Dialog, Sheet, and Drawer scroll long content (sticky header/footer) and move above the on-screen keyboard. Dialog and Alert Dialog footers stack below the `sm` breakpoint.
* Calendar stacks multiple months vertically below `md`. Pagination labels hide below `sm` and the list scrolls instead of overflowing.
* Item wraps its actions below the content on narrow screens. Card footers, Kbd groups, and Item actions wrap. Button groups, toggle groups, and menubars scroll horizontally. Input OTP scales down to fit.
* Toaster respects safe areas and the on-screen keyboard.
* Fixed `ShadButton`, `ShadToggle`, and `ShadButtonGroupText` expanding to fill all available space instead of sizing to their content.
* Fixed progress labels overflowing on narrow screens.
* `ShadBadge` labels now truncate with an ellipsis instead of overflowing narrow containers.

## 0.0.2

* Added an unofficial package disclaimer to `README.md`.
* Updated `homepage`, `repository`, and `issue_tracker` URLs in `pubspec.yaml` to `zero-ui`.

## 0.0.1

* Initial release of `zero_ui` featuring all 66 reusable shadcn/ui components under `lib/shadcn/`.
* Built strictly on `package:flutter/widgets.dart` with zero external runtime dependencies.
* Added `ShadTheme`, `ShadColorScheme` (light & dark), `ShadTypographyTokens`, `ShadRadii`, and `ShadShadows`.
* Added keyboard navigation, accessibility semantics, and RTL mirroring via `ShadDirectionProvider`.
* Included full documentation in `README.md`, `how_to_use.md`, and an interactive Flutter showcase in `example/`.
