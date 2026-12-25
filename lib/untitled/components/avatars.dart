import 'package:flutter/widgets.dart';

import '../../shadcn/utils/shad_focus_ring.dart';
import '../foundations/uui_icon.dart';
import '../foundations/uui_svg.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import '../utils/uui_decorations.dart';
import 'tooltip.dart';

/// Avatar sizes: 24, 32, 40, 48, 56, and 64px.
enum UuiAvatarSize {
  xs(24, 1, 16),
  sm(32, 1, 20),
  md(40, 1, 24),
  lg(48, 1.5, 28),
  xl(56, 2, 32),
  xxl(64, 2, 32);

  const UuiAvatarSize(this.dimension, this.borderPadding, this.iconSize);

  final double dimension;

  /// Padding inside the optional outer border.
  final double borderPadding;
  final double iconSize;
}

/// Online status shown on an avatar.
enum UuiAvatarStatus { online, offline }

/// Extracts initials from a full name: "Olivia Rhye" → "OR".
String uuiInitials(String name) {
  final parts = name.trim().split(RegExp(r'\s+'));
  final first = parts.isNotEmpty && parts[0].isNotEmpty ? parts[0][0] : '';
  final last = parts.length > 1 && parts[1].isNotEmpty ? parts[1][0] : '';
  return (first + last).toUpperCase();
}

// Badge size tables, indexed by avatar size then profile photo sizes
// (xs, sm, md, lg, xl, 2xl, 3xl, 4xl).
const _onlineSizes = [6.0, 8.0, 10.0, 12.0, 14.0, 16.0, 18.0, 20.0];
const _verifiedSizes = [10.0, 12.0, 14.0, 16.0, 18.0, 20.0, 24.0, 32.0];
const _companySizes = [8.0, 12.0, 14.0, 16.0, 18.0, 20.0, 20.0, 20.0];
const _countSizes = [
  (10.0, 2.0, 8.0),
  (12.0, 3.0, 9.0),
  (14.0, 3.0, 10.0),
  (16.0, 3.0, 11.0),
  (18.0, 4.0, 12.0),
  (20.0, 4.0, 13.0),
  (20.0, 4.0, 13.0),
  (20.0, 4.0, 13.0),
];

/// Untitled UI `Avatar`.
///
/// Shows [image], falling back to [initials], then [placeholderIcon], then a
/// user icon. Optional badges: [status], [verified], [count], or a custom
/// [badge] such as [UuiAvatarCompanyIcon].
class UuiAvatar extends StatefulWidget {
  const UuiAvatar({
    super.key,
    this.image,
    this.size = UuiAvatarSize.md,
    this.initials,
    this.placeholderIcon,
    this.placeholder,
    this.rounded = true,
    this.border = false,
    this.contrastBorder = true,
    this.status,
    this.verified = false,
    this.count,
    this.badge,
    this.semanticLabel,
  });

  final ImageProvider? image;
  final UuiAvatarSize size;
  final String? initials;
  final Widget? placeholderIcon;
  final Widget? placeholder;

  /// Circle (`true`) or rounded square.
  final bool rounded;

  /// Outer `ring-secondary_alt` border.
  final bool border;

  /// Inner 0.5px contrast outline.
  final bool contrastBorder;
  final UuiAvatarStatus? status;
  final bool verified;
  final int? count;

  /// Custom badge positioned at the bottom-right.
  final Widget? badge;
  final String? semanticLabel;

  @override
  State<UuiAvatar> createState() => _UuiAvatarState();
}

class _UuiAvatarState extends State<UuiAvatar> {
  bool _failed = false;

  @override
  void didUpdateWidget(UuiAvatar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image) _failed = false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final size = widget.size;
    final index = size.index;
    final showImage = widget.image != null && !_failed;
    final innerRadius = widget.rounded
        ? BorderRadius.circular(999)
        : BorderRadius.circular(6);
    final outerRadius = widget.rounded
        ? BorderRadius.circular(999)
        : BorderRadius.circular(7);

