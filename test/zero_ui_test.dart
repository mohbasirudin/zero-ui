import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/zero_ui.dart';

import 'shadcn/test_helpers.dart';

void main() {
  testWidgets('zero_ui barrel exports shadcn theme and components cleanly',
      (tester) async {
    var pressed = false;
    await pumpShadApp(
      tester,
      ShadCard(
        children: [
          const ShadCardHeader(
            children: [
              ShadCardTitle(child: Text('Zero UI')),
              ShadCardDescription(child: Text('All 66 shadcn components')),
            ],
          ),
          ShadCardContent(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const ShadBadge(child: Text('v1')),
                const SizedBox(height: 8),
                ShadButton(
                  onPressed: () => pressed = true,
                  child: const Text('Click me'),
                ),
                const SizedBox(height: 8),
                const ShadCodeBlock(
                  children: [
                    ShadCodeBlockContent(code: 'print("hello");'),
                  ],
                ),
                const SizedBox(height: 8),
                const ShadTrace(
                  children: [
                    ShadTraceLine(
                      children: [
                        ShadTraceTitle(child: Text('Ready')),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );

    expect(find.text('Zero UI'), findsOneWidget);
    expect(find.text('All 66 shadcn components'), findsOneWidget);
    expect(find.text('Ready'), findsOneWidget);

    await tester.tap(find.text('Click me'));
    await tester.pump();
    expect(pressed, isTrue);
  });
}
