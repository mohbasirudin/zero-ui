import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/zero_ui.dart';

import 'package:example/pages/ai_chat_code_page.dart';
import 'package:example/pages/core_primitives_page.dart';
import 'package:example/pages/data_dates_charts_page.dart';
import 'package:example/pages/form_controls_page.dart';
import 'package:example/pages/navigation_menus_page.dart';
import 'package:example/pages/overlays_disclosure_page.dart';
import 'package:example/pages/untitled_pages.dart';
import 'package:example/widgets/showcase_section.dart';

/// Window sizes covering phones, landscape phones, tablets, and desktop/web.
const _sizes = <String, Size>{
  'phone 320x568': Size(320, 568),
  'phone 390x844': Size(390, 844),
  'landscape 640x360': Size(640, 360),
  'tablet 768x1024': Size(768, 1024),
  'desktop 1440x900': Size(1440, 900),
};

void main() {
  final entries = [
    ...buildCorePrimitivesEntries(),
    ...buildFormControlsEntries(),
    ...buildOverlaysDisclosureEntries(),
    ...buildNavigationMenusEntries(),
    ...buildDataDatesChartsEntries(),
    ...buildAiChatCodeEntries(),
    ...buildUntitledActionsEntries(),
    ...buildUntitledFormsEntries(),
    ...buildUntitledDisplayEntries(),
    ...buildUntitledNavigationEntries(),
    ...buildUntitledDataEntries(),
  ];

  for (final MapEntry(key: label, value: size) in _sizes.entries) {
    group(label, () {
      for (final entry in entries) {
        testWidgets('${entry.id} lays out without overflow', (tester) async {
          tester.view.physicalSize = size;
          tester.view.devicePixelRatio = 1.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(_App(entry: entry));
          await tester.pump(const Duration(milliseconds: 300));
          // Any overflow or layout error fails the test automatically.
        });
      }
    });
  }
}

class _App extends StatelessWidget {
  const _App({required this.entry});

  final ShowcaseEntry entry;

  @override
  Widget build(BuildContext context) {
    const theme = ShadThemeData.light();
    return ShadTheme(
      data: theme,
      child: WidgetsApp(
        color: theme.colors.primary,
        pageRouteBuilder: <T>(settings, builder) => PageRouteBuilder<T>(
          settings: settings,
          pageBuilder: (context, _, _) => builder(context),
        ),
        builder: (context, child) => DefaultTextStyle(
          style: theme.typography.resolve(
            theme.typography.body,
            color: theme.colors.foreground,
          ),
          child: ColoredBox(
            color: theme.colors.background,
            child: ShadToaster(child: child ?? const SizedBox.shrink()),
          ),
        ),
        home: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ShowcaseSection(entry: entry),
        ),
      ),
    );
  }
}
