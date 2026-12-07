import 'package:quran_app/models/ayah.dart';

abstract class QuranItem {}

class AyahItem extends QuranItem {
  final Ayah ayah;
  final int surahId;

  AyahItem({required this.ayah, required this.surahId});
}

class SurahHeaderItem extends QuranItem {
  final int surahId;
  final String surahName;
  final String bismillah;

  SurahHeaderItem({
    required this.surahId,
    required this.surahName,
    this.bismillah = "بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ",
  });
}
