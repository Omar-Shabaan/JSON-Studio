import 'dart:convert';

import 'dart_generator.dart';
import 'schema.dart';

part 'java_generator.dart';
part 'script_generator.dart';
part 'python_generator.dart';

enum Language {
  dart('Dart', 'dart'),
  java('Java', 'java'),
  javascript('JavaScript', 'js'),
  typescript('TypeScript', 'ts'),
  python('Python', 'py');

  const Language(this.label, this.extension);
  final String label;
  final String extension;
}

String generateModels(Language language, dynamic json, String rootName) =>
    switch (language) {
      Language.dart => DartGenerator().generate(json, rootName),
      Language.java => _Java().generate(json, rootName),
      Language.javascript => _Script(typed: false).generate(json, rootName),
      Language.typescript => _Script(typed: true).generate(json, rootName),
      Language.python => _Python().generate(json, rootName),
    };

typedef _Field = ({String key, String name, Schema type, String child});
typedef _Model = ({String name, List<_Field> fields});

String _pascal(String s) => s
    .split(RegExp(r'[^A-Za-z0-9]+'))
    .where((p) => p.isNotEmpty)
    .map((p) {
      final word = p == p.toUpperCase() ? p.toLowerCase() : p;
      return word[0].toUpperCase() + word.substring(1);
    })
    .join();

String _camel(String key) {
  final s = _pascal(key);
  return s.isEmpty ? 'field' : s[0].toLowerCase() + s.substring(1);
}

String _unique(String base, Set<String> used) {
  var name = base;
  for (var i = 2; !used.add(name); i++) {
    name = '$base$i';
  }
  return name;
}

abstract class _Generator {
  final _models = <_Model>[];
  late final _names = <String>{...reservedTypes};

  Set<String> get reservedTypes;
  Set<String> get reservedFields;
  String get comment => '//';
  String fieldName(String key) => _camel(key);
  String listHint(String name);
  String render(List<_Model> models);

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
      return '$comment Provide a JSON object or a list of objects to generate models.';
    }
    final className = _build(root, name);
    final hint = isList ? '$comment ${listHint(className)}\n\n' : '';
    return hint + render(_models);
  }

  String _build(Schema s, String suggested) {
    final name = _unique(suggested, _names);
    final index = _models.length;
    final fields = <_Field>[];
    _models.add((name: name, fields: fields));
    final used = <String>{};
    s.fields.forEach((key, t) {
      var field = fieldName(key);
      if (RegExp(r'^[0-9]').hasMatch(field)) field = 'n$field';
      if (reservedFields.contains(field)) field = '${field}Value';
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
        if (!RegExp(r'^[A-Za-z]').hasMatch(base)) {
          base = '${_models[index].name}Item';
        }
        child = _build(inner, base);
      }
      fields.add((key: key, name: field, type: t, child: child));
    });
    return name;
  }
}