    final initialsStyle = switch (size) {
      UuiAvatarSize.xs => t.xs,
      UuiAvatarSize.sm => t.sm,
      UuiAvatarSize.md => t.md,
      UuiAvatarSize.lg => t.lg,
      UuiAvatarSize.xl => t.xl,
      UuiAvatarSize.xxl => t.displayXs,
    }.semibold.withColor(c.textQuaternary);

    Widget content;
    if (showImage) {
      content = Image(
        image: widget.image!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stack) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && !_failed) setState(() => _failed = true);
          });
          return const SizedBox.expand();
        },
      );
    } else if (widget.initials != null) {
      content = Text(
        widget.initials!,
        style: initialsStyle,
        maxLines: 1,
        overflow: TextOverflow.clip,
      );
    } else {
      content = IconTheme.merge(
        data: IconThemeData(size: size.iconSize, color: c.fgQuaternary),
        child:
            widget.placeholderIcon ??
            widget.placeholder ??
            const UuiIcon(UuiIcons.user01),
      );
    }

    Widget inner = Container(
      alignment: Alignment.center,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: c.bgTertiary, borderRadius: innerRadius),
      child: content,
    );
    inner = CustomPaint(
      foregroundPainter: _AvatarOverlayPainter(
        radius: innerRadius,
        contrast: widget.contrastBorder,
        highlight: showImage && size != UuiAvatarSize.xs,
      ),
      child: inner,
    );

    Widget avatar = SizedBox.square(
      dimension: size.dimension,
      child: widget.border
          ? Container(
              padding: EdgeInsets.all(size.borderPadding),
              decoration: BoxDecoration(
                borderRadius: outerRadius,
                border: Border.all(color: c.borderSecondaryAlt),
              ),
              child: inner,
            )
          : inner,
    );

    final badge = _badge(index, size == UuiAvatarSize.xs);
    if (badge != null) {
      avatar = Stack(clipBehavior: Clip.none, children: [avatar, badge]);
    }

    return Semantics(
      label: widget.semanticLabel,
      image: widget.semanticLabel != null,
      child: avatar,
    );
  }

  Widget? _badge(int index, bool xs) {
    if (widget.status != null) {
      return Positioned(
        right: 0,
        bottom: 0,
        child: UuiAvatarOnlineIndicator(
          status: widget.status!,
          size: _onlineSizes[index],
        ),
      );
    }
    if (widget.verified) {
      return Positioned(
        right: xs ? -1 : 0,
        bottom: xs ? -1 : 0,
        child: UuiVerifiedTick(size: _verifiedSizes[index]),
      );
    }
    if (widget.count != null && widget.count! > 0) {
      return Positioned(
        right: xs ? -1 : 0,
        bottom: xs ? -1 : 0,
        child: _AvatarCount(count: widget.count!, index: index),
      );
    }
    if (widget.badge != null) {
      return Positioned(right: -2, bottom: -2, child: widget.badge!);
    }
    return null;
  }
}

/// Paints the avatar's inner contrast outline (`outline-black/16`) and the
/// image highlight border that fades out towards the middle.
class _AvatarOverlayPainter extends CustomPainter {
  _AvatarOverlayPainter({
    required this.radius,
    required this.contrast,
    required this.highlight,
  });

  final BorderRadius radius;
  final bool contrast;
  final bool highlight;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = radius.toRRect(rect);
    if (highlight) {
      canvas.drawRRect(
        rrect.deflate(1),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..shader = const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0x52FFFFFF),
              Color(0x00FFFFFF),
              Color(0x00FFFFFF),
              Color(0x52FFFFFF),
            ],
            stops: [0, 0.25, 0.75, 1],
          ).createShader(rect),
      );
    }
    if (contrast) {
      canvas.drawRRect(
        rrect.deflate(0.25),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.5
          ..color = const Color(0x29000000),
      );
    }
  }

  @override
  bool shouldRepaint(_AvatarOverlayPainter old) =>
      old.radius != radius ||
      old.contrast != contrast ||
      old.highlight != highlight;
}

