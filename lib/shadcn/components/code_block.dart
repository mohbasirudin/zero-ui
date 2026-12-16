import 'dart:async';
import 'dart:ui' show FontFeature, PointerDeviceKind;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../theme/shad_theme.dart';
import '../utils/shad_focus_ring.dart';
import '../utils/shad_icons.dart';
import '../utils/shad_scroll_fade.dart';
import 'button.dart';

/// Size presets for [ShadCodeBlock], matching shadcn/ui `CodeBlock`.
enum ShadCodeBlockSize { defaultSize, sm }

/// Visual tone variants for [ShadCodeBlock], matching shadcn/ui `CodeBlock`.
enum ShadCodeBlockVariant { defaultVariant, destructive }

/// Per-line highlight / diff variants for [ShadCodeBlockLine].
enum ShadCodeBlockLineVariant { defaultVariant, highlighted, added, removed }

class _ShadCodeBlockScope extends InheritedWidget {
  const _ShadCodeBlockScope({
    required this.variant,
    required this.size,
    required this.hovered,
    required this.focused,
    required this.touchDetected,
    required this.hasHeader,
    required this.isInsideHeader,
    required super.child,
  });

  final ShadCodeBlockVariant variant;
  final ShadCodeBlockSize size;
  final bool hovered;
  final bool focused;
  final bool touchDetected;
  final bool hasHeader;
  final bool isInsideHeader;

  static _ShadCodeBlockScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<_ShadCodeBlockScope>();
  }

  @override
  bool updateShouldNotify(_ShadCodeBlockScope oldWidget) {
    return variant != oldWidget.variant ||
        size != oldWidget.size ||
        hovered != oldWidget.hovered ||
        focused != oldWidget.focused ||
        touchDetected != oldWidget.touchDetected ||
        hasHeader != oldWidget.hasHeader ||
        isInsideHeader != oldWidget.isInsideHeader;
  }
}

class _ShadCodeBlockLineScope extends InheritedWidget {
  const _ShadCodeBlockLineScope({
    required this.lineNumber,
    required this.showLineNumbers,
    required this.gutterWidth,
    required this.hasDiffLines,
    required this.wrap,
    required this.horizontalPadding,
    required this.codeStyle,
    required this.lineHeight,
    required super.child,
  });

  final int? lineNumber;
  final bool showLineNumbers;
  final double gutterWidth;
  final bool hasDiffLines;
  final bool wrap;
  final double horizontalPadding;
  final TextStyle codeStyle;
  final double lineHeight;

  static _ShadCodeBlockLineScope? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<_ShadCodeBlockLineScope>();
  }

  @override
  bool updateShouldNotify(_ShadCodeBlockLineScope oldWidget) {
    return lineNumber != oldWidget.lineNumber ||
        showLineNumbers != oldWidget.showLineNumbers ||
        gutterWidth != oldWidget.gutterWidth ||
        hasDiffLines != oldWidget.hasDiffLines ||
        wrap != oldWidget.wrap ||
        horizontalPadding != oldWidget.horizontalPadding ||
        codeStyle != oldWidget.codeStyle ||
        lineHeight != oldWidget.lineHeight;
  }
}

/// Lightweight built-in syntax and ANSI highlighter producing one [InlineSpan]
/// per line for [ShadCodeBlockContent] and [ShadCodeBlockLine].
///
/// Supports `ansi` terminal colors (reset per line), common languages
/// (`dart`, `ts`/`typescript`/`tsx`, `js`/`javascript`/`jsx`, `json`,
/// `python`/`py`, `bash`/`sh`/`shell`, `css`, `html`/`xml`, `sql`, `yaml`/`yml`,
/// `diff`, `markdown`/`md`), and falls back cleanly to plain text for unknown
/// languages. A single trailing newline is ignored.
List<InlineSpan> shadHighlightCode(
  String code, {
  String? language,
  required ShadThemeData theme,
}) {
  final normalized = code.endsWith('\n')
      ? code.substring(0, code.length - 1)
      : code;
  final lines = normalized.split('\n');
  final lang = language?.trim().toLowerCase();

  if (lang == null ||
      lang.isEmpty ||
      lang == 'text' ||
      lang == 'plain' ||
      lang == 'txt') {
    return lines.map<InlineSpan>((line) => TextSpan(text: line)).toList();
  }

  if (lang == 'ansi') {
    return lines
        .map<InlineSpan>((line) => _highlightAnsiLine(line, theme))
        .toList();
  }

  final palette = _ShadCodePalette.fromTheme(theme);

  if (lang == 'diff') {
    return lines.map<InlineSpan>((line) {
      if (line.startsWith('@@')) {
        return TextSpan(
          text: line,
          style: TextStyle(color: palette.comment),
        );
      }
      if (line.startsWith('+')) {
        return TextSpan(
          text: line,
          style: TextStyle(color: theme.colors.success),
        );
      }
      if (line.startsWith('-')) {
        return TextSpan(
          text: line,
          style: TextStyle(color: theme.colors.destructive),
        );
      }
      return TextSpan(text: line);
    }).toList();
  }

  if (lang == 'json') {
    return lines
        .map<InlineSpan>((line) => _highlightJsonLine(line, palette))
        .toList();
  }

  if (lang == 'bash' || lang == 'sh' || lang == 'shell' || lang == 'zsh') {
    return lines
        .map<InlineSpan>((line) => _highlightShellLine(line, palette))
        .toList();
  }

  if (lang == 'css' || lang == 'scss') {
    return _highlightCssLines(lines, palette);
  }

  if (lang == 'html' || lang == 'xml') {
    return lines
        .map<InlineSpan>((line) => _highlightMarkupLine(line, palette))
        .toList();
  }

  if (lang == 'yaml' || lang == 'yml') {
    return lines
        .map<InlineSpan>((line) => _highlightYamlLine(line, palette))
        .toList();
  }

  if (lang == 'markdown' || lang == 'md') {
    return lines
        .map<InlineSpan>((line) => _highlightMarkdownLine(line, palette))
        .toList();
  }

  if (lang == 'sql') {
    return lines
        .map<InlineSpan>(
          (line) => _highlightCodeLine(
            line,
            palette,
            _sqlKeywords,
            hashComment: false,
            dashComment: true,
          ),
        )
        .toList();
  }

  if (lang == 'python' || lang == 'py') {
    return lines
        .map<InlineSpan>(
          (line) => _highlightCodeLine(
            line,
            palette,
            _pythonKeywords,
            hashComment: true,
            dashComment: false,
          ),
        )
        .toList();
  }

  if (lang == 'dart' ||
      lang == 'ts' ||
      lang == 'typescript' ||
      lang == 'tsx' ||
      lang == 'js' ||
      lang == 'javascript' ||
      lang == 'jsx') {
    final keywords = lang == 'dart' ? _dartKeywords : _tsKeywords;
    return _highlightCStyleLines(lines, palette, keywords);
  }

  return lines.map<InlineSpan>((line) => TextSpan(text: line)).toList();
}

@immutable
class _ShadCodePalette {
  const _ShadCodePalette({
    required this.keyword,
    required this.string,
    required this.number,
    required this.comment,
    required this.type,
    required this.function,
    required this.property,
    required this.punctuation,
  });

