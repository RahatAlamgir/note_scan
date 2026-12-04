import 'package:xml/xml.dart';

import '../../docx/model/blocks.dart';
import '../../docx/model/inlines.dart';
import '../../docx/model/para_props.dart';
import '../../docx/model/run_props.dart';
import '../../docx/parse/xml_helpers.dart';
import '../model/slide_model.dart';
import 'fill_parser.dart';
import 'placeholder.dart';
import 'ppt_context.dart';
import 'table_parser.dart';
import 'text_body_parser.dart';
import 'text_levels.dart';

/// Maps coordinates inside a group to the slide (scale then shift).
class _Tf {
  const _Tf(this.sx, this.sy, this.tx, this.ty);
  static const identity = _Tf(1, 1, 0, 0);

  final double sx, sy, tx, ty;

  double x(double v) => v * sx + tx;
  double y(double v) => v * sy + ty;

  /// Transform for the inside of a group: its frame on the slide (off / ext)
  /// against the child coordinate frame the group declares (chOff / chExt).
  static _Tf group(
    double offX,
    double offY,
    double extW,
    double extH,
    double chX,
    double chY,
    double chW,
    double chH,
  ) {
    final sx = chW == 0 ? 1.0 : extW / chW, sy = chH == 0 ? 1.0 : extH / chH;
    return _Tf(sx, sy, offX - chX * sx, offY - chY * sy);
  }
}

/// Reads the shapes of a slide (or the loose shapes of a layout / master).
class ShapeParser {
  ShapeParser(
    this.ctx, {
    this.layoutTree,
    this.masterTree,
    required this.styles,
  });

  final PptxContext ctx;

  /// `p:spTree` of the slide's layout and master, for placeholder inheritance.
  final XmlElement? layoutTree, masterTree;
  final TextStyles styles;

  /// Shapes of [tree]. With [placeholders] false (layout / master) the
  /// placeholders themselves are skipped: only their loose decoration is drawn.
  List<SlideNode> parse(XmlElement tree, {required bool placeholders}) {
    final out = <SlideNode>[];
    _children(tree, out, _Tf.identity, placeholders);
    return out;
  }

  void _children(
    XmlElement parent,
    List<SlideNode> out,
    _Tf tf,
    bool placeholders,
  ) {
    for (final e in parent.childElements) {
      switch (e.name.local) {
        case 'AlternateContent':
          final choice = e.child('Choice') ?? e.child('Fallback');
          if (choice != null) _children(choice, out, tf, placeholders);
        case 'grpSp':
          final x = ctx.xfrm(e.child('grpSpPr')?.child('xfrm'));
          if (x == null) {
            _children(e, out, tf, placeholders);
          } else {
            _children(
              e,
              out,
              _Tf.group(
                tf.x(x.x),
                tf.y(x.y),
                x.w * tf.sx,
                x.h * tf.sy,
                x.chX,
                x.chY,
                x.chW,
                x.chH,
              ),
              placeholders,
            );
          }
        case 'sp' || 'pic' || 'graphicFrame' || 'cxnSp':
          if (e.child('nvSpPr')?.child('cNvPr')?.attr('hidden') == '1')
            continue;
          if (e.child('nvPicPr')?.child('cNvPr')?.attr('hidden') == '1')
            continue;
          final ph = placeholderOf(e);
          if (ph != null && !placeholders) continue;
          final node = switch (e.name.local) {
            'sp' => _shape(e, ph, tf),
            'pic' => _picture(e, ph, tf),
            'cxnSp' => _connector(e, tf),
            _ => _frame(e, ph, tf),
          };
          if (node != null) out.add(node);
      }
    }
  }

  // ---------------------------------------------------------------- chain

