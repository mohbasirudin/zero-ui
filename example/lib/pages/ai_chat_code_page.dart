import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildAiChatCodeEntries() {
  return [
    ShowcaseEntry(
      id: 'attachment',
      title: 'Attachment',
      category: 'AI, Chat & Code',
      description: 'File/image attachment cards with upload progress and quick actions.',
      builder: (_) => ShadAttachmentGroup(
        children: [
          ShadAttachment(
            state: ShadAttachmentState.done,
            children: [
              const ShadAttachmentMedia(
                child: ShadIcon(ShadIconData.file),
              ),
              const ShadAttachmentContent(
                children: [
                  ShadAttachmentTitle(text: 'architecture.pdf'),
                  ShadAttachmentDescription(text: '2.4 MB • Uploaded'),
                ],
              ),
              ShadAttachmentActions(
                children: [
                  ShadAttachmentAction(
                    onPressed: () {},
                    child: const ShadIcon(ShadIconData.download, size: 14),
                  ),
                ],
              ),
            ],
          ),
          const ShadAttachment(
            state: ShadAttachmentState.uploading,
            progress: 0.65,
            children: [
              ShadAttachmentMedia(
                child: ShadSpinner(size: 16),
              ),
              ShadAttachmentContent(
                children: [
                  ShadAttachmentTitle(text: 'screenshot.png'),
                  ShadAttachmentDescription(text: 'Uploading 65%...'),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'bubble',
      title: 'Bubble',
      category: 'AI, Chat & Code',
      description: 'Conversational message bubbles with grouping, alignment, and reactions.',
      builder: (_) => const ShadBubbleGroup(
        children: [
          ShadBubble(
            align: ShadBubbleAlign.start,
            variant: ShadBubbleVariant.muted,
            content: ShadBubbleContent(
              text: 'Hey! How is the Flutter shadcn library going?',
            ),
          ),
          ShadBubble(
            align: ShadBubbleAlign.end,
            variant: ShadBubbleVariant.defaultVariant,
            content: ShadBubbleContent(
              text: 'All 66 components are built and tested cleanly!',
            ),
            reactions: ShadBubbleReactions(
              isImageSemantics: true,
              semanticLabel: '2 reactions',
              children: [Text('🚀 2')],
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'code-block',
      title: 'Code Block',
      category: 'AI, Chat & Code',
      description: 'Syntax-highlighted code display with header, line numbers, and copy button.',
      builder: (_) {
        const sample = '''void main() {
  final greeting = 'Hello zero_ui!';
  print(greeting);
}''';
        return const ShadCodeBlock(
          children: [
            ShadCodeBlockHeader(
              title: ShadCodeBlockTitle(
                leading: ShadIcon(ShadIconData.code, size: 14),
                child: Text('main.dart'),
              ),
              actions: ShadCodeBlockActions(
                children: [ShadCodeBlockCopyButton(value: sample)],
              ),
            ),
            ShadCodeBlockContent(
              code: sample,
              language: 'dart',
              lineNumbers: true,
            ),
          ],
        );
      },
    ),
    ShowcaseEntry(
      id: 'marker',
      title: 'Marker',
      category: 'AI, Chat & Code',
      description: 'Inline status note, shimmer status, bordered row, or labeled separator.',
      builder: (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          ShadMarker(
            status: true,
            shimmer: true,
            children: [
              ShadMarkerIcon(child: ShadSpinner(size: 14)),
              ShadMarkerContent(text: 'Thinking through layout tokens...'),
            ],
          ),
          ShadMarker(
            variant: ShadMarkerVariant.separator,
            children: [
              ShadMarkerContent(text: 'Today'),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'message',
      title: 'Message',
      category: 'AI, Chat & Code',
      description: 'Conversation turn layout with avatar, header, bubble content, and footer.',
      builder: (_) => const ShadMessageGroup(
        children: [
          ShadMessage(
            align: ShadMessageAlign.start,
            avatar: ShadMessageAvatar(
              child: ShadAvatar(
                size: ShadAvatarSize.sm,
                fallback: ShadAvatarFallback(child: Text('AI')),
              ),
            ),
            content: ShadMessageContent(
              header: ShadMessageHeader(text: 'Assistant'),
              footer: ShadMessageFooter(text: 'Just now'),
              child: ShadBubble(
                variant: ShadBubbleVariant.muted,
                content: ShadBubbleContent(
                  text: 'Here is the responsive layout preview.',
                ),
              ),
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'message-scroller',
      title: 'Message Scroller',
      category: 'AI, Chat & Code',
      description: 'Chat scroll container with jump-to-bottom button and edge fade.',
      builder: (_) => const _MessageScrollerShowcase(),
    ),
    ShowcaseEntry(
      id: 'questionnaire',
      title: 'Questionnaire',
      category: 'AI, Chat & Code',
      description: 'Multi-step guided questionnaire with progress, choices, shortcuts, and submit.',
      builder: (_) => const _QuestionnaireShowcase(),
    ),
    ShowcaseEntry(
      id: 'trace',
      title: 'Trace',
      category: 'AI, Chat & Code',
      description: 'Agent reasoning, tool calls, and expandable step logs with shimmer status.',
      builder: (_) => const ShadTrace(
        children: [
          ShadTraceLine(
            status: ShadTraceStatus.none,
            icon: ShadTraceIcon(child: ShadIcon(ShadIconData.checkCircle)),
            title: ShadTraceTitle(text: 'Analyzed 66 component specs'),
            description: ShadTraceDescription(text: '0.8s'),
          ),
          ShadTraceLine(
            status: ShadTraceStatus.running,
            icon: ShadTraceIcon(child: ShadSpinner(size: 14)),
            title: ShadTraceTitle(text: 'Running widget verification'),
          ),
          ShadTraceCollapsible(
            trigger: ShadTraceCollapsibleTrigger(
              child: ShadTraceLine(
                icon: ShadTraceIcon(child: ShadIcon(ShadIconData.terminal)),
                title: ShadTraceTitle(text: 'Ran flutter test'),
                description: ShadTraceDescription(text: '344 passed'),
              ),
            ),
            content: ShadTraceCollapsibleContent(
              child: Text('All 344 tests passed with 0 analyzer issues.'),
            ),
          ),
        ],
      ),
    ),
  ];
}

class _MessageScrollerShowcase extends StatefulWidget {
  const _MessageScrollerShowcase();

  @override
  State<_MessageScrollerShowcase> createState() =>
      _MessageScrollerShowcaseState();
}

class _MessageScrollerShowcaseState extends State<_MessageScrollerShowcase> {
  final _controller = ShadMessageScrollerController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return SizedBox(
      height: 170,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: theme.radii.borderRadiusMd,
          border: Border.all(color: theme.colors.border),
        ),
        child: ShadMessageScroller(
          controller: _controller,
          viewport: ShadMessageScrollerViewport(
            scrollFade: true,
            child: ShadMessageScrollerContent(
              gap: 8,
              padding: const EdgeInsets.all(10),
              children: [
                for (var i = 1; i <= 12; i++)
                  ShadMessageScrollerItem(
                    messageId: 'msg-$i',
                    child: ShadBubble(
                      variant: ShadBubbleVariant.muted,
                      content: ShadBubbleContent(text: 'Transcript turn #$i'),
                    ),
                  ),
              ],
            ),
          ),
          button: const ShadMessageScrollerButton(),
        ),
      ),
    );
  }
}

class _QuestionnaireShowcase extends StatefulWidget {
  const _QuestionnaireShowcase();

  @override
  State<_QuestionnaireShowcase> createState() => _QuestionnaireShowcaseState();
}

class _QuestionnaireShowcaseState extends State<_QuestionnaireShowcase> {
  Map<String, dynamic>? _submitted;

  @override
  Widget build(BuildContext context) {
    if (_submitted != null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          ShadAlert(
            icon: const ShadIcon(ShadIconData.checkCircle),
            title: const ShadAlertTitle(child: Text('Submitted!')),
            description: ShadAlertDescription(
              child: Text('Answers: $_submitted'),
            ),
          ),
          ShadButton(
            variant: ShadButtonVariant.outline,
            size: ShadButtonSize.sm,
            onPressed: () => setState(() => _submitted = null),
            child: const Text('Restart'),
          ),
        ],
      );
    }

    return ShadQuestionnaire(
      onSubmit: (answers) => setState(() => _submitted = answers),
      children: [
        const ShadQuestionnaireProgress(),
        ShadQuestionnaireItem(
          id: 'platform',
          required: true,
          children: const [
            ShadQuestionnaireTitle(text: 'Target platform?'),
            ShadQuestionnaireChoices(
              children: [
                ShadQuestionnaireChoice(
                  value: 'mobile',
                  label: 'Mobile (iOS / Android)',
                  shortcut: '1',
                ),
                ShadQuestionnaireChoice(
                  value: 'desktop_web',
                  label: 'Desktop & Web',
                  shortcut: '2',
                ),
              ],
            ),
          ],
        ),
        ShadQuestionnaireItem(
          id: 'notes',
          skippable: true,
          children: const [
            ShadQuestionnaireTitle(text: 'Any feedback?'),
            ShadQuestionnaireInput(placeholder: 'Optional note...'),
          ],
        ),
        const ShadQuestionnaireActions(
          children: [
            ShadQuestionnairePrevious(),
            ShadQuestionnaireSkip(),
            ShadQuestionnaireNext(),
            ShadQuestionnaireSubmit(),
          ],
        ),
      ],
    );
  }
}
