import 'dart:math' as math;

import 'package:xml/xml.dart';

import '../../docx/model/blocks.dart';
import '../../docx/model/inlines.dart';
import '../../docx/model/para_props.dart';
import '../../docx/model/run_props.dart';
import '../../docx/parse/xml_helpers.dart';
import 'bullet_label.dart';
import 'ppt_context.dart';
import 'text_levels.dart';

/// Settings of a text body that come from the shape rather than a paragraph.
class TextBodySettings {
  const TextBodySettings({
    this.fontScale = 1.0,
    this.lineReduction = 0.0,
    this.baseRun = const RunProps(),
  });

  /// Autofit shrink ("normAutofit fontScale"), 1 = none.
  final double fontScale;

  /// Autofit line-spacing shrink as a fraction (0.1 = 10 %).
  final double lineReduction;

  /// Defaults under everything (colour from the shape style, table text style).
  final RunProps baseRun;
}

/// Turns a `p:txBody` / `a:txBody` into paragraphs of the Word model, so the
/// Word layout code can draw them. [inherited] is the style from master,
/// layout and the shape's own list style, already merged.
List<Block> parseTextBody(
  XmlElement? body,
  PptxContext ctx,
  ListStyle inherited,
  TextBodySettings settings,
) {
  if (body == null) return const [];
  final counter = NumberCounter();
  final out = <Block>[];
  for (final p in body.kids('p')) {
    out.add(_paragraph(p, ctx, inherited, settings, counter));
  }
  return out;
}

ParagraphBlock _paragraph(
  XmlElement p,
  PptxContext ctx,
  ListStyle inherited,
  TextBodySettings st,
  NumberCounter counter,
) {
  final pPr = p.child('pPr');
  final level = (int.tryParse(pPr?.attr('lvl') ?? '') ?? 0).clamp(0, 8);
  var style = inherited.at(level);
  if (pPr != null) style = style.merge(parseLevel(pPr, ctx));

  // Run formatting under everything: shape defaults, then the level's own.
  final levelRun = st.baseRun.merge(style.run);
  final size = (levelRun.size ?? 18.0) * st.fontScale;

  final inlines = <Inline>[];
  for (final e in p.childElements) {
    switch (e.name.local) {
      case 'r':
        final text = e.child('t')?.innerText ?? '';
        final rp = _runProps(e.child('rPr'), ctx, levelRun, st);
        if (text.isNotEmpty) _text(text, rp, inlines);
      case 'br':
        inlines.add(
          BreakInline(props: _runProps(e.child('rPr'), ctx, levelRun, st)),
        );
      case 'fld':
        final rp = _runProps(e.child('rPr'), ctx, levelRun, st);
        final type = e.attr('type') ?? '';
        if (type.startsWith('slidenum')) {
          inlines.add(FieldInline('PAGE', rp));
        } else {
          final text = e.child('t')?.innerText ?? '';
          if (text.isNotEmpty) _text(text, rp, inlines);
        }
    }
  }

  final markProps = _runProps(p.child('endParaRPr'), ctx, levelRun, st);
  final empty = inlines.isEmpty;

  // Bullet / number.
  String? label;
  RunProps labelProps = markProps;
  final b = style.bullet;
  final hasText =
      !empty &&
      inlines.any(
        (i) => i is TextInline && i.text.trim().isNotEmpty || i is! TextInline,
      );
  if (b != null && !b.none && hasText) {
    if (b.autoNum != null) {
      label = autoNumLabel(b.autoNum!, counter.next(level, b.startAt));
    } else if (b.char != null) {
      label = bulletGlyph(b.char!, b.font);
      counter.reset(level);
    }
    labelProps = RunProps(
      size: b.sizePct == null ? null : size * b.sizePct!,
      color: b.color,
      bold: b.autoNum != null ? null : false,
    );
    labelProps = markProps.merge(labelProps);
  } else {
    counter.reset(level);
  }

  double? spacing(Spacing? s) =>
      s == null ? null : (s.percent ? s.value * size * 1.2 : s.value);
  var para = style.para;
  if (st.lineReduction > 0 && (para.lineRule ?? 'auto') == 'auto') {
    para = para.merge(
      ParaProps(line: math.max(0.5, (para.line ?? 1.0) - st.lineReduction)),
    );
  }
  para = para.merge(
    ParaProps(before: spacing(style.before), after: spacing(style.after)),
  );
  // A bullet with no indent information still needs a small hanging indent.
  if (label != null && (para.left ?? 0) == 0 && (para.firstLine ?? 0) == 0) {
    para = para.merge(ParaProps(left: size * 1.2, firstLine: -size * 1.2));
  }
  return ParagraphBlock(
    props: para.merge(const ParaProps(contextual: false)),
    inlines: inlines,
    label: label,
    labelProps: labelProps,
    markProps: markProps,
  );
}

RunProps _runProps(
  XmlElement? rPr,
  PptxContext ctx,
  RunProps base,
  TextBodySettings st,
) {
  var rp = base;
  if (rPr != null) rp = rp.merge(parseRunProps(rPr, ctx).props);
  return RunProps(
    font: rp.font,
    size: (rp.size ?? 18.0) * st.fontScale,
    bold: rp.bold,
    italic: rp.italic,
    underline: rp.underline,
    strike: rp.strike,
    color: rp.color ?? 0xFF000000,
    highlight: rp.highlight,
    shade: rp.shade,
    vertAlign: rp.vertAlign,
    caps: rp.caps,
    smallCaps: rp.smallCaps,
    hidden: rp.hidden,
    spacing: rp.spacing,
  );
}

/// Adds [text] splitting at tabs and vertical tabs / line separators.
void _text(String text, RunProps rp, List<Inline> out) {
  final buf = StringBuffer();
  void flush() {
    if (buf.isNotEmpty) out.add(TextInline(buf.toString(), rp));
    buf.clear();
  }

  for (final ch in text.runes) {
    final c = String.fromCharCode(ch);
    if (c == '\t') {
      flush();
      out.add(TabInline(rp));
    } else if (c == '\v' || c == ' ') {
      flush();
      out.add(BreakInline(props: rp));
    } else if (c != '\r' && c != '\n') {
      buf.write(c);
    }
  }
  flush();
}
