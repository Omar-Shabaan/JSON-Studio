part of 'model_generator.dart';

class _Java extends _Generator {
  @override
  Set<String> get reservedTypes => {
        'String', 'Long', 'Double', 'Boolean', 'Object', 'List',
        'JsonProperty', 'JsonAutoDetect', 'JsonIgnoreProperties',
        'ObjectMapper', 'TypeReference',
      };

  @override
  Set<String> get reservedFields => {
        'abstract', 'assert', 'boolean', 'break', 'byte', 'case', 'catch',
        'char', 'class', 'const', 'continue', 'default', 'do', 'double',
        'else', 'enum', 'extends', 'false', 'final', 'finally', 'float',
        'for', 'goto', 'if', 'implements', 'import', 'instanceof', 'int',
        'interface', 'long', 'native', 'new', 'null', 'package', 'private',
        'protected', 'public', 'return', 'short', 'static', 'strictfp',
        'super', 'switch', 'synchronized', 'this', 'throw', 'throws',
        'transient', 'true', 'try', 'void', 'volatile', 'while',
      };

  @override
  String listHint(String name) =>
      'The root is a list: new ObjectMapper().readValue(json, new TypeReference<List<$name>>() {})';

  @override
  String render(List<_Model> models) {
    final classes = <String>[];
    for (var i = 0; i < models.length; i++) {
      final m = models[i];
      final decl = m.fields.map((f) {
        final key = jsonEncode(f.key);
        return '    @JsonProperty($key)\n    private ${_type(f.type, f.child)} ${f.name};\n';
      }).join('\n');
      final access = m.fields.map((f) {
        final type = _type(f.type, f.child);
        final cap = f.name[0].toUpperCase() + f.name.substring(1);
        return '    public $type get$cap() {\n        return ${f.name};\n    }\n\n'
            '    public void set$cap($type ${f.name}) {\n        this.${f.name} = ${f.name};\n    }\n';
      }).join('\n');
      classes.add('''
@JsonAutoDetect(
    fieldVisibility = JsonAutoDetect.Visibility.ANY,
    getterVisibility = JsonAutoDetect.Visibility.NONE,
    isGetterVisibility = JsonAutoDetect.Visibility.NONE,
    setterVisibility = JsonAutoDetect.Visibility.NONE)
@JsonIgnoreProperties(ignoreUnknown = true)
${i == 0 ? 'public ' : ''}class ${m.name} {
$decl
$access}
''');
    }
    final all = classes.join('\n');
    final imports = [
      'com.fasterxml.jackson.annotation.JsonAutoDetect',
      'com.fasterxml.jackson.annotation.JsonIgnoreProperties',
      if (all.contains('@JsonProperty'))
        'com.fasterxml.jackson.annotation.JsonProperty',
      if (all.contains('List<')) 'java.util.List',
    ].map((i) => 'import $i;\n').join();
    return '// Requires Jackson: com.fasterxml.jackson.core:jackson-databind\n'
        '// Root value = new ObjectMapper().readValue(json, Root.class);\n'
        '$imports\n$all';
  }

  String _type(Schema s, String child) => switch (s.kind) {
        Kind.boolean => 'Boolean',
        Kind.integer => 'Long',
        Kind.decimal => 'Double',
        Kind.text => 'String',
        Kind.object => child,
        Kind.list => 'List<${_type(s.item!, child)}>',
        Kind.nul || Kind.any || Kind.unknown => 'Object',
      };
}
