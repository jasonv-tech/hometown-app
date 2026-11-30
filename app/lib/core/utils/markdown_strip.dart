/// Flattens lightweight markdown to a single clean line for surfaces that
/// can't render it: inbox previews and the notifications list. Stored content
/// is never touched — this is presentation only.
class MarkdownStrip {
  static final _escapes = RegExp(r"\\x27|\\u2019|\\'");
  static final _escapeControls = RegExp(r'\\[nrt]');
  static final _codeFence = RegExp(r'```[a-zA-Z0-9]*([\s\S]*?)```');
  static final _inlineCode = RegExp('`([^`]+)`');
  static final _image = RegExp(r'!\[([^\]]*)\]\([^)]*\)');
  static final _link = RegExp(r'\[([^\]]+)\]\([^)]*\)');
  static final _emphasis = RegExp(r'(\*{1,3}|_{1,3}|~~)');
  static final _lineLeading =
      RegExp(r'^\s{0,3}(#{1,6}\s+|>\s?|[-*+]\s+|\d+\.\s+)', multiLine: true);
  static final _whitespace = RegExp(r'\s+');

  static String toPlain(String raw) => raw
      .replaceAll(_escapes, '’')
      .replaceAll(_escapeControls, ' ')
      .replaceAllMapped(_codeFence, (m) => m.group(1) ?? '')
      .replaceAllMapped(_inlineCode, (m) => m.group(1) ?? '')
      .replaceAllMapped(_image, (m) => m.group(1) ?? '')
      .replaceAllMapped(_link, (m) => m.group(1) ?? '')
      .replaceAll(_lineLeading, '')
      .replaceAll(_emphasis, '')
      .replaceAll(_whitespace, ' ')
      .trim();
}
