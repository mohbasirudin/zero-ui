import 'package:flutter/widgets.dart';

import 'uui_svg.dart';

part 'uui_icon_paths.g.dart';

/// Untitled UI line icons (24×24 grid, 2px stroke) from `@untitledui/icons`.
enum UuiIcons {
  /// `AlertCircle`
  alertCircle,

  /// `AlertTriangle`
  alertTriangle,

  /// `Archive`
  archive,

  /// `ArrowDown`
  arrowDown,

  /// `ArrowLeft`
  arrowLeft,

  /// `ArrowNarrowLeft`
  arrowNarrowLeft,

  /// `ArrowNarrowRight`
  arrowNarrowRight,

  /// `ArrowRight`
  arrowRight,

  /// `ArrowUp`
  arrowUp,

  /// `ArrowUpRight`
  arrowUpRight,

  /// `BarChartSquare02`
  barChartSquare02,

  /// `Bell01`
  bell01,

  /// `BookOpen01`
  bookOpen01,

  /// `Calendar`
  calendar,

  /// `Check`
  check,

  /// `CheckCircle`
  checkCircle,

  /// `CheckDone01`
  checkDone01,

  /// `ChevronDown`
  chevronDown,

  /// `ChevronLeft`
  chevronLeft,

  /// `ChevronLeftDouble`
  chevronLeftDouble,

  /// `ChevronRight`
  chevronRight,

  /// `ChevronRightDouble`
  chevronRightDouble,

  /// `ChevronSelectorVertical`
  chevronSelectorVertical,

  /// `ChevronUp`
  chevronUp,

  /// `Clock`
  clock,

  /// `Code02`
  code02,

  /// `Container`
  container,

  /// `Copy01`
  copy01,

  /// `Cube01`
  cube01,

  /// `DotsHorizontal`
  dotsHorizontal,

  /// `DotsVertical`
  dotsVertical,

  /// `Download01`
  download01,

  /// `DownloadCloud02`
  downloadCloud02,

  /// `Edit01`
  edit01,

  /// `Edit02`
  edit02,

  /// `Edit03`
  edit03,

  /// `Edit04`
  edit04,

  /// `Eye`
  eye,

  /// `EyeOff`
  eyeOff,

  /// `File04`
  file04,

  /// `FilterLines`
  filterLines,

  /// `Folder`
  folder,

  /// `Globe01`
  globe01,

  /// `Grid01`
  grid01,

  /// `HelpCircle`
  helpCircle,

  /// `HomeLine`
  homeLine,

  /// `Image01`
  image01,

  /// `InfoCircle`
  infoCircle,

  /// `LayersThree01`
  layersThree01,

  /// `LayersTwo01`
  layersTwo01,

  /// `LifeBuoy01`
  lifeBuoy01,

  /// `Link01`
  link01,

  /// `Lock01`
  lock01,

  /// `Lock03`
  lock03,

  /// `LogOut01`
  logOut01,

  /// `Mail01`
  mail01,

  /// `Menu02`
  menu02,

  /// `MessageChatCircle`
  messageChatCircle,

  /// `Minus`
  minus,

  /// `Moon01`
  moon01,

  /// `PieChart03`
  pieChart03,

  /// `Placeholder`
  placeholder,

  /// `Plus`
  plus,

  /// `RefreshCcw02`
  refreshCcw02,

  /// `Rows01`
  rows01,

  /// `Scissors01`
  scissors01,

  /// `SearchLg`
  searchLg,

  /// `SearchMd`
  searchMd,

  /// `Send01`
  send01,

  /// `Settings01`
  settings01,

  /// `Share04`
  share04,

  /// `Star01`
  star01,

  /// `Sun`
  sun,

  /// `TerminalSquare`
  terminalSquare,

  /// `Trash01`
  trash01,

  /// `Trash02`
  trash02,

  /// `UploadCloud02`
  uploadCloud02,

  /// `User01`
  user01,

  /// `UserCircle`
  userCircle,

  /// `UserSquare`
  userSquare,

  /// `Users01`
  users01,

  /// `XCircle`
  xCircle,

  /// `XClose`
  xClose,

  /// `Zap`
  zap,
}

/// Draws an Untitled UI line icon in the ambient [IconTheme] color.
///
/// Mirrors `<Icon className="size-5 text-fg-quaternary" />` from the React
/// library: [size] defaults to the [IconTheme] size (or 20) and [color] to
/// the [IconTheme] color.
class UuiIcon extends StatelessWidget {
  const UuiIcon(
    this.icon, {
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 2.0,
    this.semanticLabel,
  });

  final UuiIcons icon;
  final double? size;
  final Color? color;

  /// Stroke width on the 24px grid (Untitled UI uses `2`, and `2.25`/`3`
  /// for small badge icons).
  final double strokeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final effectiveSize = size ?? iconTheme.size ?? 20.0;
    final effectiveColor = color ?? iconTheme.color ?? const Color(0xFF000000);
    return UuiSvg(
      width: effectiveSize,
      height: effectiveSize,
      viewBox: const Rect.fromLTWH(0, 0, 24, 24),
      color: effectiveColor,
      semanticLabel: semanticLabel,
      layers: [
        for (final d in _uuiIconPaths[icon]!)
          UuiSvgLayer(
            d,
            stroke: effectiveColor,
            strokeWidth: strokeWidth,
            useCurrentColor: true,
          ),
      ],
    );
  }
}
