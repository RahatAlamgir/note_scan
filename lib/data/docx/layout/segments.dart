import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';
import 'package:flutter/widgets.dart';

import '../model/blocks.dart';
import '../model/inlines.dart';
import '../model/para_props.dart';
import '../model/run_props.dart';
import 'style_builder.dart';

/// A piece of a paragraph line: text, or something that takes room (tab, picture ...).
sealed class Seg {
  const Seg();

  /// Characters this piece takes in the paragraph's text (placeholders count 1).
  int get length;
}

class TextSeg extends Seg {
  const TextSeg(this.text, this.style);

  final String text;
  final TextStyle style;

  @override
  int get length => text.length;
}

enum PlaceKind { tab, image, raised }

/// Something placed in the text line as a box.
class PlaceSeg extends Seg {
  PlaceSeg.tab(this.style, {this.leader = 'none'})
      : kind = PlaceKind.tab,
        width = 0,
        height = 0,
        image = null,
        crop = null,
        text = null,
        baselineOffset = 0;

  PlaceSeg.image(this.image, this.width, this.height, this.crop)
      : kind = PlaceKind.image,
        style = null,
        leader = 'none',
        text = null,
        baselineOffset = height;

  PlaceSeg.raised(this.text, this.style, this.width, this.height, this.baselineOffset)
      : kind = PlaceKind.raised,
        image = null,
        crop = null,
        leader = 'none';

  final PlaceKind kind;
  final TextStyle? style;

  /// Filler drawn across a tab: "none", "dot", "hyphen", "underscore".
  String leader;

  /// Mutable: tab widths are found by layout passes.
  double width, height;
  final ui.Image? image;
  final List<double>? crop;
  final String? text;

  /// Distance from the top of the box to the line it sits on.
  final double baselineOffset;

  @override
  int get length => 1;
}

/// A decoded picture the layout can use.
typedef ImageLookup = ui.Image? Function(Uint8List bytes);

/// Builds the pieces of one paragraph (label first), already shaped for drawing.
class SegBuilder {
  SegBuilder({required this.lineMultiple, required this.images, required this.fields, required this.maxImageWidth});

  final double lineMultiple;
  final ImageLookup images;

  /// Value of "PAGE" / "NUMPAGES" for the page being drawn.
  final String Function(String kind) fields;
  final double maxImageWidth;

  List<Seg> build(ParagraphBlock p) {
    final out = <Seg>[];
    final label = p.label;
    if (label != null) {
      _text(out, label, p.labelProps);
      out.add(PlaceSeg.tab(buildLook(p.labelProps, lineMultiple: lineMultiple).style, leader: 'none'));
    }
    for (final i in p.inlines) {
      switch (i) {
        case TextInline():
          if (i.props.hidden ?? false) continue;
          _text(out, i.text, i.props);
        case TabInline():
          out.add(PlaceSeg.tab(buildLook(i.props, lineMultiple: lineMultiple).style));
        case BreakInline():
          if (!i.page) out.add(TextSeg('\n', buildLook(i.props, lineMultiple: lineMultiple).style));
        case FieldInline():
          _text(out, fields(i.kind), i.props);
        case ImageInline():
          final img = images(i.bytes);
          if (img == null) continue;
          var w = i.width, h = i.height;
          if (w > maxImageWidth) {
            h = h * maxImageWidth / w;
            w = maxImageWidth;
          }
          out.add(PlaceSeg.image(img, w, h, i.crop));
        case FloatingImage() || ShapeInline():
          break;
      }
    }
    if (out.isEmpty || out.every((s) => s is TextSeg && s.text.isEmpty)) {
      out
        ..clear()
        ..add(TextSeg(' ', buildLook(p.markProps, lineMultiple: lineMultiple).style));
    }
    return out;
  }

  void _text(List<Seg> out, String text, RunProps props) {
    if (text.isEmpty) return;
    var t = text;
    final look = buildLook(props, lineMultiple: lineMultiple);
    if (props.caps ?? false) t = t.toUpperCase();
    if (look.small != 0) {
      final tp = TextPainter(text: TextSpan(text: t, style: look.style.copyWith(height: null)), textDirection: ui.TextDirection.ltr)..layout();
      final base = buildLook(props, lineMultiple: lineMultiple).size;
      final raise = look.small > 0 ? base * 0.33 : -base * 0.12;
      final h = tp.height;
      final baseline = tp.computeDistanceToActualBaseline(TextBaseline.alphabetic);
      out.add(PlaceSeg.raised(t, look.style.copyWith(height: null), tp.width, h, baseline + raise));
      tp.dispose();
      return;
    }
    if ((props.smallCaps ?? false) && !(props.caps ?? false)) {
      final small = look.style.copyWith(fontSize: (look.style.fontSize ?? 11) * 0.8);
      final buf = StringBuffer();
      bool? lower;
      void flush() {
        if (buf.isEmpty) return;
        out.add(TextSeg(buf.toString().toUpperCase(), lower == true ? small : look.style));
        buf.clear();
      }
      for (final r in t.runes) {
        final ch = String.fromCharCode(r);
        final isLower = ch != ch.toUpperCase();
        if (lower != null && isLower != lower) flush();
        lower = isLower;
        buf.write(ch);
      }
      flush();
      return;
    }
    out.add(TextSeg(t, look.style));
  }
}

/// The tab stops of a paragraph in points from the left margin.
List<TabStop> stopsOf(ParaProps p) {
  final stops = <TabStop>[...(p.tabs ?? const [])];
  final left = p.left ?? 0;
  if ((p.firstLine ?? 0) < 0 && left > 0) stops.add(TabStop(left, 'left', 'none'));
  stops.sort((a, b) => a.pos.compareTo(b.pos));
  return stops;
}
