import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/untitled/components/app_store_buttons.dart';
import 'package:zero_ui/untitled/components/buttons.dart';
import 'package:zero_ui/untitled/components/credit_card.dart';
import 'package:zero_ui/untitled/components/illustrations.dart';
import 'package:zero_ui/untitled/components/social_buttons.dart';
import 'package:zero_ui/untitled/foundations/uui_icon.dart';
import 'package:zero_ui/untitled/theme/uui_theme.dart';

Widget _wrap(Widget child, {bool dark = false}) => Directionality(
  textDirection: TextDirection.ltr,
  child: MediaQuery(
    data: const MediaQueryData(size: Size(1200, 2400)),
    child: UuiTheme(
      data: dark ? UuiThemeData.dark() : UuiThemeData.light(),
      child: Overlay(
        initialEntries: [
          OverlayEntry(
            builder: (_) => SingleChildScrollView(
              child: Wrap(spacing: 8, runSpacing: 8, children: [child]),
            ),
          ),
        ],
      ),
    ),
  ),
);

void main() {
  final cases = <String, Widget>{
    'buttons': Wrap(
      children: [
        for (final color in UuiButtonColor.values)
          for (final size in UuiButtonSize.values)
            UuiButton(
              color: color,
              size: size,
              onPressed: () {},
              iconLeading: const UuiIcon(UuiIcons.plus),
              child: const Text('Button'),
            ),
        const UuiButton(isLoading: true, child: Text('Loading')),
        const UuiCloseButton(),
        UuiUtilityButton(
          icon: const UuiIcon(UuiIcons.copy01),
          tooltip: 'Copy',
          onPressed: () {},
        ),
      ],
    ),
    'social': Wrap(
      children: [
        for (final s in UuiSocialProvider.values)
          for (final t in UuiSocialButtonTheme.values) ...[
            UuiSocialButton(social: s, theme: t, onPressed: () {}),
            UuiSocialButton(
              social: s,
              theme: t,
              onPressed: () {},
              child: const Text('Sign in'),
            ),
          ],
      ],
    ),
    'stores': Wrap(
      children: [
        for (final s in UuiAppStore.values) ...[
          UuiAppStoreButton(store: s, onPressed: () {}),
          UuiAppStoreButton(store: s, outline: true, onPressed: () {}),
        ],
      ],
    ),
    'illustrations': Wrap(
      children: [
        for (final t in UuiIllustrationType.values)
          for (final s in UuiIllustrationSize.values)
            UuiIllustration(type: t, size: s),
      ],
    ),
    'cards': Wrap(
      children: [
        for (final t in UuiCreditCardType.values)
          UuiCreditCard(type: t, width: 200),
      ],
    ),
  };

  for (final dark in [false, true]) {
    for (final entry in cases.entries) {
      testWidgets('${entry.key} renders (${dark ? 'dark' : 'light'})', (
        tester,
      ) async {
        await tester.pumpWidget(_wrap(entry.value, dark: dark));
        await tester.pump(const Duration(milliseconds: 200));
        expect(tester.takeException(), isNull);
      });
    }
  }
}
