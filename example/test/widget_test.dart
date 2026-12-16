import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';
import 'package:example/pages/ai_chat_code_page.dart';
import 'package:example/pages/core_primitives_page.dart';
import 'package:example/pages/data_dates_charts_page.dart';
import 'package:example/pages/form_controls_page.dart';
import 'package:example/pages/navigation_menus_page.dart';
import 'package:example/pages/overlays_disclosure_page.dart';

void main() {
  test('all 66 showcase entries have unique ids', () {
    final entries = [
      ...buildCorePrimitivesEntries(),
      ...buildFormControlsEntries(),
      ...buildOverlaysDisclosureEntries(),
      ...buildNavigationMenusEntries(),
      ...buildDataDatesChartsEntries(),
      ...buildAiChatCodeEntries(),
    ];
    expect(entries.length, 66);
    expect(entries.map((e) => e.id).toSet().length, 66);
  });

  testWidgets(
    'example showcase renders desktop, mobile, search, dark, and RTL',
    (tester) async {
      tester.view.physicalSize = const Size(1280, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(const ZeroUiExampleApp());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      expect(find.text('Shadcn Gallery'), findsOneWidget);
      expect(find.text('66 / 66'), findsOneWidget);

      // Switch to Dark theme and RTL
      await tester.tap(find.text('Dark'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Light'), findsOneWidget);

      await tester.tap(find.text('RTL'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('LTR'), findsOneWidget);

      // Filter to Data, Dates & Charts (includes outline ShadToggleGroup) and
      // flip LTR <-> RTL across intermediate animation frames in dark mode.
      await tester.tap(find.text('Data, Dates & Charts'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));

      await tester.tap(find.text('LTR'));
      for (final ms in [16, 32, 48, 80, 150]) {
        await tester.pump(Duration(milliseconds: ms));
        expect(tester.takeException(), isNull);
      }
      await tester.tap(find.text('RTL'));
      for (final ms in [16, 32, 48, 80, 150]) {
        await tester.pump(Duration(milliseconds: ms));
        expect(tester.takeException(), isNull);
      }

      // Filter to a specific category from the sidebar
      await tester.tap(find.text('AI, Chat & Code'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('8 / 66'), findsOneWidget);

      // Verify responsive mobile layout (<768px)
      tester.view.physicalSize = const Size(390, 844);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('390px • Mobile'), findsOneWidget);
    },
  );
}
