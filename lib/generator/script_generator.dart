part of 'model_generator.dart';

class _Script extends _Generator {
  _Script({required this.typed});
  final bool typed;

  @override
  Set<String> get reservedTypes => {
        'Object', 'Array', 'Record', 'String', 'Number', 'Boolean', 'Date',
        'Map', 'Set', 'Error', 'Function', 'Symbol', 'Promise',
      };

  @override
  Set<String> get reservedFields => {'constructor', 'toJson', 'toJSON', 'fromJson'};

  @override
  String listHint(String name) =>
      'The root is a list: map each item with $name.fromJson';

  @override
  String render(List<_Model> models) => models.map((m) {
        final decl = m.fields
            .map((f) => typed
                ? '  ${f.name}!: ${_type(f.type, f.child)};\n'
                : '  ${f.name};\n')
            .join();
        final from = m.fields
            .map((f) =>
                '    model.${f.name} = ${_from(f.type, 'json[${jsonEncode(f.key)}]', f.child, 0)};\n')
            .join();
        final to = m.fields.map((f) {
          final key = f.key == '__proto__'
              ? '[${jsonEncode(f.key)}]'
              : jsonEncode(f.key);
          return '      $key: ${_to(f.type, 'this.${f.name}', 0)},\n';
        }).join();
        final arg = typed ? 'json: any' : 'json';
        final self = typed ? ': ${m.name}' : '';
        final map = typed ? ': Record<string, unknown>' : '';
        return '''
export class ${m.name} {
$decl
  static fromJson($arg)$self {
    const model = new ${m.name}();
$from    return model;
  }

  toJSON()$map {
    return {
$to    };
  }
}
''';
      }).join('\n');

  String _type(Schema s, String child) {
    final base = switch (s.kind) {
      Kind.boolean => 'boolean',
      Kind.integer || Kind.decimal => 'number',
      Kind.text => 'string',
      Kind.object => child,
      Kind.list => _array(s.item!, child),
      Kind.nul || Kind.any || Kind.unknown => 'unknown',
    };
    return s.nullable && base != 'unknown' ? '$base | null' : base;
  }

  String _array(Schema item, String child) {
    final type = _type(item, child);
    return type.contains('|') ? '($type)[]' : '$type[]';
  }

  String _from(Schema s, String v, String child, int depth) {
    var value = v;
    if (s.kind == Kind.object) value = '$child.fromJson($v)';
    if (s.kind == Kind.list) {
      final item = _from(s.item!, 'e$depth', child, depth + 1);
      final param = typed ? '(e$depth: any)' : '(e$depth)';
      if (item != 'e$depth') value = '$v.map($param => $item)';
    }
    if (!s.nullable) return value;
    return value == v ? '$v ?? null' : '$v == null ? null : $value';
  }

  String _to(Schema s, String v, int depth) {
    var value = v;
    if (s.kind == Kind.object) value = '$v.toJSON()';
    if (s.kind == Kind.list) {
      final item = _to(s.item!, 'e$depth', depth + 1);
      if (item != 'e$depth') value = '$v.map((e$depth) => $item)';
    }
    return s.nullable && value != v ? '$v == null ? null : $value' : value;
  }
}
