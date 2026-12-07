class JuzStart {
  final int juzNumber;
  final int surahId;
  final int verseNumber;
  final String arabicName;
  final String startVerseText;

  const JuzStart(this.juzNumber, this.surahId, this.verseNumber, this.arabicName, this.startVerseText);
}

// Mapping of Juz start locations with Arabic/Urdu names (Standard Indo-Pak/Persian names commonly used)
const List<JuzStart> juzStartData = [
  JuzStart(1, 1, 1, "الم", "Alif Lam Mim"),
  JuzStart(2, 2, 142, "سيقول", "Sayaqool"),
  JuzStart(3, 2, 253, "تلك الرسل", "Tilkal Rusull"),
  JuzStart(4, 3, 92, "لن تنالوا", "Lan Tanalu"),
  JuzStart(5, 4, 24, "والمحصنات", "Wal Mohsanat"),
  JuzStart(6, 4, 148, "لا يحب الله", "La Yuhibbullah"),
  JuzStart(7, 5, 83, "وإذا سمعوا", "Wa Iza Samiu"),
  JuzStart(8, 6, 111, "ولو أننا", "Wa Lau Annana"),
  JuzStart(9, 7, 88, "قال الملأ", "Qalal Malao"),
  JuzStart(10, 8, 41, "واعلموا", "Wa A'lamu"),
  JuzStart(11, 9, 94, "يعتذرون", "Ya'taziroon"),
  JuzStart(12, 11, 6, "وما من دابة", "Wa Mamin Da'abat"),  // Correct: starts at 11:6
  JuzStart(13, 12, 53, "وما أبرئ", "Wa Ma Ubrioo"),
  JuzStart(14, 15, 1, "الر", "Alif Lam Ra"),
  JuzStart(15, 17, 1, "سبحان الذي", "Subhanallazi"),
  JuzStart(16, 18, 75, "قال ألم", "Qala Alam"),
  JuzStart(17, 21, 1, "اقترب للناس", "Iqtaraba Linnas"),
  JuzStart(18, 23, 1, "قد أفلح", "Qadd Aflaha"),
  JuzStart(19, 25, 21, "وقال الذين", "Wa Qalallazina"),
  JuzStart(20, 27, 60, "أمن خلق", "Amman Khalaqa"),
  JuzStart(21, 29, 45, "اتل ما أوحی", "Utlu Ma Oohi"),
  JuzStart(22, 33, 31, "ومن يقنت", "Wa Manyaqnut"),
  JuzStart(23, 36, 28, "وما لي", "Wa Mali"),
  JuzStart(24, 39, 32, "فمن أظلم", "Faman Azlam"),
  JuzStart(25, 41, 47, "إليه يرد", "Elahe Yuruddu"),
  JuzStart(26, 46, 1, "حم", "Ha Mim"),
  JuzStart(27, 51, 31, "قال فما خطبكم", "Qala Fama Khatbukum"),
  JuzStart(28, 58, 1, "قد سمع الله", "Qadd Sami Allah"),
  JuzStart(29, 67, 1, "تبارك الذي", "Tabarakallazi"),
  JuzStart(30, 78, 1, "عم يتساءلون", "Amma Yatassaaloon"),
];