  factory _ShadCodePalette.fromTheme(ShadThemeData theme) {
    final isDark = theme.brightness == Brightness.dark;
    if (isDark) {
      return _ShadCodePalette(
        keyword: const Color(0xFFC084FC),
        string: const Color(0xFF4ADE80),
        number: const Color(0xFFFB923C),
        comment: theme.colors.mutedForeground,
        type: const Color(0xFF38BDF8),
        function: const Color(0xFF60A5FA),
        property: const Color(0xFF93C5FD),
        punctuation: theme.colors.mutedForeground,
      );
    }
    return _ShadCodePalette(
      keyword: const Color(0xFF7C3AED),
      string: const Color(0xFF15803D),
      number: const Color(0xFFC2410C),
      comment: theme.colors.mutedForeground,
      type: const Color(0xFF0369A1),
      function: const Color(0xFF1D4ED8),
      property: const Color(0xFF0F766E),
      punctuation: theme.colors.mutedForeground,
    );
  }

  final Color keyword;
  final Color string;
  final Color number;
  final Color comment;
  final Color type;
  final Color function;
  final Color property;
  final Color punctuation;
}

const Set<String> _tsKeywords = {
  'as',
  'async',
  'await',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'default',
  'delete',
  'do',
  'else',
  'enum',
  'export',
  'extends',
  'false',
  'finally',
  'for',
  'from',
  'function',
  'if',
  'implements',
  'import',
  'in',
  'instanceof',
  'interface',
  'let',
  'new',
  'null',
  'of',
  'package',
  'private',
  'protected',
  'public',
  'readonly',
  'return',
  'satisfies',
  'static',
  'super',
  'switch',
  'this',
  'throw',
  'true',
  'try',
  'type',
  'typeof',
  'undefined',
  'var',
  'void',
  'while',
  'yield',
};

const Set<String> _dartKeywords = {
  'abstract',
  'as',
  'assert',
  'async',
  'await',
  'base',
  'break',
  'case',
  'catch',
  'class',
  'const',
  'continue',
  'covariant',
  'default',
  'deferred',
  'do',
  'dynamic',
  'else',
  'enum',
  'export',
  'extends',
  'extension',
  'external',
  'factory',
  'false',
  'final',
  'finally',
  'for',
  'Function',
  'get',
  'hide',
  'if',
  'implements',
  'import',
  'in',
  'interface',
  'is',
  'late',
  'library',
  'mixin',
  'new',
  'null',
  'on',
  'operator',
  'part',
  'required',
  'rethrow',
  'return',
  'sealed',
  'set',
  'show',
  'static',
  'super',
  'switch',
  'sync',
  'this',
  'throw',
  'true',
  'try',
  'typedef',
  'var',
  'void',
  'when',
  'while',
  'with',
  'yield',
};

const Set<String> _pythonKeywords = {
  'False',
  'None',
  'True',
  'and',
  'as',
  'assert',
  'async',
  'await',
  'break',
  'class',
  'continue',
  'def',
  'del',
  'elif',
  'else',
  'except',
  'finally',
  'for',
  'from',
  'global',
  'if',
  'import',
  'in',
  'is',
  'lambda',
  'nonlocal',
  'not',
  'or',
  'pass',
  'raise',
  'return',
  'try',
  'while',
  'with',
  'yield',
};

const Set<String> _sqlKeywords = {
  'SELECT',
  'FROM',
  'WHERE',
  'INSERT',
  'INTO',
  'VALUES',
  'UPDATE',
  'SET',
  'DELETE',
  'CREATE',
  'TABLE',
  'DROP',
  'ALTER',
  'JOIN',
  'LEFT',
  'RIGHT',
  'INNER',
  'OUTER',
  'ON',
  'GROUP',
  'BY',
  'ORDER',
  'ASC',
  'DESC',
  'LIMIT',
  'OFFSET',
  'AND',
  'OR',
  'NOT',
  'NULL',
  'AS',
  'DISTINCT',
  'HAVING',
  'UNION',
  'PRIMARY',
  'KEY',
};

final RegExp _ansiRegex = RegExp(r'\x1b\[([0-9;]*)m');

InlineSpan _highlightAnsiLine(String line, ShadThemeData theme) {
  if (!line.contains('\x1b[')) {
    return TextSpan(text: line);
  }
  final isDark = theme.brightness == Brightness.dark;
  final spans = <InlineSpan>[];
  var index = 0;
  Color? currentColor;
  FontWeight? currentWeight;
  FontStyle? currentStyle;
  TextDecoration? currentDecoration;
  var dimmed = false;

  void emit(String text) {
    if (text.isEmpty) return;
    final effectiveColor = dimmed
        ? (currentColor ?? theme.colors.mutedForeground).withValues(alpha: 0.65)
        : currentColor;
    if (effectiveColor == null &&
        currentWeight == null &&
        currentStyle == null &&
        currentDecoration == null) {
      spans.add(TextSpan(text: text));
    } else {
      spans.add(
        TextSpan(
          text: text,
          style: TextStyle(
            color: effectiveColor,
            fontWeight: currentWeight,
            fontStyle: currentStyle,
            decoration: currentDecoration,
          ),
        ),
      );
    }
  }

  for (final match in _ansiRegex.allMatches(line)) {
    if (match.start > index) {
      emit(line.substring(index, match.start));
    }
    final rawCodes = match.group(1) ?? '';
    final codes = rawCodes.isEmpty
        ? const [0]
        : rawCodes.split(';').map((part) => int.tryParse(part) ?? 0).toList();
    for (final code in codes) {
      switch (code) {
        case 0:
          currentColor = null;
          currentWeight = null;
          currentStyle = null;
          currentDecoration = null;
          dimmed = false;
        case 1:
          currentWeight = FontWeight.w700;
        case 2:
          dimmed = true;
        case 3:
          currentStyle = FontStyle.italic;
        case 4:
          currentDecoration = TextDecoration.underline;
        case 22:
          currentWeight = null;
          dimmed = false;
        case 23:
          currentStyle = null;
        case 24:
          currentDecoration = null;
        case 39:
          currentColor = null;
        default:
          final mapped = _ansiColor(code, theme, isDark);
          if (mapped != null) {
            currentColor = mapped;
          }
      }
    }
    index = match.end;
  }
  if (index < line.length) {
    emit(line.substring(index));
  }
  return TextSpan(children: spans);
}

Color? _ansiColor(int code, ShadThemeData theme, bool isDark) {
  return switch (code) {
    30 => isDark ? const Color(0xFF737373) : const Color(0xFF171717),
    31 || 91 => theme.colors.destructive,
    32 || 92 => theme.colors.success,
    33 || 93 => theme.colors.warning,
    34 || 94 => theme.colors.info,
    35 || 95 => isDark ? const Color(0xFFC084FC) : const Color(0xFF9333EA),
    36 || 96 => isDark ? const Color(0xFF22D3EE) : const Color(0xFF0891B2),
    37 || 97 => isDark ? const Color(0xFFFAFAFA) : const Color(0xFF525252),
    90 => theme.colors.mutedForeground,
    _ => null,
  };
}

