import 'package:quran_app/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran_app/providers/quran_provider.dart';
import 'package:quran_app/screens/surah_detail_screen.dart';
import 'package:quran_app/ad_manager/controller_ads.dart';
class SurahListTab extends StatelessWidget {
  const SurahListTab({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<QuranProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.surahs.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        if (provider.surahs.isEmpty) {
          return Center(child: Text(AppLocalizations.of(context).noSurahsFound));
        }

        return ListView.separated(
          padding: EdgeInsets.all(16),
          itemCount: provider.surahs.length,
          separatorBuilder: (_, __) => SizedBox(height: 4,),
          itemBuilder: (context, index) {
            final surah = provider.surahs[index];

            return Directionality(
              textDirection: TextDirection.rtl,
              child: Container(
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
                  minTileHeight: 60,
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),

                  // 🔶 Number Circle (enhanced)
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
                      radius: 22,
                      backgroundColor: Colors.transparent,
                      child: Text(
                        '${surah.id}',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),

                  // 🔶 Arabic Surah Name (centered + elegant)
                  title: Text(
                    "سورۃ ${surah.name}",
                    textAlign: TextAlign.right,
                    textDirection: TextDirection.rtl,
                    style: GoogleFonts.amiri(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Colors.brown[900],
                      height: 1.4,
                    ),
                  ),

                  // 🔶 English + meta info (modern style)
                  // subtitle: Padding(
                  //   padding: const EdgeInsets.only(top: 4),
                  //   child: Column(
                  //     crossAxisAlignment: CrossAxisAlignment.end,
                  //     children: [
                  //       Text(
                  //         surah.englishName,
                  //         textDirection: TextDirection.ltr,
                  //         style: TextStyle(
                  //           fontSize: 13,
                  //           color: Colors.brown[700],
                  //           fontWeight: FontWeight.w600,
                  //         ),
                  //       ),
                  //       SizedBox(height: 2),
                  //       Text(
                  //         '${surah.revelationType} • ${surah.numberOfAyahs} Ayahs',
                  //         textDirection: TextDirection.ltr,
                  //         style: TextStyle(
                  //           fontSize: 11,
                  //           color: Colors.grey[600],
                  //         ),
                  //       ),
                  //     ],
                  //   ),
                  // ),

                  // 🔶 Arrow (clean + modern)
                  trailing: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 16,
                    color: Colors.brown[600],
                  ),

                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SurahDetailScreen(surah: surah),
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

// class SurahListTab extends StatelessWidget {
//   const SurahListTab({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return Consumer<QuranProvider>(
//       builder: (context, provider, child) {
//         if (provider.isLoading && provider.surahs.isEmpty) {
//           return const Center(child: CircularProgressIndicator());
//         }
//
//         if (provider.surahs.isEmpty) {
//            return Center(child: Text(AppLocalizations.of(context).noSurahsFound));
//         }
//
//         return ListView.builder(
//           itemCount: provider.surahs.length,
//           itemBuilder: (context, index) {
//             final surah = provider.surahs[index];
//             return Card(
//               elevation: 2,
//                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               child: ListTile(
//                 leading: CircleAvatar(
//                   backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
//                   child: Text(
//                     '${surah.id}',
//                      style: TextStyle(
//                       color: Theme.of(context).primaryColor,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//                 title: Text(
//                   surah.englishName,
//                    style: const TextStyle(fontWeight: FontWeight.bold),
//                 ),
//                 subtitle: Text(
//                   '${surah.revelationType} • ${surah.numberOfAyahs} Verses',
//                   style: TextStyle(color: Colors.grey[600], fontSize: 12),
//                 ),
//                 trailing: Text(
//                   surah.name,
//                   style: GoogleFonts.amiri(
//                     fontSize: 20,
//                      fontWeight: FontWeight.bold,
//                     color: Theme.of(context).primaryColor,
//                   ),
//                 ),
//                 onTap: () {
//                    Navigator.push(
//                     context,
//                     MaterialPageRoute(
//                       builder: (context) => SurahDetailScreen(surah: surah),
//                     ),
//                   );
//                 },
//               ),
//             );
//           },
//         );
//       },
//     );
//   }
// }
