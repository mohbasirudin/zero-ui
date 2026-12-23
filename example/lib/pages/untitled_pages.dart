import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

/// Holds a single piece of demo state so showcase entries stay interactive.
class _Demo<T> extends StatefulWidget {
  const _Demo({required this.initial, required this.builder});

  final T initial;
  final Widget Function(BuildContext context, T value, ValueChanged<T> set)
  builder;

  @override
  State<_Demo<T>> createState() => _DemoState<T>();
}

class _DemoState<T> extends State<_Demo<T>> {
  late T _value = widget.initial;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _value, (v) => setState(() => _value = v));
}

/// Lets wide demos (navigation, tables) scroll sideways on narrow screens.
Widget _scrollX(Widget child) =>
    SingleChildScrollView(scrollDirection: Axis.horizontal, child: child);

const _people = [
  UuiSelectItem(value: 1, label: 'Olivia Rhye', supportingText: '@olivia'),
  UuiSelectItem(value: 2, label: 'Phoenix Baker', supportingText: '@phoenix'),
  UuiSelectItem(value: 3, label: 'Lana Steiner', supportingText: '@lana'),
  UuiSelectItem(value: 4, label: 'Demi Wilkinson', isDisabled: true),
];

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug'];
const _seriesA = <double>[600, 620, 680, 650, 700, 740, 720, 800];
const _seriesB = <double>[300, 340, 320, 380, 400, 390, 450, 470];

const _navItems = [
  UuiNavItem(id: '/', label: 'Home', icon: UuiIcon(UuiIcons.homeLine)),
  UuiNavItem(
    id: '/dashboard',
    label: 'Dashboard',
    icon: UuiIcon(UuiIcons.barChartSquare02),
    badge: 10,
    items: [
      UuiNavItem(id: '/dashboard/overview', label: 'Overview'),
      UuiNavItem(id: '/dashboard/reports', label: 'Reports'),
    ],
  ),
  UuiNavItem(
    id: '/projects',
    label: 'Projects',
    icon: UuiIcon(UuiIcons.layersThree01),
  ),
  UuiNavItem(
    id: '/settings',
    label: 'Settings',
    icon: UuiIcon(UuiIcons.settings01),
  ),
];

const _account = UuiNavAccount(
  id: 'olivia',
  name: 'Olivia Rhye',
  email: 'olivia@untitledui.com',
);

Widget _accountCard() => UuiNavAccountCard(
  account: _account,
  menu: UuiNavAccountMenu(
    accounts: const [_account],
    selectedAccountId: 'olivia',
    onAccountSelected: (_) {},
    onViewProfile: () {},
    onSignOut: () {},
  ),
);

const _logo = Text(
  'Untitled UI',
  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
);

// ---------------------------------------------------------------------------
// Buttons & Actions
// ---------------------------------------------------------------------------

