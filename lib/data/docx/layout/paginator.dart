import 'dart:math' as math;
import 'dart:ui';

import '../model/blocks.dart';
import '../model/docx_document.dart';
import '../model/inlines.dart';
import 'laid_block.dart';
import 'laid_table.dart';
import 'layout_env.dart';
import 'page_breaks.dart';
import 'page_layout.dart';
import 'stack_layout.dart';

/// Cuts a [DocxDocument] into pages.
class Paginator {
  Paginator(this.doc, this.env);

  final DocxDocument doc;
  final LayoutEnv env;

  final _pages = <PageLayout>[];
  final _owned = <Laid>[];
  final _headerHeights = <HeaderFooter, double>{};

  late PageLayout _page;
  late DocxSection _section;
  double _y = 0, _top = 0, _bottom = 0;
  bool _forced = true;
  double _prevAfter = 0;
  String? _prevStyle;
  bool _prevContextual = false;
  bool _started = false;

  PagedDocument run() {
    for (final s in doc.sections) {
      _section = s;
      if (!_started || !s.continuous) {
        // A section that starts a page uses the current page only if it is still empty.
        if (!_started || _pages.last.items.isNotEmpty || _pages.last.floats.isNotEmpty) {
          _newPage(forced: true);
        } else {
          _restartEmptyPage();
        }
      }
      _started = true;
      _runSection(s);
    }
    if (_pages.isEmpty) _newPage(forced: true);
    return PagedDocument(_pages, _owned);
  }

  // ---------------------------------------------------------------- pages

  void _newPage({required bool forced}) {
    final index = _pages.isNotEmpty && identical(_pages.last.section, _section) ? _pages.last.indexInSection + 1 : 0;
    _page = PageLayout(_section.setup, _section, index);
    _pages.add(_page);
    _limits();
    _forced = forced;
    _prevAfter = 0;
    _prevStyle = null;
    _prevContextual = false;
  }

  /// The last page has nothing on it yet: give it the new section's setup.
  void _restartEmptyPage() {
    _pages.removeLast();
    _newPage(forced: true);
  }

  void _limits() {
    final s = _page.setup;
    final h = _measure(_page.header);
    final f = _measure(_page.footer);
    _top = _page.header == null ? s.top : math.max(s.top, s.header + h);
    _bottom = s.height - (_page.footer == null ? s.bottom : math.max(s.bottom, s.footer + f));
    if (_bottom - _top < 50) _bottom = _top + 50;
    _y = _top;
  }

  double _measure(HeaderFooter? hf) {
    if (hf == null) return 0;
    return _headerHeights.putIfAbsent(hf, () {
      final st = layoutBlocks(hf.blocks, _page.setup.contentWidth, env);
      final h = st.height;
      st.dispose();
      return h;
    });
  }

  bool get _atTop => (_y - _top).abs() < 0.01;

  // -------------------------------------------------------------- section

  void _runSection(DocxSection s) {
    final blocks = expandPageBreaks(s.blocks);
    final cache = List<Laid?>.filled(blocks.length, null);
    final width = s.setup.contentWidth;
    Laid laidAt(int i) {
      return cache[i] ??= () {
        final b = blocks[i];
        final l = switch (b) {
          ParagraphBlock() => LaidPara(env.paragraph(b, width), width) as Laid,
          TableBlock() => layoutTable(b, width, env),
        };
        _owned.add(l);
        return l;
      }();
    }

    for (var i = 0; i < blocks.length; i++) {
      final l = laidAt(i);
      if (l is LaidPara) {
        _paragraph(i, blocks, l, laidAt);
      } else if (l is LaidTable) {
        _table(l);
      }
    }
  }

  double _gap(LaidPara l) {
    final pr = l.props;
    final same = _prevContextual && pr.contextual && _prevStyle == pr.style;
    return same ? 0.0 : math.max(_prevAfter, pr.before);
  }

