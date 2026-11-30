import 'package:flutter_test/flutter_test.dart';
import 'package:hometown_workforce/core/utils/markdown_strip.dart';

void main() {
  test('strips bold, italic and inline code', () {
    expect(MarkdownStrip.toPlain('**Hello** _world_ `now`'), 'Hello world now');
  });

  test('keeps link and image labels', () {
    expect(MarkdownStrip.toPlain('See [the docs](https://x.com)'), 'See the docs');
    expect(MarkdownStrip.toPlain('![a photo](https://x.com/p.png)'), 'a photo');
  });

  test('flattens headings, quotes and lists to one line', () {
    expect(
      MarkdownStrip.toPlain('# Title\n> quoted\n- one\n1. two'),
      'Title quoted one two',
    );
  });

  test('unescapes literal control sequences', () {
    expect(MarkdownStrip.toPlain(r'Hello! I\x27m here\nnow'), 'Hello! I’m here now');
  });

  test('plain text is unchanged', () {
    expect(MarkdownStrip.toPlain('Just a normal line.'), 'Just a normal line.');
  });
}