/// Green (online) or gray (offline) status dot with a 1.5px ring in the
/// page background color.
class UuiAvatarOnlineIndicator extends StatelessWidget {
  const UuiAvatarOnlineIndicator({
    super.key,
    required this.status,
    this.size = 10,
  });

  final UuiAvatarStatus status;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: status == UuiAvatarStatus.online
            ? c.fgSuccessSecondary
            : c.utility.neutral300,
        border: Border.all(
          color: c.bgPrimary,
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        gradient: const RadialGradient(
          colors: [Color(0x00FFFFFF), Color(0x2EFFFFFF)],
          stops: [0.7466, 1],
        ),
      ),
    );
  }
}

/// The blue verified badge tick.
class UuiVerifiedTick extends StatelessWidget {
  const UuiVerifiedTick({super.key, this.size = 14});

  final double size;

  static const _badge =
      'M7.72237 1.77098C7.81734 2.00068 7.99965 2.18326 8.2292 2.27858L9.03413 '
      '2.61199C9.26384 2.70714 9.44635 2.88965 9.5415 3.11936C9.63665 3.34908 '
      '9.63665 3.60718 9.5415 3.83689L9.20833 4.64125C9.11313 4.87106 9.113 '
      '5.12943 9.20863 5.35913L9.54122 6.16325C9.58839 6.27702 9.61268 6.39897 '
      '9.6127 6.52214C9.61272 6.6453 9.58847 6.76726 9.54134 6.88105C9.4942 '
      '6.99484 9.42511 7.09823 9.33801 7.18531C9.2509 7.27238 9.14749 7.34144 '
      '9.03369 7.38854L8.22934 7.72171C7.99964 7.81669 7.81706 7.99899 7.72174 '
      '8.22855L7.38833 9.03348C7.29318 9.26319 7.11067 9.4457 6.88096 '
      '9.54085C6.65124 9.636 6.39314 9.636 6.16343 9.54085L5.35907 '
      '9.20767C5.12935 9.11276 4.87134 9.11295 4.64177 9.20821L3.83684 '
      '9.54115C3.60725 9.63608 3.34937 9.636 3.11984 9.54092C2.89032 9.44585 '
      '2.70791 9.26356 2.6127 9.03409L2.27918 8.22892C2.18421 7.99923 2.0019 '
      '7.81665 1.77235 7.72133L0.967421 7.38792C0.737807 7.29281 0.555355 '
      '7.11041 0.460169 6.88083C0.364983 6.65125 0.364854 6.39327 0.45981 '
      '6.16359L0.792984 5.35924C0.8879 5.12952 0.887707 4.87151 0.792445 '
      '4.64193L0.459749 3.83642C0.41258 3.72265 0.388291 3.60069 0.388272 '
      '3.47753C0.388252 3.35436 0.412501 3.2324 0.459634 3.11861C0.506767 '
      '3.00482 0.57586 2.90144 0.662965 2.81436C0.75007 2.72728 0.853479 '
      '2.65822 0.967283 2.61113L1.77164 2.27795C2.00113 2.18306 2.1836 2.00099 '
      '2.27899 1.7717L2.6124 0.966768C2.70755 0.737054 2.89006 0.554547 '
      '3.11978 0.459397C3.34949 0.364246 3.60759 0.364246 3.83731 '
      '0.459397L4.64166 0.792571C4.87138 0.887487 5.12939 0.887293 5.35897 '
      '0.792031L6.16424 0.459913C6.39392 0.364816 6.65197 0.364836 6.88164 '
      '0.459968C7.11131 0.555099 7.29379 0.737554 7.38895 0.967208L7.72247 '
      '1.77238L7.72237 1.77098Z';
  static const _tick =
      'M6.95829 3.68932C7.02509 3.58439 7.04747 3.45723 7.02051 3.3358C6.99356 '
      '3.21437 6.91946 3.10862 6.81454 3.04182C6.70961 2.97502 6.58245 2.95264 '
      '6.46102 2.97959C6.33959 3.00655 6.23384 3.08064 6.16704 3.18557L4.33141 '
      '6.06995L3.49141 5.01995C3.41375 4.92281 3.30069 4.8605 3.17709 '
      '4.84673C3.05349 4.83296 2.92949 4.86885 2.83235 4.94651C2.73522 5.02417 '
      '2.67291 5.13723 2.65914 5.26083C2.64536 5.38443 2.68125 5.50843 2.75891 '
      '5.60557L4.00891 7.16807C4.0555 7.22638 4.11533 7.27271 4.18344 '
      '7.30323C4.25154 7.33375 4.32595 7.34757 4.40047 7.34353C4.47499 7.3395 '
      '4.54747 7.31773 4.61188 7.28004C4.67629 7.24234 4.73077 7.18981 4.77079 '
      '7.12682L6.95829 3.68932Z';

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    return UuiSvg(
      viewBox: const Rect.fromLTWH(0, 0, 10, 10),
      width: size,
      height: size,
      layers: [
        UuiSvgLayer(_badge, fill: c.utility.blue500),
        const UuiSvgLayer(_tick, fill: Color(0xFFFFFFFF), evenOdd: true),
      ],
      semanticLabel: 'Verified',
    );
  }
}

