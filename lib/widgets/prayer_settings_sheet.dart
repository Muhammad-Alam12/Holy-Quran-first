import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/rescoures/appcolor.dart';
import 'package:quran_app/utils/l10n_helpers.dart';

/// Bottom sheet: Shia calculation method + per-prayer minute adjustments.
Future<void> showPrayerSettingsSheet(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Appcolor.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _PrayerSettingsSheet(),
  );
}

String methodName(AppLocalizations l, PrayerCalcMethod m) =>
    m == PrayerCalcMethod.tehran ? l.methodTehran : l.methodJafari;

class _PrayerSettingsSheet extends StatelessWidget {
  const _PrayerSettingsSheet();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.watch<PrayerTimesProvider>();
    const brown = Color(0xFF4E342E);
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.75,
      maxChildSize: 0.95,
      builder: (context, controller) => ListView(
        controller: controller,
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          Text(l.prayerSettings,
              style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: brown)),
          const SizedBox(height: 12),
          Text(l.calculationMethod, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: brown)),
          for (final m in PrayerCalcMethod.values)
            RadioListTile<PrayerCalcMethod>(
              value: m,
              groupValue: p.method,
              activeColor: brown,
              title: Text(methodName(l, m), style: GoogleFonts.lato(color: brown)),
              subtitle: Text('Fajr ${m.fajrAngle}°, Maghrib ${m.maghribAngle}°, Isha ${m.ishaAngle}°',
                  style: GoogleFonts.lato(fontSize: 12)),
              onChanged: (v) {
                if (v != null) p.setMethod(v);
              },
            ),
          const Divider(),
          Text(l.manualAdjustments, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: brown)),
          for (final name in PrayerTimesProvider.adjustablePrayers)
            Row(
              children: [
                Expanded(child: Text(prayerName(l, name), style: GoogleFonts.lato(color: brown))),
                IconButton(
                  icon: const Icon(Icons.remove_circle_outline, color: brown),
                  onPressed: () => p.setAdjustment(name, (p.adjustments[name] ?? 0) - 1),
                ),
                SizedBox(
                  width: 64,
                  child: Text(l.minutesValue(p.adjustments[name] ?? 0),
                      textAlign: TextAlign.center, style: GoogleFonts.lato(color: brown)),
                ),
                IconButton(
                  icon: const Icon(Icons.add_circle_outline, color: brown),
                  onPressed: () => p.setAdjustment(name, (p.adjustments[name] ?? 0) + 1),
                ),
              ],
            ),
          TextButton(onPressed: p.resetAdjustments, child: Text(l.resetAdjustments)),
        ],
      ),
    );
  }
}
