import 'dart:async';

import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';

/// Standard size presets for [ShadAvatar], matching shadcn/ui `Avatar`.
enum ShadAvatarSize {
  sm,
  defaultSize,
  lg;

  /// Diameter in logical pixels for this size preset.
  double get dimension => switch (this) {
        ShadAvatarSize.sm => 24.0,
        ShadAvatarSize.defaultSize => 32.0,
        ShadAvatarSize.lg => 40.0,
      };
}

/// Loading lifecycle state of a [ShadAvatarImage].
enum ShadAvatarImageStatus {
  idle,
  loading,
  loaded,
  error,
}

const List<double> _kGrayscaleMatrix = <double>[
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0.2126, 0.7152, 0.0722, 0, 0,
  0, 0, 0, 1, 0,
];

class _ShadAvatarGroupScope extends InheritedWidget {
  const _ShadAvatarGroupScope({
    required this.size,
    required this.customSize,
    required this.ringColor,
    required this.ringWidth,
    required this.grayscale,
    required super.child,
  });

  final ShadAvatarSize? size;
  final double? customSize;
  final Color ringColor;
  final double ringWidth;
  final bool grayscale;

  static _ShadAvatarGroupScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadAvatarGroupScope>();
  }

  @override
  bool updateShouldNotify(_ShadAvatarGroupScope oldWidget) {
    return size != oldWidget.size ||
        customSize != oldWidget.customSize ||
        ringColor != oldWidget.ringColor ||
        ringWidth != oldWidget.ringWidth ||
        grayscale != oldWidget.grayscale;
  }
}

class _ShadAvatarScope extends InheritedWidget {
  const _ShadAvatarScope({
    required this.dimension,
    required this.imageStatus,
    required this.onStatusChanged,
    required super.child,
  });

  final double dimension;
  final ShadAvatarImageStatus imageStatus;
  final ValueChanged<ShadAvatarImageStatus> onStatusChanged;

  static _ShadAvatarScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadAvatarScope>();
  }

  @override
  bool updateShouldNotify(_ShadAvatarScope oldWidget) {
    return dimension != oldWidget.dimension ||
        imageStatus != oldWidget.imageStatus;
  }
}

/// An image element with a graceful fallback and optional status badge for
/// representing a user, matching the shadcn/ui `Avatar` component.
///
/// Compose using either named slots ([image], [fallback], [badge]) or a
/// [children] list containing [ShadAvatarImage], [ShadAvatarFallback], and
/// [ShadAvatarBadge].
class ShadAvatar extends StatefulWidget {
  const ShadAvatar({
    super.key,
    this.size,
    this.customSize,
    this.image,
    this.fallback,
    this.badge,
    this.children,
    this.borderRadius,
    this.backgroundColor,
    this.ringColor,
    this.ringWidth,
    this.grayscale = false,
    this.semanticLabel,
  }) : assert(
          customSize == null || customSize > 0,
          'customSize must be greater than zero',
        );

  /// Size preset (`sm` = 24px, `defaultSize` = 32px, `lg` = 40px).
  /// When omitted inside a [ShadAvatarGroup], inherits the group's size;
  /// otherwise defaults to [ShadAvatarSize.defaultSize].
  final ShadAvatarSize? size;

  /// Explicit diameter in logical pixels, taking precedence over [size].
  final double? customSize;

  /// Optional image slot (typically a [ShadAvatarImage]).
  final Widget? image;

  /// Optional fallback slot (typically a [ShadAvatarFallback]).
  final Widget? fallback;

  /// Optional badge slot (typically a [ShadAvatarBadge]) anchored at
  /// bottom-end (bottom-right in LTR, bottom-left in RTL).
  final Widget? badge;

  /// Optional composable children list (`ShadAvatarImage`,
  /// `ShadAvatarFallback`, `ShadAvatarBadge`).
  final List<Widget>? children;

  /// Optional corner radius override. Defaults to a full circle.
  final BorderRadiusGeometry? borderRadius;

  /// Optional container background color.
  final Color? backgroundColor;

  /// Optional outer ring color (automatically set to background inside
  /// [ShadAvatarGroup]).
  final Color? ringColor;

  /// Optional outer ring width in logical pixels (defaults to `2.0` inside
  /// [ShadAvatarGroup], `0.0` standalone).
  final double? ringWidth;

  /// Applies a grayscale filter to the avatar content when `true`.
  final bool grayscale;

  /// Optional accessibility label for the avatar.
  final String? semanticLabel;

