import 'dart:async';
import 'dart:convert';

import 'package:file_selector/file_selector.dart';
import 'package:flutter/widgets.dart';

import '../generator/decode.dart';
import '../generator/model_generator.dart';

/// Holds the JSON source and everything derived from it.
class ConverterController extends ChangeNotifier {
  static const _editorLimit = 100000;

  final input = TextEditingController();
  String _source = '';
  String rootName = 'Root';
  Timer? _debounce;
  Language language = Language.dart;
  final _codeCache = <Language, String>{};
  Object? _types;

  Object? data;
  bool hasData = false;
  String code = '';
  String? error;
  String? fileName;
  bool started = false;
  bool busy = false;
  int sizeInBytes = 0;

  /// Large files are parsed but not placed in the text field, to stay fast.
  bool get isLarge => _source.length > _editorLimit;

  void edit(String value) {
    _source = value;
    started = true;
    fileName = null;
    _schedule();
  }

  void rename(String value) {
    rootName = value;
    _schedule();
  }

  void selectLanguage(Language value) {
    if (value == language) return;
    language = value;
    if (_debounce?.isActive ?? false) {
      _debounce!.cancel();
      _parse();
      return;
    }
    if (hasData) code = _generate();
    notifyListeners();
  }

  String _generate() =>
      _codeCache[language] ??= generateModels(language, _types, rootName);

  void load(String value, {String? name}) {
    _debounce?.cancel();
    _source = value;
    started = value.isNotEmpty;
    sizeInBytes = utf8.encode(value).length;
    fileName = name;
    input.text = isLarge ? '' : value;
    _parse();
  }

  Future<void> loadFile(XFile file) async {
    busy = true;
    notifyListeners();
    try {
      final text = utf8.decode(await file.readAsBytes());
      // Let the progress bar paint before the synchronous parse starts.
      await Future<void>.delayed(const Duration(milliseconds: 50));
      busy = false;
      load(text.replaceFirst('\uFEFF', ''), name: file.name);
    } catch (_) {
      busy = false;
      started = true;
      error = 'Could not read ${file.name}. Use a UTF-8 text file.';
      notifyListeners();
    }
  }

  void startBlank() {
    started = true;
    notifyListeners();
  }

  Future<void> pickFile() async {
    const type = XTypeGroup(label: 'JSON', extensions: ['json']);
    final file = await openFile(acceptedTypeGroups: [type]);
    if (file != null) await loadFile(file);
  }

  void format() {
    _debounce?.cancel();
    _parse();
    if (hasData) {
      load(const JsonEncoder.withIndent('  ').convert(data), name: fileName);
    }
  }

  void _schedule() {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 350), _parse);
  }

  void _parse() {
    data = null;
    hasData = false;
    code = '';
    error = null;
    _codeCache.clear();
    _types = null;
    if (_source.trim().isNotEmpty) {
      try {
        data = jsonDecode(_source);
        hasData = true;
        _types = decodeForTypes(_source);
        code = _generate();
      } on FormatException catch (e) {
        final end = (e.offset ?? 0).clamp(0, _source.length);
        final line = '\n'.allMatches(_source.substring(0, end)).length + 1;
        error = 'Invalid JSON on line $line: ${e.message}';
      }
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _debounce?.cancel();
    input.dispose();
    super.dispose();
  }
}