class _AvatarCount extends StatelessWidget {
  const _AvatarCount({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final (h, px, fontSize) = _countSizes[index];
    return Padding(
      padding: const EdgeInsets.all(1),
      child: Container(
        height: h,
        constraints: BoxConstraints(minWidth: h),
        padding: EdgeInsets.symmetric(horizontal: px),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.fgErrorPrimary,
          borderRadius: BorderRadius.circular(999),
        ),
        child: Text(
          '$count',
          style: UuiTheme.of(context).typography.xs.bold.copyWith(
            fontSize: fontSize,
            height: 1.15,
            color: const Color(0xFFFFFFFF),
          ),
        ),
      ),
    );
  }
}

/// A company logo badge for [UuiAvatar.badge].
class UuiAvatarCompanyIcon extends StatelessWidget {
  const UuiAvatarCompanyIcon({
    super.key,
    required this.image,
    this.avatarSize = UuiAvatarSize.md,
  });

  final ImageProvider image;

  /// Size of the avatar the badge belongs to.
  final UuiAvatarSize avatarSize;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final s = _companySizes[avatarSize.index];
    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: c.utility.brand50,
        shape: BoxShape.circle,
        border: Border.all(
          color: c.bgPrimary,
          width: avatarSize == UuiAvatarSize.xxl ? 1.67 : 1.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
        image: DecorationImage(image: image, fit: BoxFit.cover),
      ),
    );
  }
}

/// Untitled UI `AvatarLabelGroup`: an avatar with a title and subtitle.
class UuiAvatarLabelGroup extends StatelessWidget {
  const UuiAvatarLabelGroup({
    super.key,
    required this.title,
    required this.subtitle,
    this.size = UuiAvatarSize.md,
    this.image,
    this.initials,
    this.rounded = true,
    this.status,
    this.verified = false,
  }) : assert(
         size == UuiAvatarSize.sm ||
             size == UuiAvatarSize.md ||
             size == UuiAvatarSize.lg,
         'AvatarLabelGroup supports sm, md, and lg',
       );

