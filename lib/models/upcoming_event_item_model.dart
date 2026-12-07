import 'package:quran_app/models/hijri_date.dart';
import 'package:quran_app/models/islamic_event.dart';

class UpcomingItem {
  final IslamicEvent event;
  final HijriDate hijri;
  const UpcomingItem({required this.event, required this.hijri});
}
