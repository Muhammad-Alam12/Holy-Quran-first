import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:quran_app/data/cities.dart';
import 'package:quran_app/l10n/app_localizations.dart';
import 'package:quran_app/providers/jafari_prayer_time_controller.dart';
import 'package:quran_app/rescoures/appcolor.dart';

/// Human readable message for a GPS problem, or null.
String? locationIssueText(AppLocalizations l, LocationIssue issue) {
  switch (issue) {
    case LocationIssue.servicesOff: return l.locationServicesOff;
    case LocationIssue.denied: return l.locationPermissionDenied;
    case LocationIssue.deniedForever: return l.locationPermissionDeniedForever;
    case LocationIssue.unavailable: return l.locationUnavailable;
    case LocationIssue.approximate: return l.locationApproximate;
    case LocationIssue.none: return null;
  }
}

/// Bottom sheet to choose the location: GPS, offline city list, or online
/// city search (Open-Meteo geocoding, data © GeoNames CC BY 4.0).
Future<void> showLocationPicker(BuildContext context) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Appcolor.bg,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
    builder: (_) => const _LocationPickerSheet(),
  );
}

class _Result {
  _Result(this.label, this.subtitle, this.lat, this.lng, this.code, this.tz);
  final String label;
  final String subtitle;
  final double lat, lng;
  final String? code;
  final String? tz;
}

class _LocationPickerSheet extends StatefulWidget {
  const _LocationPickerSheet();
  @override
  State<_LocationPickerSheet> createState() => _LocationPickerSheetState();
}

class _LocationPickerSheetState extends State<_LocationPickerSheet> {
  final _ctrl = TextEditingController();
  Timer? _debounce;
  List<_Result> _online = [];
  bool _searching = false;
  bool _offline = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  List<_Result> _local(String q, bool ur) {
    final s = q.trim().toLowerCase();
    return builtInCities
        .where((c) => s.isEmpty || c.name.toLowerCase().contains(s) || c.country.toLowerCase().contains(s) || c.nameUr.contains(q.trim()))
        .map((c) => _Result(ur ? c.nameUr : c.name, c.country, c.lat, c.lng, c.countryCode, c.timeZone))
        .toList();
  }

  void _onChanged(String q) {
    setState(() {});
    _debounce?.cancel();
    if (q.trim().length < 2) {
      setState(() => _online = []);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 450), () => _searchOnline(q.trim()));
  }

  Future<void> _searchOnline(String q) async {
    setState(() => _searching = true);
    try {
      final lang = Localizations.localeOf(context).languageCode;
      final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {'name': q, 'count': '15', 'language': lang, 'format': 'json'});
      final res = await http.get(uri).timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = json.decode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
        final list = (data['results'] as List?) ?? const [];
        _online = list.map((e) {
          final m = e as Map<String, dynamic>;
          final admin = (m['admin1'] as String?) ?? '';
          final country = (m['country'] as String?) ?? '';
          return _Result(
            m['name'] as String,
            [admin, country].where((x) => x.isNotEmpty).join(', '),
            (m['latitude'] as num).toDouble(),
            (m['longitude'] as num).toDouble(),
            m['country_code'] as String?,
            m['timezone'] as String?,
          );
        }).toList();
        _offline = false;
      }
    } catch (_) {
      _offline = true;
      _online = [];
    } finally {
      if (mounted) setState(() => _searching = false);
    }
  }

  Future<void> _pick(_Result r) async {
    final p = context.read<PrayerTimesProvider>();
    final country = r.subtitle.split(', ').last;
    await p.setManualLocation(
      label: country.isEmpty ? r.label : '${r.label}, $country',
      lat: r.lat,
      lng: r.lng,
      isoCountryCode: r.code,
      ianaTimeZone: r.tz,
    );
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final p = context.watch<PrayerTimesProvider>();
    final ur = Localizations.localeOf(context).languageCode == 'ur';
    final local = _local(_ctrl.text, ur);
    final issue = locationIssueText(l, p.locationIssue);
    final results = [..._online, ...local];

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.8,
        child: Column(children: [
          const SizedBox(height: 10),
          Container(width: 40, height: 4, decoration: BoxDecoration(color: Appcolor.brown200, borderRadius: BorderRadius.circular(2))),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 4),
            child: Row(children: [
              const Icon(Icons.location_on, color: Appcolor.goldAccent),
              const SizedBox(width: 8),
              Expanded(
                child: Text(l.location, style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.bold, color: Appcolor.brown800)),
              ),
            ]),
          ),
          if (p.hasLocation)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  '${p.locationLabel}  ·  ${p.locationSource == 'manual' ? l.locationSourceManual : l.locationSourceGps}',
                  style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown600),
                ),
              ),
            ),
          if (issue != null)
            Container(
              margin: const EdgeInsets.fromLTRB(20, 10, 20, 0),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.redAccent.withOpacity(0.06), borderRadius: BorderRadius.circular(12)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(issue, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown800)),
                if (p.locationIssue == LocationIssue.servicesOff)
                  TextButton(onPressed: Geolocator.openLocationSettings, child: Text(l.openLocationSettings)),
                if (p.locationIssue == LocationIssue.deniedForever)
                  TextButton(onPressed: Geolocator.openAppSettings, child: Text(l.openAppSettings)),
              ]),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 6),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(backgroundColor: Appcolor.brown800, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                onPressed: p.isLoading
                    ? null
                    : () async {
                        await context.read<PrayerTimesProvider>().useCurrentLocation();
                        if (!context.mounted) return;
                        final pr = context.read<PrayerTimesProvider>();
                        if (pr.locationIssue == LocationIssue.none || pr.locationIssue == LocationIssue.approximate) {
                          Navigator.pop(context);
                        }
                      },
                icon: p.isLoading
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.my_location, size: 18),
                label: Text(l.useMyLocation),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 6),
            child: TextField(
              controller: _ctrl,
              onChanged: _onChanged,
              decoration: InputDecoration(
                hintText: l.searchCity,
                prefixIcon: const Icon(Icons.search, color: Appcolor.brown400),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                suffixIcon: _searching ? const Padding(padding: EdgeInsets.all(12), child: SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))) : null,
              ),
            ),
          ),
          if (_offline)
            Text(l.offlineCitiesOnly, style: GoogleFonts.lato(fontSize: 11, color: Appcolor.brown400)),
          Expanded(
            child: results.isEmpty
                ? Center(child: Text(_searching ? l.searching : l.noCitiesFound, style: GoogleFonts.lato(color: Appcolor.brown400)))
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: results.length,
                    separatorBuilder: (_, __) => const Divider(height: 1),
                    itemBuilder: (_, i) {
                      final r = results[i];
                      return ListTile(
                        leading: const Icon(Icons.location_city, color: Appcolor.goldAccent),
                        title: Text(r.label, style: GoogleFonts.lato(fontWeight: FontWeight.bold, color: Appcolor.brown800)),
                        subtitle: Text(r.subtitle, style: GoogleFonts.lato(fontSize: 12, color: Appcolor.brown400)),
                        onTap: () => _pick(r),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text('Geocoding: Open-Meteo · GeoNames (CC BY 4.0)', style: GoogleFonts.lato(fontSize: 9, color: Appcolor.brown200)),
          ),
        ]),
      ),
    );
  }
}
