part of 'model_generator.dart';

class _Python extends _Generator {
  @override
  Set<String> get reservedTypes =>
      {'None', 'True', 'False', 'Any', 'List', 'Optional'};

  @override
  Set<String> get reservedFields => {
        'and', 'as', 'assert', 'async', 'await', 'break', 'class', 'continue',
        'def', 'del', 'elif', 'else', 'except', 'finally', 'for', 'from',
        'global', 'if', 'import', 'in', 'is', 'lambda', 'nonlocal', 'not',
        'or', 'pass', 'raise', 'return', 'try', 'while', 'with', 'yield',
        'int', 'str', 'float', 'bool', 'list', 'dict', 'self', 'cls', 'data',
        'dataclass', 'from_dict', 'to_dict',
      };

  @override
  String get comment => '#';

  @override
  String fieldName(String key) {
    final s = key
        .replaceAllMapped(
            RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}')
        .replaceAllMapped(
            RegExp(r'([A-Z]+)([A-Z][a-z])'), (m) => '${m[1]}_${m[2]}')
        .split(RegExp(r'[^A-Za-z0-9]+'))
        .where((p) => p.isNotEmpty)
        .join('_')
        .toLowerCase();
    return s.isEmpty ? 'field' : s;
  }

  @override
  String listHint(String name) =>
      'The root is a list: map each item with $name.from_dict';

  @override
  String render(List<_Model> models) {
    final body = models.map((m) {
      final decl = m.fields
          .map((f) => '    ${f.name}: ${_type(f.type, f.child)}\n')
          .join();
      final from = m.fields.map((f) {
        final key = jsonEncode(f.key);
        final v = f.type.nullable ? 'data.get($key)' : 'data[$key]';
        return '            ${f.name}=${_from(f.type, v, f.child, 0)},\n';
      }).join();
      final to = m.fields
          .map((f) =>
              '            ${jsonEncode(f.key)}: ${_to(f.type, 'self.${f.name}', 0)},\n')
          .join();
      return '''
@dataclass
class ${m.name}:
$decl${decl.isEmpty ? '' : '\n'}    @classmethod
    def from_dict(cls, data: dict) -> ${m.name}:
        return cls(
$from        )

    def to_dict(self) -> dict:
        return {
$to        }
''';
    }).join('\n\n');
    final typing = ['Any', 'List', 'Optional']
        .where((t) => RegExp('(: |\\[)$t\\b').hasMatch(body))
        .join(', ');
    final imports = typing.isEmpty ? '' : 'from typing import $typing\n';
    return 'from __future__ import annotations\n\nfrom dataclasses import dataclass\n$imports\n\n$body';
  }

  String _type(Schema s, String child) {
    final base = switch (s.kind) {
      Kind.boolean => 'bool',
      Kind.integer => 'int',
      Kind.decimal => 'float',
      Kind.text => 'str',
      Kind.object => child,
      Kind.list => 'List[${_type(s.item!, child)}]',
      Kind.nul || Kind.any || Kind.unknown => 'Any',
    };
    return s.nullable && base != 'Any' ? 'Optional[$base]' : base;
  }

  String _from(Schema s, String v, String child, int depth) {
    var value = v;
    if (s.kind == Kind.decimal) value = 'float($v)';
    if (s.kind == Kind.object) value = '$child.from_dict($v)';
    if (s.kind == Kind.list) {
      final item = _from(s.item!, 'e$depth', child, depth + 1);
      value = '[$item for e$depth in $v]';
    }
    return s.nullable && value != v ? 'None if $v is None else $value' : value;
  }

  String _to(Schema s, String v, int depth) {
    var value = v;
    if (s.kind == Kind.object) value = '$v.to_dict()';
    if (s.kind == Kind.list) {
      final item = _to(s.item!, 'e$depth', depth + 1);
      if (item != 'e$depth') value = '[$item for e$depth in $v]';
    }
    return s.nullable && value != v ? 'None if $v is None else $value' : value;
  }
}