  void _paragraph(int i, List<Block> blocks, LaidPara l, Laid Function(int) laidAt) {
    final pr = l.props;
    final lines = l.laid.lines.length;
    if ((l.laid.block.props.pageBreakBefore ?? false) && !_atTop) _newPage(forced: true);

    // Keep with next: make sure this and the start of what follows fit together.
    if (pr.keepNext && !_atTop) {
      var need = _gap(l) + l.height;
      var j = i + 1;
      var prevAfter = pr.after;
      while (j < blocks.length) {
        final next = laidAt(j);
        if (next is LaidPara) {
          need += math.max(prevAfter, next.props.before);
          if (next.props.keepNext) {
            need += next.height;
            prevAfter = next.props.after;
            j++;
            continue;
          }
          need += next.laid.heightOf(0, math.min(lines <= 1 ? 1 : 2, next.laid.lines.length));
        } else if (next is LaidTable && next.rows.isNotEmpty) {
          need += prevAfter + next.rows.first.height;
        }
        break;
      }
      if (_y + need > _bottom) _newPage(forced: false);
    }

    var from = 0;
    var first = true;
    while (from < lines) {
      final gap = first
          ? (_atTop ? ((_forced || _pages.length == 1) ? pr.before : 0.0) : _gap(l))
          : 0.0;
      final avail = _bottom - (_y + gap);
      var to = lines;
      if (l.laid.heightOf(from, lines) > avail + 0.01) {
        to = from;
        while (to < lines && l.laid.heightOf(from, to + 1) <= avail + 0.01) {
          to++;
        }
        final widow = l.laid.block.props.widowControl ?? true;
        if (pr.keepLines && from == 0) {
          to = from;
        } else if (widow) {
          // Orphan: at least two lines stay at the bottom of the page.
          if (from == 0 && to < lines && to - from < 2) to = from;
          // Widow: at least two lines go to the next page.
          if (to < lines && lines - to == 1) {
            if (to - from >= 3) {
              to--;
            } else if (from == 0) {
              to = from;
            }
          }
        }
        if (to == from) {
          if (!_atTop) {
            _newPage(forced: false);
            continue;
          }
          to = math.min(lines, from + 1); // nothing fits even on an empty page
        }
      }
      final y = _y + gap;
      _addPara(l, from, to, y, first && from == 0);
      _y = y + l.laid.heightOf(from, to);
      from = to;
      first = false;
      if (from < lines) _newPage(forced: false);
    }
    _prevAfter = pr.after;
    _prevStyle = pr.style;
    _prevContextual = pr.contextual;
  }

  void _addPara(LaidPara l, int from, int to, double y, bool firstPart) {
    final x = _page.setup.left;
    _page.items.add((c) => l.paintLines(c, x, y, from, to));
    if (firstPart) {
      for (final f in l.laid.block.inlines) {
        if (f is FloatingImage) _page.floats.add(_imageFloat(f, y));
        if (f is ShapeInline) _page.floats.add(_shapeFloat(f, y));
      }
    }
  }

  FloatDraw _imageFloat(FloatingImage f, double paraY) {
    final at = _place(f.hRelative, f.hOffset, f.hAlign, f.vRelative, f.vOffset, f.vAlign, f.width, f.height, paraY);
    final rect = Rect.fromLTWH(at.dx, at.dy, f.width, f.height);
    return FloatDraw(f.behind, (canvas, images) {
      final img = images(f.bytes);
      if (img == null) return;
      var src = Rect.fromLTWH(0, 0, img.width.toDouble(), img.height.toDouble());
      final c = f.crop;
      if (c != null) src = Rect.fromLTRB(src.width * c[0], src.height * c[1], src.width * (1 - c[2]), src.height * (1 - c[3]));
      canvas.drawImageRect(img, src, rect, Paint()..filterQuality = FilterQuality.medium);
    });
  }