  @override
  State<ShadAvatar> createState() => _ShadAvatarState();
}

class _ShadAvatarState extends State<ShadAvatar> {
  ShadAvatarImageStatus _imageStatus = ShadAvatarImageStatus.idle;

  void _handleStatusChanged(ShadAvatarImageStatus status) {
    if (!mounted || _imageStatus == status) return;
    setState(() => _imageStatus = status);
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final groupScope = _ShadAvatarGroupScope.maybeOf(context);

    final effectiveDim = widget.customSize ??
        widget.size?.dimension ??
        groupScope?.customSize ??
        groupScope?.size?.dimension ??
        ShadAvatarSize.defaultSize.dimension;

    final effectiveRadius =
        widget.borderRadius ?? BorderRadius.circular(effectiveDim / 2);
    final effectiveRingWidth = widget.ringWidth ?? groupScope?.ringWidth ?? 0.0;
    final effectiveRingColor =
        widget.ringColor ?? groupScope?.ringColor ?? theme.colors.background;
    final effectiveGrayscale =
        widget.grayscale || (groupScope?.grayscale ?? false);

    final innerLayers = <Widget>[];
    final badges = <Widget>[];

    void addItem(Widget item) {
      if (item is ShadAvatarBadge) {
        badges.add(item);
      } else {
        innerLayers.add(item);
      }
    }

    if (widget.fallback != null) addItem(widget.fallback!);
    if (widget.image != null) addItem(widget.image!);
    if (widget.children != null) {
      final fallbackChildren = <Widget>[];
      final otherChildren = <Widget>[];
      for (final child in widget.children!) {
        if (child is ShadAvatarBadge) {
          badges.add(child);
        } else if (child is ShadAvatarFallback) {
          fallbackChildren.add(child);
        } else {
          otherChildren.add(child);
        }
      }
      innerLayers
        ..addAll(fallbackChildren)
        ..addAll(otherChildren);
    }
    if (widget.badge != null) {
      badges.add(widget.badge!);
    }

    Widget clippedContent = ClipRRect(
      borderRadius: effectiveRadius,
      child: Stack(
        fit: StackFit.expand,
        children: innerLayers,
      ),
    );

    if (effectiveGrayscale) {
      clippedContent = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_kGrayscaleMatrix),
        child: clippedContent,
      );
    }

    final decoration = BoxDecoration(
      color: widget.backgroundColor ?? theme.colors.muted,
      borderRadius: effectiveRadius,
      boxShadow: effectiveRingWidth > 0
          ? [
              BoxShadow(
                color: effectiveRingColor,
                spreadRadius: effectiveRingWidth,
                blurRadius: 0.0,
              ),
            ]
          : null,
    );

    Widget result = _ShadAvatarScope(
      dimension: effectiveDim,
      imageStatus: _imageStatus,
      onStatusChanged: _handleStatusChanged,
      child: SizedBox(
        width: effectiveDim,
        height: effectiveDim,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: DecoratedBox(
                decoration: decoration,
                child: clippedContent,
              ),
            ),
            for (final badgeWidget in badges)
              PositionedDirectional(
                end: 0.0,
                bottom: 0.0,
                child: badgeWidget,
              ),
          ],
        ),
      ),
    );

    if (widget.semanticLabel != null) {
      result = Semantics(
        label: widget.semanticLabel,
        image: true,
        child: result,
      );
    }

    return result;
  }
}

/// Displays the image inside a [ShadAvatar], falling back cleanly to
/// [ShadAvatarFallback] while loading or on load failure.
class ShadAvatarImage extends StatefulWidget {
  const ShadAvatarImage({
    super.key,
    this.image,
    this.src,
    this.alt,
    this.fit = BoxFit.cover,
    this.grayscale = false,
    this.onStatusChange,
  });

  /// Explicit [ImageProvider] (e.g., [MemoryImage], [AssetImage],
  /// [NetworkImage]). Takes precedence over [src].
  final ImageProvider? image;

  /// Optional network image URL convenience equivalent to shadcn `src`.
  final String? src;

  /// Accessible description of the avatar image (equivalent to HTML `alt`).
  final String? alt;

  /// How the image is inscribed into the avatar bounds. Defaults to
  /// [BoxFit.cover].
  final BoxFit fit;

  /// Applies a grayscale color filter to the image when `true`.
  final bool grayscale;

  /// Optional callback fired whenever the image loading status changes.
  final ValueChanged<ShadAvatarImageStatus>? onStatusChange;

  @override
  State<ShadAvatarImage> createState() => _ShadAvatarImageState();
}