  final String title;
  final String subtitle;
  final UuiAvatarSize size;
  final ImageProvider? image;
  final String? initials;
  final bool rounded;
  final UuiAvatarStatus? status;
  final bool verified;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final titleStyle = size == UuiAvatarSize.lg ? t.md : t.sm;
    final subtitleStyle = switch (size) {
      UuiAvatarSize.sm => t.xs,
      UuiAvatarSize.lg => t.md,
      _ => t.sm,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        UuiAvatar(
          size: size,
          image: image,
          initials: initials,
          rounded: rounded,
          border: true,
          status: status,
          verified: verified,
        ),
        Flexible(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: titleStyle.semibold.withColor(c.textPrimary),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: subtitleStyle.withColor(c.textTertiary),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Profile photo sizes: 72, 96, and 160px.
enum UuiAvatarProfilePhotoSize { sm, md, lg }

/// Untitled UI `AvatarProfilePhoto`: a large avatar with a white ring and
/// shadow, used on profile headers.
class UuiAvatarProfilePhoto extends StatefulWidget {
  const UuiAvatarProfilePhoto({
    super.key,
    this.image,
    this.size = UuiAvatarProfilePhotoSize.md,
    this.initials,
    this.placeholderIcon,
    this.status,
    this.verified = false,
    this.badge,
  });

  final ImageProvider? image;
  final UuiAvatarProfilePhotoSize size;
  final String? initials;
  final Widget? placeholderIcon;
  final UuiAvatarStatus? status;
  final bool verified;
  final Widget? badge;

  @override
  State<UuiAvatarProfilePhoto> createState() => _UuiAvatarProfilePhotoState();
}

class _UuiAvatarProfilePhotoState extends State<UuiAvatarProfilePhoto> {
  bool _failed = false;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final t = theme.typography;
    final showImage = widget.image != null && !_failed;
    final (
      double dim,
      double pad,
      double placeholderPad,
      double icon,
      TextStyle initials,
      List<BoxShadow>? shadow,
      double badgeInset,
      int badgeIndex,
    ) = switch (widget.size) {
      UuiAvatarProfilePhotoSize.sm => (72, 3, 4, 36, t.displaySm, null, 2, 5),
      UuiAvatarProfilePhotoSize.md => (
        96,
        4,
        5,
        48,
        t.displayMd,
        UuiShadows.xl,
        4,
        6,
      ),
      UuiAvatarProfilePhotoSize.lg => (
        160,
        6,
        7,
        80,
        t.displayXl,
        UuiShadows.xxl,
        8,
        7,
      ),
    };

    final circle = BorderRadius.circular(999);
    Widget content;
    if (showImage) {
      content = CustomPaint(
        foregroundPainter: _AvatarOverlayPainter(
          radius: circle,
          contrast: true,
          highlight: true,
        ),
        child: Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(borderRadius: circle, boxShadow: shadow),
          child: Image(
            image: widget.image!,
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
            errorBuilder: (context, error, stack) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && !_failed) setState(() => _failed = true);
              });
              return const SizedBox.expand();
            },
          ),
        ),
      );
    } else {
      content = Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: c.bgTertiary,
          borderRadius: circle,
          border: Border.all(color: c.borderSecondaryAlt),
          boxShadow: shadow,
        ),
        child: widget.initials != null
            ? Text(
                widget.initials!,
                style: initials.semibold.withColor(c.textQuaternary),
              )
            : IconTheme.merge(
                data: IconThemeData(size: icon, color: c.fgQuaternary),
                child: widget.placeholderIcon ?? const UuiIcon(UuiIcons.user01),
              ),
      );
    }

    Widget? badge;
    if (widget.status != null) {
      badge = UuiAvatarOnlineIndicator(
        status: widget.status!,
        size: _onlineSizes[badgeIndex],
      );
    } else if (widget.verified) {
      badge = UuiVerifiedTick(size: _verifiedSizes[badgeIndex]);
    } else {
      badge = widget.badge;
    }

    return SizedBox.square(
      dimension: dim,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: Container(
              padding: EdgeInsets.all(showImage ? pad : placeholderPad),
              decoration: BoxDecoration(
                color: c.bgPrimary,
                shape: BoxShape.circle,
              ),
              foregroundDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: c.borderSecondaryAlt),
              ),
              child: content,
            ),
          ),
          if (badge != null)
            Positioned(right: badgeInset, bottom: badgeInset, child: badge),
        ],
      ),
    );
  }
}

/// Untitled UI `AvatarAddButton`: a dashed circular "+" button, usually at
/// the end of an avatar group.
class UuiAvatarAddButton extends StatelessWidget {
  const UuiAvatarAddButton({
    super.key,
    this.onPressed,
    this.size = UuiAvatarSize.sm,
    this.title = 'Add user',
  });

  final VoidCallback? onPressed;