  FloatDraw _shapeFloat(ShapeInline s, double paraY) {
    final at = _place(s.hRelative, s.hOffset, s.hAlign, s.vRelative, s.vOffset, s.vAlign, s.width, s.height, paraY);
    final rect = Rect.fromLTWH(at.dx, at.dy, s.width, s.height);
    final inner = Rect.fromLTRB(rect.left + s.insets[0], rect.top + s.insets[1], rect.right - s.insets[2], rect.bottom - s.insets[3]);
    LaidStack? text;
    if (s.blocks.isNotEmpty && inner.width > 5) {
      text = layoutBlocks(s.blocks, inner.width, env);
      _owned.add(text);
    }
    return FloatDraw(s.behind, (canvas, images) {
      final fill = s.fill, line = s.lineColor;
      final fillPaint = fill == null ? null : (Paint()..color = Color(fill));
      final linePaint = line == null || s.lineWidth <= 0
          ? null
          : (Paint()
            ..color = Color(line)
            ..style = PaintingStyle.stroke
            ..strokeWidth = s.lineWidth);
      switch (s.geometry) {
        case 'ellipse':
          if (fillPaint != null) canvas.drawOval(rect, fillPaint);
          if (linePaint != null) canvas.drawOval(rect, linePaint);
        case 'roundRect':
          final r = RRect.fromRectAndRadius(rect, Radius.circular(math.min(rect.width, rect.height) * 0.16667));
          if (fillPaint != null) canvas.drawRRect(r, fillPaint);
          if (linePaint != null) canvas.drawRRect(r, linePaint);
        case 'line':
          if (linePaint != null) canvas.drawLine(rect.topLeft, rect.bottomRight, linePaint);
        default:
          if (fillPaint != null) canvas.drawRect(rect, fillPaint);
          if (linePaint != null) canvas.drawRect(rect, linePaint);
      }
      if (text != null) {
        var dy = 0.0;
        if (s.textAnchor == 'ctr') dy = (inner.height - text.height) / 2;
        if (s.textAnchor == 'b') dy = inner.height - text.height;
        canvas.save();
        canvas.clipRect(rect);
        text.paint(canvas, inner.left, inner.top + dy);
        canvas.restore();
      }
    });
  }

  /// Top-left corner of something positioned relative to the page, margins or paragraph.
  Offset _place(String hRel, double hOff, String? hAlign, String vRel, double vOff, String? vAlign, double w, double h, double paraY) {
    final s = _page.setup;
    double x, y;
    final pageH = hRel == 'page';
    final start = pageH ? 0.0 : s.left, span = pageH ? s.width : s.contentWidth;
    x = switch (hAlign) { 'center' => start + (span - w) / 2, 'right' => start + span - w, _ => start } + hOff;
    switch (vRel) {
      case 'page':
        y = switch (vAlign) { 'center' => (s.height - h) / 2, 'bottom' => s.height - h, _ => 0.0 };
      case 'margin' || 'topMargin' || 'insideMargin':
        final span = s.height - s.top - s.bottom;
        y = s.top + switch (vAlign) { 'center' => (span - h) / 2, 'bottom' => span - h, _ => 0.0 };
      default:
        y = paraY;
    }
    return Offset(x, y + vOff);
  }

  // ---------------------------------------------------------------- tables

  void _table(LaidTable t) {
    if (t.rows.isEmpty) return;
    final s = _page.setup;
    _y += _prevAfter;
    _prevAfter = 0;
    _prevStyle = null;
    _prevContextual = false;
    var x = s.left + t.block.indent;
    if (t.block.align == 'center') x = s.left + (s.contentWidth - t.width) / 2;
    if (t.block.align == 'right') x = s.left + s.contentWidth - t.width;
    final headers = <int>[];
    for (var r = 0; r < t.rows.length && t.rows[r].isHeader; r++) {
      headers.add(r);
    }
    var next = 0;
    var repeat = <int>[];
    while (next < t.rows.length) {
      final chunk = <int>[];
      var h = repeat.fold(0.0, (a, r) => a + t.rows[r].height);
      while (next < t.rows.length) {
        final rh = t.rows[next].height;
        if (_y + h + rh > _bottom + 0.01 && (chunk.isNotEmpty || !_atTop)) break;
        chunk.add(next);
        h += rh;
        next++;
        if (_y + h > _bottom + 0.01) break;
      }
      if (chunk.isEmpty) {
        _newPage(forced: false);
        continue;
      }
      final y = _y;
      final which = [...repeat, ...chunk];
      _page.items.add((c) => t.paintRows(c, x, y, which));
      _y += h;
      if (next < t.rows.length) {
        _newPage(forced: false);
        repeat = headers;
      }
    }
  }
}
