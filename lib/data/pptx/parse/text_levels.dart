import 'package:xml/xml.dart';

import '../../docx/model/para_props.dart';
import '../../docx/model/run_props.dart';
import '../../docx/parse/drawing_color.dart';
import '../../docx/parse/xml_helpers.dart';
import 'ppt_context.dart';

/// Space before / after a paragraph: points, or a percentage of the font size.
class Spacing {
  const Spacing.pts(this.value) : percent = false;
  const Spacing.pct(this.value) : percent = true;

  final double value;
  final bool percent;
}

/// How a paragraph is marked as a list item.
class BulletSpec {
  const BulletSpec({
    this.none = false,
    this.char,
    this.font,
    this.autoNum,
    this.startAt = 1,
    this.color,
    this.sizePct,
  });

  /// `a:buNone`.
  final bool none;
  final String? char, font;

  /// "arabicPeriod", "alphaLcParenR" ... (`a:buAutoNum`).
  final String? autoNum;
  final int startAt;
  final int? color;
  final double? sizePct;

  BulletSpec merge(BulletSpec? o) {
    if (o == null) return this;
    // A new kind of bullet replaces the old one; colour and size carry on.
    final kind = o.none || o.char != null || o.autoNum != null;
    return BulletSpec(
      none: kind ? o.none : none,
      char: kind ? o.char : char,
      font: kind ? (o.font ?? font) : (o.font ?? font),
      autoNum: kind ? o.autoNum : autoNum,
      startAt: kind ? o.startAt : startAt,
      color: o.color ?? color,
      sizePct: o.sizePct ?? sizePct,
    );
  }
}

/// Formatting of one list level (`a:lvl1pPr` ...).
class LevelStyle {
  const LevelStyle({
    this.para = const ParaProps(),
    this.run = const RunProps(),
    this.bullet,
    this.before,
    this.after,
  });

  final ParaProps para;
  final RunProps run;
  final BulletSpec? bullet;
  final Spacing? before, after;

  LevelStyle merge(LevelStyle? o) {
    if (o == null) return this;
    return LevelStyle(
      para: para.merge(o.para),
      run: run.merge(o.run),
      bullet: bullet == null ? o.bullet : bullet!.merge(o.bullet),
      before: o.before ?? before,
      after: o.after ?? after,
    );
  }
}

/// Levels 0..8 of a text style (master text styles, placeholder `a:lstStyle`).
class ListStyle {
  const ListStyle([this.levels = const {}]);

  final Map<int, LevelStyle> levels;

  LevelStyle at(int level) => levels[level] ?? const LevelStyle();

  ListStyle merge(ListStyle? o) {
    if (o == null || o.levels.isEmpty) return this;
    final out = {...levels};
    for (final e in o.levels.entries) {
      out[e.key] = out[e.key]?.merge(e.value) ?? e.value;
    }
    return ListStyle(out);
  }

  /// Reads the `lvlNpPr` children of [style] (`a:lstStyle`, `p:bodyStyle`, `p:defaultTextStyle`).
  factory ListStyle.parse(XmlElement? style, PptxContext ctx) {
    if (style == null) return const ListStyle();
    final out = <int, LevelStyle>{};
    // The text defaults of a "defPPr" apply to every level.
    final def = style.child('defPPr');
    final defStyle = def == null ? null : parseLevel(def, ctx);
    for (var i = 1; i <= 9; i++) {
      final e = style.child('lvl${i}pPr');
      if (e != null) {
        final lvl = parseLevel(e, ctx);
        out[i - 1] = defStyle == null ? lvl : defStyle.merge(lvl);
      }
    }
    return ListStyle(out);
  }
}