  /// [slide, layout, master] versions of a placeholder (the last two may be null).
  List<XmlElement?> _chain(XmlElement shape, PhRef? ph) {
    if (ph == null) return [shape];
    final lay = findPlaceholder(layoutTree, ph);
    final layRef = lay == null ? ph : (placeholderOf(lay) ?? ph);
    final mas =
        findPlaceholder(masterTree, layRef) ?? findPlaceholder(masterTree, ph);
    return [shape, lay, mas];
  }

  XmlElement? _spPr(XmlElement? s) => s?.child('spPr');

  ({
    double x,
    double y,
    double w,
    double h,
    double rot,
    bool flipH,
    bool flipV,
    double chX,
    double chY,
    double chW,
    double chH,
  })?
  _frameOf(List<XmlElement?> chain) {
    for (final s in chain) {
      final x = ctx.xfrm(_spPr(s)?.child('xfrm') ?? s?.child('xfrm'));
      if (x != null) return x;
    }
    return null;
  }

  // ---------------------------------------------------------------- sp

  SlideNode? _shape(XmlElement sp, PhRef? ph, _Tf tf) {
    final chain = _chain(sp, ph);
    final f = _frameOf(chain);
    if (f == null) return null;

    // Geometry, fill and outline: the first element of the chain that says something.
    XmlElement? geomHolder;
    for (final s in chain) {
      final pr = _spPr(s);
      if (pr != null &&
          (pr.child('prstGeom') != null || pr.child('custGeom') != null)) {
        geomHolder = pr;
        break;
      }
    }
    final geometry = parseGeometry(geomHolder);
    final style = sp.child('style');
    SlideFill? fill;
    var fillSaid = false;
    SlideStroke? stroke;
    var strokeSaid = false;
    for (final s in chain) {
      final pr = _spPr(s);
      if (!fillSaid && hasFillSpec(pr)) {
        fill = parseFill(pr, ctx);
        fillSaid = true;
      }
      final ln = pr?.child('ln');
      if (!strokeSaid &&
          ln != null &&
          (ln.child('noFill') != null ||
              ln.child('solidFill') != null ||
              ln.child('gradFill') != null)) {
        stroke = parseStroke(ln, ctx);
        strokeSaid = true;
      } else if (!strokeSaid && ln != null && ln.attr('w') != null) {
        // Width only: colour comes from the style reference.
        final base = styleStroke(style, ctx);
        if (base != null) {
          stroke = SlideStroke(
            color: base.color,
            width: (num.tryParse(ln.attr('w')!) ?? 12700) * emuToPt,
            dash: ln.child('prstDash')?.attr('val') ?? 'solid',
          );
          strokeSaid = true;
        }
      }
    }
    if (!fillSaid) fill = styleFill(style, ctx);
    if (!strokeSaid) stroke = styleStroke(style, ctx);

    // Text.
    final body = sp.child('txBody');
    var blocks = const <Block>[];
    var insets = const [7.2, 3.6, 7.2, 3.6];
    var anchor = 't';
    var wrap = true;
    if (body != null) {
      var bp = const BodyProps();
      for (final s in chain.reversed) {
        bp = bp.over(BodyProps.parse(s?.child('txBody')?.child('bodyPr')));
      }
      insets = [
        bp.left ?? 7.2,
        bp.top ?? 3.6,
        bp.right ?? 7.2,
        bp.bottom ?? 3.6,
      ];
      anchor = bp.anchor ?? 't';
      wrap = bp.wrap ?? true;

      var list = ph == null ? styles.defaults : styles.forKind(ph.styleKind);
      for (final s in chain.reversed) {
        list = list.merge(
          ListStyle.parse(s?.child('txBody')?.child('lstStyle'), ctx),
        );
      }
      final fontColor = colorOfChild(style?.child('fontRef'), ctx);
      final settings = TextBodySettings(
        fontScale: bp.fontScale ?? 1.0,
        lineReduction: bp.lineReduction ?? 0.0,
        baseRun: RunProps(color: fontColor),
      );
      blocks = parseTextBody(body, ctx, list, settings);
      if (blocks.every((b) => b is ParagraphBlock && b.inlines.isEmpty))
        blocks = const [];
    }
    if (blocks.isEmpty && fill == null && stroke == null) return null;
    return ShapeNode(
      tf.x(f.x),
      tf.y(f.y),
      f.w * tf.sx,
      f.h * tf.sy,
      rotation: f.rot,
      flipH: f.flipH,
      flipV: f.flipV,
      geometry: geometry,
      fill: fill,
      stroke: stroke,
      text: blocks,
      insets: insets,
      anchor: anchor,
      wrap: wrap,
    );
  }

