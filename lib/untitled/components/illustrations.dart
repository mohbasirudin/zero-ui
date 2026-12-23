import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';

import '../foundations/uui_icon.dart';
import '../foundations/uui_svg.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_theme.dart';

part 'illustrations.g.dart';

/// Untitled UI illustration artwork.
enum UuiIllustrationType { box, cloud, documents, creditCard }

/// Illustration sizes.
enum UuiIllustrationSize { sm, md, lg }

/// Untitled UI `Illustration`: themed empty-state artwork with an optional
/// frosted icon badge on top.
///
/// The colors follow the active [UuiTheme], so the artwork adapts to light
/// and dark mode.
class UuiIllustration extends StatelessWidget {
  const UuiIllustration({
    super.key,
    required this.type,
    this.size = UuiIllustrationSize.lg,
    this.icon,
    this.showIcon = true,
    this.semanticLabel,
  });

  final UuiIllustrationType type;
  final UuiIllustrationSize size;

  /// Icon inside the frosted badge. Defaults to the illustration's own icon
  /// (upload cloud, search, or alert).
  final Widget? icon;

  /// Shows the frosted icon badge.
  final bool showIcon;
  final String? semanticLabel;

  (Rect, List<UuiSvgLayer>) _art(UuiColorScheme c) => switch ((type, size)) {
    (UuiIllustrationType.box, UuiIllustrationSize.sm) => (
      _illBoxSmViewBox,
      _illBoxSm(c, false),
    ),
    (UuiIllustrationType.box, UuiIllustrationSize.md) => (
      _illBoxMdViewBox,
      _illBoxMd(c, false),
    ),
    (UuiIllustrationType.box, UuiIllustrationSize.lg) => (
      _illBoxLgViewBox,
      _illBoxLg(c, false),
    ),
    (UuiIllustrationType.cloud, UuiIllustrationSize.sm) => (
      _illCloudSmViewBox,
      _illCloudSm(c, false),
    ),
    (UuiIllustrationType.cloud, UuiIllustrationSize.md) => (
      _illCloudMdViewBox,
      _illCloudMd(c, false),
    ),
    (UuiIllustrationType.cloud, UuiIllustrationSize.lg) => (
      _illCloudLgViewBox,
      _illCloudLg(c, false),
    ),
    (UuiIllustrationType.documents, UuiIllustrationSize.sm) => (
      _illDocumentsSmViewBox,
      _illDocumentsSm(c, false),
    ),
    (UuiIllustrationType.documents, UuiIllustrationSize.md) => (
      _illDocumentsMdViewBox,
      _illDocumentsMd(c, false),
    ),
    (UuiIllustrationType.documents, UuiIllustrationSize.lg) => (
      _illDocumentsLgViewBox,
      _illDocumentsLg(c, false),
    ),
    (UuiIllustrationType.creditCard, UuiIllustrationSize.sm) => (
      _illCreditCardSmViewBox,
      _illCreditCardSm(c, false),
    ),
    (UuiIllustrationType.creditCard, UuiIllustrationSize.md) => (
      _illCreditCardMdViewBox,
      _illCreditCardMd(c, false),
    ),
    (UuiIllustrationType.creditCard, UuiIllustrationSize.lg) => (
      _illCreditCardLgViewBox,
      _illCreditCardLg(c, false),
    ),
  };

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (viewBox, layers) = _art(c);
    final (badge, iconSize, bottom) = switch (size) {
      UuiIllustrationSize.sm => (48.0, 24.0, 8.0),
      UuiIllustrationSize.md => (56.0, 28.0, 12.0),
      UuiIllustrationSize.lg => (56.0, 28.0, 20.0),
    };
    final defaultIcon = switch (type) {
      UuiIllustrationType.cloud => UuiIcons.searchLg,
      UuiIllustrationType.creditCard => UuiIcons.alertCircle,
      _ => UuiIcons.uploadCloud02,
    };

    return Semantics(
      label: semanticLabel,
      image: semanticLabel != null,
      child: FittedBox(
        child: SizedBox(
          width: viewBox.width,
          height: viewBox.height,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned.fill(
                child: UuiSvg(layers: layers, viewBox: viewBox),
              ),
              if (showIcon)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: bottom,
                  child: Center(
                    child: ClipOval(
                      child: BackdropFilter(
                        filter: ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4),
                        child: Container(
                          width: badge,
                          height: badge,
                          alignment: Alignment.center,
                          color: c.alphaBlack.withValues(
                            alpha: c.alphaBlack.a * 0.2,
                          ),
                          child: IconTheme.merge(
                            data: IconThemeData(
                              size: iconSize,
                              color: c.fgWhite,
                            ),
                            child: icon ?? UuiIcon(defaultIcon),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