/// Reads one paragraph-properties element (`a:pPr`, `a:lvl1pPr` ...).
LevelStyle parseLevel(XmlElement p, PptxContext ctx) {
  final align = switch (p.attr('algn')) {
    'ctr' => 'center',
    'r' => 'right',
    'just' || 'dist' => 'both',
    'l' => 'left',
    _ => null,
  };
  final marL = p.attr('marL'), indent = p.attr('indent');
  double? line;
  String? rule;
  final ln = p.child('lnSpc');
  if (ln != null) {
    final pct = ln.child('spcPct')?.attr('val'),
        pts = ln.child('spcPts')?.attr('val');
    if (pct != null) {
      line = (num.tryParse(pct) ?? 100000) / 100000.0;
      rule = 'auto';
    } else if (pts != null) {
      line = (num.tryParse(pts) ?? 0) / 100.0;
      rule = 'exact';
    }
  }
  Spacing? spc(String name) {
    final e = p.child(name);
    if (e == null) return null;
    final pct = e.child('spcPct')?.attr('val'),
        pts = e.child('spcPts')?.attr('val');
    if (pct != null) return Spacing.pct((num.tryParse(pct) ?? 0) / 100000.0);
    if (pts != null) return Spacing.pts((num.tryParse(pts) ?? 0) / 100.0);
    return null;
  }

  final stops = <TabStop>[];
  for (final t in p.child('tabLst')?.kids('tab') ?? const <XmlElement>[]) {
    final pos = (num.tryParse(t.attr('pos') ?? '') ?? 0) * emuToPt;
    stops.add(
      TabStop(pos, switch (t.attr('algn')) {
        'ctr' => 'center',
        'r' => 'right',
        _ => 'left',
      }, 'none'),
    );
  }
  final defRPr = p.child('defRPr');
  return LevelStyle(
    para: ParaProps(
      align: align,
      left: marL == null ? null : (num.tryParse(marL) ?? 0) * emuToPt,
      firstLine: indent == null ? null : (num.tryParse(indent) ?? 0) * emuToPt,
      line: line,
      lineRule: rule,
      tabs: stops.isEmpty ? null : stops,
    ),
    run: defRPr == null ? const RunProps() : parseRunProps(defRPr, ctx).props,
    bullet: _bullet(p, ctx),
    before: spc('spcBef'),
    after: spc('spcAft'),
  );
}

BulletSpec? _bullet(XmlElement p, PptxContext ctx) {
  final none = p.child('buNone') != null;
  final ch = p.child('buChar')?.attr('char');
  final auto = p.child('buAutoNum');
  final font = p.child('buFont')?.attr('typeface');
  final colorEl = p.child('buClr');
  final color = colorEl == null
      ? null
      : solidColor(
          XmlElement(XmlName.parts('solidFill'), const [], [
            if (colorEl.childElements.isNotEmpty)
              colorEl.childElements.first.copy(),
          ]),
          ctx.theme,
        );
  final sz = p.child('buSzPct')?.attr('val');
  if (!none &&
      ch == null &&
      auto == null &&
      font == null &&
      color == null &&
      sz == null)
    return null;
  return BulletSpec(
    none: none,
    char: ch,
    font: font,
    autoNum: auto?.attr('type'),
    startAt: int.tryParse(auto?.attr('startAt') ?? '') ?? 1,
    color: color,
    sizePct: sz == null ? null : (num.tryParse(sz) ?? 100000) / 100000.0,
  );
}

/// Result of reading `a:rPr`: the formatting and whether the run is a link.
({RunProps props, bool link}) parseRunProps(XmlElement r, PptxContext ctx) {
  final sz = num.tryParse(r.attr('sz') ?? '');
  final u = r.attr('u');
  final base = num.tryParse(r.attr('baseline') ?? '');
  final spc = num.tryParse(r.attr('spc') ?? '');
  final link = r.child('hlinkClick') != null;
  var color = solidColor(r, ctx.theme);
  var underline = u == null ? null : (u == 'none' ? 'none' : 'single');
  if (link) {
    color ??= ctx.theme.colorOf('hlink');
    underline ??= 'single';
  }
  String? font = r.child('latin')?.attr('typeface');
  if (font != null) {
    if (font == '+mj-lt') {
      font = ctx.theme.majorFont;
    } else if (font == '+mn-lt') {
      font = ctx.theme.minorFont;
    } else if (font.startsWith('+')) {
      font = null;
    }
  }
  return (
    props: RunProps(
      font: font,
      size: sz == null ? null : sz / 100.0,
      bold: r.attr('b') == null
          ? null
          : r.attr('b') == '1' || r.attr('b') == 'true',
      italic: r.attr('i') == null
          ? null
          : r.attr('i') == '1' || r.attr('i') == 'true',
      underline: underline,
      strike: r.attr('strike') == null ? null : r.attr('strike') != 'noStrike',
      color: color,
      vertAlign: base == null ? null : (base > 0 ? 1 : (base < 0 ? -1 : 0)),
      caps: r.attr('cap') == null ? null : r.attr('cap') == 'all',
      smallCaps: r.attr('cap') == 'small' ? true : null,
      spacing: spc == null ? null : spc / 100.0,
    ),
    link: link,
  );
}