List<InlineSpan> _highlightCStyleLines(
  List<String> lines,
  _ShadCodePalette palette,
  Set<String> keywords,
) {
  final result = <InlineSpan>[];
  var inBlockComment = false;
  for (final line in lines) {
    if (inBlockComment) {
      final closeIdx = line.indexOf('*/');
      if (closeIdx == -1) {
        result.add(
          TextSpan(
            text: line,
            style: TextStyle(color: palette.comment),
          ),
        );
        continue;
      }
      inBlockComment = false;
      final commentPart = line.substring(0, closeIdx + 2);
      final rest = line.substring(closeIdx + 2);
      result.add(
        TextSpan(
          children: [
            TextSpan(
              text: commentPart,
              style: TextStyle(color: palette.comment),
            ),
            _highlightCodeLine(
              rest,
              palette,
              keywords,
              hashComment: false,
              dashComment: false,
              onBlockCommentOpen: () => inBlockComment = true,
            ),
          ],
        ),
      );
      continue;
    }

    result.add(
      _highlightCodeLine(
        line,
        palette,
        keywords,
        hashComment: false,
        dashComment: false,
        onBlockCommentOpen: () => inBlockComment = true,
      ),
    );
  }
  return result;
}

final RegExp _cTokenRegex = RegExp(
  r'''(//.*$|/\*[\s\S]*?\*/|/\*.*$|"([^"\\]|\\.)*"|'([^'\\]|\\.)*'|`([^`\\]|\\.)*`|\b0x[0-9a-fA-F]+\b|\b\d+(\.\d+)?\b|@[A-Za-z_]\w*|\b[A-Za-z_]\w*\b)''',
);

final RegExp _pyTokenRegex = RegExp(
  r'''(#.*$|[fFrRbBuU]?"([^"\\]|\\.)*"|[fFrRbBuU]?'([^'\\]|\\.)*'|\b\d+(\.\d+)?\b|@[A-Za-z_]\w*|\b[A-Za-z_]\w*\b)''',
);

final RegExp _sqlTokenRegex = RegExp(
  r'''(--.*$|'([^'\\]|\\.)*'|"([^"\\]|\\.)*"|\b\d+(\.\d+)?\b|\b[A-Za-z_]\w*\b)''',
);

InlineSpan _highlightCodeLine(
  String line,
  _ShadCodePalette palette,
  Set<String> keywords, {
  required bool hashComment,
  required bool dashComment,
  VoidCallback? onBlockCommentOpen,
}) {
  if (line.isEmpty) return const TextSpan(text: '');
  final regex = hashComment
      ? _pyTokenRegex
      : dashComment
      ? _sqlTokenRegex
      : _cTokenRegex;
  final spans = <InlineSpan>[];
  var cursor = 0;

  for (final match in regex.allMatches(line)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: line.substring(cursor, match.start)));
    }
    final token = match.group(0)!;
    Color? color;
    if (token.startsWith('//') ||
        token.startsWith('/*') ||
        (hashComment && token.startsWith('#')) ||
        (dashComment && token.startsWith('--'))) {
      color = palette.comment;
      if (token.startsWith('/*') && !token.endsWith('*/')) {
        onBlockCommentOpen?.call();
      }
    } else if (token.startsWith('"') ||
        token.startsWith("'") ||
        token.startsWith('`') ||
        (hashComment &&
            token.length > 1 &&
            (token[1] == '"' || token[1] == "'"))) {
      color = palette.string;
    } else if (token.startsWith('@')) {
      color = palette.property;
    } else if (RegExp(r'^(0x[0-9a-fA-F]+|\d)').hasMatch(token)) {
      color = palette.number;
    } else if (keywords.contains(token) ||
        (dashComment && keywords.contains(token.toUpperCase()))) {
      color = palette.keyword;
    } else if (token.isNotEmpty &&
        token[0] == token[0].toUpperCase() &&
        token[0] != token[0].toLowerCase()) {
      color = palette.type;
    } else if (match.end < line.length && line[match.end] == '(') {
      color = palette.function;
    }

    spans.add(
      color == null
          ? TextSpan(text: token)
          : TextSpan(
              text: token,
              style: TextStyle(color: color),
            ),
    );
    cursor = match.end;
  }

  if (cursor < line.length) {
    spans.add(TextSpan(text: line.substring(cursor)));
  }
  return TextSpan(children: spans);
}

final RegExp _jsonTokenRegex = RegExp(
  r'"([^"\\]|\\.)*"|\b(true|false|null)\b|-?\b\d+(\.\d+)?([eE][+-]?\d+)?\b',
);

InlineSpan _highlightJsonLine(String line, _ShadCodePalette palette) {
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in _jsonTokenRegex.allMatches(line)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: line.substring(cursor, match.start)));
    }
    final token = match.group(0)!;
    Color color;
    if (token.startsWith('"')) {
      final after = line.substring(match.end).trimLeft();
      color = after.startsWith(':') ? palette.property : palette.string;
    } else if (token == 'true' || token == 'false' || token == 'null') {
      color = palette.keyword;
    } else {
      color = palette.number;
    }
    spans.add(
      TextSpan(
        text: token,
        style: TextStyle(color: color),
      ),
    );
    cursor = match.end;
  }
  if (cursor < line.length) {
    spans.add(TextSpan(text: line.substring(cursor)));
  }
  return TextSpan(children: spans);
}

final RegExp _shellTokenRegex = RegExp(
  r'''(#.*$|"([^"\\]|\\.)*"|'([^'\\]|\\.)*'|\$[A-Za-z_]\w*|\b[A-Z][A-Z0-9_]*=|^\s*\$\s|\s--?[A-Za-z0-9-]+)''',
);

InlineSpan _highlightShellLine(String line, _ShadCodePalette palette) {
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in _shellTokenRegex.allMatches(line)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: line.substring(cursor, match.start)));
    }
    final token = match.group(0)!;
    Color color;
    if (token.startsWith('#')) {
      color = palette.comment;
    } else if (token.startsWith('"') || token.startsWith("'")) {
      color = palette.string;
    } else if (token.trimLeft().startsWith('-')) {
      color = palette.property;
    } else if (token.endsWith('=')) {
      color = palette.type;
    } else {
      color = palette.keyword;
    }
    spans.add(
      TextSpan(
        text: token,
        style: TextStyle(color: color),
      ),
    );
    cursor = match.end;
  }
  if (cursor < line.length) {
    spans.add(TextSpan(text: line.substring(cursor)));
  }
  return TextSpan(children: spans);
}

final RegExp _cssTokenRegex = RegExp(
  r'''(/\*.*?\*/|"([^"\\]|\\.)*"|'([^'\\]|\\.)*'|@[a-zA-Z-]+|--[a-zA-Z0-9-]+|#[0-9a-fA-F]{3,8}\b|\b\d+(\.\d+)?(px|rem|em|%|vh|vw|ms|s|deg)?\b|:[a-zA-Z-]+)''',
);

List<InlineSpan> _highlightCssLines(
  List<String> lines,
  _ShadCodePalette palette,
) {
  return lines.map<InlineSpan>((line) {
    final spans = <InlineSpan>[];
    var cursor = 0;
    for (final match in _cssTokenRegex.allMatches(line)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: line.substring(cursor, match.start)));
      }
      final token = match.group(0)!;
      Color color;
      if (token.startsWith('/*')) {
        color = palette.comment;
      } else if (token.startsWith('"') || token.startsWith("'")) {
        color = palette.string;
      } else if (token.startsWith('@') || token.startsWith(':')) {
        color = palette.keyword;
      } else if (token.startsWith('--')) {
        color = palette.property;
      } else {
        color = palette.number;
      }
      spans.add(
        TextSpan(
          text: token,
          style: TextStyle(color: color),
        ),
      );
      cursor = match.end;
    }
    if (cursor < line.length) {
      spans.add(TextSpan(text: line.substring(cursor)));
    }
    return TextSpan(children: spans);
  }).toList();
}

