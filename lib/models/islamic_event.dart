class IslamicEvent {
  final int month, day;
  final String title, titleAr, type;
  const IslamicEvent({
    required this.month, required this.day,
    required this.title, required this.titleAr, required this.type,
  });
}
const List<IslamicEvent> islamicEvents = [
  // --- Month 1: Muharram ---
  IslamicEvent(month:1, day:1,  type:'special',   title:'Islamic New Year',                    titleAr:'رأس السنة الهجرية'),
  IslamicEvent(month:1, day:2,  type:'special',   title:'Arrival of Imam Hussain (AS) in Karbala', titleAr:'وصول الإمام الحسين إلى كربلاء'),
  IslamicEvent(month:1, day:7,  type:'martyrdom', title:'Water Blocked on Ahl al-Bayt',        titleAr:'منع الماء عن أهل البيت (ع)'),
  IslamicEvent(month:1, day:9,  type:'martyrdom', title:'Tasu\'a — Eve of Ashura',             titleAr:'تاسوعاء'),
  IslamicEvent(month:1, day:10, type:'martyrdom', title:'Ashura — Martyrdom of Imam Hussain (AS)', titleAr:'عاشوراء — شهادة سيد الشهداء'),
  IslamicEvent(month:1, day:25, type:'martyrdom', title:'Martyrdom of Imam Ali al-Sajjad (AS)', titleAr:'شهادة الإمام علي السجاد'),

  // --- Month 2: Safar ---
  IslamicEvent(month:2, day:7,  type:'martyrdom', title:'Martyrdom of Imam Hasan al-Mujtaba (AS)', titleAr:'شهادة الإمام الحسن المجتبى'),
  IslamicEvent(month:2, day:13, type:'martyrdom', title:'Martyrdom of Sayyida Sakina (SA)',      titleAr:'شهادة السيدة سكينة بنت الحسين'),
  IslamicEvent(month:2, day:20, type:'martyrdom', title:'Arba\'een — 40th Day of Ashura',      titleAr:'الأربعين'),
  IslamicEvent(month:2, day:28, type:'martyrdom', title:'Death of Prophet Muhammad (PBUH)',     titleAr:'وفاة النبي محمد ﷺ'),
  IslamicEvent(month:2, day:30, type:'martyrdom', title:'Martyrdom of Imam Ali al-Rida (AS)',  titleAr:'شهادة الإمام علي الرضا'),

  // --- Month 3: Rabi' al-Awwal ---
  IslamicEvent(month:3, day:8,  type:'martyrdom', title:'Martyrdom of Imam Hasan al-Askari (AS)', titleAr:'شهادة الإمام الحسن العسكري'),
  IslamicEvent(month:3, day:9,  type:'eid',       title:'Eid-e-Zahra — Start of Imam Mahdi Imamate', titleAr:'عيد الزهراء — فرحة الشيعة'),
  IslamicEvent(month:3, day:17, type:'birth',     title:'Birth of Prophet Muhammad (PBUH) & Imam Sadiq (AS)', titleAr:'مولد النبي ﷺ والإمام جعفر الصادق'),

  // --- Month 4: Rabi' al-Thani ---
  IslamicEvent(month:4, day:8,  type:'birth',     title:'Birth of Imam Hasan al-Askari (AS)',  titleAr:'مولد الإمام الحسن العسكري'),
  IslamicEvent(month:4, day:10, type:'martyrdom', title:'Martyrdom of Sayyida Fatima Masuma (SA)', titleAr:'شهادة السيدة فاطمة المعصومة'),

  // --- Month 5: Jumada al-Awwal ---
  IslamicEvent(month:5, day:5,  type:'birth',     title:'Birth of Sayyida Zainab (SA)',          titleAr:'مولد السيدة زينب الكبرى'),
  IslamicEvent(month:5, day:13, type:'martyrdom', title:'Martyrdom of Sayyida Fatima al-Zahra (SA) - 1st narration', titleAr:'شهادة السيدة فاطمة الزهراء'),

  // --- Month 6: Jumada al-Thani ---
  IslamicEvent(month:6, day:3,  type:'martyrdom', title:'Martyrdom of Sayyida Fatima al-Zahra (SA)', titleAr:'شهادة السيدة فاطمة الزهراء (ع)'),
  IslamicEvent(month:6, day:20, type:'birth',     title:'Birth of Sayyida Fatima al-Zahra (SA)', titleAr:'مولد السيدة فاطمة الزهراء'),

  // --- Month 7: Rajab ---
  IslamicEvent(month:7, day:1,  type:'birth',     title:'Birth of Imam Muhammad al-Baqir (AS)', titleAr:'مولد الإمام محمد الباقر'),
  IslamicEvent(month:7, day:3,  type:'martyrdom', title:'Martyrdom of Imam Ali al-Hadi (AS)',   titleAr:'شهادة الإمام علي الهادي'),
  IslamicEvent(month:7, day:10, type:'birth',     title:'Birth of Imam Muhammad al-Jawad (AS)', titleAr:'مولد الإمام محمد الجواد'),
  IslamicEvent(month:7, day:13, type:'birth',     title:'Birth of Imam Ali ibn Abi Talib (AS) in Ka\'bah', titleAr:'ولادة الإمام علي في الكعبة'),
  IslamicEvent(month:7, day:25, type:'martyrdom', title:'Martyrdom of Imam Musa al-Kadhim (AS)', titleAr:'شهادة الإمام موسى الكاظم'),
  IslamicEvent(month:7, day:27, type:'eid',       title:'Mab\'ath — Prophet\'s Mission Day',    titleAr:'مبعث النبي محمد ﷺ'),

  // --- Month 8: Sha'ban ---
  IslamicEvent(month:8, day:3,  type:'birth',     title:'Birth of Imam Husayn (AS)',            titleAr:'مولد الإمام الحسين (ع)'),
  IslamicEvent(month:8, day:4,  type:'birth',     title:'Birth of Hazrat Abbas (AS)',           titleAr:'مولد قمر بني هاشم العباس'),
  IslamicEvent(month:8, day:5,  type:'birth',     title:'Birth of Imam Ali ibn Husayn (AS)',    titleAr:'مولد الإمام السجاد'),
  IslamicEvent(month:8, day:11, type:'birth',     title:'Birth of Hazrat Ali al-Akbar (AS)',    titleAr:'مولد علي الأكبر'),
  IslamicEvent(month:8, day:15, type:'eid',       title:'Birth of Imam Mahdi (AJFS)',           titleAr:'مولد الإمام المهدي (عج)'),

  // --- Month 9: Ramadan ---
  IslamicEvent(month:9, day:1,  type:'fast',      title:'Start of Ramadan',                     titleAr:'بداية شهر رمضان'),
  IslamicEvent(month:9, day:10, type:'martyrdom', title:'Death of Lady Khadija (SA)',           titleAr:'وفاة السيدة خديجة الكبرى'),
  IslamicEvent(month:9, day:15, type:'birth',     title:'Birth of Imam Hasan al-Mujtaba (AS)',  titleAr:'مولد الإمام الحسن المجتبى'),
  IslamicEvent(month:9, day:19, type:'martyrdom', title:'Imam Ali (AS) Struck in Kufa Mosque',  titleAr:'ليلة ضرب الإمام علي'),
  IslamicEvent(month:9, day:21, type:'martyrdom', title:'Martyrdom of Imam Ali (AS)',           titleAr:'شهادة الإمام علي بن أبي طالب'),
  IslamicEvent(month:9, day:23, type:'special',   title:'Laylat al-Qadr (The Night of Power)',  titleAr:'ليلة القدر المباركة'),

  // --- Month 10: Shawwal ---
  IslamicEvent(month:10, day:1, type:'eid',       title:'Eid al-Fitr',                          titleAr:'عيد الفطر المبارك'),
  IslamicEvent(month:10, day:8, type:'special',   title:'Demolition of Baqi Cemetery',          titleAr:'يوم هدم جنة البقيع'),
  IslamicEvent(month:10, day:25,type:'martyrdom', title:'Martyrdom of Imam Jafar al-Sadiq (AS)', titleAr:'شهادة الإمام جعفر الصادق'),

  // --- Month 11: Dhu al-Qa'dah ---
  IslamicEvent(month:11, day:1, type:'birth',     title:'Birth of Sayyida Fatima Masuma (SA)',  titleAr:'مولد السيدة فاطمة المعصومة'),
  IslamicEvent(month:11, day:11,type:'birth',     title:'Birth of Imam Ali al-Rida (AS)',       titleAr:'مولد الإمام علي الرضا'),
  IslamicEvent(month:11, day:29,type:'martyrdom', title:'Martyrdom of Imam Muhammad al-Jawad (AS)', titleAr:'شهادة الإمام محمد الجواد'),

  // --- Month 12: Dhu al-Hijjah ---
  IslamicEvent(month:12, day:1, type:'special',   title:'Marriage of Imam Ali & Lady Fatima (SA)', titleAr:'زواج الإمام علي والسيدة فاطمة'),
  IslamicEvent(month:12, day:7, type:'martyrdom', title:'Martyrdom of Imam Muhammad al-Baqir (AS)', titleAr:'شهادة الإمام محمد الباقر'),
  IslamicEvent(month:12, day:9, type:'martyrdom', title:'Day of Arafah & Martyrdom of Muslim ibn Aqeel', titleAr:'يوم عرفة وشهادة مسلم بن عقيل'),
  IslamicEvent(month:12, day:10,type:'eid',       title:'Eid al-Adha',                          titleAr:'عيد الأضحى المبارك'),
  IslamicEvent(month:12, day:15,type:'birth',     title:'Birth of Imam Ali al-Hadi (AS)',       titleAr:'مولد الإمام علي الهادي'),
  IslamicEvent(month:12, day:18,type:'eid',       title:'Eid al-Ghadir — Appointment of Imam Ali', titleAr:'عيد الغدير الأغر'),
  IslamicEvent(month:12, day:24,type:'eid',       title:'Eid al-Mubahala',                      titleAr:'عيد المباهلة المبارك'),
];




