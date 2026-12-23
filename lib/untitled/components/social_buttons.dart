import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_svg.dart';
import '../theme/uui_color_scheme.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';

part 'social_logos.g.dart';

/// Social sign-in providers supported by [UuiSocialButton].
enum UuiSocialProvider { google, facebook, apple, twitter, figma, dribbble }

/// How a [UuiSocialButton] applies the provider branding.
enum UuiSocialButtonTheme {
  /// Fills the button with the provider's brand color.
  brand,

  /// Neutral button with a full-color logo.
  color,

  /// Neutral button and logo.
  gray,
}

/// Social button sizes.
enum UuiSocialButtonSize { md, lg }

/// A provider logo used by [UuiSocialButton] (Google, Facebook, Apple, X,
/// Figma, Dribbble).
class UuiSocialLogo extends StatelessWidget {
  const UuiSocialLogo(
    this.provider, {
    super.key,
    this.size = 24,
    this.colorful = false,
    this.outlined = false,
    this.color,
  });

  final UuiSocialProvider provider;
  final double size;

  /// Uses the provider's brand colors instead of a single color.
  final bool colorful;

  /// Outlined variant (Figma only).
  final bool outlined;

  /// Single color for non-colorful logos; defaults to the [IconTheme] color.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (viewBox, layers) = switch (provider) {
      UuiSocialProvider.google => (
        _socialGoogleLogoViewBox,
        _socialGoogleLogo(c, colorful),
      ),
      UuiSocialProvider.facebook => (
        _socialFacebookLogoViewBox,
        _socialFacebookLogo(c, colorful),
      ),
      UuiSocialProvider.apple => (
        _socialAppleLogoViewBox,
        _socialAppleLogo(c, colorful),
      ),
      UuiSocialProvider.twitter => (
        _socialTwitterLogoViewBox,
        _socialTwitterLogo(c, colorful),
      ),
      UuiSocialProvider.figma =>
        outlined
            ? (
                _socialFigmaLogoOutlinedViewBox,
                _socialFigmaLogoOutlined(c, colorful),
              )
            : (_socialFigmaLogoViewBox, _socialFigmaLogo(c, colorful)),
      UuiSocialProvider.dribbble => (
        _socialDribbleLogoViewBox,
        _socialDribbleLogo(c, colorful),
      ),
    };
    return UuiSvg(
      layers: layers,
      viewBox: viewBox,
      width: size,
      height: size,
      color: color,
    );
  }
}

/// Untitled UI `SocialButton` for "Sign in with …" actions.
///
/// Omitting [child] renders a square, icon-only button.
///
/// ```dart
/// UuiSocialButton(
///   social: UuiSocialProvider.google,
///   onPressed: () {},
///   child: const Text('Sign in with Google'),
/// )
/// ```
class UuiSocialButton extends StatelessWidget {
  const UuiSocialButton({
    super.key,
    required this.social,
    this.child,
    this.onPressed,
    this.size = UuiSocialButtonSize.lg,
    this.theme = UuiSocialButtonTheme.brand,
    this.isDisabled = false,
    this.semanticLabel,
    this.focusNode,
  });

  final UuiSocialProvider social;
  final Widget? child;
  final VoidCallback? onPressed;
  final UuiSocialButtonSize size;
  final UuiSocialButtonTheme theme;
  final bool isDisabled;
  final String? semanticLabel;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final uui = UuiTheme.of(context);
    final c = uui.colors;
    final lg = size == UuiSocialButtonSize.lg;
    final iconSize = lg ? 20.0 : 16.0;
    final radius = BorderRadius.circular(8);
    final iconOnly = child == null;
    final enabled = !isDisabled && onPressed != null;

    // Brand fill per provider; `null` means the neutral gray style.
    final (Color, Color)? brandFill = theme != UuiSocialButtonTheme.brand
        ? null
        : switch (social) {
            UuiSocialProvider.google => null,
            UuiSocialProvider.facebook => (
              const Color(0xFF1877F2),
              const Color(0xFF0C63D4),
            ),
            UuiSocialProvider.dribbble => (
              const Color(0xFFEA4C89),
              const Color(0xFFE62872),
            ),
            UuiSocialProvider.apple ||
            UuiSocialProvider.twitter ||
            UuiSocialProvider.figma => (
              const Color(0xFF000000),
              const Color(0xFF000000),
            ),
          };

    final colorful =
        (theme == UuiSocialButtonTheme.brand &&
            (social == UuiSocialProvider.google ||
                social == UuiSocialProvider.figma)) ||
        (theme == UuiSocialButtonTheme.color &&
            social != UuiSocialProvider.apple &&
            social != UuiSocialProvider.twitter);

    return ShadInteractive(
      enabled: enabled,
      onTap: onPressed,
      focusNode: focusNode,
      semanticButton: true,
      semanticLabel: semanticLabel ?? (iconOnly ? social.name : null),
      cursor: isDisabled ? SystemMouseCursors.forbidden : null,
      builder: (context, state) {
        final hovered = state.hovered;
        final gray = brandFill == null;
        final bg = gray
            ? (hovered ? c.bgPrimaryHover : c.bgPrimary)
            : (hovered ? brandFill.$2 : brandFill.$1);
        final fg = gray
            ? (hovered ? c.textSecondaryHover : c.textSecondary)
            : const Color(0xFFFFFFFF);
        final logoColor = switch (theme) {
          UuiSocialButtonTheme.gray =>
            hovered ? c.fgQuaternaryHover : c.fgQuaternary,
          UuiSocialButtonTheme.brand => gray ? fg : const Color(0xFFFFFFFF),
          UuiSocialButtonTheme.color =>
            social == UuiSocialProvider.apple ||
                    social == UuiSocialProvider.twitter
                ? c.alphaBlack
                : fg,
        };

        final logo = UuiSocialLogo(
          social,
          size: iconSize,
          colorful: colorful,
          outlined:
              theme == UuiSocialButtonTheme.gray &&
              social == UuiSocialProvider.figma,
          color: logoColor,
        );

        Widget box = AnimatedContainer(
          duration: uui.animationDuration,
          padding: iconOnly
              ? const EdgeInsets.all(12)
              : EdgeInsets.symmetric(horizontal: lg ? 16 : 14, vertical: 10),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: radius,
            boxShadow: UuiShadows.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: lg ? 10 : 8,
            children: [
              logo,
              if (child != null)
                Flexible(
                  child: DefaultTextStyle.merge(
                    style: (lg ? uui.typography.md : uui.typography.sm).semibold
                        .withColor(fg),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    child: child!,
                  ),
                ),
            ],
          ),
        );
        box = CustomPaint(
          foregroundPainter: UuiSurfacePainter(
            borderRadius: radius,
            skeuomorphic: true,
            ringColor: gray ? c.borderPrimary : null,
            highlight: !gray,
          ),
          child: box,
        );
        box = UuiFocusOutline(
          visible: uuiFocusVisible(state.focused),
          borderRadius: radius,
          color: c.focusRing,
          child: box,
        );
        return enabled ? box : Opacity(opacity: 0.5, child: box);
      },
    );
  }
}
