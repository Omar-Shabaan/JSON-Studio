import 'schema.dart';

const _reserved = {
  'abstract', 'as', 'assert', 'async', 'await', 'base', 'bool', 'break', 'case',
  'catch', 'class', 'const', 'continue', 'covariant', 'default', 'deferred',
  'do', 'double', 'dynamic', 'else', 'enum', 'export', 'extends', 'extension',
  'external', 'factory', 'false', 'final', 'finally', 'for', 'get', 'hashCode',
  'if', 'implements', 'import', 'in', 'int', 'interface', 'is', 'late',
  'library', 'mixin', 'new', 'noSuchMethod', 'null', 'num', 'on', 'operator',
  'part', 'required', 'rethrow', 'return', 'runtimeType', 'sealed', 'set',
  'static', 'super', 'switch', 'sync', 'this', 'throw', 'toJson', 'toString',
  'true', 'try', 'typedef', 'var', 'void', 'when', 'while', 'with', 'yield',
};

const _coreTypes = {
  'String', 'List', 'Map', 'Set', 'Object', 'Function', 'Type', 'Null',
  'DateTime', 'Duration', 'Error', 'Exception', 'Future', 'Stream', 'Record',
  'Iterable', 'Symbol', 'Uri', 'Pattern', 'Match', 'Enum',
};

String _pascal(String s) => s
    .split(RegExp(r'[^A-Za-z0-9]+'))
    .where((p) => p.isNotEmpty)
    .map((p) {
      // URL -> Url, ID -> Id, while userName stays UserName.
      final word = p == p.toUpperCase() ? p.toLowerCase() : p;
      return word[0].toUpperCase() + word.substring(1);
    })
    .join();

String _unique(String base, Set<String> used) {
  var name = base;
  for (var i = 2; !used.add(name); i++) {
    name = '$base$i';
  }
  return name;
}

class DartGenerator {
  final _classes = <String>[];
  final _names = <String>{..._coreTypes};

  String generate(dynamic json, String rootName) {
    var root = Schema.of(json);
    var name = _pascal(rootName);
    if (!RegExp(r'^[A-Za-z]').hasMatch(name)) name = 'Root';

    var isList = false;
    while (root.kind == Kind.list) {
      root = root.item!;
      isList = true;
    }
    if (root.kind != Kind.object) {
      return '// Provide a JSON object or a list of objects to generate models.';
    }
    final className = _build(root, name);
    final hint = isList
        ? '// The root is a list: map each item with $className.fromJson\n\n'
        : '';
    return hint + _classes.join('\n');
  }

  String _build(Schema s, String suggested) {
    final name = _unique(suggested, _names);
    final index = _classes.length;
    _classes.add('');

    final used = <String>{};
    final decl = <String>[], params = <String>[];
    final from = <String>[], to = <String>[];

    s.fields.forEach((key, t) {
      var field = _pascal(key);
      field = field.isEmpty
          ? 'field'
          : field[0].toLowerCase() + field.substring(1);
      if (RegExp(r'^[0-9]').hasMatch(field)) field = 'n$field';
      if (_reserved.contains(field)) field = '${field}Value';
      field = _unique(field, used);

      var inner = t;
      var isList = false;
      while (inner.kind == Kind.list) {
        inner = inner.item!;
        isList = true;
      }
      var child = '';
      if (inner.kind == Kind.object) {
        var base = _pascal(key);
        if (isList && base.length > 3 && base.endsWith('s')) {
          base = base.substring(0, base.length - 1);
        }
        if (!RegExp(r'^[A-Za-z]').hasMatch(base)) base = '${name}Item';
        child = _build(inner, base);
      }

      final k = key
          .replaceAll(r'\', r'\\')
          .replaceAll("'", r"\'")
          .replaceAll(r'$', r'\$')
          .replaceAll('\n', r'\n')
          .replaceAll('\r', r'\r');
      decl.add('  final ${_type(t, child)} $field;');
      params.add('    ${t.nullable ? '' : 'required '}this.$field,');
      from.add("        $field: ${_from(t, "json['$k']", child)},");
      to.add("        '$k': ${_to(t, field)},");
    });

    final ctor = params.isEmpty
        ? '  $name();'
        : '  $name({\n${params.join('\n')}\n  });';
    final create =
        from.isEmpty ? '$name()' : '$name(\n${from.join('\n')}\n      )';

    _classes[index] = '''
class $name {
${decl.map((d) => '$d\n').join()}
$ctor

  factory $name.fromJson(Map<String, dynamic> json) => $create;

  Map<String, dynamic> toJson() => {
${to.map((t) => '$t\n').join()}      };
}
''';
    return name;
  }

  String _type(Schema s, String child) {
    final base = switch (s.kind) {
      Kind.boolean => 'bool',
      Kind.integer => 'int',
      Kind.decimal => 'double',
      Kind.text => 'String',
      Kind.object => child,
      Kind.list => 'List<${_type(s.item!, child)}>',
      Kind.nul || Kind.any || Kind.unknown => 'dynamic',
    };
    return s.nullable && base != 'dynamic' ? '$base?' : base;
  }

  String _from(Schema s, String v, String child) {
    final q = s.nullable ? '?' : '';
    switch (s.kind) {
      case Kind.boolean:
        return '$v as bool$q';
      case Kind.text:
        return '$v as String$q';
      case Kind.integer:
        return '($v as num$q)$q.toInt()';
      case Kind.decimal:
        return '($v as num$q)$q.toDouble()';
      case Kind.object:
        final call = '$child.fromJson($v as Map<String, dynamic>)';
        return s.nullable ? '$v == null ? null : $call' : call;
      case Kind.list:
        return '($v as List$q)$q.map((e) => ${_from(s.item!, 'e', child)}).toList()';
      case Kind.nul:
      case Kind.any:
      case Kind.unknown:
        return v;
    }
  }

  String _to(Schema s, String v) {
    final q = s.nullable ? '?' : '';
    if (s.kind == Kind.object) return '$v$q.toJson()';
    if (s.kind == Kind.list) {
      final item = _to(s.item!, 'e');
      if (item != 'e') return '$v$q.map((e) => $item).toList()';
    }
    return v;
  }
}