class _ShadAvatarImageState extends State<ShadAvatarImage> {
  ImageProvider? _resolvedProvider;
  ImageStream? _imageStream;
  ImageStreamListener? _streamListener;
  ImageInfo? _imageInfo;
  ShadAvatarImageStatus _status = ShadAvatarImageStatus.idle;
  bool _inResolve = false;

  ImageProvider? get _effectiveProvider {
    if (widget.image != null) return widget.image;
    final src = widget.src;
    if (src != null && src.isNotEmpty) {
      return NetworkImage(src);
    }
    return null;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _resolveImage();
  }

  @override
  void didUpdateWidget(ShadAvatarImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.image != widget.image || oldWidget.src != widget.src) {
      _resolveImage(force: true);
    }
  }

  void _unsubscribe() {
    if (_imageStream != null && _streamListener != null) {
      _imageStream!.removeListener(_streamListener!);
    }
    _imageStream = null;
    _streamListener = null;
  }

  void _updateStatus(ShadAvatarImageStatus nextStatus) {
    if (_status == nextStatus) return;
    _status = nextStatus;
    if (_inResolve) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _notifyStatus(nextStatus);
      });
    } else {
      _notifyStatus(nextStatus);
    }
  }

  void _notifyStatus(ShadAvatarImageStatus status) {
    _ShadAvatarScope.maybeOf(context)?.onStatusChanged(status);
    widget.onStatusChange?.call(status);
  }

  void _resolveImage({bool force = false}) {
    final provider = _effectiveProvider;
    if (!force && provider == _resolvedProvider && _imageStream != null) {
      return;
    }

    _unsubscribe();
    _resolvedProvider = provider;

    if (provider == null) {
      _imageInfo?.dispose();
      _imageInfo = null;
      _inResolve = true;
      _updateStatus(ShadAvatarImageStatus.error);
      _inResolve = false;
      return;
    }

    _inResolve = true;
    _updateStatus(ShadAvatarImageStatus.loading);

    try {
      final stream = provider.resolve(createLocalImageConfiguration(context));
      final listener = ImageStreamListener(
        _handleImage,
        onError: _handleError,
      );
      _imageStream = stream;
      _streamListener = listener;
      stream.addListener(listener);
    } catch (error, stackTrace) {
      _handleError(error, stackTrace);
    } finally {
      _inResolve = false;
    }
  }

  void _handleImage(ImageInfo info, bool synchronousCall) {
    if (!mounted) {
      info.dispose();
      return;
    }
    final previous = _imageInfo;
    _imageInfo = info;
    previous?.dispose();
    _updateStatus(ShadAvatarImageStatus.loaded);
    if (!_inResolve) {
      setState(() {});
    }
  }

  void _handleError(Object error, StackTrace? stackTrace) {
    if (!mounted) return;
    _imageInfo?.dispose();
    _imageInfo = null;
    _updateStatus(ShadAvatarImageStatus.error);
    if (!_inResolve) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _unsubscribe();
    _imageInfo?.dispose();
    _imageInfo = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_status != ShadAvatarImageStatus.loaded || _imageInfo == null) {
      return const SizedBox.shrink();
    }

    Widget imageWidget = RawImage(
      image: _imageInfo!.image,
      scale: _imageInfo!.scale,
      fit: widget.fit,
      width: double.infinity,
      height: double.infinity,
    );

    if (widget.grayscale) {
      imageWidget = ColorFiltered(
        colorFilter: const ColorFilter.matrix(_kGrayscaleMatrix),
        child: imageWidget,
      );
    }

    if (widget.alt != null) {
      imageWidget = Semantics(
        label: widget.alt,
        image: true,
        child: imageWidget,
      );
    }

    return imageWidget;
  }
}

/// Displays fallback content (such as user initials or an icon) inside a
/// [ShadAvatar] whenever the [ShadAvatarImage] is loading or fails to load.
class ShadAvatarFallback extends StatefulWidget {
  const ShadAvatarFallback({
    super.key,
    required this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.delay,
    this.style,
  });

  /// Fallback content (typically a short [Text] like `'CN'` or an icon).
  final Widget child;

  /// Optional background color override (defaults to `colors.muted`).
  final Color? backgroundColor;

  /// Optional foreground color override (defaults to `colors.mutedForeground`).
  final Color? foregroundColor;

  /// Optional delay before rendering the fallback while an image is loading.
  final Duration? delay;

  /// Optional text style override.
  final TextStyle? style;

