import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/zero_ui.dart';

Future<void> _pump(
  WidgetTester tester,
  Widget child,
  double width, {
  bool dark = false,
}) async {
  tester.view.physicalSize = Size(width, 1800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: MediaQuery(
        data: MediaQueryData(size: Size(width, 1800)),
        child: UuiTheme(
          data: dark ? UuiThemeData.dark() : UuiThemeData.light(),
          child: Overlay(
            initialEntries: [
              OverlayEntry(
                builder: (_) => SingleChildScrollView(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Wrap(spacing: 12, runSpacing: 12, children: [child]),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
}

const _items = [
  UuiSelectItem(value: 1, label: 'Olivia Rhye', supportingText: '@olivia'),
  UuiSelectItem(value: 2, label: 'Phoenix Baker'),
  UuiSelectItem(value: 3, label: 'Lana Steiner', isDisabled: true),
];

Map<String, Widget> _cases() => {
  'badges': Wrap(
    spacing: 8,
    runSpacing: 8,
    children: [
      for (final type in UuiBadgeType.values)
        for (final size in UuiBadgeSize.values) ...[
          UuiBadge(
            type: type,
            size: size,
            color: UuiColor.brand,
            child: const Text('Label'),
          ),
          UuiBadge.dot(
            type: type,
            size: size,
            color: UuiColor.success,
            child: const Text('Dot'),
          ),
          UuiBadge.icon(
            type: type,
            size: size,
            iconLeading: const UuiIcon(UuiIcons.arrowUp),
            child: const Text('Icon'),
          ),
          UuiBadge.button(
            type: type,
            size: size,
            onButtonPressed: () {},
            child: const Text('X'),
          ),
        ],
      for (final theme in UuiBadgeGroupTheme.values)
        for (final align in UuiBadgeGroupAlign.values)
          UuiBadgeGroup(
            addonText: 'New feature',
            theme: theme,
            align: align,
            onPressed: () {},
            child: const Text('We just released something'),
          ),
    ],
  ),
  'avatars': Wrap(
    spacing: 8,
    children: [
      for (final size in UuiAvatarSize.values) ...[
        UuiAvatar(size: size, initials: 'OR'),
        UuiAvatar(size: size, status: UuiAvatarStatus.online),
        UuiAvatar(size: size, verified: true, initials: 'PB'),
      ],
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
  ),
  'featured icons': Wrap(
    spacing: 8,
    children: [
      for (final theme in UuiFeaturedIconTheme.values)
        for (final color in UuiFeaturedIconColor.values)
          UuiFeaturedIcon(
            icon: const UuiIcon(UuiIcons.checkCircle),
            theme: theme,
            color: color,
          ),
    ],
  ),
  'controls': Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: 12,
    children: [
      UuiButtonGroup(
        items: const [
          UuiButtonGroupItem(id: 1, label: Text('Archive')),
          UuiButtonGroupItem(id: 2, label: Text('Edit')),
          UuiButtonGroupItem(id: 3, iconLeading: UuiIcon(UuiIcons.trash01)),
        ],
        selectedKeys: const {1},
        onSelectionChange: (_) {},
      ),
      for (final size in UuiCheckboxSize.values)
        for (final v in [true, false, null])
          UuiCheckbox(
            value: v,
            size: size,
            onChanged: (_) {},
            label: const Text('Remember me'),
            hint: const Text('Save login'),
          ),
      UuiRadioGroup<int>(
        items: const [
          UuiRadioItem(value: 1, label: Text('One')),
          UuiRadioItem(value: 2, label: Text('Two'), isDisabled: true),
        ],
        value: 1,
        onChanged: (_) {},
      ),
      for (final size in UuiToggleSize.values) ...[
        UuiToggle(
          value: true,
          size: size,
          onChanged: (_) {},
          label: const Text('On'),
        ),
        UuiToggle(value: false, size: size, slim: true, onChanged: (_) {}),
      ],
      SizedBox(
        width: 320,
        child: UuiSlider(
          values: const [20, 80],
          onChanged: (_) {},
          labelPosition: UuiSliderLabelPosition.bottom,
        ),
      ),
      SizedBox(
        width: 320,
        child: UuiSlider(
          values: const [40],
          onChanged: (_) {},
          labelPosition: UuiSliderLabelPosition.topFloating,
        ),
      ),
    ],
  ),
  'fields': SizedBox(
    width: 360,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        for (final size in UuiInputSize.values)
          UuiInput(
            size: size,
            label: 'Email',
            hint: 'We never share it.',
            placeholder: 'olivia@untitledui.com',
            icon: const UuiIcon(UuiIcons.mail01),
            tooltip: 'Help',
            isRequired: true,
          ),
        const UuiInput(label: 'Invalid', isInvalid: true, hint: 'Error'),
        const UuiInput(label: 'Password', isPassword: true, isDisabled: true),
        const UuiTextarea(
          label: 'Description',
          placeholder: 'Write…',
          hint: 'Max 500',
        ),
        UuiVerificationCodeInput(
          length: 6,
          separatorAfter: const {2},
          onChanged: (_) {},
        ),
        UuiSelect<int>(
          items: _items,
          value: 1,
          onChanged: (_) {},
          label: 'Team member',
        ),
        UuiMultiSelect<int>(
          items: _items,
          values: const {1, 2},
          onChanged: (_) {},
          showSearch: true,
        ),
      ],
    ),
  ),
  'menus & tags': Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      UuiMenu(
        entries: [
          const UuiMenuHeader('Account'),
          UuiMenuItem(
            label: 'Profile',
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
      UuiDropdown(
        entries: [UuiMenuItem(label: 'Edit', onSelected: () {})],
        triggerBuilder: (context, toggle, open) =>
            UuiDropdownDotsButton(onPressed: toggle),
      ),
      const UuiContextMenu(
        entries: [UuiMenuItem(label: 'Copy')],
        child: Text('Right-click me'),
      ),
      for (final size in UuiTagSize.values) ...[
        UuiTag(label: 'Label', size: size, onClose: () {}),
        UuiTag(label: 'Count', size: size, count: 5, dot: true),
        UuiTag(
          label: 'Pick',
          size: size,
          selectable: true,
          isSelected: true,
          onSelectedChange: (_) {},
        ),
      ],
      const UuiTooltip(
        title: 'Tooltip',
        description: 'Supporting text',
        arrow: true,
        isOpen: true,
        child: Text('Hover'),
      ),
    ],
  ),
  'progress & rating': Wrap(
    spacing: 12,
    runSpacing: 12,
    children: [
      for (final p in UuiProgressLabelPosition.values)
        SizedBox(
          width: 240,
          child: UuiProgressBar(value: 40, labelPosition: p),
        ),
      for (final size in UuiProgressCircleSize.values) ...[
        UuiProgressCircle(value: 40, size: size),
        UuiProgressHalfCircle(value: 60, size: size),
      ],
      for (final type in UuiLoadingIndicatorType.values)
        for (final size in UuiLoadingIndicatorSize.values)
          UuiLoadingIndicator(type: type, size: size, label: 'Loading...'),
      const UuiRatingStars(rating: 3.5),
      const UuiRatingBadge(),
      const UuiRatingBadge(light: true),
      const UuiQrCode(value: 'https://untitledui.com', scanning: true),
    ],
  ),
};

void main() {
  for (final width in [375.0, 1280.0]) {
    for (final dark in [false, true]) {
      for (final entry in _cases().entries) {
        testWidgets(
          '${entry.key} @${width.toInt()} ${dark ? 'dark' : 'light'}',
          (tester) async {
            await _pump(tester, entry.value, width, dark: dark);
            expect(tester.takeException(), isNull);
          },
        );
      }
    }
  }

  testWidgets('select opens and chooses', (tester) async {
    int? value;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => SizedBox(
          width: 320,
          child: UuiSelect<int>(
            items: _items,
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
        ),
      ),
      800,
    );
    await tester.tap(find.text('Select'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Phoenix Baker'));
    await tester.pumpAndSettle();
    expect(value, 2);
  });

  testWidgets('checkbox and toggle report changes', (tester) async {
    bool? checked = false;
    var on = false;
    await _pump(
      tester,
      StatefulBuilder(
        builder: (context, setState) => Column(
          children: [
            UuiCheckbox(
              value: checked,
              label: const Text('Check'),
              onChanged: (v) => setState(() => checked = v),
            ),
            UuiToggle(
              value: on,
              label: const Text('Toggle'),
              onChanged: (v) => setState(() => on = v),
            ),
          ],
        ),
      ),
      800,
    );
    await tester.tap(find.text('Check'));
    await tester.tap(find.text('Toggle'));
    await tester.pump();
    expect(checked, isTrue);
    expect(on, isTrue);
  });
}