final RegExp _markupTokenRegex = RegExp(
  r'''(<!--.*?-->|</?[A-Za-z][A-Za-z0-9-]*|/?>|"([^"\\]|\\.)*"|'([^'\\]|\\.)*')''',
);

InlineSpan _highlightMarkupLine(String line, _ShadCodePalette palette) {
  final spans = <InlineSpan>[];
  var cursor = 0;
  for (final match in _markupTokenRegex.allMatches(line)) {
    if (match.start > cursor) {
      spans.add(TextSpan(text: line.substring(cursor, match.start)));
    }
    final token = match.group(0)!;
    Color color;
    if (token.startsWith('<!--')) {
      color = palette.comment;
    } else if (token.startsWith('"') || token.startsWith("'")) {
      color = palette.string;
    } else if (token.startsWith('<')) {
      color = palette.keyword;
    } else {
      color = palette.punctuation;
    }
    spans.add(
      TextSpan(
        text: token,
        style: TextStyle(color: color),
      ),
    );
    cursor = match.end;
  }
  if (cursor < line.length) {
    spans.add(TextSpan(text: line.substring(cursor)));
  }
  return TextSpan(children: spans);
}

final RegExp _yamlLineRegex = RegExp(r'^(\s*)([A-Za-z0-9_.-]+)(:)(\s*)(.*)$');

InlineSpan _highlightYamlLine(String line, _ShadCodePalette palette) {
  final trimmed = line.trimLeft();
  if (trimmed.startsWith('#')) {
    return TextSpan(
      text: line,
      style: TextStyle(color: palette.comment),
    );
  }
  final match = _yamlLineRegex.firstMatch(line);
  if (match == null) {
    return TextSpan(text: line);
  }
  final indent = match.group(1)!;
  final key = match.group(2)!;
  final colon = match.group(3)!;
  final space = match.group(4)!;
  final val = match.group(5)!;
  Color? valColor;
  if (val == 'true' || val == 'false' || val == 'null') {
    valColor = palette.keyword;
  } else if (RegExp(r'^-?\d+(\.\d+)?$').hasMatch(val)) {
    valColor = palette.number;
  } else if (val.startsWith('"') || val.startsWith("'")) {
    valColor = palette.string;
  }
  return TextSpan(
    children: [
      TextSpan(text: indent),
      TextSpan(
        text: key,
        style: TextStyle(color: palette.property),
      ),
      TextSpan(text: colon + space),
      valColor == null
          ? TextSpan(text: val)
          : TextSpan(
              text: val,
              style: TextStyle(color: valColor),
            ),
    ],
  );
}

InlineSpan _highlightMarkdownLine(String line, _ShadCodePalette palette) {
  if (line.startsWith('#')) {
    return TextSpan(
      text: line,
      style: TextStyle(color: palette.keyword, fontWeight: FontWeight.w600),
    );
  }
  if (line.startsWith('```')) {
    return TextSpan(
      text: line,
      style: TextStyle(color: palette.comment),
    );
  }
  return TextSpan(text: line);
}

/// Surface holding a code block's header, floating or inline actions,
/// scrollable/wrappable code content, and optional footer, matching the
/// shadcn/ui `CodeBlock` component.
class ShadCodeBlock extends StatefulWidget {
  const ShadCodeBlock({
    super.key,
    this.variant = ShadCodeBlockVariant.defaultVariant,
    this.size = ShadCodeBlockSize.defaultSize,
    this.header,
    this.actions,
    this.content,
    this.footer,
    this.children,
    this.child,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.semanticLabel,
  }) : assert(
         child == null || children == null,
         'Provide either child or children, not both.',
       );

  /// Visual tone (`defaultVariant` or `destructive` for errors).
  final ShadCodeBlockVariant variant;

  /// Size preset (`defaultSize` or compact `sm` for trace/tool output).
  final ShadCodeBlockSize size;

  /// Optional header slot (typically [ShadCodeBlockHeader]).
  final Widget? header;

  /// Optional floating actions slot rendered at top-end when there is no header.
  final Widget? actions;

  /// Optional content slot (typically [ShadCodeBlockContent]).
  final Widget? content;

  /// Optional footer slot (typically [ShadCodeBlockFooter]).
  final Widget? footer;

  /// Compositional list of children (`ShadCodeBlockHeader`,
  /// `ShadCodeBlockActions`, `ShadCodeBlockContent`, `ShadCodeBlockFooter`).
  final List<Widget>? children;

  /// Single custom child subtree.
  final Widget? child;

  /// Optional corner radius override (defaults to `theme.radii.borderRadiusLg`).
  final BorderRadiusGeometry? borderRadius;

  /// Optional surface background color override.
  final Color? backgroundColor;

  /// Optional border color override.
  final Color? borderColor;

  /// Accessible label for the code block container.
  final String? semanticLabel;

  @override
  State<ShadCodeBlock> createState() => _ShadCodeBlockState();
}

class _ShadCodeBlockState extends State<ShadCodeBlock> {
  bool _hovered = false;
  bool _focused = false;
  bool _touchDetected = false;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isDestructive = widget.variant == ShadCodeBlockVariant.destructive;

    final effectiveBg =
        widget.backgroundColor ??
        (isDestructive
            ? theme.colors.destructive.withValues(alpha: isDark ? 0.14 : 0.06)
            : (isDark
                  ? theme.colors.card
                  : theme.colors.muted.withValues(alpha: 0.45)));
    final effectiveBorder =
        widget.borderColor ??
        (isDestructive
            ? theme.colors.destructive.withValues(alpha: isDark ? 0.4 : 0.3)
            : theme.colors.border);
    final effectiveFg = isDestructive
        ? theme.colors.destructive
        : theme.colors.foreground;
    final effectiveRadius =
        widget.borderRadius ??
        (widget.size == ShadCodeBlockSize.sm
            ? theme.radii.borderRadiusMd
            : theme.radii.borderRadiusLg);

    final List<Widget> columnChildren = [];
    Widget? floatingActions = widget.actions;
    var hasHeader = widget.header != null;

    if (widget.header != null) {
      columnChildren.add(widget.header!);
    }
    if (widget.content != null) {
      columnChildren.add(widget.content!);
    }
    if (widget.footer != null) {
      columnChildren.add(widget.footer!);
    }
    if (widget.child != null) {
      if (widget.child is ShadCodeBlockHeader) {
        hasHeader = true;
      }
      columnChildren.add(widget.child!);
    }
    if (widget.children != null) {
      for (final item in widget.children!) {
        if (item is ShadCodeBlockHeader) {
          hasHeader = true;
          columnChildren.add(item);
        } else if (item is ShadCodeBlockActions) {
          floatingActions = item;
        } else {
          columnChildren.add(item);
        }
      }
    }

