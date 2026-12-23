import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildFormControlsEntries() {
  return [
    ShowcaseEntry(
      id: 'button-group',
      title: 'Button Group',
      category: 'Forms & Inputs',
      description: 'Groups buttons, inputs, and separators with seamlessly merged borders.',
      builder: (_) => ShadButtonGroup(
        children: [
          ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            onPressed: () {},
            child: const Text('Archive'),
          ),
          const ShadButtonGroupSeparator(),
          ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            onPressed: () {},
            child: const Text('Snooze'),
          ),
          const ShadButtonGroupText(text: 'All'),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'checkbox',
      title: 'Checkbox',
      category: 'Forms & Inputs',
      description:
          'Checked, unchecked, indeterminate (tristate), and disabled states.',
      builder: (_) => const _CheckboxShowcase(),
    ),
    ShowcaseEntry(
      id: 'combobox',
      title: 'Combobox',
      category: 'Forms & Inputs',
      description: 'Searchable autocomplete dropdown supporting single and multi-chip selection.',
      builder: (_) => SizedBox(
        width: 320,
        child: ShadCombobox<String>(
          items: const ['Flutter', 'Next.js', 'SvelteKit', 'Remix', 'Astro'],
          multiple: true,
          defaultValues: const ['Flutter'],
          content: const ShadComboboxContent(child: ShadComboboxList<String>()),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'field',
      title: 'Field',
      category: 'Forms & Inputs',
      description: 'Accessible form layout with legend, labels, descriptions, and validation errors.',
      builder: (_) => ShadFieldSet(
        children: [
          const ShadFieldLegend(text: 'Profile Settings'),
          ShadFieldGroup(
            children: [
              ShadField(
                children: [
                  const ShadFieldLabel(text: 'Display Name', required: true),
                  const ShadInput(placeholder: 'Jane Doe'),
                  const ShadFieldDescription(
                    text: 'Shown publicly across your workspace.',
                  ),
                ],
              ),
              ShadField(
                invalid: true,
                children: const [
                  ShadFieldLabel(text: 'API Key'),
                  ShadInput(initialValue: 'bad_token', invalid: true),
                  ShadFieldError(message: 'Token must start with sk_live_.'),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'input',
      title: 'Input',
      category: 'Forms & Inputs',
      description: 'Single-line text input with placeholder, icons, password masking, and validation.',
      builder: (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          ShadInput(
            placeholder: 'Search repositories...',
            leading: ShadIcon(ShadIconData.search, size: 14),
          ),
          ShadInput(
            initialValue: 'secret-password',
            obscureText: true,
            placeholder: 'Password',
          ),
          ShadInput(enabled: false, initialValue: 'Disabled input'),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'input-group',
      title: 'Input Group',
      category: 'Forms & Inputs',
      description: 'Combines addons, text prefixes, and inline action buttons with an input.',
      builder: (_) => const ShadInputGroup(
        children: [
          ShadInputGroupAddon(
            align: ShadInputGroupAddonAlign.inlineStart,
            child: ShadInputGroupText(text: 'https://'),
          ),
          ShadInputGroupInput(placeholder: 'example.com'),
          ShadInputGroupAddon(
            align: ShadInputGroupAddonAlign.inlineEnd,
            child: ShadInputGroupButton(child: Text('Copy')),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'input-otp',
      title: 'Input OTP',
      category: 'Forms & Inputs',
      description: 'Segmented one-time verification code input with paste & caret support.',
      builder: (_) => const _OtpShowcase(),
    ),
    ShowcaseEntry(
      id: 'native-select',
      title: 'Native Select',
      category: 'Forms & Inputs',
      description: 'Styled option/optgroup selector with sm and default sizes.',
      builder: (_) => const ShadNativeSelect<String>(
        placeholder: 'Choose timezone',
        options: [
          ShadNativeSelectOptGroup(
            label: 'Asia',
            options: [
              ShadNativeSelectOption(value: 'wib', label: 'Asia/Jakarta (WIB)'),
              ShadNativeSelectOption(value: 'jst', label: 'Asia/Tokyo (JST)'),
            ],
          ),
          ShadNativeSelectOptGroup(
            label: 'America',
            options: [
              ShadNativeSelectOption(value: 'est', label: 'America/New_York'),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'progress',
      title: 'Progress',
      category: 'Forms & Inputs',
      description: 'Animated determinate and indeterminate completion bars.',
      builder: (_) => const _ProgressShowcase(),
    ),
    ShowcaseEntry(
      id: 'radio-group',
      title: 'Radio Group',
      category: 'Forms & Inputs',
      description:
          'Mutually exclusive radio options with arrow-key navigation.',
      builder: (_) => const ShadRadioGroup<String>(
        defaultValue: 'comfortable',
        children: [
          ShadRadioGroupItem<String>(value: 'default', label: 'Default'),
          ShadRadioGroupItem<String>(
            value: 'comfortable',
            label: 'Comfortable',
          ),
          ShadRadioGroupItem<String>(value: 'compact', label: 'Compact'),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'select',
      title: 'Select',
      category: 'Forms & Inputs',
      description:
          'Portal-anchored dropdown list with groups, labels, and checkmarks.',
      builder: (_) => const SizedBox(
        width: 240,
        child: ShadSelect<String>(
          defaultValue: 'apple',
          trigger: ShadSelectTrigger(
            child: ShadSelectValue<String>(placeholder: 'Pick a fruit'),
          ),
          content: ShadSelectContent(
            children: [
              ShadSelectGroup(
                children: [
                  ShadSelectLabel(child: Text('Fruits')),
                  ShadSelectItem<String>(value: 'apple', label: 'Apple'),
                  ShadSelectItem<String>(value: 'banana', label: 'Banana'),
                  ShadSelectItem<String>(value: 'mango', label: 'Mango'),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'slider',
      title: 'Slider',
      category: 'Forms & Inputs',
      description: 'Single-thumb and multi-thumb range slider with drag and keyboard steps.',
      builder: (_) => const _SliderShowcase(),
    ),
    ShowcaseEntry(
      id: 'switch',
      title: 'Switch',
      category: 'Forms & Inputs',
      description: 'Two-state toggle switch in default and compact sizes.',
      builder: (_) => const _SwitchShowcase(),
    ),
    ShowcaseEntry(
      id: 'textarea',
      title: 'Textarea',
      category: 'Forms & Inputs',
      description:
          'Multiline editable text box with focus and validation rings.',
      builder: (_) => const ShadTextarea(
        placeholder: 'Write your release notes here...',
        minLines: 3,
      ),
    ),
    ShowcaseEntry(
      id: 'toggle',
      title: 'Toggle',
      category: 'Forms & Inputs',
      description: 'Two-state pressed button in default and outline styles.',
      builder: (_) => const Wrap(
        spacing: 8,
        children: [
          ShadToggle(
            defaultPressed: true,
            variant: ShadToggleVariant.outline,
            child: Text('Bold'),
          ),
          ShadToggle(
            variant: ShadToggleVariant.defaultVariant,
            child: Text('Italic'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'toggle-group',
      title: 'Toggle Group',
      category: 'Forms & Inputs',
      description:
          'Single and multiple toggle groups with connected or spaced items.',
      builder: (_) => const ShadToggleGroup<String>(
        type: ShadToggleGroupType.multiple,
        variant: ShadToggleVariant.outline,
        defaultValues: {'b'},
        children: [
          ShadToggleGroupItem<String>(value: 'b', child: Text('B')),
          ShadToggleGroupItem<String>(value: 'i', child: Text('I')),
          ShadToggleGroupItem<String>(value: 'u', child: Text('U')),
        ],
      ),
    ),
  ];
}

class _CheckboxShowcase extends StatefulWidget {
  const _CheckboxShowcase();

  @override
  State<_CheckboxShowcase> createState() => _CheckboxShowcaseState();
}

class _CheckboxShowcaseState extends State<_CheckboxShowcase> {
  bool? _value = true;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            ShadCheckbox(
              tristate: true,
              checked: _value,
              onChanged: (next) => setState(() => _value = next),
            ),
            Text(
              'State: ${_value == null ? "indeterminate" : _value.toString()}',
            ),
          ],
        ),
        const ShadCheckbox(checked: false, disabled: true),
      ],
    );
  }
}

class _OtpShowcase extends StatefulWidget {
  const _OtpShowcase();

  @override
  State<_OtpShowcase> createState() => _OtpShowcaseState();
}

class _OtpShowcaseState extends State<_OtpShowcase> {
  String _code = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ShadInputOTP(
          maxLength: 6,
          pattern: shadOtpOnlyDigits,
          onChanged: (v) => setState(() => _code = v),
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
        ShadMuted(_code.isEmpty ? 'Enter 6 digits' : 'Entered: $_code'),
      ],
    );
  }
}

class _ProgressShowcase extends StatefulWidget {
  const _ProgressShowcase();

  @override
  State<_ProgressShowcase> createState() => _ProgressShowcaseState();
}

class _ProgressShowcaseState extends State<_ProgressShowcase> {
  double _progress = 64;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        ShadProgress(
          value: _progress,
          children: const [
            ShadProgressLabel(text: 'Uploading build'),
            ShadProgressValue(),
          ],
        ),
        Wrap(
          spacing: 8,
          children: [
            ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.xs,
              onPressed: () =>
                  setState(() => _progress = (_progress - 15).clamp(0, 100)),
              child: const Text('-15%'),
            ),
            ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.xs,
              onPressed: () =>
                  setState(() => _progress = (_progress + 15).clamp(0, 100)),
              child: const Text('+15%'),
            ),
          ],
        ),
        const ShadProgress(indeterminate: true),
      ],
    );
  }
}

class _SliderShowcase extends StatefulWidget {
  const _SliderShowcase();

  @override
  State<_SliderShowcase> createState() => _SliderShowcaseState();
}

class _SliderShowcaseState extends State<_SliderShowcase> {
  List<double> _range = const [25, 75];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ShadSlider(
          values: _range,
          min: 0,
          max: 100,
          step: 5,
          onChanged: (next) => setState(() => _range = next),
        ),
        ShadMuted('Range: ${_range[0].round()} – ${_range[1].round()}'),
      ],
    );
  }
}

class _SwitchShowcase extends StatefulWidget {
  const _SwitchShowcase();

  @override
  State<_SwitchShowcase> createState() => _SwitchShowcaseState();
}

class _SwitchShowcaseState extends State<_SwitchShowcase> {
  bool _enabled = true;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 16,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            ShadSwitch(
              checked: _enabled,
              onChanged: (next) => setState(() => _enabled = next),
            ),
            Flexible(
              child: Text(_enabled ? 'Notifications On' : 'Notifications Off'),
            ),
          ],
        ),
        const ShadSwitch(defaultChecked: true, size: ShadSwitchSize.sm),
      ],
    );
  }
}
