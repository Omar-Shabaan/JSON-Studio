import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/theme.dart';
import 'tree_row.dart';

typedef _Node = ({String name, Object? value, String path, int depth});

Iterable<(String, Object?, String)> _children(Object? v, String path) sync* {
  if (v is Map) {
    for (final e in v.entries) {
      final k = '${e.key}';
      final simple = RegExp(r'^[A-Za-z_]\w*$').hasMatch(k);
      yield (k, e.value, simple ? '$path.$k' : '$path[${jsonEncode(k)}]');
    }
  } else if (v is List) {
    for (var i = 0; i < v.length; i++) {
      yield ('[$i]', v[i], '$path[$i]');
    }
  }
}

/// A virtualized, searchable tree: only visible rows are built.
class JsonTree extends StatefulWidget {
  const JsonTree({super.key, required this.data});
  final Object? data;

  @override
  State<JsonTree> createState() => _JsonTreeState();
}

class _JsonTreeState extends State<JsonTree>
    with AutomaticKeepAliveClientMixin {
  /// Rebuilt only when data, search or open nodes change.
  List<_Node>? _rows;
  Timer? _debounce;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _refresh(VoidCallback change) => setState(() {
        change();
        _rows = null;
      });

  List<_Node> _buildRows() {
    final rows = <_Node>[];
    _collect(rows, 'root', widget.data, r'$', 0);
    return rows;
  }

  final open = <String>{};
  String query = '';
  String selected = r'$';

  @override
  void initState() {
    super.initState();
    _expand(widget.data, r'$', 0, 4);
  }

  @override
  void didUpdateWidget(JsonTree old) {
    super.didUpdateWidget(old);
    if (!identical(old.data, widget.data)) {
      _rows = null;
      open.clear();
      selected = r'$';
      _expand(widget.data, r'$', 0, 4);
    }
  }

  void _expand(Object? v, String path, int depth, int maxDepth) {
    if (depth >= maxDepth || (v is! Map && v is! List)) return;
    open.add(path);
    for (final (_, child, p) in _children(v, path)) {
      _expand(child, p, depth + 1, maxDepth);
    }
  }

  /// Adds visible rows. Returns true if this node or a descendant matches.
  bool _collect(
      List<_Node> rows, String name, Object? v, String path, int depth) {
    final branch = v is Map || v is List;
    final searching = query.isNotEmpty;
    var match = !searching ||
        name.toLowerCase().contains(query) ||
        (!branch && '$v'.toLowerCase().contains(query));
    final start = rows.length;
    rows.add((name: name, value: v, path: path, depth: depth));
    if (searching || open.contains(path)) {
      for (final (n, child, p) in _children(v, path)) {
        if (_collect(rows, n, child, p, depth + 1)) match = true;
      }
    }
    if (!match) rows.removeRange(start, rows.length);
    return match;
  }

  void _copy(String text, String message) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Widget _row(_Node node) {
    final v = node.value;
    return TreeRow(
      key: ValueKey(node.path),
      name: node.name,
      value: v,
      depth: node.depth,
      expanded: query.isNotEmpty || open.contains(node.path),
      selected: selected == node.path,
      onTap: () => setState(() {
        selected = node.path;
        if (v is Map || v is List) {
          if (!open.remove(node.path)) open.add(node.path);
          _rows = null;
        }
      }),
      onCopy: () => _copy(jsonEncode(v), 'Value copied'),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final rows = _rows ??= _buildRows();
    return Column(children: [
      Row(children: [
        Expanded(
          child: TextField(
            onChanged: (s) {
              _debounce?.cancel();
              _debounce = Timer(const Duration(milliseconds: 250),
                  () => _refresh(() => query = s.trim().toLowerCase()));
            },
            decoration: const InputDecoration(
                hintText: 'Search keys and values',
                prefixIcon: Icon(Icons.search),
                isDense: true),
          ),
        ),
        IconButton(
            tooltip: 'Expand all',
            onPressed: () =>
                _refresh(() => _expand(widget.data, r'$', 0, 1000)),
            icon: const Icon(Icons.unfold_more)),
        IconButton(
            tooltip: 'Collapse all',
            onPressed: () => _refresh(open.clear),
            icon: const Icon(Icons.unfold_less)),
      ]),
      const SizedBox(height: 8),
      Expanded(
        child: rows.isEmpty
            ? const Center(child: Text('No matches. Try another word.'))
            : ListView.builder(
                itemExtent: 38,
                itemCount: rows.length,
                itemBuilder: (_, i) => _row(rows[i]),
              ),
      ),
      const Divider(color: AppColors.border),
      Row(children: [
        Expanded(
          child: Text(selected,
              style: mono(color: AppColors.muted),
              maxLines: 1,
              overflow: TextOverflow.ellipsis),
        ),
        TextButton.icon(
            onPressed: () => _copy(selected, 'Path copied'),
            icon: const Icon(Icons.route_outlined, size: 16),
            label: const Text('Copy path')),
      ]),
    ]);
  }
}
