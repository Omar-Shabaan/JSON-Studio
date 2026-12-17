enum Kind { nul, boolean, integer, decimal, text, object, list, any, unknown }

class Schema {
  Schema(this.kind, {this.nullable = false, this.fields = const {}, this.item});
  final Kind kind;
  final bool nullable;
  final Map<String, Schema> fields;
  final Schema? item;

  Schema asNullable() =>
      Schema(kind, nullable: true, fields: fields, item: item);

  static Schema of(dynamic v) {
    if (v == null) return Schema(Kind.nul, nullable: true);
    if (v is bool) return Schema(Kind.boolean);
    if (v is int) return Schema(Kind.integer);
    if (v is num) return Schema(Kind.decimal);
    if (v is String) return Schema(Kind.text);
    if (v is List) {
      final items = v.map(of);
      return Schema(Kind.list,
          item: items.isEmpty ? Schema(Kind.unknown) : items.reduce(merge));
    }
    final map = v as Map<String, dynamic>;
    return Schema(Kind.object,
        fields: {for (final e in map.entries) e.key: of(e.value)});
  }

  static Schema merge(Schema a, Schema b) {
    // An empty list says nothing about its items, so the other side wins.
    if (a.kind == Kind.unknown) return b;
    if (b.kind == Kind.unknown) return a;
    if (a.kind == Kind.nul) return b.asNullable();
    if (b.kind == Kind.nul) return a.asNullable();
    final nullable = a.nullable || b.nullable;
    if (a.kind != b.kind) {
      const numbers = {Kind.integer, Kind.decimal};
      final isNum = numbers.contains(a.kind) && numbers.contains(b.kind);
      return Schema(isNum ? Kind.decimal : Kind.any, nullable: nullable);
    }
    if (a.kind == Kind.object) {
      final keys = {...a.fields.keys, ...b.fields.keys};
      return Schema(Kind.object, nullable: nullable, fields: {
        for (final k in keys)
          k: a.fields[k] == null
              ? b.fields[k]!.asNullable()
              : b.fields[k] == null
                  ? a.fields[k]!.asNullable()
                  : merge(a.fields[k]!, b.fields[k]!),
      });
    }
    return Schema(a.kind,
        nullable: nullable,
        item: a.kind == Kind.list ? merge(a.item!, b.item!) : null);
  }
}