    Widget body = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: columnChildren,
    );

    if (floatingActions != null && !hasHeader) {
      final inset = widget.size == ShadCodeBlockSize.sm ? 6.0 : 8.0;
      body = Stack(
        children: [
          body,
          PositionedDirectional(top: inset, end: inset, child: floatingActions),
        ],
      );
    } else if (floatingActions != null && hasHeader) {
      columnChildren.add(floatingActions);
    }

    Widget surface = Container(
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: effectiveRadius,
        border: Border.all(color: effectiveBorder),
      ),
      child: ClipRRect(
        borderRadius: effectiveRadius,
        child: DefaultTextStyle(
          style: theme.typography.resolve(
            widget.size == ShadCodeBlockSize.sm
                ? theme.typography.bodyXs
                : theme.typography.bodySm,
            color: effectiveFg,
          ),
          child: IconTheme(
            data: IconThemeData(
              size: widget.size == ShadCodeBlockSize.sm ? 14.0 : 15.0,
              color: isDestructive
                  ? theme.colors.destructive
                  : theme.colors.mutedForeground,
            ),
            child: body,
          ),
        ),
      ),
    );

    surface = _ShadCodeBlockScope(
      variant: widget.variant,
      size: widget.size,
      hovered: _hovered,
      focused: _focused,
      touchDetected: _touchDetected,
      hasHeader: hasHeader,
      isInsideHeader: false,
      child: surface,
    );

    surface = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        if (event.kind == PointerDeviceKind.touch && !_touchDetected) {
          setState(() => _touchDetected = true);
        }
      },
      child: MouseRegion(
        onEnter: (_) {
          if (!_hovered) setState(() => _hovered = true);
        },
        onExit: (_) {
          if (_hovered) setState(() => _hovered = false);
        },
        child: Focus(
          canRequestFocus: false,
          onFocusChange: (focused) {
            if (_focused != focused) setState(() => _focused = focused);
          },
          child: surface,
        ),
      ),
    );

    if (widget.semanticLabel != null) {
      surface = Semantics(
        container: true,
        label: widget.semanticLabel,
        child: surface,
      );
    }

    return surface;
  }
}

/// Header bar for [ShadCodeBlock] holding [ShadCodeBlockTitle] and
/// [ShadCodeBlockActions]. Follows the page's [Directionality].
class ShadCodeBlockHeader extends StatelessWidget {
  const ShadCodeBlockHeader({
    super.key,
    this.title,
    this.actions,
    this.children,
    this.child,
    this.padding,
    this.backgroundColor,
    this.borderColor,
    this.gap = 8.0,
  }) : assert(
         child == null || children == null,
         'Provide either child or children, not both.',
       );

  /// Optional title slot (typically [ShadCodeBlockTitle]).
  final Widget? title;

  /// Optional actions slot (typically [ShadCodeBlockActions]).
  final Widget? actions;

  /// Compositional row children (e.g. `[ShadCodeBlockTitle(...), ShadCodeBlockActions(...)]`).
  final List<Widget>? children;

  /// Single custom header child.
  final Widget? child;

  /// Inner header padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional header background color override.
  final Color? backgroundColor;

  /// Optional bottom border color override.
  final Color? borderColor;

  /// Spacing between header items.
  final double gap;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadCodeBlockScope.maybeOf(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSm = scope?.size == ShadCodeBlockSize.sm;
    final isDestructive = scope?.variant == ShadCodeBlockVariant.destructive;

    final effectivePadding =
        padding ??
        (isSm
            ? const EdgeInsets.symmetric(horizontal: 10.0, vertical: 6.0)
            : const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0));
    final effectiveBorder =
        borderColor ??
        (isDestructive
            ? theme.colors.destructive.withValues(alpha: isDark ? 0.35 : 0.25)
            : theme.colors.border);
    final effectiveBg =
        backgroundColor ??
        (isDestructive
            ? theme.colors.destructive.withValues(alpha: isDark ? 0.08 : 0.04)
            : theme.colors.muted.withValues(alpha: isDark ? 0.35 : 0.4));

    final rowChildren = <Widget>[];
    if (title != null) {
      rowChildren.add(Expanded(child: title!));
    }
    if (actions != null) {
      rowChildren.add(actions!);
    }
    if (child != null) {
      rowChildren.add(Expanded(child: child!));
    }
    if (children != null) {
      for (var i = 0; i < children!.length; i++) {
        final item = children![i];
        if (item is ShadCodeBlockActions) {
          rowChildren.add(item);
        } else if (i == 0) {
          rowChildren.add(Expanded(child: item));
        } else {
          rowChildren.add(item);
        }
      }
    }

    Widget content = Container(
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: effectiveBg,
        border: Border(bottom: BorderSide(color: effectiveBorder)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: gap,
        children: rowChildren,
      ),
    );

    if (scope != null) {
      content = _ShadCodeBlockScope(
        variant: scope.variant,
        size: scope.size,
        hovered: scope.hovered,
        focused: scope.focused,
        touchDetected: scope.touchDetected,
        hasHeader: true,
        isInsideHeader: true,
        child: content,
      );
    }

    return content;
  }
}

/// Filename or label slot inside [ShadCodeBlockHeader], with an optional icon.
/// Automatically truncates long titles with ellipsis.
class ShadCodeBlockTitle extends StatelessWidget {
  const ShadCodeBlockTitle({
    super.key,
    this.text,
    this.leading,
    this.child,
    this.children,
    this.gap = 6.0,
    this.style,
  }) : assert(
         text != null || child != null || children != null,
         'Provide text, child, or children.',
       );

  /// Plain text filename or title.
  final String? text;

  /// Optional leading icon widget.
  final Widget? leading;

  /// Optional single child widget.
  final Widget? child;

  /// Optional compositional list of children (e.g., icon + [Text]).
  final List<Widget>? children;

  /// Spacing between icon and text.
  final double gap;

  /// Custom text style override.
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadCodeBlockScope.maybeOf(context);
    final isSm = scope?.size == ShadCodeBlockSize.sm;
    final isDestructive = scope?.variant == ShadCodeBlockVariant.destructive;
    final fg = isDestructive
        ? theme.colors.destructive
        : theme.colors.mutedForeground;

    final effectiveStyle = theme.typography
        .resolve(
          (isSm ? theme.typography.bodyXs : theme.typography.bodySm).copyWith(
            fontWeight: FontWeight.w500,
          ),
          color: fg,
        )
        .merge(style);

    final rowItems = <Widget>[];
    if (leading != null) {
      rowItems.add(leading!);
    }
    if (text != null) {
      rowItems.add(
        Flexible(
          child: Text(
            text!,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      );
    } else if (child != null) {
      rowItems.add(Flexible(child: child!));
    } else if (children != null) {
      for (var i = 0; i < children!.length; i++) {
        final item = children![i];
        if (i == children!.length - 1) {
          rowItems.add(Flexible(child: item));
        } else {
          rowItems.add(item);
        }
      }
    }

    return DefaultTextStyle(
      style: effectiveStyle,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      child: IconTheme(
        data: IconThemeData(size: isSm ? 13.0 : 14.0, color: fg),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: gap,
          children: rowItems,
        ),
      ),
    );
  }
}

/// Action bar rendered at the end of [ShadCodeBlockHeader], or floating at
/// top-end inside [ShadCodeBlock] when there is no header (revealing on hover,
/// keyboard focus, or touch).
class ShadCodeBlockActions extends StatelessWidget {
  const ShadCodeBlockActions({
    super.key,
    this.children,
    this.child,
    this.gap = 2.0,
    this.alwaysVisible = false,
    this.padding,
  }) : assert(
         (children != null) != (child != null),
         'Provide either children or child, but not both.',
       );

  /// Action buttons (e.g. wrap toggle, download, [ShadCodeBlockCopyButton]).
  final List<Widget>? children;

  /// Single action widget.
  final Widget? child;

  /// Horizontal spacing between action controls.
  final double gap;

  /// Keeps floating actions visible even when not hovered or focused.
  final bool alwaysVisible;

  /// Optional padding override when rendered as a floating overlay.
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadCodeBlockScope.maybeOf(context);
    final isFloating =
        scope != null && !scope.isInsideHeader && !scope.hasHeader;

