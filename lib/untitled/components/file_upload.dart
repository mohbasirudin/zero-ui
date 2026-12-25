import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../foundations/uui_icon.dart';
import '../theme/uui_theme.dart';
import '../theme/uui_typography.dart';
import 'buttons.dart';
import 'featured_icon.dart';
import 'progress_indicators.dart';

/// Formats a byte count like Untitled UI: "0 KB", "512 B", "1 MB", "3 GB".
String uuiReadableFileSize(int bytes) {
  if (bytes <= 0) return '0 KB';
  const suffixes = ['B', 'KB', 'MB', 'GB', 'TB', 'PB', 'EB', 'ZB', 'YB'];
  final i = math.min(
    (math.log(bytes) / math.log(1024)).floor(),
    suffixes.length - 1,
  );
  return '${(bytes / math.pow(1024, i)).floor()} ${suffixes[i]}';
}

/// Whether a file matches an HTML-style `accept` list such as
/// `"image/*,.pdf,application/zip"`. A null or empty [accept] accepts all.
bool uuiIsFileTypeAccepted({
  required String fileName,
  String? mimeType,
  String? accept,
}) {
  if (accept == null || accept.trim().isEmpty) return true;
  final ext = fileName.contains('.')
      ? '.${fileName.split('.').last.toLowerCase()}'
      : '';
  final mime = (mimeType ?? '').toLowerCase();
  return accept.split(',').map((t) => t.trim().toLowerCase()).any((type) {
    if (type.startsWith('.')) return ext == type;
    if (type.endsWith('/*')) {
      return mime.startsWith(type.substring(0, type.length - 1));
    }
    return mime == type;
  });
}

/// Visual variant of a [UuiFileTypeIcon].
enum UuiFileIconVariant {
  /// White page with a colored extension label.
  defaultStyle,

  /// Page filled with the type color.
  solid,

  /// White page with a gray label.
  gray,
}

/// A file-type icon: a page with a folded corner and an extension label,
/// colored by type (PDF red, DOC blue, XLS green, …).
///
/// [type] is a file extension or name ("pdf", "report.docx"); unknown types
/// render a plain page.
class UuiFileTypeIcon extends StatelessWidget {
  const UuiFileTypeIcon({
    super.key,
    this.type,
    this.variant = UuiFileIconVariant.defaultStyle,
    this.size = 40,
  });

  final String? type;
  final UuiFileIconVariant variant;
  final double size;

  static String? _extension(String? type) {
    if (type == null || type.isEmpty) return null;
    final t = type.toLowerCase();
    if (t.contains('/')) {
      // MIME type.
      final sub = t.split('/').last;
      return switch (sub) {
        'jpeg' => 'jpg',
        'svg+xml' => 'svg',
        'plain' => 'txt',
        'vnd.ms-excel' => 'xls',
        'msword' => 'doc',
        _ => sub.length <= 4 ? sub : null,
      };
    }
    return t.split('.').last;
  }

