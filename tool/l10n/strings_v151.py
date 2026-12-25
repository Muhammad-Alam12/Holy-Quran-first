# v1.5.1 interface strings (automatic Hijri adjustment, calendar / tasbih /
# qibla redesign) in the 10 non-English UI languages.
# MACHINE-DRAFTED; not yet reviewed by native speakers.
# Generates lib/core/i18n/strings_v151.dart.
#
# The compass.* keys also replace earlier machine drafts of N / E / S / W
# that were not compass words (e.g. Spanish "mi", Arabic "دبليو"); the
# Qibla screen now shows them next to the bearing.
import re

K = [
    "Automatic (by region)",
    "Region not detected: calculated date",
    "@region · @days",
    "@n day",
    "@n days",
    "Automatic",
    "Manual",
    "Previous month",
    "Next month",
    "Calibration",
    "Turn sound off",
    "Turn sound on",
    "My tasbeehs",
    "Mihrab",
    "Sri Lanka",
    "Nepal",
    "compass.N",
    "compass.NE",
    "compass.E",
    "compass.SE",
    "compass.S",
    "compass.SW",
    "compass.W",
    "compass.NW",
]

T = {}
T['ur'] = [
    "خودکار (علاقے کے مطابق)",
    "علاقہ معلوم نہیں ہوا: حسابی تاریخ",
    "@region · @days",
    "@n دن",
    "@n دن",
    "خودکار",
    "دستی",
    "پچھلا مہینہ",
    "اگلا مہینہ",
    "کیلیبریشن",
    "آواز بند کریں",
    "آواز چالو کریں",
    "میری تسبیحات",
    "محراب",
    "سری لنکا",
    "نیپال",
    "شمال", "شمال مشرق", "مشرق", "جنوب مشرق", "جنوب", "جنوب مغرب", "مغرب", "شمال مغرب",
]
T['ar'] = [
    "تلقائي (حسب المنطقة)",
    "لم تُحدَّد المنطقة: التاريخ المحسوب",
    "@region · @days",
    "@n يوم",
    "@n أيام",
    "تلقائي",
    "يدوي",
    "الشهر السابق",
    "الشهر التالي",
    "المعايرة",
    "إيقاف الصوت",
    "تشغيل الصوت",
    "تسبيحاتي",
    "المحراب",
    "سريلانكا",
    "نيبال",
    "شمال", "شمال شرق", "شرق", "جنوب شرق", "جنوب", "جنوب غرب", "غرب", "شمال غرب",
]
T['fa'] = [
    "خودکار (بر اساس منطقه)",
    "منطقه شناسایی نشد: تاریخ محاسبه‌شده",
    "@region · @days",
    "@n روز",
    "@n روز",
    "خودکار",
    "دستی",
    "ماه قبل",
    "ماه بعد",
    "کالیبره کردن",
    "خاموش کردن صدا",
    "روشن کردن صدا",
    "تسبیحات من",
    "محراب",
    "سریلانکا",
    "نپال",
    "شمال", "شمال شرقی", "شرق", "جنوب شرقی", "جنوب", "جنوب غربی", "غرب", "شمال غربی",
]
T['hi'] = [
    "स्वचालित (क्षेत्र के अनुसार)",
    "क्षेत्र का पता नहीं चला: गणना की गई तिथि",
    "@region · @days",
    "@n दिन",
    "@n दिन",
    "स्वचालित",
    "मैनुअल",
    "पिछला महीना",
    "अगला महीना",
    "कैलिब्रेशन",
    "आवाज़ बंद करें",
    "आवाज़ चालू करें",
    "मेरी तस्बीहें",
    "मेहराब",
    "श्रीलंका",
    "नेपाल",
    "उत्तर", "उत्तर-पूर्व", "पूर्व", "दक्षिण-पूर्व", "दक्षिण", "दक्षिण-पश्चिम", "पश्चिम", "उत्तर-पश्चिम",
]
T['bn'] = [
    "স্বয়ংক্রিয় (অঞ্চল অনুযায়ী)",
    "অঞ্চল শনাক্ত হয়নি: গণনাকৃত তারিখ",
    "@region · @days",
    "@n দিন",
    "@n দিন",
    "স্বয়ংক্রিয়",
    "ম্যানুয়াল",
    "আগের মাস",
    "পরের মাস",
    "ক্যালিব্রেশন",
    "শব্দ বন্ধ করুন",
    "শব্দ চালু করুন",
    "আমার তাসবিহ",
    "মিহরাব",
    "শ্রীলঙ্কা",
    "নেপাল",
    "উত্তর", "উত্তর-পূর্ব", "পূর্ব", "দক্ষিণ-পূর্ব", "দক্ষিণ", "দক্ষিণ-পশ্চিম", "পশ্চিম", "উত্তর-পশ্চিম",
]
T['id'] = [
    "Otomatis (menurut wilayah)",
    "Wilayah tidak terdeteksi: tanggal hitungan",
    "@region · @days",
    "@n hari",
    "@n hari",
    "Otomatis",
    "Manual",
    "Bulan sebelumnya",
    "Bulan berikutnya",
    "Kalibrasi",
    "Matikan suara",
    "Nyalakan suara",
    "Tasbih saya",
    "Mihrab",
    "Sri Lanka",
    "Nepal",
    "U", "TL", "T", "TG", "S", "BD", "B", "BL",
]
T['tr'] = [
    "Otomatik (bölgeye göre)",
    "Bölge algılanamadı: hesaplanan tarih",
    "@region · @days",
    "@n gün",
    "@n gün",
    "Otomatik",
    "Elle",
    "Önceki ay",
    "Sonraki ay",
    "Kalibrasyon",
    "Sesi kapat",
    "Sesi aç",
    "Tesbihlerim",
    "Mihrap",
    "Sri Lanka",
    "Nepal",
    "K", "KD", "D", "GD", "G", "GB", "B", "KB",
]
T['fr'] = [
    "Automatique (selon la région)",
    "Région non détectée : date calculée",
    "@region · @days",
    "@n jour",
    "@n jours",
    "Automatique",
    "Manuel",
    "Mois précédent",
    "Mois suivant",
    "Étalonnage",
    "Couper le son",
    "Activer le son",
    "Mes tasbihs",
    "Mihrab",
    "Sri Lanka",
    "Népal",
    "N", "NE", "E", "SE", "S", "SO", "O", "NO",
]
T['es'] = [
    "Automático (según la región)",
    "Región no detectada: fecha calculada",
    "@region · @days",
    "@n día",
    "@n días",
    "Automático",
    "Manual",
    "Mes anterior",
    "Mes siguiente",
    "Calibración",
    "Desactivar sonido",
    "Activar sonido",
    "Mis tasbih",
    "Mihrab",
    "Sri Lanka",
    "Nepal",
    "N", "NE", "E", "SE", "S", "SO", "O", "NO",
]
T['ml'] = [
    "സ്വയമേവ (പ്രദേശം അനുസരിച്ച്)",
    "പ്രദേശം കണ്ടെത്തിയില്ല: കണക്കാക്കിയ തീയതി",
    "@region · @days",
    "@n ദിവസം",
    "@n ദിവസം",
    "സ്വയമേവ",
    "മാനുവൽ",
    "മുൻ മാസം",
    "അടുത്ത മാസം",
    "കാലിബ്രേഷൻ",
    "ശബ്ദം ഓഫാക്കുക",
    "ശബ്ദം ഓണാക്കുക",
    "എന്റെ തസ്ബീഹുകൾ",
    "മിഹ്റാബ്",
    "ശ്രീലങ്ക",
    "നേപ്പാൾ",
    "വടക്ക്", "വടക്കുകിഴക്ക്", "കിഴക്ക്", "തെക്കുകിഴക്ക്", "തെക്ക്", "തെക്കുപടിഞ്ഞാറ്", "പടിഞ്ഞാറ്", "വടക്കുപടിഞ്ഞാറ്",
]

out = [
    "// v1.5.1: interface strings added with the automatic Hijri adjustment",
    "// and the calendar / tasbih / qibla redesign.",
    "//",
    "// MACHINE-DRAFTED for every language below (the keys are the English).",
    "// Not yet reviewed by native speakers; please review before publishing.",
    "// Generated by tool/l10n/strings_v151.py. Merged into AppTranslations.",
    "",
    "const Map<String, Map<String, String>> stringsV151 = {",
]


def q(s):
    return "'" + s.replace("\\", "\\\\").replace("'", "\\'").replace("$", "\\$") + "'"


for lang, vals in T.items():
    assert len(vals) == len(K), (lang, len(vals), len(K))
    for k, v in zip(K, vals):
        assert v.strip(), (lang, k)
        for ph in re.findall(r'@\w+', k):
            assert ph in v, (lang, k, v)
    out.append(f"  '{lang}': {{")
    for k, v in zip(K, vals):
        out.append(f"    {q(k)}: {q(v)},")
    out.append("  },")
out.append("};")
open('lib/core/i18n/strings_v151.dart', 'w').write("\n".join(out) + "\n")
print("ok", len(K))