  // ---------------------------------------------------------------- pic

  SlideNode? _picture(XmlElement pic, PhRef? ph, _Tf tf) {
    final f = _frameOf(_chain(pic, ph));
    if (f == null) return null;
    final blip = pic.child('blipFill');
    final rid = blip?.child('blip')?.attr('embed');
    final rel = rid == null ? null : ctx.rels[rid];
    final bytes = rel == null ? null : ctx.package.bytes(rel.target);
    if (bytes == null) return null;
    final spPr = pic.child('spPr');
    return PictureNode(
      tf.x(f.x),
      tf.y(f.y),
      f.w * tf.sx,
      f.h * tf.sy,
      rotation: f.rot,
      flipH: f.flipH,
      flipV: f.flipV,
      bytes: bytes,
      crop: parseCrop(blip),
      geometry: spPr?.child('prstGeom')?.attr('prst') ?? 'rect',
      stroke: parseStroke(spPr?.child('ln'), ctx),
    );
  }

  // ---------------------------------------------------------------- connector

  SlideNode? _connector(XmlElement cx, _Tf tf) {
    final f = ctx.xfrm(cx.child('spPr')?.child('xfrm'));
    if (f == null) return null;
    final stroke =
        parseStroke(cx.child('spPr')?.child('ln'), ctx) ??
        styleStroke(cx.child('style'), ctx);
    if (stroke == null) return null;
    return LineNode(
      tf.x(f.x),
      tf.y(f.y),
      f.w * tf.sx,
      f.h * tf.sy,
      rotation: f.rot,
      flipH: f.flipH,
      flipV: f.flipV,
      stroke: stroke,
    );
  }

  // ---------------------------------------------------------------- tables / charts

  SlideNode? _frame(XmlElement gf, PhRef? ph, _Tf tf) {
    final f = _frameOf(_chain(gf, ph));
    if (f == null) return null;
    final data = gf.child('graphic')?.child('graphicData');
    final tbl = data?.child('tbl');
    if (tbl != null) {
      final table = parseTable(
        tbl,
        ctx,
        styles.defaults,
        widthScale: tf.sx,
        heightScale: tf.sy,
      );
      if (table == null) return null;
      return TableNode(
        tf.x(f.x),
        tf.y(f.y),
        f.w * tf.sx,
        f.h * tf.sy,
        table: table,
      );
    }
    // Charts, diagrams, media: not drawn; a grey note says so.
    final kind = (data?.attr('uri') ?? '').split('/').last;
    final label = kind.toLowerCase().contains('chart')
        ? 'Chart'
        : (kind.toLowerCase().contains('diagram') ? 'Diagram' : 'Object');
    return ShapeNode(
      tf.x(f.x),
      tf.y(f.y),
      f.w * tf.sx,
      f.h * tf.sy,
      geometry: const Geometry('rect'),
      fill: const SolidFill(0xFFF2F2F2),
      stroke: const SlideStroke(color: 0xFFBFBFBF, width: 1, dash: 'dash'),
      anchor: 'ctr',
      text: [
        ParagraphBlock(
          props: const ParaProps(align: 'center'),
          inlines: [
            TextInline(
              '$label (not shown)',
              const RunProps(size: 14, color: 0xFF7F7F7F, font: 'Calibri'),
            ),
          ],
        ),
      ],
    );
  }
}