    final Widget row = Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: gap,
      children: children ?? <Widget>[child!],
    );

    if (!isFloating) {
      return row;
    }

    final visible =
        alwaysVisible || scope.hovered || scope.focused || scope.touchDetected;
    final isDestructive = scope.variant == ShadCodeBlockVariant.destructive;

    return AnimatedOpacity(
      opacity: visible ? 1.0 : 0.0,
      duration: theme.animationDuration,
      child: Container(
        padding: padding ?? const EdgeInsets.all(2.0),
        decoration: BoxDecoration(
          color: theme.colors.background.withValues(alpha: 0.9),
          borderRadius: theme.radii.borderRadiusSm,
          border: Border.all(
            color: isDestructive
                ? theme.colors.destructive.withValues(alpha: 0.35)
                : theme.colors.border,
          ),
          boxShadow: theme.shadows.xs,
        ),
        child: row,
      ),
    );
  }
}

/// Ghost icon button that copies [value] to the system [Clipboard] and shows
/// brief check-icon feedback, matching shadcn/ui `CodeBlockCopyButton`.
class ShadCodeBlockCopyButton extends StatefulWidget {
  const ShadCodeBlockCopyButton({
    super.key,
    required this.value,
    this.onCopied,
    this.copiedDuration = const Duration(seconds: 2),
    this.disabled = false,
    this.variant = ShadButtonVariant.ghost,
    this.size = ShadButtonSize.iconXs,
    this.copyIcon,
    this.copiedIcon,
    this.focusNode,
    this.autofocus = false,
    this.semanticLabel = 'Copy',
    this.copiedSemanticLabel = 'Copied',
  });

  /// Text written to the clipboard when pressed.
  final String value;

  /// Optional callback invoked after copying succeeds.
  final VoidCallback? onCopied;

  /// How long the check feedback icon remains displayed.
  final Duration copiedDuration;

  /// Disables the copy button (e.g., while streaming an incomplete code fence).
  final bool disabled;

  /// Button visual variant (defaults to [ShadButtonVariant.ghost]).
  final ShadButtonVariant variant;

  /// Button size preset (defaults to [ShadButtonSize.iconXs]).
  final ShadButtonSize size;

  /// Custom resting copy icon widget.
  final Widget? copyIcon;

  /// Custom confirmation icon widget shown after copy.
  final Widget? copiedIcon;

  /// Optional focus node.
  final FocusNode? focusNode;

  /// Whether this button requests focus on mount.
  final bool autofocus;

  /// Accessible label while idle (`Copy`).
  final String semanticLabel;

  /// Polite live-region announcement after copying (`Copied`).
  final String copiedSemanticLabel;

  @override
  State<ShadCodeBlockCopyButton> createState() =>
      _ShadCodeBlockCopyButtonState();
}

class _ShadCodeBlockCopyButtonState extends State<ShadCodeBlockCopyButton> {
  bool _copied = false;
  Timer? _resetTimer;

  @override
  void dispose() {
    _resetTimer?.cancel();
    super.dispose();
  }

