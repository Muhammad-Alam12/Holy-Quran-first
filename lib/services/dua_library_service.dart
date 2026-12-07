import 'dart:convert';
import 'dart:io' show gzip;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// One text (dua / ziyarat / Sahifa supplication) of the Mafatih library.
/// Content transferred read-only from the Tawalla reference app; see
/// docs/upgrade/translation_sources.md for sources and licences.
class LibraryItem {
  LibraryItem(this.json);
  final Map<String, dynamic> json;
  int get id => json['id'] as int;
  String get name => json['name'] as String;
  String? get nameUr => json['name_ur'] as String?;
  String? get nameAr => json['name_ar'] as String?;
  String get category => json['category'] as String;
  int get lines => (json['lines'] as num?)?.toInt() ?? 0;
  String? get sourceRef => json['src_ref'] as String?;
  List<String> get urduSources => ((json['src_ur'] as List?) ?? const []).cast<String>();
  String? get urduSourcePage => json['src_ur_page'] as String?;
}

class LibraryRow {
  LibraryRow(this.json);
  final Map<String, dynamic> json;
  String? get number => json['n'] as String?;
  String get arabic => (json['a'] as String?) ?? '';
  String get transliteration => (json['t'] as String?) ?? '';
  String get english => (json['e'] as String?) ?? '';
  String get urdu => (json['u'] as String?) ?? '';
  String? get heading => json['h'] as String?;
  String? get instruction => json['i'] as String?;
}

class DuaLibraryService {
  DuaLibraryService._();
  static final DuaLibraryService instance = DuaLibraryService._();

  static const categories = [
    'famous', 'ziyarat', 'sahifa', 'daily', 'week', 'salaat', 'ramadhan', 'rajab', 'shaban', 'muharram_eid', 'dhulhijjah',
  ];

  Future<List<LibraryItem>>? _items;
  Future<Map<String, dynamic>>? _texts;

  Future<List<LibraryItem>> items() => _items ??= () async {
        final d = await rootBundle.load('assets/dua_library/index.json.gz');
        final m = await compute(_decode, d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes));
        return ((m as Map<String, dynamic>)['items'] as List).map((e) => LibraryItem(e as Map<String, dynamic>)).toList();
      }();

  Future<List<LibraryRow>> rows(int id) async {
    _texts ??= () async {
      final d = await rootBundle.load('assets/dua_library/texts.json.gz');
      return (await compute(_decode, d.buffer.asUint8List(d.offsetInBytes, d.lengthInBytes))) as Map<String, dynamic>;
    }();
    final t = await _texts!;
    return ((t['$id'] as List?) ?? const []).map((e) => LibraryRow(e as Map<String, dynamic>)).toList();
  }
}

Object? _decode(Uint8List bytes) => json.decode(utf8.decode(gzip.decode(bytes)));
