import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/checkbox.dart';
import 'package:zero_ui/shadcn/components/field.dart';
import 'package:zero_ui/shadcn/components/input.dart';
import 'package:zero_ui/shadcn/theme/shad_theme.dart';

import '../test_helpers.dart';

void main() {
  group('ShadField', () {
    testWidgets(
      'renders FieldSet, FieldLegend variants, FieldGroup, Field, Description, and Separator',
      (tester) async {
        await pumpShadApp(
          tester,
          const SingleChildScrollView(
            child: SizedBox(
              width: 360,
              child: ShadFieldGroup(
                children: [
                  ShadFieldSet(
                    children: [
                      ShadFieldLegend(text: 'Payment Method'),
                      ShadFieldDescription(
                        text: 'All transactions are secure and encrypted.',
                      ),
                      ShadField(
                        children: [
                          ShadFieldLabel(text: 'Name on Card', required: true),
                          ShadInput(placeholder: 'Jane Doe'),
                          ShadFieldDescription(text: 'Enter your full name.'),
                        ],
                      ),
                    ],
                  ),
                  ShadFieldSeparator(label: 'Or continue with'),
                  ShadFieldSet(
                    children: [
                      ShadFieldLegend(
                        variant: ShadFieldLegendVariant.label,
                        text: 'Nested Preferences',
                      ),
                      ShadFieldSeparator(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        expect(find.text('Payment Method'), findsOneWidget);
        expect(
          find.text('All transactions are secure and encrypted.'),
          findsOneWidget,
        );
        expect(find.text('Name on Card'), findsOneWidget);
        expect(find.text('*'), findsOneWidget);
        expect(find.text('Or continue with'), findsOneWidget);
        expect(find.text('Nested Preferences'), findsOneWidget);

        // Verify legend vs label variant font sizes.
        final legendStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Payment Method'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        final labelLegendStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Nested Preferences'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        expect(legendStyle.fontSize, 16.0);
        expect(labelLegendStyle.fontSize, 14.0);
      },
    );

    testWidgets(
      'supports vertical, horizontal, and container-aware responsive orientations',
      (tester) async {
        // Horizontal layout places checkbox and content side by side.
        await pumpShadApp(
          tester,
          const SizedBox(
            width: 400,
            child: ShadField(
              orientation: ShadFieldOrientation.horizontal,
              children: [
                ShadCheckbox(key: ValueKey('h-check'), defaultChecked: true),
                ShadFieldContent(
                  key: ValueKey('h-content'),
                  children: [
                    ShadFieldTitle(text: 'Sync folders'),
                    ShadFieldDescription(
                      text: 'Keep files synced across devices.',
                    ),
                  ],
                ),
              ],
            ),
          ),
        );

        final checkRect = tester.getRect(find.byKey(const ValueKey('h-check')));
        final contentRect = tester.getRect(
          find.byKey(const ValueKey('h-content')),
        );
        expect(contentRect.left, greaterThan(checkRect.right));

        // Responsive layout stacks vertically below breakpoint and horizontally at/above.
        Widget buildResponsive(double width) {
          return Center(
            child: SizedBox(
              width: width,
              child: const ShadFieldGroup(
                responsiveBreakpoint: 400.0,
                children: [
                  ShadField(
                    orientation: ShadFieldOrientation.responsive,
                    children: [
                      ShadFieldContent(
                        key: ValueKey('r-content'),
                        children: [
                          ShadFieldLabel(text: 'Name'),
                          ShadFieldDescription(text: 'Your display name.'),
                        ],
                      ),
                      ShadInput(key: ValueKey('r-input'), placeholder: 'Ada'),
                    ],
                  ),
                ],
              ),
            ),
          );
        }

        await pumpShadApp(tester, buildResponsive(300.0));
        var rContent = tester.getRect(find.byKey(const ValueKey('r-content')));
        var rInput = tester.getRect(find.byKey(const ValueKey('r-input')));
        expect(rInput.top, greaterThanOrEqualTo(rContent.bottom));

        await pumpShadApp(tester, buildResponsive(500.0));
        rContent = tester.getRect(find.byKey(const ValueKey('r-content')));
        rInput = tester.getRect(find.byKey(const ValueKey('r-input')));
        expect(rInput.left, greaterThan(rContent.right));
      },
    );

    testWidgets(
      'invalid propagates destructive styling and disabled dims & blocks taps',
      (tester) async {
        var tapped = 0;
        const theme = ShadThemeData.light();

        await pumpShadApp(
          tester,
          Column(
            children: [
              const ShadField(
                invalid: true,
                children: [
                  ShadFieldLabel(text: 'Email'),
                  ShadFieldTitle(text: 'Account Email'),
                  ShadFieldError(message: 'Enter a valid email.'),
                ],
              ),
              ShadField(
                disabled: true,
                children: [
                  ShadFieldLabel(text: 'Disabled Label', onTap: () => tapped++),
                ],
              ),
            ],
          ),
          theme: theme,
        );

        final emailStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Email'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        expect(emailStyle.color, theme.colors.destructive);

        final titleStyle = tester
            .widget<DefaultTextStyle>(
              find
                  .ancestor(
                    of: find.text('Account Email'),
                    matching: find.byType(DefaultTextStyle),
                  )
                  .first,
            )
            .style;
        expect(titleStyle.color, theme.colors.destructive);

        expect(find.text('Enter a valid email.'), findsOneWidget);

        await tester.tap(find.text('Disabled Label'), warnIfMissed: false);
        await tester.pump();
        expect(tapped, 0);
      },
    );

    testWidgets('ShadFieldError deduplicates errors and renders bullet list', (
      tester,
    ) async {
      // Empty / null errors render nothing.
      await pumpShadApp(
        tester,
        const ShadFieldError(errors: [null, '', '   ']),
      );
      expect(find.byType(Text), findsNothing);

      // Single unique message after deduplication renders without bullets.
      await pumpShadApp(
        tester,
        const ShadFieldError(
          errors: [
            'Required field',
            {'message': 'Required field'},
            null,
          ],
        ),
      );
      expect(find.text('Required field'), findsOneWidget);
      expect(find.text('•'), findsNothing);

      // Multiple unique messages render a bulleted list preserving order.
      await pumpShadApp(
        tester,
        const ShadFieldError(
          errors: [
            'At least 8 characters',
            'Must contain a number',
            'At least 8 characters',
            {'message': 'Must contain a symbol'},
          ],
        ),
      );
      expect(find.text('At least 8 characters'), findsOneWidget);
      expect(find.text('Must contain a number'), findsOneWidget);
      expect(find.text('Must contain a symbol'), findsOneWidget);
      expect(find.text('•'), findsNWidgets(3));

      // Custom child overrides message/errors.
      await pumpShadApp(
        tester,
        const ShadFieldError(
          message: 'Ignored',
          child: Text('Custom Error Widget'),
        ),
      );
      expect(find.text('Custom Error Widget'), findsOneWidget);
      expect(find.text('Ignored'), findsNothing);
    });

    testWidgets('supports Choice Card pattern and RTL horizontal layout', (
      tester,
    ) async {
      var selected = false;
      await pumpShadApp(
        tester,
        StatefulBuilder(
          builder: (context, setState) {
            return SizedBox(
              width: 320,
              child: ShadFieldLabel(
                selected: selected,
                onTap: () => setState(() => selected = !selected),
                child: const ShadField(
                  orientation: ShadFieldOrientation.horizontal,
                  children: [
                    ShadFieldContent(
                      key: ValueKey('rtl-card-content'),
                      children: [
                        ShadFieldTitle(text: 'Kubernetes'),
                        ShadFieldDescription(text: 'Run GPU workloads.'),
                      ],
                    ),
                    ShadCheckbox(key: ValueKey('rtl-card-check')),
                  ],
                ),
              ),
            );
          },
        ),
        textDirection: TextDirection.rtl,
      );

      // In RTL, FieldContent (inline-start) sits to the right of Checkbox.
      final contentRect = tester.getRect(
        find.byKey(const ValueKey('rtl-card-content')),
      );
      final checkRect = tester.getRect(
        find.byKey(const ValueKey('rtl-card-check')),
      );
      expect(contentRect.left, greaterThan(checkRect.right));

      await tester.tap(find.text('Kubernetes'));
      await tester.pump();
      expect(selected, isTrue);
    });
  });
}
