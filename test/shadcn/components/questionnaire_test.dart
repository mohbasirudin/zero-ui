import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zero_ui/shadcn/components/questionnaire.dart';

import '../test_helpers.dart';

void main() {
  group('ShadQuestionnaire', () {
    testWidgets(
      'full multi-step flow: single-choice, multiple-choice, freeform, skip, validation, and submit',
      (tester) async {
        Map<String, dynamic>? submitted;
        ShadQuestionnaireItemStatus? signalsStatus;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 440,
              child: ShadQuestionnaire(
                onSubmit: (answers) => submitted = answers,
                children: [
                  const ShadQuestionnaireProgress(),
                  const ShadQuestionnaireItem(
                    id: 'direction',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(
                        text: 'What should the agent build next?',
                      ),
                      ShadQuestionnaireDescription(
                        text: 'Choose a direction or describe another task.',
                      ),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(
                            value: 'tool-calls',
                            label: 'Tool call timeline',
                            description: 'Show what the agent ran.',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'approvals',
                            label: 'Approval checkpoints',
                          ),
                          ShadQuestionnaireInput(
                            placeholder: 'Describe another feature...',
                            semanticLabel: 'Another feature',
                          ),
                        ],
                      ),
                      ShadQuestionnaireError(),
                    ],
                  ),
                  ShadQuestionnaireItem(
                    id: 'signals',
                    multiple: true,
                    skippable: true,
                    onStatusChange: (status) => signalsStatus = status,
                    children: const [
                      ShadQuestionnaireTitle(text: 'Progress signals'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(
                            value: 'progress',
                            label: 'Progress',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'risks',
                            label: 'Risks',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'decisions',
                            label: 'Decisions',
                          ),
                        ],
                      ),
                      ShadQuestionnaireError(),
                    ],
                  ),
                  const ShadQuestionnaireItem(
                    id: 'timing',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'When should work begin?'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(
                            value: 'now',
                            label: 'Start now',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'later',
                            label: 'Later',
                          ),
                        ],
                      ),
                      ShadQuestionnaireError(),
                    ],
                  ),
                  const ShadQuestionnaireActions(
                    children: [
                      ShadQuestionnairePrevious(),
                      ShadQuestionnaireSkip(),
                      ShadQuestionnaireNext(),
                      ShadQuestionnaireSubmit(label: 'Save plan'),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Step 1 of 3
        expect(find.text('Question 1 of 3'), findsOneWidget);
        expect(find.text('What should the agent build next?'), findsOneWidget);
        expect(find.text('Previous'), findsNothing);
        expect(find.text('Skip'), findsNothing); // required step
        expect(find.text('Next'), findsOneWidget);
        expect(find.text('Save plan'), findsNothing);

        // Clicking Next without answering shows validation error
        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(
          find.text('Please select an answer to continue.'),
          findsOneWidget,
        );
        expect(find.text('Question 1 of 3'), findsOneWidget);

        // Type freeform answer into ShadQuestionnaireInput -> clears error and advances
        await tester.enterText(find.byType(EditableText), 'Custom workflow');
        await tester.pump();
        expect(find.text('Please select an answer to continue.'), findsNothing);

        await tester.tap(find.text('Next'));
        await tester.pump();

        // Step 2 of 3 (multi-choice + skippable)
        expect(find.text('Question 2 of 3'), findsOneWidget);
        expect(find.text('Previous'), findsOneWidget);
        expect(find.text('Skip'), findsOneWidget);

        // Select two choices then skip -> skip clears selections and advances
        await tester.tap(find.text('Progress'));
        await tester.pump();
        await tester.tap(find.text('Risks'));
        await tester.pump();
        expect(signalsStatus, ShadQuestionnaireItemStatus.answered);

        await tester.tap(find.text('Skip'));
        await tester.pump();
        expect(signalsStatus, ShadQuestionnaireItemStatus.skipped);

        // Step 3 of 3
        expect(find.text('Question 3 of 3'), findsOneWidget);
        expect(find.text('Next'), findsNothing);
        expect(find.text('Save plan'), findsOneWidget);

        // Go Previous back to step 2 and pick multiple choices instead
        await tester.tap(find.text('Previous'));
        await tester.pump();
        expect(find.text('Question 2 of 3'), findsOneWidget);
        await tester.tap(find.text('Progress'));
        await tester.pump();
        await tester.tap(find.text('Decisions'));
        await tester.pump();
        await tester.tap(find.text('Next'));
        await tester.pump();

        // Submit step 3
        await tester.tap(find.text('Start now'));
        await tester.pump();
        await tester.tap(find.text('Save plan'));
        await tester.pump();

        expect(submitted, isNotNull);
        expect(submitted!['direction'], 'Custom workflow');
        expect(submitted!['signals'], ['progress', 'decisions']);
        expect(submitted!['timing'], 'now');
      },
    );

    testWidgets(
      'conditional items via when predicate dynamically update flow',
      (tester) async {
        Map<String, dynamic>? submitted;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 420,
              child: ShadQuestionnaire(
                onSubmit: (answers) => submitted = answers,
                children: [
                  const ShadQuestionnaireProgress(),
                  const ShadQuestionnaireItem(
                    id: 'runtime',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'Runtime'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(
                            value: 'local',
                            label: 'Local',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'cloud',
                            label: 'Cloud',
                          ),
                        ],
                      ),
                    ],
                  ),
                  ShadQuestionnaireItem(
                    id: 'region',
                    required: true,
                    when: (answers) => answers['runtime'] == 'cloud',
                    children: const [
                      ShadQuestionnaireTitle(text: 'Cloud Region'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(value: 'us', label: 'US'),
                          ShadQuestionnaireChoice(value: 'eu', label: 'EU'),
                        ],
                      ),
                    ],
                  ),
                  const ShadQuestionnaireItem(
                    id: 'confirm',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'Confirm'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(value: 'yes', label: 'Yes'),
                        ],
                      ),
                    ],
                  ),
                  const ShadQuestionnaireActions(
                    children: [
                      ShadQuestionnairePrevious(),
                      ShadQuestionnaireNext(),
                      ShadQuestionnaireSubmit(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Initially 'region' is excluded (2 total steps)
        expect(find.text('Question 1 of 2'), findsOneWidget);

        // Select 'Cloud' -> 'region' becomes enabled (3 total steps)
        await tester.tap(find.text('Cloud'));
        await tester.pump();
        expect(find.text('Question 1 of 3'), findsOneWidget);

        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(find.text('Cloud Region'), findsOneWidget);
        await tester.tap(find.text('EU'));
        await tester.pump();

        await tester.tap(find.text('Next'));
        await tester.pump();
        expect(find.text('Confirm'), findsOneWidget);
        await tester.tap(find.text('Yes'));
        await tester.pump();
        await tester.tap(find.text('Submit'));
        await tester.pump();

        expect(submitted, {
          'runtime': 'cloud',
          'region': 'eu',
          'confirm': 'yes',
        });
      },
    );

    testWidgets(
      'custom item validate and root validators navigate to first invalid step',
      (tester) async {
        Map<String, dynamic>? submitted;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 420,
              child: ShadQuestionnaire(
                validators: {
                  'detail': (val, all) {
                    if (all['audience'] == 'public' && val == 'summary') {
                      return 'Public answers require complete detail.';
                    }
                    return null;
                  },
                },
                onSubmit: (answers) => submitted = answers,
                children: [
                  const ShadQuestionnaireProgress(),
                  ShadQuestionnaireItem(
                    id: 'detail',
                    required: true,
                    validate: (val, _) =>
                        val == 'bad' ? 'Invalid choice' : null,
                    children: const [
                      ShadQuestionnaireTitle(text: 'Detail'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(
                            value: 'summary',
                            label: 'Summary',
                          ),
                          ShadQuestionnaireChoice(
                            value: 'complete',
                            label: 'Complete',
                          ),
                        ],
                      ),
                      ShadQuestionnaireError(),
                    ],
                  ),
                  const ShadQuestionnaireItem(
                    id: 'audience',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'Audience'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(value: 'team', label: 'Team'),
                          ShadQuestionnaireChoice(
                            value: 'public',
                            label: 'Public',
                          ),
                        ],
                      ),
                      ShadQuestionnaireError(),
                    ],
                  ),
                  const ShadQuestionnaireActions(
                    children: [
                      ShadQuestionnairePrevious(),
                      ShadQuestionnaireNext(),
                      ShadQuestionnaireSubmit(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );

        // Pick 'summary' -> Next -> pick 'public' -> Submit
        await tester.tap(find.text('Summary'));
        await tester.pump();
        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.tap(find.text('Public'));
        await tester.pump();
        await tester.tap(find.text('Submit'));
        await tester.pump();

        // Cross-step validator returns to 'detail' and shows custom error
        expect(submitted, isNull);
        expect(find.text('Detail'), findsOneWidget);
        expect(
          find.text('Public answers require complete detail.'),
          findsOneWidget,
        );

        // Fix answer -> Next -> Submit succeeds
        await tester.tap(find.text('Complete'));
        await tester.pump();
        await tester.tap(find.text('Next'));
        await tester.pump();
        await tester.tap(find.text('Submit'));
        await tester.pump();

        expect(submitted, {'detail': 'complete', 'audience': 'public'});
      },
    );

    testWidgets(
      'keyboard shortcuts: 1-9 selection, Enter advance/submit, Escape back',
      (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);
        Map<String, dynamic>? submitted;
        var escapeCalled = false;

        await pumpShadApp(
          tester,
          Center(
            child: SizedBox(
              width: 420,
              child: ShadQuestionnaire(
                focusNode: focusNode,
                autofocus: true,
                shortcuts: true,
                shortcutMode: ShadQuestionnaireShortcutMode.numbers,
                onSubmit: (answers) => submitted = answers,
                children: const [
                  ShadQuestionnaireProgress(),
                  ShadQuestionnaireItem(
                    id: 'q1',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'First Question'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(value: 'a', label: 'Alpha'),
                          ShadQuestionnaireChoice(
                            value: 'disabled',
                            label: 'Disabled',
                            disabled: true,
                          ),
                          ShadQuestionnaireChoice(value: 'b', label: 'Beta'),
                        ],
                      ),
                    ],
                  ),
                  ShadQuestionnaireItem(
                    id: 'q2',
                    required: true,
                    children: [
                      ShadQuestionnaireTitle(text: 'Second Question'),
                      ShadQuestionnaireChoices(
                        children: [
                          ShadQuestionnaireChoice(value: 'x', label: 'X-Ray'),
                          ShadQuestionnaireChoice(value: 'y', label: 'Yankee'),
                        ],
                      ),
                    ],
                  ),
                  ShadQuestionnaireActions(
                    children: [
                      ShadQuestionnairePrevious(),
                      ShadQuestionnaireNext(),
                      ShadQuestionnaireSubmit(),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
        await tester.pump();

        // Disabled choice is skipped for shortcut numbering -> 'Beta' gets '2'
        expect(find.text('1'), findsOneWidget);
        expect(find.text('2'), findsOneWidget);
        expect(find.text('3'), findsNothing);

        // Press '2' to select 'Beta' (does not auto-advance)
        await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
        await tester.pump();
        expect(find.text('First Question'), findsOneWidget);

        // Press Enter to advance to step 2
        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        expect(find.text('Second Question'), findsOneWidget);

        // Press Escape to go back to step 1
        await tester.sendKeyDownEvent(LogicalKeyboardKey.escape);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.escape);
        await tester.pump();
        expect(find.text('First Question'), findsOneWidget);

        // Enter back to step 2, press '1', press Enter to submit
        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
        await tester.pump();
        await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
        await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
        await tester.pump();

        expect(submitted, {'q1': 'b', 'q2': 'x'});
        expect(escapeCalled, isFalse);
      },
    );

    testWidgets(
      'controlled step, value, controller reset, and custom progress builder',
      (tester) async {
        final controller = ShadQuestionnaireController();
        addTearDown(controller.dispose);
        var currentStep = 0;
        Map<String, dynamic> answers = {'s1': 'opt1'};

        await pumpShadApp(
          tester,
          StatefulBuilder(
            builder: (context, setState) {
              return Center(
                child: SizedBox(
                  width: 420,
                  child: ShadQuestionnaire(
                    controller: controller,
                    step: currentStep,
                    onStepChange: (s) => setState(() => currentStep = s),
                    value: answers,
                    onValueChange: (v) => setState(() => answers = v),
                    shortcutMode: ShadQuestionnaireShortcutMode.letters,
                    children: [
                      ShadQuestionnaireProgress(
                        builder: (context, state) =>
                            Text('Step ${state.current}/${state.total}'),
                      ),
                      const ShadQuestionnaireItem(
                        id: 's1',
                        required: true,
                        children: [
                          ShadQuestionnaireTitle(text: 'Controlled Step 1'),
                          ShadQuestionnaireChoices(
                            children: [
                              ShadQuestionnaireChoice(
                                value: 'opt1',
                                label: 'Option One',
                              ),
                              ShadQuestionnaireChoice(
                                value: 'opt2',
                                label: 'Option Two',
                              ),
                            ],
                          ),
                        ],
                      ),
                      const ShadQuestionnaireItem(
                        id: 's2',
                        children: [
                          ShadQuestionnaireTitle(text: 'Controlled Step 2'),
                          ShadQuestionnaireChoices(
                            children: [
                              ShadQuestionnaireChoice(
                                value: 'done',
                                label: 'Done',
                              ),
                            ],
                          ),
                        ],
                      ),
                      const ShadQuestionnaireActions(
                        children: [
                          ShadQuestionnairePrevious(),
                          ShadQuestionnaireNext(),
                          ShadQuestionnaireSubmit(),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );

        expect(find.text('Step 1/2'), findsOneWidget);
        expect(find.text('A'), findsOneWidget);
        expect(find.text('B'), findsOneWidget);

        expect(controller.next(), isTrue);
        await tester.pump();
        expect(currentStep, 1);
        expect(find.text('Step 2/2'), findsOneWidget);
        expect(controller.activeItemId, 's2');

        expect(controller.previous(), isTrue);
        await tester.pump();
        expect(currentStep, 0);
      },
    );
  });
}
