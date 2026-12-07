import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:quran_app/models/ayah.dart';
import 'package:quran_app/models/surah.dart';
import 'package:quran_app/models/dua.dart';
import 'package:quran_app/models/quran_item.dart';
import 'package:quran_app/core/constants/juz_data.dart';

class QuranProvider with ChangeNotifier {
  List<Surah> _surahs = [];
  List<Ayah> _currentSurahAyahs = [];
  bool _isLoading = false;

  List<Surah> get surahs => _surahs;
  List<Ayah> get currentSurahAyahs => _currentSurahAyahs;
  List<QuranItem> _currentJuzItems = [];
  List<QuranItem> get currentJuzItems => _currentJuzItems;
  
  List<Dua> _duas = [];
  List<Dua> get duas => _duas;

  List<String> _favoriteDuaSlugs = [];
  List<String> get favoriteDuaSlugs => _favoriteDuaSlugs;

  bool get isLoading => _isLoading;

  int? _surahLoading;
  int? _juzLoading;

  QuranProvider() {
    loadFavorites();
  }

  Future<void> loadFavorites() async {
    final prefs = await SharedPreferences.getInstance();
    _favoriteDuaSlugs = prefs.getStringList('favoriteDuaSlugs') ?? [];
    notifyListeners();
  }

  Future<void> toggleDuaFavorite(String slug) async {
    if (_favoriteDuaSlugs.contains(slug)) {
      _favoriteDuaSlugs.remove(slug);
    } else {
      _favoriteDuaSlugs.add(slug);
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('favoriteDuaSlugs', _favoriteDuaSlugs);
  }

  bool isDuaFavorite(String slug) => _favoriteDuaSlugs.contains(slug);

  Future<void> loadSurahList() async {
    if (_surahs.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final String response = await rootBundle.loadString('assets/quran_data/surahs_index.json');
      final List<dynamic> data = json.decode(response);
      _surahs = data.map((json) => Surah.fromJson(json)).toList();
    } catch (e) {
      debugPrint("Error loading surah list: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDuas() async {
    if (_duas.isNotEmpty) return;

    _isLoading = true;
    notifyListeners();

    try {
      final Map<String, String> duaFiles = {
        'daily_dua_short101.json': 'Daily Dua',
        'assets/dua/nabi.json': 'Dua Nabi',
         'assets/dua2/Ahad.json': 'Daily dua',
         'assets/dua2/Allahumma Kun li-waliyyik.json': 'Daily dua',
         'assets/dua2/daywise_dua.json': 'Daily dua',
        'assets/dua2/dua_daith_kisa.json': 'Daily dua',
        'assets/dua2/dua_faraz.json': 'Daily dua',
        'assets/dua2/dua_jawshan.json': 'Daily dua',
        'assets/dua2/dua_kumayl.json': 'Daily dua',
        'assets/dua2/dua_marifat_imam_mehdi.json': 'Daily dua',
        'assets/dua2/dua_nudba.json': 'Daily dua',
        'assets/dua2/dua_tawassul.json': 'Daily dua',
        'assets/dua/dailydua1.json': 'Other Important Duas',
        'assets/dua/daildua2.json': 'Other Important Duas',
        'assets/dua/deepseek_json_20260411_27c258.json': 'Other Important Duas',
        'assets/dua/duanoor.json': 'Other Important Duas',
        'assets/dua/duasuba.json': 'Other Important Duas',
        'assets/dua/duatawusal.json': 'Other Important Duas',
        'assets/dua/nadalifull2.json': 'Other Important Duas',
      };

      final Map<String, String> ziyaratFiles = {
        'assets/ziyarart/hazartmuhammad.json': 'Ziyarat',
        'assets/ziyarart/ali.json': 'Ziyarat',
        'assets/ziyarart/fatima.json': 'Ziyarat',
        'assets/ziyarart/hassan.json': 'Ziyarat',
        'assets/ziyarart/ziyarartashura.json': 'Ziyarat',
        'assets/ziyarart/hzaynulabdeen.json': 'Ziyarat',
        'assets/ziyarart/baqir.json': 'Ziyarat',
        'assets/ziyarart/jaffersadiq.json': 'Ziyarat',
        'assets/ziyarart/musakazim.json': 'Ziyarat',
        'assets/ziyarart/aliraza.json': 'Ziyarat',
        'assets/ziyarart/muhammadtaqi.json': 'Ziyarat',
        'assets/ziyarart/alinaqi.json': 'Ziyarat',
        'assets/ziyarart/hasanaskari.json': 'Ziyarat',
        'assets/ziyarart/mehdi.json': 'Ziyarat',
        'assets/ziyarart/duamarifatimam.json': 'Ziyarat',
        'assets/ziyarart/allshaheedofkarbala.json': 'Ziyarat',
      };
      final Map<String, String> taqeebatnamaz = {
        'assets/taqeebat/fajar_taqeebat.json': 'Namaz Asha',
        'assets/taqeebat/asha_taqeebat.json': 'Namaz Asha',

      };
      final Map<String, String> allFiles = {...ziyaratFiles, ...duaFiles};

      List<Dua> allDuas = [];
      for (var entry in allFiles.entries) {
        final String file = entry.key;
        final String mainCategory = entry.value;

        try {
          final String response = await rootBundle.loadString(file);
          final dynamic decoded = json.decode(response);
          List<dynamic> rawDuas = [];
          
          String fileName = file.split('/').last.split('.').first;
          Map<String, List<String>> titleMap = {
            'hazartmuhammad': ['Prophet Muhammad (pbuh)', 'حضرت محمد مصطفیٰ (ص)'],
            'ali': ['Imam Ali ibn Abi Talib', 'امام علی ابن ابی طالب (ع)'],
            'fatima': ['Bibi Fatima az-Zahra', 'بی بی فاطمہ الزہرا (س)'],
            'hassan': ['Imam Hasan ibn Ali', 'امام حسن ابن علی (ع)'],
            'ziyarartashura': ['Imam Hussain ibn Ali', 'امام حسین ابن علی (ع)'],
            'hzaynulabdeen': ['Imam Ali ibn Hussain (Zain-ul-Abideen)', 'امام علی ابن حسین (ع)'],
            'baqir': ['Imam Muhammad ibn Ali (al-Baqir)', 'امام محمد ابن علی الباقر (ع)'],
            'jaffersadiq': ['Imam Ja\'far ibn Muhammad (as-Sadiq)', 'امام جعفر ابن محمد الصادق (ع)'],
            'musakazim': ['Imam Musa ibn Ja\'far (al-Kazim)', 'امام موسیٰ ابن جعفر الکاظم (ع)'],
            'aliraza': ['Imam Ali ibn Musa (ar-Rida)', 'امام علی ابن موسیٰ الرضا (ع)'],
            'muhammadtaqi': ['Imam Muhammad ibn Ali (at-Taqi)', 'امام محمد ابن علی التقی (ع)'],
            'alinaqi': ['Imam Ali ibn Muhammad (an-Naqi)', 'امام علی ابن محمد النقی (ع)'],
            'hasanaskari': ['Imam Hasan ibn Ali (al-Askari)', 'امام حسن ابن علی العسکری (ع)'],
            'mehdi': ['Imam Muhammad ibn Hasan (al-Mahdi)', 'امام محمد ابن حسن المہدی (ع)'],
            'duamarifatimam': ['Ziyarat e Marifat e Imam', 'زیارت معرفت امام (ع)'],
            'allshaheedofkarbala': ['All Shaheed of Karbala', 'زیارت شہدائے کربلا'],
          };

          if (decoded is List) {
            if (decoded.isNotEmpty && decoded[0] is Map && (decoded[0] as Map).containsKey('arabic') && !(decoded[0] as Map).containsKey('id')) {
              String title = titleMap[fileName]?[0] ?? fileName.replaceAll('_', ' ').split(' ').map((s) => s.isNotEmpty ? s[0].toUpperCase() + s.substring(1) : '').join(' ');
              String urduTitle = titleMap[fileName]?[1] ?? '';
              
              rawDuas = [{
                'title': title,
                'title_ur': urduTitle,
                'sections': decoded,
                'category': mainCategory,
                'slug': fileName,
              }];
            } else {
              rawDuas = decoded;
            }
          } else if (decoded is Map<String, dynamic>) {
            if (decoded.containsKey('collection') && decoded['collection'].containsKey('duas')) {
              rawDuas = decoded['collection']['duas'];
            } else if (decoded.containsKey('duas')) {
              rawDuas = decoded['duas'];
            } else {
              // Extract titles from map, but override if in titleMap
              String title = titleMap[fileName]?[0] ?? decoded['title'] ?? decoded['title_en'] ?? fileName;
              String urduTitle = titleMap[fileName]?[1] ?? decoded['title_ur'] ?? decoded['title_urdu'] ?? '';
              
              decoded['title'] = title;
              decoded['title_ur'] = urduTitle;
              if (!decoded.containsKey('category')) decoded['category'] = mainCategory;
              if (!decoded.containsKey('slug')) decoded['slug'] = fileName;
              
              rawDuas = [decoded];
            }
          }

          for (var jsonDua in rawDuas) {
            Dua dua = Dua.fromJson(jsonDua as Map<String, dynamic>);
            // Add the main category tag if not already present
            if (!dua.tags.contains(mainCategory)) {
              dua.tags.insert(0, mainCategory);
            }
            allDuas.add(dua);
          }
        } catch (e) {
          debugPrint("Error loading dua file $file: $e");
        }
      }
      _duas = allDuas;
    } catch (e) {
      debugPrint("Error loading all duas: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  int? _lastLoadedSurahId;
  String? _lastLoadedLanguage;

  Future<void> loadSurahDetail(int surahId, {String language = 'en', bool forceReload = false}) async {
    if (!forceReload && _lastLoadedSurahId == surahId && _lastLoadedLanguage == language && _currentSurahAyahs.isNotEmpty) {
        return;
    }

    if (_surahLoading == surahId && _lastLoadedLanguage == language) return;
    _surahLoading = surahId;

    _isLoading = true;
    notifyListeners();

    try {
      String path;
      if (language == 'en') {
         path = 'assets/quran_data/chapters/en/$surahId.json';
      } else {
         path = 'assets/quran_data/chapters/$language/$surahId.json';
      }
      
      final String response = await rootBundle.loadString(path);
      _currentSurahAyahs = await compute(_parseAyahs, response);
      
      _lastLoadedSurahId = surahId;
      _lastLoadedLanguage = language;

    } catch (e) {
      debugPrint("Error loading surah $surahId with language $language: $e");
      // Fallback for English if files are in root instead of /en/
      if (language == 'en') {
        try {
           String fallbackPath = 'assets/quran_data/chapters/$surahId.json';
           final String response = await rootBundle.loadString(fallbackPath);
           _currentSurahAyahs = await compute(_parseAyahs, response);
           _lastLoadedSurahId = surahId;
           _lastLoadedLanguage = language;
        } catch (e2) {
           debugPrint("Full fallback failed for surah $surahId: $e2");
        }
      } else {
         debugPrint("Falling back to default (en)");
         await loadSurahDetail(surahId, language: 'en', forceReload: forceReload);
         return;
      }
    } finally {
      _surahLoading = null;
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadJuzDetail(int juzNumber, {String language = 'en'}) async {
    // Ensure metadata is available
    if (_surahs.isEmpty) {
        await loadSurahList();
    }
  
    if (_juzLoading == juzNumber && _lastLoadedLanguage == language && _currentJuzItems.isNotEmpty) return;
    _juzLoading = juzNumber;

    _isLoading = true;
    _currentJuzItems = [];
    notifyListeners();

    try {
      final startIndex = juzNumber - 1;
      if (startIndex < 0 || startIndex >= juzStartData.length) {
         return;
      }
      
      final startJuz = juzStartData[startIndex];
      
      int endSurahId;
      int endVerse;

      if (juzNumber == 30) {
        endSurahId = 114;
        endVerse = 6;
      } else {
        if (startIndex + 1 < juzStartData.length) {
            final nextJuz = juzStartData[startIndex + 1];
            if (nextJuz.verseNumber == 1) {
              endSurahId = nextJuz.surahId - 1;
              final endSurahObj = _surahs.firstWhere((s) => s.id == endSurahId, orElse: () => _surahs.last);
              endVerse = endSurahObj.numberOfAyahs;
            } else {
              endSurahId = nextJuz.surahId;
              endVerse = nextJuz.verseNumber - 1;
            }
        } else {
            endSurahId = 114;
            endVerse = 6;
        }
      }

      // ── OPTIMIZATION: Load all Surahs in parallel ────────────────
      final List<Future<List<QuranItem>>> tasks = [];
      for (int i = startJuz.surahId; i <= endSurahId; i++) {
        tasks.add(_loadSurahPartForJuz(
          surahId: i,
          juzNumber: juzNumber,
          startV: (i == startJuz.surahId) ? startJuz.verseNumber : 1,
          endV: (i == endSurahId) ? endVerse : null, // null means use surah total ayahs
          language: language,
        ));
      }

      final results = await Future.wait(tasks);
      for (var list in results) {
        _currentJuzItems.addAll(list);
      }
    } catch (e) {
      debugPrint("Global Error loading Juz $juzNumber: $e");
    } finally {
      _juzLoading = null;
      _lastLoadedLanguage = language;
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Helper to load a specific part of a Surah for a Juz (Parallelizable)
  Future<List<QuranItem>> _loadSurahPartForJuz({
    required int surahId,
    required int juzNumber,
    required int startV,
    int? endV,
    required String language,
  }) async {
    final List<QuranItem> items = [];
    try {
      final surahObj = _surahs.firstWhere((s) => s.id == surahId, orElse: () => _surahs.first);
      int actualEndV = endV ?? surahObj.numberOfAyahs;

      String path = 'assets/quran_data/chapters/$language/$surahId.json';
      if (language == 'en') {
        try {
          // Check if file exists in /en/ or root
          await rootBundle.loadString(path);
        } catch (_) {
          path = 'assets/quran_data/chapters/$surahId.json';
        }
      }

      final String response = await rootBundle.loadString(path);
      // OPTIMIZATION: Consider using compute() for very large JSON if needed
      final Map<String, dynamic> data = json.decode(response);
      final List<dynamic> versesJson = data['verses'];
      
      final List<Ayah> surahAyahs = versesJson.map((json) => Ayah.fromJson(json)).toList();
      final List<Ayah> relevantAyahs = surahAyahs.where((a) => a.number >= startV && a.number <= actualEndV).toList();

      if (relevantAyahs.isNotEmpty) {
        if (startV == 1) {
          bool showBismillah = (surahId != 9 && surahId != 1);
          items.add(SurahHeaderItem(
            surahId: surahId,
            surahName: surahObj.name,
            bismillah: showBismillah ? "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ" : "",
          ));
        }
        for (var ayah in relevantAyahs) {
          items.add(AyahItem(ayah: ayah, surahId: surahId));
        }
      }
    } catch (e) {
      debugPrint("Error loading surah $surahId for juz: $e");
    }
    return items;
  }

  static List<Ayah> _parseAyahs(String response) {
    final Map<String, dynamic> data = json.decode(response);
    final List<dynamic> verses = data['verses'];
    return verses.map((json) => Ayah.fromJson(json)).toList();
  }
}
