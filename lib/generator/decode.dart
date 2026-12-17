import 'dart:convert';

final _token = RegExp(r'"(?:\\.|[^"\\])*"|-?\d+(?:\.\d+)?(?:[eE][+-]?\d+)?');

/// Decodes JSON for type inference. On the web 50.0 and 50 are the same value,
/// so every decimal literal is replaced by 0.5 to keep it a `double`.
Object? decodeForTypes(String source) => jsonDecode(source.replaceAllMapped(
    _token, (m) {
      final t = m[0]!;
      return !t.startsWith('"') && t.contains(RegExp('[.eE]')) ? '0.5' : t;
    }));
