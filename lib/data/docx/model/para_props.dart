import 'border.dart';

/// A tab stop: [pos] points from the left margin.
class TabStop {
  const TabStop(this.pos, this.kind, this.leader);

  final double pos;

  /// "left", "center", "right", "decimal", "clear".
  final String kind;

  /// "none", "dot", "hyphen", "underscore".
  final String leader;
}

/// Paragraph formatting; nullable fields so styles can be layered with [merge].
class ParaProps {
  const ParaProps({
    this.align,
    this.before,
    this.after,
    this.line,
    this.lineRule,
    this.left,
    this.right,
    this.firstLine,
    this.keepNext,
    this.keepLines,
    this.pageBreakBefore,
    this.widowControl,
    this.contextual,
    this.shade,
    this.borderTop,
    this.borderBottom,
    this.borderLeft,
    this.borderRight,
    this.tabs,
    this.numId,
    this.numLevel,
    this.outline,
  });

  /// "left", "center", "right", "both" (justified).
  final String? align;

  /// Space before / after in points.
  final double? before, after;

  /// Line spacing: for rule "auto" a multiple (1.0 = single), otherwise points.
  final double? line;

  /// "auto", "exact", "atLeast".
  final String? lineRule;

  /// Indents in points; [firstLine] is negative for a hanging indent.
  final double? left, right, firstLine;
  final bool? keepNext, keepLines, pageBreakBefore, widowControl, contextual;
  final int? shade;
  final DocxBorder? borderTop, borderBottom, borderLeft, borderRight;
  final List<TabStop>? tabs;
  final int? numId, numLevel;
  final int? outline;

  ParaProps merge(ParaProps? o) {
    if (o == null) return this;
    return ParaProps(
      align: o.align ?? align,
      before: o.before ?? before,
      after: o.after ?? after,
      line: o.line ?? line,
      lineRule: o.lineRule ?? lineRule,
      left: o.left ?? left,
      right: o.right ?? right,
      firstLine: o.firstLine ?? firstLine,
      keepNext: o.keepNext ?? keepNext,
      keepLines: o.keepLines ?? keepLines,
      pageBreakBefore: o.pageBreakBefore ?? pageBreakBefore,
      widowControl: o.widowControl ?? widowControl,
      contextual: o.contextual ?? contextual,
      shade: o.shade ?? shade,
      borderTop: o.borderTop ?? borderTop,
      borderBottom: o.borderBottom ?? borderBottom,
      borderLeft: o.borderLeft ?? borderLeft,
      borderRight: o.borderRight ?? borderRight,
      tabs: _mergeTabs(tabs, o.tabs),
      numId: o.numId ?? numId,
      numLevel: o.numLevel ?? numLevel,
      outline: o.outline ?? outline,
    );
  }

  static List<TabStop>? _mergeTabs(List<TabStop>? a, List<TabStop>? b) {
    if (a == null) return b;
    if (b == null) return a;
    final map = {for (final t in a) t.pos: t};
    for (final t in b) {
      if (t.kind == 'clear') {
        map.remove(t.pos);
      } else {
        map[t.pos] = t;
      }
    }
    return map.values.toList()..sort((x, y) => x.pos.compareTo(y.pos));
  }
}