  static Color _colorFor(String ext) => switch (ext) {
    'pdf' => const Color(0xFFD92D20),
    'doc' || 'docx' || 'rtf' => const Color(0xFF155EEF),
    'xls' || 'xlsx' || 'csv' => const Color(0xFF079455),
    'ppt' || 'pptx' || 'key' => const Color(0xFFE62E05),
    'jpg' ||
    'jpeg' ||
    'png' ||
    'gif' ||
    'webp' ||
    'svg' ||
    'img' ||
    'tiff' ||
    'bmp' ||
    'heic' => const Color(0xFF7F56D9),
    'mp4' || 'mov' || 'avi' || 'mkv' || 'webm' => const Color(0xFF155EEF),
    'mp3' || 'wav' || 'aac' || 'flac' || 'ogg' => const Color(0xFFDD2590),
    'zip' || 'rar' || '7z' || 'tar' || 'gz' => const Color(0xFF344054),
    'fig' || 'sketch' || 'xd' || 'psd' || 'ai' => const Color(0xFF6938EF),
    'js' ||
    'ts' ||
    'html' ||
    'css' ||
    'json' ||
    'xml' ||
    'dart' ||
    'py' ||
    'java' ||
    'sql' => const Color(0xFF444CE7),
    _ => const Color(0xFF344054),
  };

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final ext = _extension(type);
    final typeColor = ext == null ? null : _colorFor(ext);
    final label = ext == null || ext == 'empty'
        ? null
        : ext.toUpperCase().substring(0, math.min(4, ext.length));
    return Semantics(
      label: label == null ? 'File' : '$label file',
      child: SizedBox.square(
        dimension: size,
        child: FittedBox(
          child: SizedBox.square(
            dimension: 40,
            child: CustomPaint(
              painter: _FilePagePainter(
                variant: variant,
                typeColor: typeColor,
                dark: theme.isDark,
              ),
              child: label == null
                  ? null
                  : Align(
                      alignment: const Alignment(-1, 0.3),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 3,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: switch (variant) {
                            UuiFileIconVariant.defaultStyle => typeColor,
                            UuiFileIconVariant.solid => null,
                            UuiFileIconVariant.gray => const Color(0xFF475467),
                          },
                          borderRadius: BorderRadius.circular(2),
                        ),
                        child: Text(
                          label,
                          maxLines: 1,
                          style: const TextStyle(
                            fontSize: 9,
                            height: 1.1,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFFFFFF),
                          ),
                        ),
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FilePagePainter extends CustomPainter {
  _FilePagePainter({
    required this.variant,
    required this.typeColor,
    required this.dark,
  });

  final UuiFileIconVariant variant;
  final Color? typeColor;
  final bool dark;

  @override
  void paint(Canvas canvas, Size size) {
    // 40×40 viewBox: page from x=4 to x=36 with a 12px folded corner.
    final page = Path()
      ..moveTo(8, 0.75)
      ..lineTo(24, 0.75)
      ..lineTo(35.25, 12)
      ..lineTo(35.25, 36)
      ..arcToPoint(const Offset(32, 39.25), radius: const Radius.circular(3.25))
      ..lineTo(8, 39.25)
      ..arcToPoint(const Offset(4.75, 36), radius: const Radius.circular(3.25))
      ..lineTo(4.75, 4)
      ..arcToPoint(const Offset(8, 0.75), radius: const Radius.circular(3.25))
      ..close();
    final corner = Path()
      ..moveTo(24, 0.75)
      ..lineTo(24, 8)
      ..arcToPoint(
        const Offset(28, 12),
        radius: const Radius.circular(4),
        clockwise: false,
      )
      ..lineTo(35.25, 12);

    final solid = variant == UuiFileIconVariant.solid;
    final fill = solid
        ? (typeColor ?? const Color(0xFF475467))
        : (dark ? const Color(0xFF0C111D) : const Color(0xFFFFFFFF));
    final stroke = solid
        ? fill
        : (dark ? const Color(0xFF333741) : const Color(0xFFD0D5DD));
    canvas.drawPath(page, Paint()..color = fill);
    canvas.drawPath(
      page,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = stroke,
    );
    canvas.drawPath(
      corner,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..color = solid ? const Color(0x66FFFFFF) : stroke,
    );
  }

  @override
  bool shouldRepaint(_FilePagePainter old) =>
      old.variant != variant || old.typeColor != typeColor || old.dark != dark;
}

/// Untitled UI `FileUpload.DropZone`: a bordered drop area with an upload
/// icon, a "Click to upload" link and a hint.
///
/// Flutter has no built-in file picker or OS drag-and-drop, so wire
/// [onUploadPressed] to your picker (e.g. `file_selector`) and set
/// [isDraggingOver] from your drop target (e.g. `desktop_drop`). Use
/// [uuiIsFileTypeAccepted] to validate files and set [isInvalid] to turn
/// the hint red.
class UuiFileUploadDropZone extends StatelessWidget {
  const UuiFileUploadDropZone({
    super.key,
    this.onUploadPressed,
    this.hint = 'SVG, PNG, JPG or GIF (max. 800x400px)',
    this.isDisabled = false,
    this.isInvalid = false,
    this.isDraggingOver = false,
  });

  final VoidCallback? onUploadPressed;
  final String hint;
  final bool isDisabled;
  final bool isInvalid;
  final bool isDraggingOver;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final radius = BorderRadius.circular(12);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 400;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 100),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          decoration: BoxDecoration(
            color: isDisabled ? c.bgSecondary : c.bgPrimary,
            borderRadius: radius,
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: isDraggingOver ? c.borderBrand : c.borderSecondary,
              width: isDraggingOver ? 2 : 1,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              Opacity(
                opacity: isDisabled ? 0.5 : 1,
                child: const UuiFeaturedIcon(
                  icon: UuiIcon(UuiIcons.uploadCloud02),
                  color: UuiFeaturedIconColor.gray,
                  theme: UuiFeaturedIconTheme.modern,
                  size: UuiFeaturedIconSize.md,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                spacing: 4,
                children: [
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    children: [
                      UuiButton(
                        color: UuiButtonColor.linkColor,
                        size: UuiButtonSize.md,
                        isDisabled: isDisabled || onUploadPressed == null,
                        onPressed: onUploadPressed,
                        child: Text(
                          wide
                              ? 'Click to upload'
                              : 'Click to upload and attach files',
                        ),
                      ),
                      if (wide)
                        Text(
                          'or drag and drop',
                          style: theme.typography.sm.copyWith(
                            color: c.textTertiary,
                          ),
                        ),
                    ],
                  ),
                  AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 100),
                    style: theme.typography.xs.copyWith(
                      color: isInvalid ? c.textErrorPrimary : c.textTertiary,
                    ),
                    textAlign: TextAlign.center,
                    child: Text(hint, textAlign: TextAlign.center),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Style of a [UuiFileListItem].
enum UuiFileListItemStyle {
  /// Status row and a progress bar (`FileListItemProgressBar`).
  progressBar,

  /// The background fills as the upload progresses
  /// (`FileListItemProgressFill`).
  progressFill,
}

/// Untitled UI uploaded-file row with upload progress, completion and
/// failure states.
class UuiFileListItem extends StatelessWidget {
  const UuiFileListItem({
    super.key,
    required this.name,
    required this.size,
    required this.progress,
    this.failed = false,
    this.type,
    this.style = UuiFileListItemStyle.progressBar,
    this.iconVariant,
    this.onDelete,
    this.onRetry,
  });

  final String name;

  /// File size in bytes.
  final int size;

  /// Upload progress from 0 to 100.
  final double progress;
  final bool failed;

  /// File extension, name or MIME type used for the icon; defaults to the
  /// extension of [name].
  final String? type;
  final UuiFileListItemStyle style;

  /// Icon variant; defaults to `defaultStyle` for [UuiFileListItemStyle.progressBar]
  /// and `solid` for [UuiFileListItemStyle.progressFill].
  final UuiFileIconVariant? iconVariant;
  final VoidCallback? onDelete;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = UuiTheme.of(context);
    final c = theme.colors;
    final complete = progress >= 100;
    final fill = style == UuiFileListItemStyle.progressFill;
    final radius = BorderRadius.circular(12);
    final sm = theme.typography.sm;

    final icon = UuiFileTypeIcon(
      type: type ?? (name.contains('.') ? name : null),
      variant:
          iconVariant ??
          (fill ? UuiFileIconVariant.solid : UuiFileIconVariant.defaultStyle),
    );

    Widget status;
    if (fill) {
      status = Row(
        spacing: 8,
        children: [
          Flexible(
            child: Text(
              failed
                  ? 'Upload failed, please try again'
                  : uuiReadableFileSize(size),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sm.copyWith(color: c.textTertiary),
            ),
          ),
          if (!failed) ...[
            _Divider(color: c.borderPrimary),
            UuiIcon(
              complete ? UuiIcons.checkCircle : UuiIcons.uploadCloud02,
              size: 16,
              strokeWidth: 2.5,
              color: complete ? c.fgSuccessPrimary : c.fgQuaternary,
            ),
            Text(
              '${progress.round()}%',
              style: sm.copyWith(color: c.textTertiary),
            ),
          ],
        ],
      );
    } else {
      final (
        statusIcon,
        Color iconColor,
        String label,
        Color labelColor,
      ) = complete
          ? (
              UuiIcons.checkCircle,
              c.fgSuccessPrimary,
              'Complete',
              c.textSuccessPrimary,
            )
          : failed
          ? (UuiIcons.xCircle, c.fgErrorPrimary, 'Failed', c.textErrorPrimary)
          : (
              UuiIcons.uploadCloud02,
              c.fgQuaternary,
              'Uploading...',
              c.textQuaternary,
            );
      status = Row(
        spacing: 8,
        children: [
          Flexible(
            child: Text(
              uuiReadableFileSize(size),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sm.copyWith(color: c.textTertiary),
            ),
          ),
          _Divider(color: c.borderPrimary),
          UuiIcon(
            statusIcon,
            size: 16,
            strokeWidth: failed ? 2 : 2.5,
            color: iconColor,
          ),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: sm.medium.copyWith(color: labelColor),
            ),
          ),
        ],
      );
    }

    final delete = Transform.translate(
      offset: const Offset(8, -8),
      child: UuiUtilityButton(
        icon: const UuiIcon(UuiIcons.trash01),
        size: UuiUtilityButtonSize.xs,
        color: UuiUtilityButtonColor.tertiary,
        tooltip: 'Delete',
        onPressed: onDelete,
      ),
    );

    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: sm.medium.copyWith(color: c.textSecondary),
                  ),
                  status,
                ],
              ),
            ),
            delete,
          ],
        ),
        if (!fill && !failed)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: UuiProgressBar(
              value: progress,
              labelPosition: UuiProgressLabelPosition.right,
            ),
          ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: UuiButton(
              color: UuiButtonColor.linkDestructive,
              size: UuiButtonSize.sm,
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ),
      ],
    );

    final ring = BoxDecoration(
      borderRadius: radius,
      border: Border.all(
        color: failed ? c.borderError : c.borderSecondary,
        width: failed ? 2 : 1,
      ),
    );

    return Semantics(
      container: true,
      label: name,
      value: failed ? 'Failed' : '${progress.round()}%',
      child: Container(
        decoration: BoxDecoration(color: c.bgPrimary, borderRadius: radius),
        foregroundDecoration: ring,
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            if (fill)
              Positioned.fill(
                child: AnimatedOpacity(
                  duration: const Duration(milliseconds: 150),
                  opacity: complete ? 0 : 1,
                  child: FractionallySizedBox(
                    alignment: AlignmentDirectional.centerStart,
                    widthFactor: (progress / 100).clamp(0.0, 1.0),
                    child: ColoredBox(color: c.bgSecondary),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 12,
                children: [
                  icon,
                  Expanded(child: details),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 12,
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(1),
    ),
  );
}

/// Untitled UI `FileUpload.Root` + `FileUpload.List`: a drop zone above a
/// list of uploaded files.
class UuiFileUpload extends StatelessWidget {
  const UuiFileUpload({
    super.key,
    required this.dropZone,
    this.files = const [],
  });

  final Widget dropZone;

  /// Usually [UuiFileListItem]s.
  final List<Widget> files;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 16,
      children: [
        dropZone,
        if (files.isNotEmpty)
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            alignment: Alignment.topCenter,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 12,
              children: files,
            ),
          ),
      ],
    );
  }
}
