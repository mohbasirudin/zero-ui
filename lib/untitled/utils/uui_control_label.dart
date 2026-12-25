import 'package:flutter/widgets.dart';

import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';

/// Lays out a checkbox, radio, or toggle [control] next to an optional
/// [label] and [hint], following the Untitled UI `sm`/`md` text sizes.
class UuiControlLabel extends StatelessWidget {
  const UuiControlLabel({
    super.key,
    required this.control,
    this.label,
    this.hint,
    this.large = false,
    this.controlTopPadding = 2,
  });

  final Widget control;
  final Widget? label;
  final Widget? hint;

  /// `md` size: 12px gap and `text-md` (otherwise 8px and `text-sm`).
  final bool large;
  final double controlTopPadding;

  @override
  Widget build(BuildContext context) {
    if (label == null && hint == null) return control;
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final style = large ? theme.typography.md : theme.typography.sm;
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: large ? 12 : 8,
      children: [
        Padding(
          padding: EdgeInsets.only(top: controlTopPadding),
          child: control,
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: large ? 2 : 0,
            children: [
              if (label != null)
                DefaultTextStyle.merge(
                  style: style.medium.withColor(c.textSecondary),
                  child: label!,
                ),
              if (hint != null)
                DefaultTextStyle.merge(
                  style: style.withColor(c.textTertiary),
                  child: hint!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}
