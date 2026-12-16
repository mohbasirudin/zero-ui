import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

import '../widgets/showcase_section.dart';

List<ShowcaseEntry> buildCorePrimitivesEntries() {
  return [
    ShowcaseEntry(
      id: 'aspect-ratio',
      title: 'Aspect Ratio',
      category: 'Core & Layout',
      description: 'Displays content constrained to a fixed aspect ratio.',
      builder: (context) {
        final theme = ShadTheme.of(context);
        return SizedBox(
          width: 260,
          child: ShadAspectRatio(
            ratio: 16 / 9,
            borderRadius: theme.radii.borderRadiusMd,
            backgroundColor: theme.colors.muted,
            child: Center(
              child: ShadMuted('16 : 9 Container'),
            ),
          ),
        );
      },
    ),
    ShowcaseEntry(
      id: 'avatar',
      title: 'Avatar',
      category: 'Core & Layout',
      description: 'Circular user representation with fallback, status badge, and group stack.',
      builder: (context) {
        final theme = ShadTheme.of(context);
        return Wrap(
          spacing: 16,
          runSpacing: 12,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ShadAvatar(
              size: ShadAvatarSize.lg,
              fallback: const ShadAvatarFallback(child: Text('ZR')),
              badge: ShadAvatarBadge(
                backgroundColor: theme.colors.success,
              ),
            ),
            const ShadAvatarGroup(
              children: [
                ShadAvatar(
                  size: ShadAvatarSize.sm,
                  fallback: ShadAvatarFallback(child: Text('AL')),
                ),
                ShadAvatar(
                  size: ShadAvatarSize.sm,
                  fallback: ShadAvatarFallback(child: Text('BK')),
                ),
                ShadAvatar(
                  size: ShadAvatarSize.sm,
                  fallback: ShadAvatarFallback(child: Text('CN')),
                ),
                ShadAvatarGroupCount(
                  size: ShadAvatarSize.sm,
                  child: Text('+4'),
                ),
              ],
            ),
          ],
        );
      },
    ),
    ShowcaseEntry(
      id: 'badge',
      title: 'Badge',
      category: 'Core & Layout',
      description: 'Status pills across default, secondary, outline, destructive, ghost, and link variants.',
      builder: (_) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: const [
          ShadBadge(child: Text('Default')),
          ShadBadge(
            variant: ShadBadgeVariant.secondary,
            leading: ShadIcon(ShadIconData.checkCircle, size: 12),
            child: Text('Verified'),
          ),
          ShadBadge(
            variant: ShadBadgeVariant.outline,
            child: Text('Outline'),
          ),
          ShadBadge(
            variant: ShadBadgeVariant.destructive,
            child: Text('Error'),
          ),
          ShadBadge(
            variant: ShadBadgeVariant.ghost,
            child: Text('Ghost'),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'button',
      title: 'Button',
      category: 'Core & Layout',
      description: 'Interactive buttons with 6 variants, 8 sizes, icons, and loading spinner.',
      builder: (_) => const _ButtonShowcase(),
    ),
    ShowcaseEntry(
      id: 'card',
      title: 'Card',
      category: 'Core & Layout',
      description: 'Structured surface with header, action slot, content, and footer.',
      builder: (_) => ShadCard(
        size: ShadCardSize.sm,
        header: ShadCardHeader(
          title: const ShadCardTitle(child: Text('Create project')),
          description: const ShadCardDescription(
            child: Text('Deploy your new project in one click.'),
          ),
          action: ShadCardAction(
            child: ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.xs,
              onPressed: () {},
              child: const Text('Docs'),
            ),
          ),
        ),
        content: const ShadCardContent(
          child: Text('Clean card spacing and optional muted footer.'),
        ),
        footer: ShadCardFooter(
          showBorder: true,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            ShadButton(
              variant: ShadButtonVariant.outline,
              size: ShadButtonSize.sm,
              onPressed: () {},
              child: const Text('Cancel'),
            ),
            ShadButton(
              size: ShadButtonSize.sm,
              onPressed: () {},
              child: const Text('Deploy'),
            ),
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'direction',
      title: 'Direction',
      category: 'Core & Layout',
      description: 'Provides explicit LTR/RTL reading direction to any subtree.',
      builder: (_) => ShadDirectionProvider(
        dir: TextDirection.rtl,
        child: Builder(
          builder: (context) {
            final isRtl = ShadDirection.isRtl(context);
            return Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                ShadBadge(
                  variant: ShadBadgeVariant.outline,
                  child: Text(isRtl ? 'RTL Active' : 'LTR Active'),
                ),
                ShadButton(
                  size: ShadButtonSize.sm,
                  variant: ShadButtonVariant.outline,
                  trailing: const ShadIcon(ShadIconData.arrowRight, size: 14),
                  onPressed: () {},
                  child: const Text('إرسال'),
                ),
              ],
            );
          },
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'empty',
      title: 'Empty',
      category: 'Core & Layout',
      description: 'Placeholder state with icon media, title, description, and actions.',
      builder: (_) => ShadEmpty(
        dashed: true,
        children: [
          const ShadEmptyHeader(
            children: [
              ShadEmptyMedia(
                variant: ShadEmptyMediaVariant.icon,
                child: ShadIcon(ShadIconData.file),
              ),
              ShadEmptyTitle(text: 'No Projects Found'),
              ShadEmptyDescription(
                text: 'You have not created any projects yet. Start one now.',
              ),
            ],
          ),
          ShadEmptyContent(
            children: [
              ShadButton(
                size: ShadButtonSize.sm,
                onPressed: () {},
                child: const Text('Create Project'),
              ),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'kbd',
      title: 'Kbd',
      category: 'Core & Layout',
      description: 'Keyboard shortcut keycaps and grouped combinations.',
      builder: (_) => const Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          ShadKbdGroup(
            children: [
              ShadKbd(text: '⌘'),
              ShadKbd(text: 'K'),
            ],
          ),
          ShadKbdGroup(
            separator: Text('+'),
            children: [
              ShadKbd(text: 'Ctrl'),
              ShadKbd(text: 'B'),
            ],
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'label',
      title: 'Label',
      category: 'Core & Layout',
      description: 'Accessible form labels with required indicator and disabled styling.',
      builder: (_) => const Wrap(
        spacing: 16,
        children: [
          ShadLabel(text: 'Email Address', required: true),
          ShadLabel(text: 'Disabled Label', disabled: true),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'scroll-area',
      title: 'Scroll Area',
      category: 'Core & Layout',
      description: 'Scrollable viewport with pill ShadScrollBar and optional edge fade.',
      builder: (_) => ShadScrollArea(
        height: 140,
        width: 280,
        bordered: true,
        fade: true,
        thumbVisibility: true,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ShadSmall('Tags'),
            const SizedBox(height: 8),
            for (var i = 1; i <= 15; i++) ...[
              Text('v1.0.$i — Release snapshot'),
              if (i < 15) const ShadSeparator(margin: EdgeInsets.symmetric(vertical: 6)),
            ],
          ],
        ),
      ),
    ),
    ShowcaseEntry(
      id: 'separator',
      title: 'Separator',
      category: 'Core & Layout',
      description: 'Horizontal and vertical dividers.',
      builder: (_) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const ShadSmall('zero_ui Design System'),
          const ShadMuted('Pure widgets.dart shadcn components.'),
          const ShadSeparator(margin: EdgeInsets.symmetric(vertical: 10)),
          SizedBox(
            height: 20,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 12,
              children: const [
                Text('Blog'),
                ShadSeparator.vertical(),
                Text('Docs'),
                ShadSeparator.vertical(),
                Text('Source'),
              ],
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'skeleton',
      title: 'Skeleton',
      category: 'Core & Layout',
      description: 'Animated pulse placeholders for loading cards and avatars.',
      builder: (_) => Row(
        spacing: 12,
        children: [
          const ShadSkeleton(
            width: 44,
            height: 44,
            shape: BoxShape.circle,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: const [
                ShadSkeleton(width: 180, height: 14),
                ShadSkeleton(width: 120, height: 14),
              ],
            ),
          ),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'spinner',
      title: 'Spinner',
      category: 'Core & Layout',
      description: 'Smooth rotating loading indicator.',
      builder: (_) => const Row(
        spacing: 16,
        children: [
          ShadSpinner(size: 16),
          ShadSpinner(size: 24),
          ShadSpinner(size: 32, strokeWidth: 2.5),
        ],
      ),
    ),
    ShowcaseEntry(
      id: 'typography',
      title: 'Typography',
      category: 'Core & Layout',
      description: 'Headings, lead, paragraph, blockquote, inline code, lists, and table.',
      builder: (_) => const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          ShadH3('Shadcn Typography'),
          ShadLead('Clear hierarchy across headings, prose, and inline code.'),
          ShadInlineCode('ShadTheme.of(context)'),
          ShadBlockquote('Everything is built on pure flutter/widgets.dart.'),
          ShadList(
            type: ShadListType.ordered,
            children: [
              Text('Responsive layout tokens'),
              Text('Automatic light and dark contrast'),
            ],
          ),
        ],
      ),
    ),
  ];
}

class _ButtonShowcase extends StatefulWidget {
  const _ButtonShowcase();

  @override
  State<_ButtonShowcase> createState() => _ButtonShowcaseState();
}

class _ButtonShowcaseState extends State<_ButtonShowcase> {
  int _clicks = 0;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ShadButton(
          onPressed: () => setState(() => _clicks++),
          child: Text('Primary ($_clicks)'),
        ),
        ShadButton(
          variant: ShadButtonVariant.outline,
          leading: const ShadIcon(ShadIconData.plus, size: 14),
          onPressed: () {},
          child: const Text('Outline'),
        ),
        ShadButton(
          variant: ShadButtonVariant.secondary,
          size: ShadButtonSize.sm,
          onPressed: () {},
          child: const Text('Secondary'),
        ),
        ShadButton(
          variant: ShadButtonVariant.ghost,
          onPressed: () {},
          child: const Text('Ghost'),
        ),
        ShadButton(
          variant: ShadButtonVariant.destructive,
          onPressed: () {},
          child: const Text('Destructive'),
        ),
        ShadButton(
          variant: ShadButtonVariant.link,
          onPressed: () {},
          child: const Text('Link'),
        ),
        ShadButton(
          variant: ShadButtonVariant.outline,
          loading: true,
          onPressed: () {},
          child: const Text('Loading'),
        ),
      ],
    );
  }
}