List<ShowcaseEntry> buildUntitledActionsEntries() {
  const category = 'Buttons & Actions';
  return [
    ShowcaseEntry(
      id: 'uui-buttons',
      title: 'Buttons',
      category: category,
      description:
          'Primary, secondary, tertiary, link and destructive buttons.',
      builder: (context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final color in [
            UuiButtonColor.primary,
            UuiButtonColor.secondary,
            UuiButtonColor.tertiary,
            UuiButtonColor.linkColor,
            UuiButtonColor.primaryDestructive,
          ])
            UuiButton(
              color: color,
              iconLeading: const UuiIcon(UuiIcons.plus),
              onPressed: () {},
              child: const Text('Button'),
            ),
          const UuiButton(isLoading: true, child: Text('Saving')),
          const UuiButton(isDisabled: true, child: Text('Disabled')),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-button-groups',
      title: 'Button groups',
      category: category,
      description: 'Segmented buttons with single selection.',
      builder: (context) => _Demo<Set<Object>>(
        initial: const {'week'},
        builder: (context, value, set) => _scrollX(
          UuiButtonGroup(
            items: const [
              UuiButtonGroupItem(id: 'day', label: Text('Day')),
              UuiButtonGroupItem(id: 'week', label: Text('Week')),
              UuiButtonGroupItem(id: 'month', label: Text('Month')),
            ],
            selectedKeys: value,
            onSelectionChange: set,
          ),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-social-buttons',
      title: 'Social buttons',
      category: category,
      description: 'Sign-in buttons for social providers in three themes.',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          UuiSocialButton(
            social: UuiSocialProvider.google,
            theme: UuiSocialButtonTheme.gray,
            onPressed: () {},
            child: const Text('Sign in with Google'),
          ),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final s in UuiSocialProvider.values)
                UuiSocialButton(social: s, onPressed: () {}),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-utility-buttons',
      title: 'Utility buttons',
      category: category,
      description: 'Compact icon-only buttons with tooltips.',
      builder: (context) => Wrap(
        spacing: 8,
        children: [
          for (final (icon, tip) in const [
            (UuiIcons.copy01, 'Copy'),
            (UuiIcons.edit01, 'Edit'),
            (UuiIcons.trash01, 'Delete'),
          ]) ...[
            UuiUtilityButton(
              icon: UuiIcon(icon),
              tooltip: tip,
              onPressed: () {},
            ),
            UuiUtilityButton(
              icon: UuiIcon(icon),
              tooltip: tip,
              color: UuiUtilityButtonColor.tertiary,
              onPressed: () {},
            ),
          ],
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-app-store-buttons',
      title: 'Mobile app store buttons',
      category: category,
      description:
          'App Store, Google Play, Galaxy Store and AppGallery badges.',
      builder: (context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final store in UuiAppStore.values)
            UuiAppStoreButton(store: store, onPressed: () {}),
          for (final store in UuiAppStore.values)
            UuiAppStoreButton(store: store, outline: true, onPressed: () {}),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-dropdowns',
      title: 'Dropdowns',
      category: category,
      description: 'Menu with header, shortcuts and separators.',
      builder: (context) => Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          UuiDropdown(
            align: ShadAlign.start,
            triggerBuilder: (context, toggle, open) => UuiButton(
              color: UuiButtonColor.secondary,
              iconTrailing: const UuiIcon(UuiIcons.chevronDown),
              onPressed: toggle,
              child: const Text('Account'),
            ),
            entries: [
              const UuiMenuHeader('olivia@untitledui.com'),
              UuiMenuItem(
                label: 'View profile',
                icon: const UuiIcon(UuiIcons.user01),
                addon: '⌘K→P',
                onSelected: () {},
              ),
              UuiMenuItem(
                label: 'Settings',
                icon: const UuiIcon(UuiIcons.settings01),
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
          UuiDropdown(
            triggerBuilder: (context, toggle, open) =>
                UuiDropdownDotsButton(onPressed: toggle),
            entries: [
              UuiMenuItem(label: 'Edit', onSelected: () {}),
              UuiMenuItem(label: 'Duplicate', onSelected: () {}),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-context-menus',
      title: 'Context menus',
      category: category,
      description: 'Right-click (or long-press) to open a menu.',
      builder: (context) {
        final c = UuiTheme.of(context).colors;
        return UuiContextMenu(
          entries: [
            UuiMenuItem(
              label: 'Copy',
              icon: const UuiIcon(UuiIcons.copy01),
              onSelected: () {},
            ),
            UuiMenuItem(
              label: 'Delete',
              icon: const UuiIcon(UuiIcons.trash01),
              onSelected: () {},
            ),
          ],
          child: Container(
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              border: Border.all(color: c.borderSecondary),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text('Right-click or long-press here'),
          ),
        );
      },
    ),
  ];
}

// ---------------------------------------------------------------------------
// Forms & Inputs
// ---------------------------------------------------------------------------

List<ShowcaseEntry> buildUntitledFormsEntries() {
  const category = 'Forms & Inputs';
  return [
    ShowcaseEntry(
      id: 'uui-inputs',
      title: 'Inputs',
      category: category,
      description: 'Text inputs with label, icon, hint, tooltip and states.',
      builder: (context) => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          UuiInput(
            label: 'Email',
            placeholder: 'olivia@untitledui.com',
            hint: 'This is a hint text to help user.',
            icon: UuiIcon(UuiIcons.mail01),
            tooltip: 'We never share your email.',
            isRequired: true,
          ),
          UuiInput(label: 'Password', isPassword: true, placeholder: '••••••'),
          UuiInput(
            label: 'Invalid',
            isInvalid: true,
            hint: 'This is an error message.',
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-textareas',
      title: 'Textareas',
      category: category,
      description: 'Multi-line text input.',
      builder: (context) => const UuiTextarea(
        label: 'Description',
        placeholder: 'Enter a description...',
        hint: 'This is a hint text to help user.',
      ),
    ),
    ShowcaseEntry(
      id: 'uui-verification-code-inputs',
      title: 'Verification code inputs',
      category: category,
      description: 'One-time code entry with optional separator.',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          UuiVerificationCodeInput(onChanged: (_) {}),
          UuiVerificationCodeInput(
            length: 6,
            size: UuiVerificationCodeSize.sm,
            separatorAfter: const {2},
            onChanged: (_) {},
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-select',
      title: 'Select',
      category: category,
      description: 'Single-value picker with supporting text.',
      builder: (context) => _Demo<int?>(
        initial: 1,
        builder: (context, value, set) => UuiSelect<int>(
          label: 'Team member',
          hint: 'This is a hint text to help user.',
          items: _people,
          value: value,
          onChanged: set,
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-multi-select',
      title: 'Multi-select',
      category: category,
      description: 'Pick several values with search and footer actions.',
      builder: (context) => _Demo<Set<int>>(
        initial: const {1, 2},
        builder: (context, value, set) => UuiMultiSelect<int>(
          label: 'Team members',
          items: _people,
          values: value,
          onChanged: set,
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-checkboxes',
      title: 'Checkboxes',
      category: category,
      description: 'Checked, unchecked and indeterminate states.',
      builder: (context) => _Demo<bool?>(
        initial: true,
        builder: (context, value, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            UuiCheckbox(
              value: value,
              onChanged: set,
              label: const Text('Remember me'),
              hint: const Text('Save my login details for next time.'),
            ),
            UuiCheckbox(
              value: null,
              onChanged: (_) {},
              label: const Text('Indeterminate'),
            ),
            const UuiCheckbox(
              value: false,
              isDisabled: true,
              label: Text('Disabled'),
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-radio-buttons',
      title: 'Radio buttons',
      category: category,
      description: 'Choose one option from a group.',
      builder: (context) => _Demo<String>(
        initial: 'basic',
        builder: (context, value, set) => UuiRadioGroup<String>(
          value: value,
          onChanged: set,
          items: const [
            UuiRadioItem(
              value: 'basic',
              label: Text('Basic plan'),
              hint: Text('Up to 10 users and 20 GB data.'),
            ),
            UuiRadioItem(
              value: 'business',
              label: Text('Business plan'),
              hint: Text('Up to 20 users and 40 GB data.'),
            ),
            UuiRadioItem(
              value: 'enterprise',
              label: Text('Enterprise plan'),
              isDisabled: true,
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-toggles',
      title: 'Toggles',
      category: category,
      description: 'Switches in default and slim styles.',
      builder: (context) => _Demo<bool>(
        initial: true,
        builder: (context, value, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            UuiToggle(
              value: value,
              onChanged: set,
              label: const Text('Remember me'),
              hint: const Text('Save my login details for next time.'),
            ),
            UuiToggle(
              value: !value,
              slim: true,
              size: UuiToggleSize.md,
              onChanged: (v) => set(!v),
              label: const Text('Slim toggle'),
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-sliders',
      title: 'Sliders',
      category: category,
      description: 'Single and range sliders with value labels.',
      builder: (context) => Column(
        spacing: 32,
        children: [
          _Demo<List<double>>(
            initial: const [40],
            builder: (context, value, set) => UuiSlider(
              values: value,
              onChanged: set,
              labelPosition: UuiSliderLabelPosition.topFloating,
            ),
          ),
          _Demo<List<double>>(
            initial: const [20, 80],
            builder: (context, value, set) => UuiSlider(
              values: value,
              onChanged: set,
              labelPosition: UuiSliderLabelPosition.bottom,
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-file-uploaders',
      title: 'File uploaders',
      category: category,
      description: 'Drop zone and upload progress list.',
      builder: (context) => UuiFileUpload(
        dropZone: UuiFileUploadDropZone(
          hint: 'SVG, PNG, JPG or GIF (max. 800x400px)',
          onUploadPressed: () {},
        ),
        files: [
          UuiFileListItem(
            name: 'Tech design requirements.pdf',
            size: 200 * 1024,
            progress: 100,
            onDelete: () {},
          ),
          UuiFileListItem(
            name: 'Dashboard recording.mp4',
            size: 16 * 1024 * 1024,
            progress: 40,
            onDelete: () {},
          ),
          UuiFileListItem(
            name: 'Prototype.fig',
            size: 4 * 1024 * 1024,
            progress: 80,
            failed: true,
            onRetry: () {},
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-date-pickers',
      title: 'Date pickers',
      category: category,
      description: 'Single date and date range pickers with Apply / Cancel.',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _Demo<DateTime?>(
                initial: DateTime(2026, 1, 10),
                builder: (context, value, set) =>
                    UuiDatePicker(value: value, onChanged: set),
              ),
              _Demo<UuiDateRange?>(
                initial: UuiDateRange(
                  DateTime(2026, 1, 10),
                  DateTime(2026, 1, 16),
                ),
                builder: (context, value, set) =>
                    UuiDateRangePicker(value: value, onChanged: set),
              ),
            ],
          ),
          _Demo<DateTime?>(
            initial: DateTime(2026, 1, 10),
            builder: (context, value, set) =>
                UuiCalendar(value: value, onChanged: set),
          ),
        ],
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Display & Feedback
// ---------------------------------------------------------------------------

List<ShowcaseEntry> buildUntitledDisplayEntries() {
  const category = 'Display & Feedback';
  return [
    ShowcaseEntry(
      id: 'uui-avatars',
      title: 'Avatars',
      category: category,
      description: 'Initials, status, verified tick, label groups and stacks.',
      builder: (context) => Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          const UuiAvatar(initials: 'OR', status: UuiAvatarStatus.online),
          const UuiAvatar(
            size: UuiAvatarSize.lg,
            initials: 'PB',
            verified: true,
          ),
          const UuiAvatar(size: UuiAvatarSize.xl),
          UuiAvatarGroup(
            avatars: const [
              UuiAvatar(initials: 'AL'),
              UuiAvatar(initials: 'BK'),
              UuiAvatar(initials: 'CN'),
              UuiAvatar(initials: 'DW'),
              UuiAvatar(initials: 'EF'),
            ],
            max: 3,
            onAdd: () {},
          ),
          const UuiAvatarLabelGroup(
            title: 'Olivia Rhye',
            subtitle: 'olivia@untitledui.com',
            initials: 'OR',
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-badges',
      title: 'Badges',
      category: category,
      description: 'Pill, badge and modern styles with dots, icons and close.',
      builder: (context) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final color in [
            UuiColor.gray,
            UuiColor.brand,
            UuiColor.error,
            UuiColor.warning,
            UuiColor.success,
          ])
            UuiBadge(color: color, child: const Text('Label')),
          const UuiBadge.dot(
            type: UuiBadgeType.color,
            color: UuiColor.success,
            child: Text('Online'),
          ),
          const UuiBadge.icon(
            type: UuiBadgeType.modern,
            iconLeading: UuiIcon(UuiIcons.arrowUp),
            child: Text('12%'),
          ),
          UuiBadge.button(
            color: UuiColor.brand,
            onButtonPressed: () {},
            child: const Text('Removable'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-badge-groups',
      title: 'Badge groups',
      category: category,
      description: 'Announcement pills with an add-on badge.',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          UuiBadgeGroup(
            addonText: 'New feature',
            onPressed: () {},
            child: const Text('We just released something'),
          ),
          UuiBadgeGroup(
            addonText: 'Fix',
            color: UuiColor.error,
            theme: UuiBadgeGroupTheme.modern,
            align: UuiBadgeGroupAlign.trailing,
            onPressed: () {},
            child: const Text('Bug fixes'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-tags',
      title: 'Tags',
      category: category,
      description: 'Removable, counted and selectable tags.',
      builder: (context) => _Demo<bool>(
        initial: true,
        builder: (context, value, set) => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            UuiTag(label: 'Design', onClose: () {}),
            const UuiTag(label: 'Count', count: 5, dot: true),
            UuiTag(
              label: 'Selectable',
              selectable: true,
              isSelected: value,
              onSelectedChange: set,
            ),
            const UuiTag(label: 'Large', size: UuiTagSize.lg),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-tooltips',
      title: 'Tooltips',
      category: category,
      description: 'Hover or focus to show a tooltip.',
      builder: (context) => Wrap(
        spacing: 16,
        children: [
          UuiTooltip(
            title: 'This is a tooltip',
            child: UuiButton(
              color: UuiButtonColor.secondary,
              onPressed: () {},
              child: const Text('Hover me'),
            ),
          ),
          UuiTooltip(
            title: 'This is a tooltip',
            description:
                'Tooltips are used to describe or identify an element.',
            arrow: true,
            placement: UuiTooltipPlacement.bottom,
            child: UuiButton(
              color: UuiButtonColor.secondary,
              onPressed: () {},
              child: const Text('With description'),
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-featured-icons',
      title: 'Featured icons',
      category: category,
      description: 'Icons in light, gradient, dark and outline themes.',
      builder: (context) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          for (final theme in UuiFeaturedIconTheme.values)
            for (final color in [
              UuiFeaturedIconColor.brand,
              UuiFeaturedIconColor.success,
              UuiFeaturedIconColor.error,
            ])
              UuiFeaturedIcon(
                icon: const UuiIcon(UuiIcons.checkCircle),
                theme: theme,
                color: color,
              ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-illustrations',
      title: 'Illustrations',
      category: category,
      description: 'Empty-state illustrations.',
      builder: (context) => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          for (final type in UuiIllustrationType.values)
            UuiIllustration(type: type, size: UuiIllustrationSize.sm),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-credit-cards',
      title: 'Credit cards',
      category: category,
      description: 'Payment card artwork in several styles.',
      builder: (context) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: const [
          UuiCreditCard(type: UuiCreditCardType.brandDark),
          UuiCreditCard(type: UuiCreditCardType.gradientStrip),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-qr-codes',
      title: 'QR codes',
      category: category,
      description: 'Pure-Dart QR encoder with frame and scanning effect.',
      builder: (context) => const Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          UuiQrCode(value: 'https://www.untitledui.com'),
          UuiQrCode(
            value: 'https://www.untitledui.com',
            size: UuiQrCodeSize.lg,
            scanning: true,
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-rating',
      title: 'Rating badge and stars',
      category: category,
      description: 'Star ratings and award badge.',
      builder: (context) => const Wrap(
        spacing: 24,
        runSpacing: 16,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [UuiRatingStars(rating: 4.5), UuiRatingBadge()],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-progress-indicators',
      title: 'Progress indicators',
      category: category,
      description: 'Progress bars, circles and half circles.',
      builder: (context) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          UuiProgressBar(
            value: 40,
            labelPosition: UuiProgressLabelPosition.right,
          ),
          UuiProgressBar(
            value: 70,
            labelPosition: UuiProgressLabelPosition.bottomFloating,
          ),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            children: [
              UuiProgressCircle(value: 60, size: UuiProgressCircleSize.xxs),
              UuiProgressCircle(value: 60, size: UuiProgressCircleSize.sm),
              UuiProgressHalfCircle(value: 60, size: UuiProgressCircleSize.sm),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-loading-indicators',
      title: 'Loading indicators',
      category: category,
      description: 'Spinners with optional label.',
      builder: (context) => Wrap(
        spacing: 24,
        runSpacing: 16,
        children: [
          for (final type in UuiLoadingIndicatorType.values)
            UuiLoadingIndicator(
              type: type,
              size: UuiLoadingIndicatorSize.md,
              label: 'Loading...',
            ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-carousels',
      title: 'Carousels',
      category: category,
      description: 'Swipeable slides with arrows and indicators.',
      builder: (context) => UuiCarousel(
        loop: true,
        children: [
          for (final (color, label) in const [
            (Color(0xFF7F56D9), 'Slide 1'),
            (Color(0xFF155EEF), 'Slide 2'),
            (Color(0xFF079455), 'Slide 3'),
          ])
            ColoredBox(
              color: color,
              child: Center(
                child: Text(
                  label,
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Navigation
// ---------------------------------------------------------------------------

enum _SidebarVariant { simple, dividers, subheadings, dualTier, slim }

List<ShowcaseEntry> buildUntitledNavigationEntries() {
  const category = 'Navigation';
  return [
    ShowcaseEntry(
      id: 'uui-header-navigations',
      title: 'Header navigations',
      category: category,
      description:
          'Top navigation; collapses into a mobile header with a drawer when '
          'narrower than 1024px.',
      builder: (context) => _Demo<String>(
        initial: '/dashboard/overview',
        builder: (context, value, set) => UuiHeaderNavigation(
          logo: _logo,
          items: _navItems,
          activeId: value,
          onNavigate: (item) => set(item.id! as String),
          actions: [
            UuiNavButton(
              icon: const UuiIcon(UuiIcons.bell01),
              label: 'Notifications',
              count: 2,
              onPressed: () {},
            ),
            const UuiNavAccountAvatarButton(account: _account),
          ],
          mobileDrawerFooter: _accountCard(),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-sidebar-navigations',
      title: 'Sidebar navigations',
      category: category,
      description: 'Simple, section dividers, subheadings, dual-tier and slim.',
      builder: (context) => _Demo<(_SidebarVariant, String)>(
        initial: (_SidebarVariant.simple, '/'),
        builder: (context, value, set) {
          final (variant, active) = value;
          void navigate(UuiNavItem item) => set((variant, item.id! as String));
          final sidebar = switch (variant) {
            _SidebarVariant.simple => UuiSidebarNavigation.simple(
              logo: _logo,
              items: _navItems,
              activeId: active,
              onNavigate: navigate,
              account: _accountCard(),
            ),
            _SidebarVariant.dividers => UuiSidebarNavigation.sectionDividers(
              logo: _logo,
              items: [
                ..._navItems.take(2),
                const UuiNavItem.divider(),
                ..._navItems.skip(2),
              ],
              activeId: active,
              onNavigate: navigate,
              account: _accountCard(),
            ),
            _SidebarVariant.subheadings =>
              UuiSidebarNavigation.sectionSubheadings(
                logo: _logo,
                sections: [
                  UuiNavSection(
                    label: 'General',
                    items: _navItems.sublist(0, 2),
                  ),
                  UuiNavSection(
                    label: 'Workspace',
                    items: _navItems.sublist(2),
                  ),
                ],
                activeId: active,
                onNavigate: navigate,
                onSearchPressed: () {},
              ),
            _SidebarVariant.dualTier => UuiSidebarNavigation.dualTier(
              logo: _logo,
              items: _navItems,
              activeId: active,
              onNavigate: navigate,
              account: _accountCard(),
            ),
            _SidebarVariant.slim => UuiSidebarNavigation.slim(
              logo: const UuiIcon(UuiIcons.layersThree01),
              items: _navItems,
              activeId: active,
              onNavigate: navigate,
              account: const UuiNavAccountAvatarButton(account: _account),
            ),
          };
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 12,
            children: [
              _scrollX(
                UuiButtonGroup(
                  size: UuiButtonGroupSize.sm,
                  items: const [
                    UuiButtonGroupItem(
                      id: _SidebarVariant.simple,
                      label: Text('Simple'),
                    ),
                    UuiButtonGroupItem(
                      id: _SidebarVariant.dividers,
                      label: Text('Dividers'),
                    ),
                    UuiButtonGroupItem(
                      id: _SidebarVariant.subheadings,
                      label: Text('Subheadings'),
                    ),
                    UuiButtonGroupItem(
                      id: _SidebarVariant.dualTier,
                      label: Text('Dual-tier'),
                    ),
                    UuiButtonGroupItem(
                      id: _SidebarVariant.slim,
                      label: Text('Slim'),
                    ),
                  ],
                  selectedKeys: {variant},
                  onSelectionChange: (keys) {
                    if (keys.isNotEmpty) {
                      set((keys.first as _SidebarVariant, active));
                    }
                  },
                ),
              ),
              SizedBox(height: 560, child: _scrollX(sidebar)),
            ],
          );
        },
      ),
    ),
    ShowcaseEntry(
      id: 'uui-tabs',
      title: 'Tabs',
      category: category,
      description: 'Button, underline and line tabs with badges.',
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 24,
        children: [
          for (final type in [
            UuiTabsType.buttonBrand,
            UuiTabsType.buttonBorder,
            UuiTabsType.underline,
          ])
            UuiTabs(
              type: type,
              items: const [
                UuiTabItem(
                  id: 'details',
                  label: 'My details',
                  icon: UuiIcon(UuiIcons.user01),
                ),
                UuiTabItem(id: 'team', label: 'Team', badge: '4'),
                UuiTabItem(id: 'billing', label: 'Billing'),
              ],
              panelBuilder: (context, id) => Text('Panel: $id'),
            ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-paginations',
      title: 'Paginations',
      category: category,
      description: 'Page numbers, card footers, dots and lines.',
      builder: (context) => _Demo<int>(
        initial: 1,
        builder: (context, page, set) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 20,
          children: [
            UuiPagination(page: page, total: 10, onPageChange: set),
            UuiPagination(
              page: page,
              total: 10,
              style: UuiPaginationStyle.cardDefault,
              onPageChange: set,
            ),
            Center(
              child: UuiPaginationDot(
                page: (page - 1) % 4 + 1,
                total: 4,
                onPageChange: set,
              ),
            ),
            Center(
              child: UuiPaginationLine(
                page: (page - 1) % 4 + 1,
                total: 4,
                onPageChange: set,
              ),
            ),
          ],
        ),
      ),
    ),
  ];
}

// ---------------------------------------------------------------------------
// Data & Charts
// ---------------------------------------------------------------------------

typedef _Member = ({int id, String name, String role, String email});

const _members = <_Member>[
  (
    id: 1,
    name: 'Olivia Rhye',
    role: 'Product Designer',
    email: 'olivia@untitledui.com',
  ),
  (
    id: 2,
    name: 'Phoenix Baker',
    role: 'Product Manager',
    email: 'phoenix@untitledui.com',
  ),
  (
    id: 3,
    name: 'Lana Steiner',
    role: 'Frontend Developer',
    email: 'lana@untitledui.com',
  ),
  (
    id: 4,
    name: 'Demi Wilkinson',
    role: 'Backend Developer',
    email: 'demi@untitledui.com',
  ),
];

class _TableDemo extends StatefulWidget {
  const _TableDemo();

  @override
  State<_TableDemo> createState() => _TableDemoState();
}

class _TableDemoState extends State<_TableDemo> {
  Set<Object> _selected = const {2};
  UuiTableSort _sort = const UuiTableSort('name', UuiSortDirection.ascending);

  List<_Member> get _rows {
    final rows = [..._members];
    int compare(_Member a, _Member b) => switch (_sort.columnId) {
      'role' => a.role.compareTo(b.role),
      _ => a.name.compareTo(b.name),
    };
    rows.sort(
      _sort.direction == UuiSortDirection.ascending
          ? compare
          : (a, b) => compare(b, a),
    );
    return rows;
  }

  @override
  Widget build(BuildContext context) {
    return UuiTableCard(
      title: 'Team members',
      badge: '${_members.length} users',
      description: 'Manage your team members and their account permissions.',
      child: UuiTable<_Member>(
        rows: _rows,
        rowKey: (m) => m.id,
        selectionMode: UuiTableSelectionMode.multiple,
        selectedKeys: _selected,
        onSelectionChange: (keys) => setState(() => _selected = keys),
        sort: _sort,
        onSortChange: (sort) => setState(() => _sort = sort),
        columns: [
          UuiTableColumn(
            id: 'name',
            label: 'Name',
            allowsSorting: true,
            flex: 2,
            minWidth: 200,
            cellBuilder: (context, m) => UuiAvatarLabelGroup(
              size: UuiAvatarSize.md,
              title: m.name,
              subtitle: m.email,
              initials: uuiInitials(m.name),
            ),
          ),
          UuiTableColumn(
            id: 'role',
            label: 'Role',
            allowsSorting: true,
            cellBuilder: (context, m) => Text(m.role),
          ),
          UuiTableColumn(
            id: 'actions',
            width: 72,
            minWidth: 72,
            cellBuilder: (context, m) =>
                UuiTableRowActionsDropdown(onEdit: () {}, onDelete: () {}),
          ),
        ],
      ),
    );
  }
}

const _pieData = [
  UuiChartDatum(name: 'Desktop', value: 200),
  UuiChartDatum(name: 'Mobile', value: 350),
  UuiChartDatum(name: 'Tablet', value: 100),
  UuiChartDatum(name: 'Other', value: 60),
];

List<ShowcaseEntry> buildUntitledDataEntries() {
  const category = 'Data & Charts';
  return [
    ShowcaseEntry(
      id: 'uui-tables',
      title: 'Tables',
      category: category,
      description: 'Sortable, selectable table inside a card.',
      builder: (context) => const _TableDemo(),
    ),
    ShowcaseEntry(
      id: 'uui-line-bar-charts',
      title: 'Line & bar charts',
      category: category,
      description: 'Hover or tap the charts to see tooltips.',
      builder: (context) => const Column(
        spacing: 24,
        children: [
          UuiLineChart(
            labels: _months,
            yAxisLabel: 'Active users',
            series: [
              UuiChartSeries(
                name: 'This year',
                values: _seriesA,
                fillArea: true,
              ),
              UuiChartSeries(name: 'Last year', values: _seriesB),
            ],
          ),
          UuiBarChart(
            labels: _months,
            layout: UuiBarChartLayout.grouped,
            series: [
              UuiChartSeries(name: 'This year', values: _seriesA),
              UuiChartSeries(name: 'Last year', values: _seriesB),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-pie-charts',
      title: 'Pie charts',
      category: category,
      description: 'Donut chart with legend.',
      builder: (context) => const Center(
        child: UuiPieChart(data: _pieData, size: UuiPieChartSize.md),
      ),
    ),
    ShowcaseEntry(
      id: 'uui-radar-charts',
      title: 'Radar charts',
      category: category,
      description: 'Compare series across several axes.',
      builder: (context) => const UuiRadarChart(
        height: 360,
        axes: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        series: [
          UuiChartSeries(
            name: 'This week',
            values: [80, 60, 90, 70, 50, 40, 65],
          ),
          UuiChartSeries(
            name: 'Last week',
            values: [60, 70, 50, 80, 60, 55, 45],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'uui-activity-gauges',
      title: 'Activity gauges',
      category: category,
      description: 'Concentric rings for several metrics.',
      builder: (context) => const Center(
        child: UuiActivityGauge(
          title: '1,000',
          subtitle: 'Active users',
          size: UuiActivityGaugeSize.sm,
          data: [
            UuiChartDatum(name: 'Desktop', value: 800),
            UuiChartDatum(name: 'Mobile', value: 600),
            UuiChartDatum(name: 'Tablet', value: 400),
          ],
        ),
      ),
    ),
  ];
}