  @override
  State<ShadAvatarFallback> createState() => _ShadAvatarFallbackState();
}

class _ShadAvatarFallbackState extends State<ShadAvatarFallback> {
  Timer? _delayTimer;
  late bool _canShow;

  @override
  void initState() {
    super.initState();
    final delay = widget.delay;
    if (delay != null && delay > Duration.zero) {
      _canShow = false;
      _delayTimer = Timer(delay, () {
        if (mounted) {
          setState(() => _canShow = true);
        }
      });
    } else {
      _canShow = true;
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _ShadAvatarScope.maybeOf(context);
    if (scope?.imageStatus == ShadAvatarImageStatus.loaded) {
      return const SizedBox.shrink();
    }
    if (!_canShow) {
      return const SizedBox.shrink();
    }

    final theme = ShadTheme.of(context);
    final dim = scope?.dimension ?? ShadAvatarSize.defaultSize.dimension;
    final bg = widget.backgroundColor ?? theme.colors.muted;
    final fg = widget.foregroundColor ?? theme.colors.mutedForeground;
    final fontSize = dim <= 24.0
        ? 10.0
        : dim <= 32.0
            ? 12.0
            : 14.0;

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          color: fg,
        )
        .merge(widget.style);

    return ColoredBox(
      color: bg,
      child: Center(
        child: DefaultTextStyle.merge(
          style: effectiveStyle,
          child: IconTheme(
            data: IconThemeData(color: fg, size: fontSize + 2.0),
            child: widget.child,
          ),
        ),
      ),
    );
  }
}

/// Displays a status or icon badge anchored at the bottom-end corner of a
/// [ShadAvatar], matching the shadcn/ui `AvatarBadge` component.
class ShadAvatarBadge extends StatelessWidget {
  const ShadAvatarBadge({
    super.key,
    this.child,
    this.backgroundColor,
    this.foregroundColor,
    this.ringColor,
    this.ringWidth = 2.0,
    this.size,
    this.semanticLabel,
  });

  /// Optional icon or tiny widget rendered centered inside the badge.
  final Widget? child;

  /// Badge fill color (defaults to `colors.primary`).
  final Color? backgroundColor;

  /// Icon/text color inside the badge (defaults to `colors.primaryForeground`).
  final Color? foregroundColor;

  /// Ring color separating the badge from the avatar (defaults to
  /// `colors.background`).
  final Color? ringColor;

  /// Width of the ring separating the badge from the avatar. Defaults to `2.0`.
  final double ringWidth;

  /// Explicit diameter of the badge. When omitted, scales automatically with
  /// the parent [ShadAvatar] size.
  final double? size;

  /// Optional accessibility label for the badge (e.g., `'Online'`).
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadAvatarScope.maybeOf(context);
    final avatarDim = scope?.dimension ?? ShadAvatarSize.defaultSize.dimension;

    final hasChild = child != null;
    final effectiveSize = size ??
        (avatarDim <= 24.0
            ? (hasChild ? 10.0 : 8.0)
            : avatarDim <= 32.0
                ? (hasChild ? 14.0 : 10.0)
                : (hasChild ? 16.0 : 12.0));

    final bg = backgroundColor ?? theme.colors.primary;
    final fg = foregroundColor ?? theme.colors.primaryForeground;
    final ring = ringColor ?? theme.colors.background;

    Widget badge = Container(
      width: effectiveSize,
      height: effectiveSize,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        boxShadow: ringWidth > 0
            ? [
                BoxShadow(
                  color: ring,
                  spreadRadius: ringWidth,
                  blurRadius: 0.0,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: child != null
          ? IconTheme(
              data: IconThemeData(
                color: fg,
                size: (effectiveSize * 0.65).clamp(6.0, 14.0),
              ),
              child: DefaultTextStyle.merge(
                style: TextStyle(
                  color: fg,
                  fontSize: (effectiveSize * 0.6).clamp(6.0, 12.0),
                  fontWeight: FontWeight.w600,
                  height: 1.0,
                ),
                child: child!,
              ),
            )
          : null,
    );

    if (semanticLabel != null) {
      badge = Semantics(
        label: semanticLabel,
        child: badge,
      );
    }

    return badge;
  }
}

/// Displays a horizontal overlapping row of [ShadAvatar] and
/// [ShadAvatarGroupCount] widgets, matching the shadcn/ui `AvatarGroup`
/// component.
///
/// Automatically mirrors overlapping order in RTL layouts and applies a
/// background-colored cutout ring around each item.
class ShadAvatarGroup extends StatelessWidget {
  const ShadAvatarGroup({
    super.key,
    required this.children,
    this.size,
    this.customSize,
    this.overlap = 8.0,
    this.ringColor,
    this.ringWidth = 2.0,
    this.grayscale = false,
  }) : assert(
          customSize == null || customSize > 0,
          'customSize must be greater than zero',
        );