  /// `xs`, `sm`, or `md`.
  final UuiAvatarSize size;
  final String title;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final dim = size.dimension.clamp(24.0, 40.0);
    final icon = size == UuiAvatarSize.md ? 20.0 : 16.0;
    return UuiTooltip(
      title: title,
      child: ShadInteractive(
        enabled: onPressed != null,
        onTap: onPressed,
        semanticButton: true,
        semanticLabel: title,
        builder: (context, state) {
          final hovered = state.hovered;
          final radius = BorderRadius.circular(999);
          Widget button = CustomPaint(
            painter: _DashedCirclePainter(c.borderPrimary),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 100),
              width: dim,
              height: dim,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: hovered ? c.bgPrimaryHover : c.bgPrimary,
                shape: BoxShape.circle,
              ),
              child: UuiIcon(
                UuiIcons.plus,
                size: icon,
                color: hovered ? c.fgQuaternaryHover : c.fgQuaternary,
              ),
            ),
          );
          button = UuiFocusOutline(
            visible: uuiFocusVisible(state.focused),
            borderRadius: radius,
            color: c.focusRing,
            child: button,
          );
          return onPressed == null
              ? Opacity(opacity: 0.5, child: button)
              : button;
        },
      ),
    );
  }
}

class _DashedCirclePainter extends CustomPainter {
  _DashedCirclePainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 - 0.5;
    final center = size.center(Offset.zero);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const dash = 3.0;
    final circumference = 2 * 3.141592653589793 * r;
    final count = (circumference / (dash * 2)).floor();
    final step = 2 * 3.141592653589793 / count;
    for (var i = 0; i < count; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: r),
        i * step,
        step / 2,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_DashedCirclePainter old) => old.color != color;
}

/// An overlapping stack of avatars (`flex -space-x-*` with a 1.5px ring in
/// the page background), optionally ending with a "+N" counter and an add
/// button.
class UuiAvatarGroup extends StatelessWidget {
  const UuiAvatarGroup({
    super.key,
    required this.avatars,
    this.size = UuiAvatarSize.sm,
    this.max,
    this.onAdd,
  });

  /// Avatar images or `null` for placeholders.
  final List<UuiAvatar> avatars;
  final UuiAvatarSize size;

  /// Shows at most [max] avatars followed by a "+N" avatar.
  final int? max;

  /// Shows a trailing [UuiAvatarAddButton].
  final VoidCallback? onAdd;

  @override
  Widget build(BuildContext context) {
    final c = UuiTheme.of(context).colors;
    final t = UuiTheme.of(context).typography;
    final overlap = switch (size) {
      UuiAvatarSize.xs => 6.0,
      UuiAvatarSize.sm || UuiAvatarSize.md => 8.0,
      _ => 12.0,
    };
    final visible = max != null && avatars.length > max!
        ? avatars.sublist(0, max)
        : avatars;
    final extra = avatars.length - visible.length;

    Widget ring(Widget child) => Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: c.bgPrimary,
          width: 1.5,
          strokeAlign: BorderSide.strokeAlignOutside,
        ),
      ),
      child: child,
    );

    final items = <Widget>[
      for (final a in visible)
        ring(
          UuiAvatar(
            key: a.key,
            image: a.image,
            initials: a.initials,
            size: size,
            placeholderIcon: a.placeholderIcon,
            semanticLabel: a.semanticLabel,
          ),
        ),
      if (extra > 0)
        ring(
          Container(
            width: size.dimension,
            height: size.dimension,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: c.bgSecondary,
              shape: BoxShape.circle,
            ),
            child: Text(
              '+$extra',
              style: (size.index <= 1 ? t.xs : t.sm).semibold.withColor(
                c.textQuaternary,
              ),
            ),
          ),
        ),
    ];

    final dim = size.dimension;
    final step = dim - overlap;
    final stack = SizedBox(
      width: items.isEmpty ? 0 : dim + step * (items.length - 1),
      height: dim,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = 0; i < items.length; i++)
            Positioned(left: step * i, top: 0, child: items[i]),
        ],
      ),
    );
    if (onAdd == null) return stack;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        stack,
        UuiAvatarAddButton(
          onPressed: onAdd,
          size: size.index <= UuiAvatarSize.md.index ? size : UuiAvatarSize.md,
        ),
      ],
    );
  }
}
