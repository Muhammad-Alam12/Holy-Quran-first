import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../core/services/settings_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/hijri_region.dart';
import '../../core/utils/hijri_utils.dart';
import '../../core/widgets/mihrab_kit.dart';

/// "+1 day" / "−1 day" / "0 days" for an adjustment.
String hijriDaysLabel(int adj) {
  final n = adj.abs();
  final sign = adj > 0 ? '+' : (adj < 0 ? '−' : '');
  // The signed number is isolated left-to-right so "−1" never reads "1−"
  // in an RTL sentence.
  return (n == 1 ? '@n day' : '@n days').trParams({
    'n': '\u2066$sign$n\u2069',
  });
}

/// Region name for the automatic adjustment (country name when known).
String hijriRegionLabel(String iso) {
  final name = HijriRegion.nameOf(iso);
  return name == null ? iso : name.tr;
}

/// v1.5.1: the Hijri date adjustment, used in Settings and from the
/// calendar: an "Automatic (by region)" switch and the manual − / + steps
/// (a step turns the automatic value off and starts from it), with a
/// preview of today's Hijri date.
class HijriAdjustControl extends StatelessWidget {
  const HijriAdjustControl({super.key, this.padding = EdgeInsets.zero});
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final s = Get.find<SettingsService>();
    return Padding(
      padding: padding,
      child: Obx(() {
        final adj = s.hijriAdjustment.value;
        final auto = s.hijriAuto.value;
        final region = s.hijriRegion.value;
        final today = HijriUtils.fromGregorian(DateTime.now(), adjustment: adj);
        Widget step(IconData icon, String tip, int to, String key) => Tooltip(
          message: tip,
          child: Material(
            color: Rd.card(context),
            shape: CircleBorder(side: BorderSide(color: Rd.line(context))),
            child: InkWell(
              key: Key(key),
              customBorder: const CircleBorder(),
              onTap: to < -2 || to > 2 ? null : () => s.setHijriAdjustment(to),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Icon(
                  icon,
                  size: 20,
                  color: to < -2 || to > 2
                      ? Rd.muted(context).withValues(alpha: 0.4)
                      : Rd.ink(context),
                ),
              ),
            ),
          ),
        );
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Shift the calculated Hijri date to match the moon sighting in your region.'
                  .tr,
              style: Rd.body(context, size: 12.5),
            ),
            const SizedBox(height: 10),
            Material(
              color: Rd.tint(context),
              borderRadius: BorderRadius.circular(18),
              child: SwitchListTile(
                key: const Key('hijri-auto'),
                value: auto,
                onChanged: s.setHijriAuto,
                activeThumbColor: AppColors.accent,
                contentPadding: const EdgeInsetsDirectional.only(
                  start: 14,
                  end: 8,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
                title: Text(
                  'Automatic (by region)'.tr,
                  style: Rd.title(context, size: 14),
                ),
                subtitle: Text(
                  region.isEmpty
                      ? 'Region not detected: calculated date'.tr
                      : '@region · @days'.trParams({
                          'region': hijriRegionLabel(region),
                          'days': hijriDaysLabel(
                            HijriRegion.autoOffset(
                              region,
                              remote: s.hijriRemote,
                            ),
                          ),
                        }),
                  key: const Key('hijri-region'),
                  style: Rd.body(context, size: 12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        Rd.caps(auto ? 'Automatic'.tr : 'Manual'.tr),
                        style: Rd.eyebrow(context),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Today: @date'.trParams({
                          'date': HijriUtils.formatEnglish(today),
                        }),
                        key: const Key('hijri-preview'),
                        style: Rd.title(context, size: 14),
                      ),
                    ],
                  ),
                ),
                step(
                  Icons.remove_rounded,
                  'Earlier'.tr,
                  adj - 1,
                  'hijri-minus',
                ),
                SizedBox(
                  width: 40,
                  child: Text(
                    adj > 0 ? '+$adj' : '$adj',
                    key: const Key('hijri-adjustment'),
                    textAlign: TextAlign.center,
                    textDirection: TextDirection.ltr,
                    style: Rd.display(context, size: 20),
                  ),
                ),
                step(Icons.add_rounded, 'Later'.tr, adj + 1, 'hijri-plus'),
              ],
            ),
          ],
        );
      }),
    );
  }

  /// Opens the control as a bottom sheet (calendar, Home date).
  static void showSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Rd.bg(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Rd.line(ctx),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                'Hijri date adjustment (moon sighting)'.tr,
                style: Rd.display(ctx, size: 20),
              ),
              const SizedBox(height: 8),
              const HijriAdjustControl(key: Key('hijri-adjust-sheet')),
            ],
          ),
        ),
      ),
    );
  }
}