  /// The avatars and optional trailing [ShadAvatarGroupCount] to display.
  final List<Widget> children;

  /// Optional shared [ShadAvatarSize] inherited by children that do not specify
  /// their own size.
  final ShadAvatarSize? size;

  /// Optional shared custom diameter in logical pixels.
  final double? customSize;

  /// Overlap distance in logical pixels between adjacent items. Defaults to
  /// `8.0` (matching `-space-x-2`).
  final double overlap;

  /// Ring color applied to child avatars (defaults to `colors.background`).
  final Color? ringColor;

  /// Ring width applied to child avatars. Defaults to `2.0`.
  final double ringWidth;

  /// Applies a grayscale filter to all avatars in the group when `true`.
  final bool grayscale;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final effectiveRingColor = ringColor ?? theme.colors.background;
    final referenceDim =
        customSize ?? size?.dimension ?? ShadAvatarSize.defaultSize.dimension;
    final widthFactor =
        ((referenceDim - overlap) / referenceDim).clamp(0.1, 1.0);

    return _ShadAvatarGroupScope(
      size: size,
      customSize: customSize,
      ringColor: effectiveRingColor,
      ringWidth: ringWidth,
      grayscale: grayscale,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++)
            i < children.length - 1
                ? Align(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: widthFactor,
                    child: children[i],
                  )
                : children[i],
        ],
      ),
    );
  }
}

/// Displays an overflow count (e.g., `'+3'`) or icon at the end of a
/// [ShadAvatarGroup], matching the shadcn/ui `AvatarGroupCount` component.
class ShadAvatarGroupCount extends StatelessWidget {
  const ShadAvatarGroupCount({
    super.key,
    required this.child,
    this.size,
    this.customSize,
    this.backgroundColor,
    this.foregroundColor,
    this.ringColor,
    this.ringWidth,
    this.style,
    this.semanticLabel,
  }) : assert(
          customSize == null || customSize > 0,
          'customSize must be greater than zero',
        );

  /// Content displayed inside the count circle (e.g., `Text('+3')` or an icon).
  final Widget child;

  /// Optional size preset. Inherits from [ShadAvatarGroup] when omitted.
  final ShadAvatarSize? size;

  /// Optional explicit diameter in logical pixels.
  final double? customSize;

  /// Optional background color override (defaults to `colors.muted`).
  final Color? backgroundColor;

  /// Optional foreground color override (defaults to `colors.mutedForeground`).
  final Color? foregroundColor;

  /// Optional ring color override.
  final Color? ringColor;

  /// Optional ring width override.
  final double? ringWidth;

  /// Optional text style override.
  final TextStyle? style;

  /// Optional accessibility label.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final groupScope = _ShadAvatarGroupScope.maybeOf(context);

    final dim = customSize ??
        size?.dimension ??
        groupScope?.customSize ??
        groupScope?.size?.dimension ??
        ShadAvatarSize.defaultSize.dimension;

    final bg = backgroundColor ?? theme.colors.muted;
    final fg = foregroundColor ?? theme.colors.mutedForeground;
    final effectiveRingWidth = ringWidth ?? groupScope?.ringWidth ?? 2.0;
    final effectiveRingColor =
        ringColor ?? groupScope?.ringColor ?? theme.colors.background;

    final fontSize = dim <= 24.0
        ? 10.0
        : dim <= 32.0
            ? 12.0
            : 14.0;

    final effectiveStyle = theme.typography
        .resolve(
          TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w500,
            height: 1.0,
          ),
          color: fg,
        )
        .merge(style);

    Widget result = Container(
      width: dim,
      height: dim,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        boxShadow: effectiveRingWidth > 0
            ? [
                BoxShadow(
                  color: effectiveRingColor,
                  spreadRadius: effectiveRingWidth,
                  blurRadius: 0.0,
                ),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: DefaultTextStyle.merge(
        style: effectiveStyle,
        child: IconTheme(
          data: IconThemeData(color: fg, size: fontSize + 2.0),
          child: child,
        ),
      ),
    );

    if (semanticLabel != null) {
      result = Semantics(
        label: semanticLabel,
        child: result,
      );
    }

    return result;
  }
}
