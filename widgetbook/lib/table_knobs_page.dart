// Host-only demo: rebuilds card JSON from knobs to patch Table column widths,
// grid styling, and a highlighted cell's minHeight / style.

import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_adaptive_cards_fs/flutter_adaptive_cards_fs.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook_workspace/widgetbook_card_registry.dart';

/// Column-width options offered by the Table knobs page, in the order shown.
///
/// `auto` sizes a column to its content (consistent across rows), `stretch`
/// fills remaining space, a bare number is a relative flex weight, and `Npx` is
/// a fixed pixel width.
const tableWidthOptions = <String>[
  'auto',
  'stretch',
  '1',
  '2',
  '60px',
  '120px',
];

/// Container-style options for the highlighted cell (and `gridStyle`).
const tableStyleOptions = <String>[
  'default',
  'emphasis',
  'good',
  'attention',
  'warning',
  'accent',
];

/// Row/column of the cell the `minHeight` and `style` knobs target.
const _highlightRow = 1;
const _highlightCol = 0;

/// Widgetbook page that deep-clones a base card and patches its first Table
/// from story args, demonstrating `auto`/`stretch`/numeric/`px` column widths
/// plus cell `minHeight` and `style`.
///
/// The defaults mirror `lib/samples/table/table_widths_demo.json`, so the
/// first render matches the sample.
class const TableKnobsPage({
  /// Asset path to the Adaptive Card JSON (Widgetbook bundle path).
  required final String assetPath,
  super.key,

  /// Whether grid lines are drawn (`showGridLines`).
  final bool showGridLines = true,

  /// Whether the first row uses header styling (`firstRowAsHeader`).
  final bool firstRowAsHeader = true,

  /// Grid line color token (`gridStyle`), one of [tableStyleOptions].
  final String gridStyle = 'accent',

  /// `width` of column 1, one of [tableWidthOptions].
  final String column1Width = 'auto',

  /// `width` of column 2, one of [tableWidthOptions].
  final String column2Width = 'stretch',

  /// `width` of column 3, one of [tableWidthOptions].
  final String column3Width = '60px',

  /// `width` of column 4, one of [tableWidthOptions].
  final String column4Width = '2',

  /// `minHeight` of the highlighted cell in px; `0` removes it.
  final double cellMinHeight = 0,

  /// `style` of the highlighted cell; `none` removes it.
  final String cellStyle = 'good',
}) extends StatefulWidget {
  /// Creates a Table knobs page for the sample at [assetPath].
  this;

  @override
  State<TableKnobsPage> createState() => _TableKnobsPageState();
}

class _TableKnobsPageState extends State<TableKnobsPage> {
  final GlobalKey<RawAdaptiveCardState> _cardKey = GlobalKey();

  Map<String, dynamic>? _baseCardMap;

  @override
  void initState() {
    super.initState();
    unawaited(_loadCard());
  }

  Future<void> _loadCard() async {
    final json = await rootBundle.loadString(widget.assetPath);
    final map = jsonDecode(json) as Map<String, dynamic>;
    if (!mounted) {
      return;
    }
    setState(() => _baseCardMap = map);
  }

  /// Coerces a dropdown width string back to the JSON form the parser expects:
  /// an int for bare numbers, otherwise the string (`auto`/`stretch`/`Npx`).
  Object _widthFromString(String value) {
    final asInt = int.tryParse(value);
    return asInt ?? value;
  }

  Map<String, dynamic>? _findFirstTable(Object? node) {
    if (node is Map<String, dynamic>) {
      if (node['type'] == 'Table') {
        return node;
      }
      for (final value in node.values) {
        final found = _findFirstTable(value);
        if (found != null) {
          return found;
        }
      }
    } else if (node is List) {
      for (final item in node) {
        final found = _findFirstTable(item);
        if (found != null) {
          return found;
        }
      }
    }
    return null;
  }

  Map<String, dynamic> _cloneAndPatch({
    required bool showGridLines,
    required bool firstRowAsHeader,
    required String gridStyle,
    required List<String> columnWidths,
    required double cellMinHeight,
    required String cellStyle,
  }) {
    final patched =
        jsonDecode(jsonEncode(_baseCardMap)) as Map<String, dynamic>;
    final table = _findFirstTable(patched);
    if (table == null) {
      return patched;
    }

    table['showGridLines'] = showGridLines;
    table['firstRowAsHeader'] = firstRowAsHeader;
    table['gridStyle'] = gridStyle;

    final columns = (table['columns'] as List<dynamic>?) ?? const [];
    for (var i = 0; i < columns.length && i < columnWidths.length; i++) {
      final column = columns[i];
      if (column is Map<String, dynamic>) {
        column['width'] = _widthFromString(columnWidths[i]);
      }
    }

    _patchHighlightCell(
      table,
      cellMinHeight: cellMinHeight,
      cellStyle: cellStyle,
    );
    return patched;
  }

  void _patchHighlightCell(
    Map<String, dynamic> table, {
    required double cellMinHeight,
    required String cellStyle,
  }) {
    final rows = table['rows'] as List<dynamic>?;
    if (rows == null || rows.length <= _highlightRow) {
      return;
    }
    final row = rows[_highlightRow];
    if (row is! Map<String, dynamic>) {
      return;
    }
    final cells = row['cells'] as List<dynamic>?;
    if (cells == null || cells.length <= _highlightCol) {
      return;
    }
    final cell = cells[_highlightCol];
    if (cell is! Map<String, dynamic>) {
      return;
    }

    if (cellMinHeight <= 0) {
      cell.remove('minHeight');
    } else {
      cell['minHeight'] = '${cellMinHeight.round()}px';
    }

    if (cellStyle == 'none') {
      cell.remove('style');
    } else {
      cell['style'] = cellStyle;
    }
  }

  @override
  Widget build(BuildContext context) {
    final baseCardMap = _baseCardMap;
    if (baseCardMap == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final cardMap = _cloneAndPatch(
      showGridLines: widget.showGridLines,
      firstRowAsHeader: widget.firstRowAsHeader,
      gridStyle: widget.gridStyle,
      columnWidths: [
        widget.column1Width,
        widget.column2Width,
        widget.column3Width,
        widget.column4Width,
      ],
      cellMinHeight: widget.cellMinHeight,
      cellStyle: widget.cellStyle,
    );

    return SelectionArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(8),
        child: RawAdaptiveCard.fromMap(
          key: _cardKey,
          map: cardMap,
          cardTypeRegistry: widgetbookCardTypeRegistry,
          hostConfigs: HostConfigs(),
          showDebugJson: true,
        ),
      ),
    );
  }
}