// const List<IslamicEvent> islamicEvents = [
//   IslamicEvent(month:1, day:1,  type:'special',   title:'Islamic New Year',                    titleAr:'رأس السنة الهجرية'),
//   IslamicEvent(month:1, day:2,  type:'special',   title:'Arrival of Imam Hussain in Karbala',   titleAr:'وصول الإمام الحسين إلى كربلاء'),
//   IslamicEvent(month:1, day:7,  type:'martyrdom', title:'Water Blocked on Imam Hussain\'s Camp',titleAr:'منع الماء عن أهل كربلاء'),
//   IslamicEvent(month:1, day:9,  type:'martyrdom', title:'Tasu\'a — Eve of Ashura',             titleAr:'تاسوعاء'),
//   IslamicEvent(month:1, day:10, type:'martyrdom', title:'Ashura — Martyrdom of Imam Hussain (AS)', titleAr:'عاشوراء — شهادة سيد الشهداء'),
//   IslamicEvent(month:1, day:25, type:'martyrdom', title:'Martyrdom of Imam Ali al-Sajjad (AS)',titleAr:'شهادة الإمام علي زين العابدين'),
//   IslamicEvent(month:2, day:7,  type:'martyrdom', title:'Martyrdom of Imam Hasan al-Mujtaba (AS)',titleAr:'شهادة الإمام الحسن المجتبى'),
//   IslamicEvent(month:2, day:20, type:'martyrdom', title:'Arba\'een — 40th Day of Ashura',      titleAr:'الأربعين'),
//   IslamicEvent(month:2, day:28, type:'martyrdom', title:'Martyrdom of Prophet Muhammad (PBUH) & Imam al-Rida', titleAr:'وفاة النبي ﷺ وشهادة الإمام الرضا'),
//   IslamicEvent(month:2, day:30, type:'martyrdom', title:'Martyrdom of Imam Hasan al-Askari (AS)', titleAr:'شهادة الإمام الحسن العسكري'),
//   IslamicEvent(month:3, day:17, type:'birth',     title:'Birth of Prophet Muhammad (PBUH) & Imam Jafar al-Sadiq (AS)', titleAr:'مولد النبي ﷺ والإمام جعفر الصادق'),
//   IslamicEvent(month:4, day:10, type:'birth',     title:'Birth of Imam Ali al-Hadi (AS)',       titleAr:'مولد الإمام علي الهادي'),
//   IslamicEvent(month:5, day:13, type:'birth',     title:'Birth of Imam Ali ibn Abi Talib (AS)', titleAr:'مولد الإمام علي ابن أبي طالب'),
//   IslamicEvent(month:6, day:3,  type:'martyrdom', title:'Martyrdom of Sayyida Fatima al-Zahra (AS)', titleAr:'شهادة السيدة فاطمة الزهراء'),
//   IslamicEvent(month:6, day:20, type:'birth',     title:'Birth of Sayyida Fatima al-Zahra (AS)',titleAr:'مولد السيدة فاطمة الزهراء'),
//   IslamicEvent(month:7, day:1,  type:'birth',     title:'Birth of Imam Muhammad al-Baqir (AS)', titleAr:'مولد الإمام محمد الباقر'),
//   IslamicEvent(month:7, day:3,  type:'martyrdom', title:'Martyrdom of Imam Ali al-Hadi (AS)',   titleAr:'شهادة الإمام علي الهادي'),
//   IslamicEvent(month:7, day:10, type:'birth',     title:'Birth of Imam Muhammad al-Jawad (AS)', titleAr:'مولد الإمام محمد الجواد'),
//   IslamicEvent(month:7, day:13, type:'birth',     title:'Birth of Imam Ali in the Ka\'bah',     titleAr:'ولادة الإمام علي في الكعبة المشرفة'),
//   IslamicEvent(month:7, day:15, type:'birth',     title:'Birth of Imam Muhammad al-Mahdi (AS)', titleAr:'مولد الإمام المهدي المنتظر (عج)'),
//   IslamicEvent(month:7, day:27, type:'eid',       title:'Mab\'ath — Prophet\'s Mission Day',    titleAr:'مبعث النبي محمد ﷺ'),
//   IslamicEvent(month:8, day:3,  type:'birth',     title:'Birth of Imam Husayn ibn Ali (AS)',    titleAr:'مولد الإمام الحسين ابن علي'),
//   IslamicEvent(month:8, day:4,  type:'birth',     title:'Birth of Hazrat Abbas ibn Ali (AS)',   titleAr:'مولد العباس ابن علي'),
//   IslamicEvent(month:8, day:5,  type:'birth',     title:'Birth of Imam Ali ibn Husayn (AS)',    titleAr:'مولد الإمام علي بن الحسين'),
//   IslamicEvent(month:8, day:11, type:'birth',     title:'Birth of Imam Ali al-Rida (AS)',       titleAr:'مولد الإمام علي الرضا'),
//   IslamicEvent(month:8, day:15, type:'eid',       title:'Mid-Sha\'ban — Birth of Imam Mahdi & Night of Bara\'at', titleAr:'النصف من شعبان — مولد الإمام المهدي وليلة البراءة'),
//   IslamicEvent(month:9, day:1,  type:'fast',      title:'Start of Ramadan — Month of Fasting',  titleAr:'بداية شهر رمضان المبارك'),
//   IslamicEvent(month:9, day:19, type:'martyrdom', title:'Imam Ali (AS) Struck with Sword',      titleAr:'ليلة ضرب الإمام علي'),
//   IslamicEvent(month:9, day:21, type:'martyrdom', title:'Martyrdom of Imam Ali ibn Abi Talib (AS)', titleAr:'شهادة الإمام علي ابن أبي طالب'),
//   IslamicEvent(month:9, day:23, type:'eid',       title:'Laylat al-Qadr — Night of Power',      titleAr:'ليلة القدر المباركة'),
//   IslamicEvent(month:9, day:27, type:'eid',       title:'Laylat al-Qadr (2nd) — Night of Power',titleAr:'ليلة القدر الثانية'),
//   IslamicEvent(month:10, day:1, type:'eid',       title:'Eid al-Fitr',                          titleAr:'عيد الفطر المبارك'),
//   IslamicEvent(month:10, day:25,type:'martyrdom', title:'Martyrdom of Imam Jafar al-Sadiq (AS)',titleAr:'شهادة الإمام جعفر الصادق'),
//   IslamicEvent(month:11, day:11,type:'birth',     title:'Birth of Imam Ali al-Rida (AS)',       titleAr:'مولد الإمام علي الرضا'),
//   IslamicEvent(month:11, day:29,type:'martyrdom', title:'Martyrdom of Imam Muhammad al-Jawad (AS)', titleAr:'شهادة الإمام محمد الجواد'),
//   IslamicEvent(month:12, day:7, type:'martyrdom', title:'Martyrdom of Imam Muhammad al-Baqir (AS)', titleAr:'شهادة الإمام محمد الباقر'),
//   IslamicEvent(month:12, day:9, type:'special',   title:'Day of Arafah',                        titleAr:'يوم عرفة المبارك'),
//   IslamicEvent(month:12, day:10,type:'eid',       title:'Eid al-Adha',                          titleAr:'عيد الأضحى المبارك'),
//   IslamicEvent(month:12, day:15,type:'birth',     title:'Birth of Imam Ali al-Hadi (AS)',       titleAr:'مولد الإمام علي الهادي'),
//   IslamicEvent(month:12, day:18,type:'eid',       title:'Eid al-Ghadir — Appointment of Imam Ali', titleAr:'عيد الغدير الأغر'),
//   IslamicEvent(month:12, day:24,type:'eid',       title:'Eid al-Mubahala',                      titleAr:'عيد المباهلة المبارك'),
// ];
