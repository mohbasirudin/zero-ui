import 'package:flutter/widgets.dart';
import 'package:zero_ui/zero_ui.dart';

/// Metadata + live interactive widget builder for a single shadcn component demo.
class ShowcaseEntry {
  const ShowcaseEntry({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.builder,
  });

  final String id;
  final String title;
  final String category;
  final String description;
  final WidgetBuilder builder;
}

/// Renders a [ShowcaseEntry] inside a styled [ShadCard] with component title,
/// slug badge, description, and responsive content container.
class ShowcaseSection extends StatelessWidget {
  const ShowcaseSection({super.key, required this.entry});

  final ShowcaseEntry entry;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    return ShadCard(
      header: ShadCardHeader(
        title: ShadCardTitle(child: Text(entry.title)),
        description: ShadCardDescription(child: Text(entry.description)),
        // The slug badge is decorative; drop it on phones so long ids never
        // squeeze the title.
        action: MediaQuery.sizeOf(context).width < 600
            ? null
            : ShadCardAction(
                child: ShadBadge(
                  variant: ShadBadgeVariant.secondary,
                  child: Text(entry.id),
                ),
              ),
        showBorder: true,
      ),
      content: ShadCardContent(
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.only(top: 12),
          child: DefaultTextStyle.merge(
            style: theme.typography.resolve(
              theme.typography.body,
              color: theme.colors.foreground,
            ),
            child: entry.builder(context),
          ),
        ),
      ),
    );
  }
}
