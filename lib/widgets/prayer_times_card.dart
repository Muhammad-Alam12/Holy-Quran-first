// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:adhan/adhan.dart';
// import 'package:intl/intl.dart';
//
// class PrayerTimesCard extends StatelessWidget {
//   const PrayerTimesCard({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Coordinates for Mecca (default) or user location
//     final myCoordinates = Coordinates(21.4225, 39.8262);
//
//     // Shia Ithna Ashari Parameters
//     final params = CalculationMethod.tehran.getParameters();
//     params.madhab = Madhab.shafi; // Shia doesn't have Asr/Isha shadow diffs, standard is fine
//
//     final prayerTimes = PrayerTimes.today(myCoordinates, params);
//     final nextPrayer = prayerTimes.nextPrayer();
//     final nextPrayerTime = prayerTimes.timeForPrayer(nextPrayer);
//
//     return Container(
//       margin: const EdgeInsets.all(16),
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(20),
//         gradient: LinearGradient(
//           colors: [
//             const Color(0xFF4E342E), // Dark Brown
//             const Color(0xFF8D6E63), // Light Brown
//           ],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.brown.withOpacity(0.4),
//             blurRadius: 10,
//             offset: const Offset(0, 5),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     "Next Prayer",
//                     style: GoogleFonts.lato(color: Colors.white70, fontSize: 14),
//                   ),
//                   const SizedBox(height: 4),
//                   Text(
//                     _getPrayerName(nextPrayer),
//                     style: GoogleFonts.amiri(
//                       color: Colors.white,
//                       fontSize: 24,
//                       fontWeight: FontWeight.bold
//                     ),
//                   ),
//                 ],
//               ),
//               if (nextPrayerTime != null)
//                 Text(
//                   DateFormat.jm().format(nextPrayerTime),
//                   style: GoogleFonts.lato(
//                     color: Colors.amber,
//                     fontSize: 32,
//                     fontWeight: FontWeight.bold
//                   ),
//                 )
//                else
//                  const Icon(Icons.check_circle_outline, color: Colors.white, size: 32),
//             ],
//           ),
//           const SizedBox(height: 20),
//           const Divider(color: Colors.white12),
//           const SizedBox(height: 10),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceAround,
//             children: [
//               _prayerItem("Fajr", prayerTimes.fajr),
//               _prayerItem("Dhuhr", prayerTimes.dhuhr),
//               _prayerItem("Asr", prayerTimes.asr),
//               _prayerItem("Maghrib", prayerTimes.maghrib),
//               _prayerItem("Isha", prayerTimes.isha),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _prayerItem(String name, DateTime time) {
//     return Column(
//       children: [
//         Text(
//           name,
//           style: GoogleFonts.lato(color: Colors.white70, fontSize: 12),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           DateFormat.jm().format(time),
//           style: GoogleFonts.lato(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
//         ),
//       ],
//     );
//   }
//
//   String _getPrayerName(Prayer prayer) {
//     switch (prayer) {
//       case Prayer.fajr: return "Fajr";
//       case Prayer.sunrise: return "Sunrise";
//       case Prayer.dhuhr: return "Dhuhr";
//       case Prayer.asr: return "Asr";
//       case Prayer.maghrib: return "Maghrib";
//       case Prayer.isha: return "Isha";
//       case Prayer.none: return "Completed";
//     }
//   }
// }
