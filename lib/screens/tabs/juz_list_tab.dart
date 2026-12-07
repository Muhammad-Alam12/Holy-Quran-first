import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/core/constants/juz_data.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/screens/juz_detail_screen.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';

class JuzListTab extends StatelessWidget {
  const JuzListTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, quranProvider, child) {
        return ListView.separated(
          padding: EdgeInsets.all(16),
          itemCount: juzStartData.length,
          separatorBuilder: (context, index) => SizedBox(height: 4,),
          itemBuilder: (context, index) {
            final juz = juzStartData[index];
            
            // Find Surah Names
            String surahArabicName = "";
            String surahEnglishName = "Surah ${juz.surahId}";
            if (quranProvider.surahs.isNotEmpty) {
              final surah = quranProvider.surahs.firstWhere(
                (s) => s.id == juz.surahId,
                orElse: () => quranProvider.surahs.first, 
              );
              surahArabicName = surah.name;
              surahEnglishName = surah.englishName;
            }

            return Directionality(
              textDirection: TextDirection.rtl,
              child:Container(
                margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      Color(0xFFF8F3E7),
                      Color(0xFFF1E4C8),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.brown.withOpacity(0.15),
                      blurRadius: 8,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: ListTile(
                  minTileHeight: 16,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: Container(
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [
                          Color(0xFF8D6E63),
                          Color(0xFF5D4037),
                        ],
                      ),
                    ),
                    child: CircleAvatar(
                       radius: 24,
                      backgroundColor: Colors.transparent,
                      child: Text(
                        '${juz.juzNumber}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Amiri',
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  title: Row(
                    children: [
                      Text(
                        'پارہ ',
                           // ''
                           // '${juz.juzNumber}',
                        style: GoogleFonts.amiri(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown[900],
                        ),
                      ),
                      Text(
                        juz.arabicName,
                        style: GoogleFonts.amiri(
                          fontSize: 18,
                          color: Colors.brown[700],
                        ),
                      ),
                    ],
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Text(
                      //   juz.arabicName,
                      //   style: GoogleFonts.amiri(
                      //     fontSize: 18,
                      //     color: Colors.brown[700],
                      //   ),
                      // ),
                      // Text(
                      //   "Starts at $surahArabicName ($surahEnglishName) : Ayah ${juz.verseNumber}",
                      //   textDirection: TextDirection.ltr, // Keep English LTR
                      //   style: GoogleFonts.lato(
                      //     fontSize: 12,
                      //     color: Colors.grey[600],
                      //   ),
                      // ),
                    ],
                  ),
                  trailing: Icon(Icons.arrow_forward_ios, size: 16, color: Colors.brown),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => JuzDetailScreen(
                          juzNumber: juz.juzNumber,
                        ),
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}
