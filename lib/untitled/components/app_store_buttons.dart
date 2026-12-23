import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_svg.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_theme.dart';
import '../utils/uui_decorations.dart';

part 'app_store_badges.g.dart';

/// Mobile app stores supported by [UuiAppStoreButton].
enum UuiAppStore {
  googlePlay('Get it on Google Play'),
  appStore('Download on the App Store'),
  galaxyStore('Available on Galaxy Store'),
  appGallery('Explore it on AppGallery');

  const UuiAppStore(this.label);

  /// Accessibility label of the badge.
  final String label;
}

/// App store badge sizes (`md` = 40px tall, `lg` = 44px tall).
enum UuiAppStoreButtonSize { md, lg }

/// Untitled UI mobile app store badge buttons.
///
/// The default style is the official black badge; [outline] renders the
/// single-color outlined badge in `fg-primary`.
class UuiAppStoreButton extends StatelessWidget {
  const UuiAppStoreButton({
    super.key,
    required this.store,
    this.onPressed,
    this.size = UuiAppStoreButtonSize.md,
    this.outline = false,
    this.whiteBorder = false,
    this.focusNode,
  });

  final UuiAppStore store;
  final VoidCallback? onPressed;
  final UuiAppStoreButtonSize size;

  /// Single-color outlined badge.
  final bool outline;

  /// Google Play badge with a white border (`GooglePlayWhiteButton`).
  final bool whiteBorder;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (Rect viewBox, List<UuiSvgLayer> layers) = switch ((store, outline)) {
      (UuiAppStore.googlePlay, false) =>
        whiteBorder
            ? (
                _storeGooglePlayWhiteButtonViewBox,
                _storeGooglePlayWhiteButton(c, true),
              )
            : (_storeGooglePlayButtonViewBox, _storeGooglePlayButton(c, true)),
      (UuiAppStore.appStore, false) => (
        _storeAppStoreButtonViewBox,
        _storeAppStoreButton(c, true),
      ),
      (UuiAppStore.galaxyStore, false) => (
        _storeGalaxyStoreButtonViewBox,
        _storeGalaxyStoreButton(c, true),
      ),
      (UuiAppStore.appGallery, false) => (
        _storeAppGalleryButtonViewBox,
        _storeAppGalleryButton(c, true),
      ),
      (UuiAppStore.googlePlay, true) => (
        _storeOutlineGooglePlayButtonViewBox,
        _storeOutlineGooglePlayButton(c, true),
      ),
      (UuiAppStore.appStore, true) => (
        _storeOutlineAppStoreButtonViewBox,
        _storeOutlineAppStoreButton(c, true),
      ),
      (UuiAppStore.galaxyStore, true) => (
        _storeOutlineGalaxyStoreButtonViewBox,
        _storeOutlineGalaxyStoreButton(c, true),
      ),
      (UuiAppStore.appGallery, true) => (
        _storeOutlineAppGalleryButtonViewBox,
        _storeOutlineAppGalleryButton(c, true),
      ),
    };
    final height = size == UuiAppStoreButtonSize.md ? 40.0 : 44.0;
    final width = height * viewBox.width / viewBox.height;
    final radius = BorderRadius.circular(7);

    return ShadInteractive(
      enabled: onPressed != null,
      onTap: onPressed,
      focusNode: focusNode,
      semanticButton: true,
      semanticLabel: store.label,
      builder: (context, state) {
        Widget badge = UuiSvg(
          layers: layers,
          viewBox: viewBox,
          width: width,
          height: height,
          color: c.fgPrimary,
          fit: BoxFit.fill,
        );
        badge = DecoratedBox(
          decoration: BoxDecoration(
            color: outline ? null : const Color(0xFF000000),
            borderRadius: radius,
          ),
          child: CustomPaint(
            foregroundPainter: UuiSurfacePainter(
              borderRadius: radius,
              ringColor: outline ? c.fgPrimary : c.appStoreBadgeBorder,
            ),
            child: badge,
          ),
        );
        return UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: badge,
        );
      },
    );
  }
}
