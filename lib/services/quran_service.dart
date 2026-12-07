import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:quran_app/models/surah.dart';
import 'package:quran_app/models/ayah.dart';

class QuranService {
  Future<List<Surah>> loadSurahList() async {
    final String response = await rootBundle.loadString('assets/quran_data/surahs_index.json');
    final List<dynamic> data = json.decode(response);
    return data.map((json) => Surah.fromJson(json)).toList();
  }

  Future<List<Ayah>> loadSurahDetail(int surahId) async {
    final String response = await rootBundle.loadString('assets/quran_data/chapters/$surahId.json');
    final Map<String, dynamic> data = json.decode(response);
    final List<dynamic> verses = data['verses'];
    return verses.map((json) => Ayah.fromJson(json)).toList();
  }
}
