## Unreleased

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

## 0.0.2

* Added an unofficial package disclaimer to `README.md`.
* Updated `homepage`, `repository`, and `issue_tracker` URLs in `pubspec.yaml` to `zero-ui`.

## 0.0.1

* Initial release of `zero_ui` featuring all 66 reusable shadcn/ui components under `lib/shadcn/`.
* Built strictly on `package:flutter/widgets.dart` with zero external runtime dependencies.
* Added `ShadTheme`, `ShadColorScheme` (light & dark), `ShadTypographyTokens`, `ShadRadii`, and `ShadShadows`.
* Added keyboard navigation, accessibility semantics, and RTL mirroring via `ShadDirectionProvider`.
* Included full documentation in `README.md`, `how_to_use.md`, and an interactive Flutter showcase in `example/`.
