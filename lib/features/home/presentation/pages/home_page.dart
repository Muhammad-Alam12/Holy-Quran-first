import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../../app/routes/app_routes.dart';
import '../../../../core/utils/hijri_utils.dart';
import '../../../../core/widgets/mihrab_kit.dart';
import '../../../../first/ad_manager/banner_ui.dart';
import '../controllers/home_controller.dart';
import '../widgets/home_sections.dart';
import '../widgets/mihrab_dial.dart';

/// v1.5.0 "Mihrab & Manuscript" Home: date header, the mihrab prayer dial,
/// For today, the next occasion as a calendar page, FIRST's Home banner
/// (in the scroll, after today's content), the Explore bento, continue
/// reading, the index of every section and Support.
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Rd.bg(context),
      body: SafeArea(
        bottom: false,
        child: ListView(
          key: const Key('home-scroll'),
          padding: EdgeInsets.only(bottom: Rd.scrollBottom(context)),
          children: [
            const HomeDateHeader(),
            const SizedBox(height: 14),
            const MihrabPrayerCard(),
            const ForTodaySection(),
            const NextEventCard(),
            // FIRST's Home banner: same manager, size and unit id as
            // before; now in the scroll after today's content.
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Center(child: bannerAdWidget(context)),
            ),
            RdSectionHeader('Explore'.tr),
            const ExploreBento(),
            RdSectionHeader('Pick up where you left'.tr),
            const ContinueReadingTile(),
            RdSectionHeader(
              'Index'.tr,
              action: 'See all'.tr,
              actionKey: const Key('home-index-all'),
              onAction: () => AllSectionsSheet.show(context),
            ),
            const HomeIndex(),
            const SizedBox(height: 18),
            const SupportCard(),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

/// Weekday and greeting, the Hijri date large, the Gregorian date and the
/// Arabic date with a gold hairline.
class HomeDateHeader extends GetView<HomeController> {
  const HomeDateHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final h = controller.hijri.value;
      final d = controller.today.value;
      return Padding(
        key: const Key('home-date-card'),
        padding: const EdgeInsets.fromLTRB(20, 12, 16, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      Rd.caps(
                        '@day · @greeting'.trParams({
                          'day': weekdayName(d),
                          'greeting': 'Assalamu alaikum'.tr,
                        }),
                      ),
                      maxLines: 2,
                      style: Rd.eyebrow(context, size: 11),
                    ),
                  ),
                ),
                RdRoundButton(
                  icon: Icons.search_rounded,
                  tooltip: 'Search'.tr,
                  onPressed: () => controller.open(AppRoutes.search),
                ),
                const SizedBox(width: 8),
                RdRoundButton(
                  icon: Icons.notifications_none_rounded,
                  tooltip: 'Prayer alarms'.tr,
                  onPressed: () => controller.open(AppRoutes.alarms),
                ),
              ],
            ),
            InkWell(
              onTap: controller.openCalendar,
              borderRadius: BorderRadius.circular(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    '${h.hDay}',
                    style: Rd.display(context, size: 66, height: 1.05),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '@month @year'.trParams({
                            'month': HijriUtils.monthNames[h.hMonth - 1].tr,
                            'year': '${h.hYear}',
                          }),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Rd.display(context, size: 24),
                        ),
                        Text(
                          gregorianLong(d),
                          style: Rd.body(context, size: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 1,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: AlignmentDirectional.centerStart,
                        end: AlignmentDirectional.centerEnd,
                        colors: [
                          Rd.eyebrowColor(context).withValues(alpha: 0.6),
                          Rd.eyebrowColor(context).withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                // Shrinks on small phones / large text instead of overflowing.
                Flexible(
                  flex: 3,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      HijriUtils.formatArabic(h),
                      textDirection: TextDirection.rtl,
                      maxLines: 1,
                      style: TextStyle(
                        fontFamily: 'Amiri',
                        fontSize: 21,
                        color: Rd.ink(context),
                        locale: const Locale('ar'),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    });
  }
}