  Future<void> _handleCopy() async {
    if (widget.disabled) return;
    await Clipboard.setData(ClipboardData(text: widget.value));
    if (!mounted) return;
    _resetTimer?.cancel();
    setState(() => _copied = true);
    widget.onCopied?.call();
    _resetTimer = Timer(widget.copiedDuration, () {
      if (mounted) {
        setState(() => _copied = false);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final iconWidget = _copied
        ? (widget.copiedIcon ??
              ShadIcon(
                ShadIconData.check,
                size: 13.0,
                color: theme.colors.success,
              ))
        : (widget.copyIcon ?? const ShadIcon(ShadIconData.copy, size: 13.0));

    return Stack(
      clipBehavior: Clip.none,
      children: [
        ShadButton(
          variant: widget.variant,
          size: widget.size,
          disabled: widget.disabled,
          focusNode: widget.focusNode,
          autofocus: widget.autofocus,
          semanticLabel: _copied
              ? widget.copiedSemanticLabel
              : widget.semanticLabel,
          onPressed: widget.disabled ? null : _handleCopy,
          child: iconWidget,
        ),
        if (_copied)
          Positioned.fill(
            child: IgnorePointer(
              child: Semantics(
                liveRegion: true,
                label: widget.copiedSemanticLabel,
                child: const SizedBox.shrink(),
              ),
            ),
          ),
      ],
    );
  }
}

/// Scrollable or wrappable code body for [ShadCodeBlock], always laid out in
/// left-to-right reading direction (`dir="ltr"`), with optional line numbers,
/// diff markers, max-height scrolling, keyboard scroll support, and edge fades
/// via [ShadScrollFade].
class ShadCodeBlockContent extends StatefulWidget {
  const ShadCodeBlockContent({
    super.key,
    this.code,
    this.language,
    this.lines,
    this.children,
    this.child,
    this.lineNumbers = false,
    this.startLine = 1,
    this.wrap = false,
    this.maxHeight,
    this.scrollFade = true,
    this.scrollable = true,
    this.selectable = true,
    this.focusable = true,
    this.focusNode,
    this.horizontalController,
    this.verticalController,
    this.padding,
    this.textStyle,
  }) : assert(startLine >= 0, 'startLine must be non-negative.');

  /// Raw code string. When [language] is provided, automatically highlights via
  /// [shadHighlightCode].
  final String? code;

  /// Optional language identifier used to highlight [code].
  final String? language;

  /// Explicit list of line widgets (typically [ShadCodeBlockLine]).
  final List<Widget>? lines;

  /// Compositional alias for [lines].
  final List<Widget>? children;

  /// Custom single child widget.
  final Widget? child;

  /// Displays a non-selectable, screen-reader-hidden line number gutter.
  final bool lineNumbers;

  /// First line number when [lineNumbers] is `true` (defaults to `1`).
  final int startLine;

  /// Wraps long lines instead of scrolling horizontally.
  final bool wrap;

  /// Optional maximum height in logical pixels, enabling vertical scrolling.
  final double? maxHeight;

  /// Enables scroll-aware edge fades using [ShadScrollFade].
  final bool scrollFade;

  /// Whether vertical scrolling is active when [maxHeight] clips content.
  /// Set `false` for collapsed "Show more" previews.
  final bool scrollable;

  /// Wraps code content in a [SelectionArea] while excluding line numbers and
  /// diff markers from copied text.
  final bool selectable;

  /// Allows keyboard focus and arrow/page scrolling (`tabIndex={0}`).
  final bool focusable;

  /// Optional focus node for keyboard scrolling.
  final FocusNode? focusNode;

  /// Optional external horizontal scroll controller.
  final ScrollController? horizontalController;

  /// Optional external vertical scroll controller.
  final ScrollController? verticalController;

  /// Optional padding override around code lines.
  final EdgeInsetsGeometry? padding;

  /// Optional monospace code text style override.
  final TextStyle? textStyle;

  @override
  State<ShadCodeBlockContent> createState() => _ShadCodeBlockContentState();
}

class _ShadCodeBlockContentState extends State<ShadCodeBlockContent> {
  ScrollController? _internalHorizontalController;
  ScrollController? _internalVerticalController;
  FocusNode? _internalFocusNode;
  bool _focused = false;

  ScrollController get _horizontalController =>
      widget.horizontalController ??
      (_internalHorizontalController ??= ScrollController());

  ScrollController get _verticalController =>
      widget.verticalController ??
      (_internalVerticalController ??= ScrollController());

  FocusNode get _focusNode =>
      widget.focusNode ?? (_internalFocusNode ??= FocusNode());

  @override
  void dispose() {
    _internalHorizontalController?.dispose();
    _internalVerticalController?.dispose();
    _internalFocusNode?.dispose();
    super.dispose();
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    const step = 40.0;
    const pageStep = 200.0;
    final key = event.logicalKey;

    if (key == LogicalKeyboardKey.arrowDown ||
        key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.pageDown ||
        key == LogicalKeyboardKey.pageUp) {
      if (_verticalController.hasClients) {
        final pos = _verticalController.position;
        if (pos.maxScrollExtent > 0) {
          final delta = switch (key) {
            LogicalKeyboardKey.arrowDown => step,
            LogicalKeyboardKey.arrowUp => -step,
            LogicalKeyboardKey.pageDown => pageStep,
            LogicalKeyboardKey.pageUp => -pageStep,
            _ => 0.0,
          };
          final next = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
          _verticalController.jumpTo(next);
          return KeyEventResult.handled;
        }
      }
    }

    if (!widget.wrap &&
        (key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight)) {
      if (_horizontalController.hasClients) {
        final pos = _horizontalController.position;
        if (pos.maxScrollExtent > 0) {
          final delta = key == LogicalKeyboardKey.arrowRight ? step : -step;
          final next = (pos.pixels + delta).clamp(0.0, pos.maxScrollExtent);
          _horizontalController.jumpTo(next);
          return KeyEventResult.handled;
        }
      }
    }

    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadCodeBlockScope.maybeOf(context);
    final isSm = scope?.size == ShadCodeBlockSize.sm;
    final isDestructive = scope?.variant == ShadCodeBlockVariant.destructive;

    final fontSize = isSm ? 12.0 : 13.0;
    final lineHeightFactor = isSm ? 1.5 : 1.55;
    final lineHeight = fontSize * lineHeightFactor;
    final horizontalPad = isSm ? 10.0 : 14.0;
    final verticalPad = isSm ? 8.0 : 12.0;

    final codeColor = isDestructive
        ? theme.colors.destructive
        : theme.colors.foreground;
    final effectiveStyle = TextStyle(
      fontFamily: theme.typography.monoFontFamily,
      fontSize: fontSize,
      height: lineHeightFactor,
      color: codeColor,
    ).merge(widget.textStyle);

    final explicitLines = widget.lines ?? widget.children;
    final resolvedPadding =
        widget.padding?.resolve(TextDirection.ltr) ??
        EdgeInsets.symmetric(horizontal: horizontalPad, vertical: verticalPad);

    Widget contentBody;

    if (widget.child != null && explicitLines == null && widget.code == null) {
      contentBody = Padding(padding: resolvedPadding, child: widget.child!);
    } else if (explicitLines == null &&
        widget.code != null &&
        !widget.lineNumbers &&
        widget.language == null) {
      // Single text node fast path for plain streaming output without line numbers.
      contentBody = Padding(
        padding: resolvedPadding,
        child: Text(widget.code!, style: effectiveStyle, softWrap: widget.wrap),
      );
    } else {
      final List<Widget> lineWidgets;
      if (explicitLines != null) {
        lineWidgets = explicitLines;
      } else {
        final rawCode = widget.code ?? '';
        if (widget.language != null) {
          final spans = shadHighlightCode(
            rawCode,
            language: widget.language,
            theme: theme,
          );
          lineWidgets = spans
              .map<Widget>((span) => ShadCodeBlockLine(span: span))
              .toList();
        } else {
          final normalized = rawCode.endsWith('\n')
              ? rawCode.substring(0, rawCode.length - 1)
              : rawCode;
          lineWidgets = normalized
              .split('\n')
              .map<Widget>((line) => ShadCodeBlockLine(text: line))
              .toList();
        }
      }

      final hasDiffLines = lineWidgets.any(
        (w) =>
            w is ShadCodeBlockLine &&
            (w.variant == ShadCodeBlockLineVariant.added ||
                w.variant == ShadCodeBlockLineVariant.removed),
      );

      final maxLineNumber =
          widget.startLine + (lineWidgets.isEmpty ? 0 : lineWidgets.length - 1);
      final digits = maxLineNumber.toString().length.clamp(2, 8);
      final gutterWidth = digits * (fontSize * 0.65) + 12.0;

      final scopedLines = <Widget>[];
      for (var i = 0; i < lineWidgets.length; i++) {
        scopedLines.add(
          _ShadCodeBlockLineScope(
            lineNumber: widget.startLine + i,
            showLineNumbers: widget.lineNumbers,
            gutterWidth: gutterWidth,
            hasDiffLines: hasDiffLines,
            wrap: widget.wrap,
            horizontalPadding: resolvedPadding.left,
            codeStyle: effectiveStyle,
            lineHeight: lineHeight,
            child: lineWidgets[i],
          ),
        );
      }

      contentBody = Padding(
        padding: EdgeInsets.only(
          top: resolvedPadding.top,
          bottom: resolvedPadding.bottom,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: scopedLines,
        ),
      );
    }

    if (!widget.wrap) {
      final innerLineContent = contentBody;
      contentBody = LayoutBuilder(
        builder: (context, constraints) {
          Widget scrollChild = IntrinsicWidth(child: innerLineContent);
          if (constraints.hasBoundedWidth) {
            scrollChild = ConstrainedBox(
              constraints: BoxConstraints(minWidth: constraints.maxWidth),
              child: scrollChild,
            );
          }
          Widget horizontalScroll = SingleChildScrollView(
            controller: _horizontalController,
            scrollDirection: Axis.horizontal,
            child: scrollChild,
          );
          if (widget.scrollFade) {
            horizontalScroll = ShadScrollFade(
              axis: ShadScrollFadeAxis.horizontal,
              child: horizontalScroll,
            );
          }
          return horizontalScroll;
        },
      );
    }

    if (widget.maxHeight != null) {
      Widget verticalContent = SingleChildScrollView(
        controller: _verticalController,
        physics: widget.scrollable
            ? null
            : const NeverScrollableScrollPhysics(),
        child: contentBody,
      );
      if (widget.scrollFade) {
        verticalContent = ShadScrollFade(
          axis: ShadScrollFadeAxis.vertical,
          child: verticalContent,
        );
      }
      contentBody = ConstrainedBox(
        constraints: BoxConstraints(maxHeight: widget.maxHeight!),
        child: verticalContent,
      );
    }

    if (widget.selectable) {
      contentBody = SelectableRegion(
        selectionControls: emptyTextSelectionControls,
        child: contentBody,
      );
    }

    contentBody = DefaultTextStyle(
      style: effectiveStyle,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: contentBody,
      ),
    );

    if (widget.focusable) {
      contentBody = Focus(
        focusNode: _focusNode,
        onKeyEvent: _handleKeyEvent,
        onFocusChange: (focused) {
          if (_focused != focused) setState(() => _focused = focused);
        },
        child: AnimatedContainer(
          duration: theme.animationDuration,
          decoration: BoxDecoration(
            boxShadow: shadFocusRingShadows(theme, focused: _focused),
          ),
          child: contentBody,
        ),
      );
    }

    return contentBody;
  }
}

/// A single rendered line inside [ShadCodeBlockContent], supporting
/// [ShadCodeBlockLineVariant] highlighting and `+`/`−` diff markers.
class ShadCodeBlockLine extends StatelessWidget {
  const ShadCodeBlockLine({
    super.key,
    this.variant = ShadCodeBlockLineVariant.defaultVariant,
    this.text,
    this.span,
    this.spans,
    this.child,
    this.lineNumber,
    this.backgroundColor,
    this.textStyle,
  });

  /// Line state (`defaultVariant`, `highlighted`, `added`, `removed`).
  final ShadCodeBlockLineVariant variant;

  /// Plain string line content.
  final String? text;

  /// Pre-highlighted [InlineSpan] (such as from [shadHighlightCode]).
  final InlineSpan? span;

  /// List of [InlineSpan] tokens for this line.
  final List<InlineSpan>? spans;

  /// Custom widget child for this line.
  final Widget? child;

  /// Explicit line number override when line numbers are enabled.
  final int? lineNumber;

  /// Optional line background color override.
  final Color? backgroundColor;

  /// Optional text style override.
  final TextStyle? textStyle;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final lineScope = _ShadCodeBlockLineScope.maybeOf(context);

    final effectiveStyle =
        (lineScope?.codeStyle ??
                TextStyle(
                  fontFamily: theme.typography.monoFontFamily,
                  fontSize: 13.0,
                  height: 1.55,
                  color: theme.colors.foreground,
                ))
            .merge(textStyle);
    final lineHeight =
        lineScope?.lineHeight ??
        ((effectiveStyle.fontSize ?? 13.0) * (effectiveStyle.height ?? 1.55));
    final hPad = lineScope?.horizontalPadding ?? 14.0;
    final wrap = lineScope?.wrap ?? false;
    final showLineNumbers = lineScope?.showLineNumbers ?? false;
    final gutterWidth = lineScope?.gutterWidth ?? 28.0;
    final resolvedLineNumber = lineNumber ?? lineScope?.lineNumber;
    final showDiffColumn =
        (lineScope?.hasDiffLines ?? false) ||
        variant == ShadCodeBlockLineVariant.added ||
        variant == ShadCodeBlockLineVariant.removed;

    Color? bg = backgroundColor;
    Color? accentBorderColor;
    String? diffSymbol;
    Color? diffColor;

    switch (variant) {
      case ShadCodeBlockLineVariant.defaultVariant:
        break;
      case ShadCodeBlockLineVariant.highlighted:
        bg ??= theme.colors.primary.withValues(alpha: isDark ? 0.14 : 0.07);
        accentBorderColor = theme.colors.primary.withValues(alpha: 0.65);
      case ShadCodeBlockLineVariant.added:
        bg ??= theme.colors.success.withValues(alpha: isDark ? 0.16 : 0.10);
        accentBorderColor = theme.colors.success;
        diffSymbol = '+';
        diffColor = theme.colors.success;
      case ShadCodeBlockLineVariant.removed:
        bg ??= theme.colors.destructive.withValues(alpha: isDark ? 0.16 : 0.10);
        accentBorderColor = theme.colors.destructive;
        diffSymbol = '\u2212';
        diffColor = theme.colors.destructive;
    }

    Widget codeWidget;
    if (child != null) {
      codeWidget = child!;
    } else if (span != null) {
      final isEmptySpan =
          span is TextSpan &&
          (span as TextSpan).text?.isEmpty == true &&
          ((span as TextSpan).children?.isEmpty ?? true);
      codeWidget = isEmptySpan
          ? SizedBox(
              height: lineHeight,
              child: Text(' ', style: effectiveStyle),
            )
          : Text.rich(span!, style: effectiveStyle, softWrap: wrap);
    } else if (spans != null) {
      codeWidget = Text.rich(
        TextSpan(children: spans),
        style: effectiveStyle,
        softWrap: wrap,
      );
    } else {
      final contentText = text ?? '';
      codeWidget = contentText.isEmpty
          ? SizedBox(
              height: lineHeight,
              child: Text(' ', style: effectiveStyle),
            )
          : Text(contentText, style: effectiveStyle, softWrap: wrap);
    }

    final rowChildren = <Widget>[];
    if (showLineNumbers) {
      rowChildren.add(
        ExcludeSemantics(
          child: SelectionContainer.disabled(
            child: SizedBox(
              width: gutterWidth,
              child: Padding(
                padding: const EdgeInsets.only(right: 12.0),
                child: Text(
                  resolvedLineNumber?.toString() ?? '',
                  textAlign: TextAlign.right,
                  softWrap: false,
                  style: effectiveStyle.copyWith(
                    color: theme.colors.mutedForeground.withValues(alpha: 0.7),
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    if (showDiffColumn) {
      rowChildren.add(
        SelectionContainer.disabled(
          child: SizedBox(
            width: 16.0,
            child: Text(
              diffSymbol ?? ' ',
              textAlign: TextAlign.center,
              softWrap: false,
              style: effectiveStyle.copyWith(
                color: diffColor ?? theme.colors.mutedForeground,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    rowChildren.add(wrap ? Expanded(child: codeWidget) : codeWidget);

    return Container(
      constraints: BoxConstraints(minHeight: lineHeight),
      padding: EdgeInsets.only(
        left: accentBorderColor != null ? (hPad - 2.0).clamp(0.0, hPad) : hPad,
        right: hPad,
      ),
      decoration: BoxDecoration(
        color: bg,
        border: accentBorderColor != null
            ? Border(left: BorderSide(color: accentBorderColor, width: 2.0))
            : null,
      ),
      child: Row(
        mainAxisSize: wrap ? MainAxisSize.max : MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: rowChildren,
      ),
    );
  }
}

/// Optional footer bar below [ShadCodeBlockContent], such as for a Show More
/// toggle button.
class ShadCodeBlockFooter extends StatelessWidget {
  const ShadCodeBlockFooter({
    super.key,
    this.child,
    this.children,
    this.mainAxisAlignment = MainAxisAlignment.center,
    this.gap = 8.0,
    this.padding,
    this.backgroundColor,
    this.borderColor,
  }) : assert(
         (child != null) != (children != null),
         'Provide either child or children, but not both.',
       );

  /// Single footer widget.
  final Widget? child;

  /// Multiple footer widgets laid out horizontally.
  final List<Widget>? children;

  /// Horizontal alignment of footer content (defaults to [MainAxisAlignment.center]).
  final MainAxisAlignment mainAxisAlignment;

  /// Spacing between [children].
  final double gap;

  /// Optional padding override.
  final EdgeInsetsGeometry? padding;

  /// Optional background color override.
  final Color? backgroundColor;

  /// Optional top border color override.
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    final theme = ShadTheme.of(context);
    final scope = _ShadCodeBlockScope.maybeOf(context);
    final isDark = theme.brightness == Brightness.dark;
    final isSm = scope?.size == ShadCodeBlockSize.sm;
    final isDestructive = scope?.variant == ShadCodeBlockVariant.destructive;

    final effectivePadding =
        padding ??
        (isSm
            ? const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0)
            : const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0));
    final effectiveBorder =
        borderColor ??
        (isDestructive
            ? theme.colors.destructive.withValues(alpha: isDark ? 0.35 : 0.25)
            : theme.colors.border);

    return Container(
      padding: effectivePadding,
      decoration: BoxDecoration(
        color: backgroundColor,
        border: Border(top: BorderSide(color: effectiveBorder)),
      ),
      child: Row(
        mainAxisAlignment: mainAxisAlignment,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: gap,
        children: children ?? <Widget>[child!],
      ),
    );
  }
}
