import '../model/blocks.dart';
import '../model/inlines.dart';
import '../model/para_props.dart';

/// Splits paragraphs that contain page breaks so each part can start a page.
/// The part after a break gets "page break before".
List<Block> expandPageBreaks(List<Block> blocks) {
  final out = <Block>[];
  for (final b in blocks) {
    if (b is! ParagraphBlock || !b.inlines.any((i) => i is BreakInline && i.page)) {
      out.add(b);
      continue;
    }
    var part = 0;
    var current = <Inline>[];
    void emit() {
      out.add(
        ParagraphBlock(
          props: part == 0 ? b.props : b.props.merge(const ParaProps(pageBreakBefore: true, before: 0, firstLine: 0)),
          inlines: current,
          styleId: b.styleId,
          label: part == 0 ? b.label : null,
          labelProps: b.labelProps,
          markProps: b.markProps,
        ),
      );
    }

    for (final i in b.inlines) {
      if (i is BreakInline && i.page) {
        // An empty part before the break takes no room (unless it carries the list label).
        if (current.isNotEmpty || (part == 0 && b.label != null)) emit();
        part++;
        current = <Inline>[];
      } else {
        current.add(i);
      }
    }
    emit();
  }
  return out;
}
