import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter/foundation.dart';
import '../models/dua.dart';

class DuaProvider extends ChangeNotifier {
  List<Dua> _duas = [];
  bool _isLoading = true;
  String? _error;

  List<Dua> get duas => _duas;
  bool get isLoading => _isLoading;
  String? get error => _error;

  DuaProvider() {
    _loadDuas();
  }

  Future<void> _loadDuas() async {
    try {
      final String jsonString = await rootBundle.loadString('assets/quran_data/duas.json');
      final List<dynamic> data = json.decode(jsonString) as List<dynamic>;
      _duas = data.map((e) => Dua.fromJson(e as Map<String, dynamic>)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      _isLoading = false;
      notifyListeners();
    }
  }
}
