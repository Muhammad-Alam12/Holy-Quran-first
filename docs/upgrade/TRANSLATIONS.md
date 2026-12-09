# TRANSLATIONS — Quran text, Quran translations and dua texts (v1.2.0)

## Arabic Quran text
FIRST's audited **KFGQPC Uthmani Hafs** text (King Fahd Glorious Qur'an Printing
Complex), 114 surahs / 6236 ayahs, with the 3 audited corrections (2:72, 37:164,
41:47) — see QURAN_AUDIT.md. It replaces Tawalla's own Arabic text in the Tawalla
reader. Attribution to the KFGQPC is shown on the sources/legal page.
Integrity is guarded by `test/quran_text_integrity_test.dart` (25/25 passed in the earlier run).

## Quran translations — 15, all from Tanzil.net
Each file in `assets/quran_data/translations/` is a verbatim gzip copy of Tanzil's
text download (`https://tanzil.net/trans/?transID=<id>&type=txt-2`) with Tanzil's
own header; nothing is machine-translated or edited. Catalogue:
`lib/core/constants/quran_translations.dart`. The reader shows the translator and
a link to the Tanzil source page (https://tanzil.net/trans/).

| Language | Tanzil id | Translator |
|---|---|---|
| Urdu | ur.maududi (default) | Abul A'ala Maududi |
| Urdu | ur.najafi | Muhammad Hussain Najafi |
| English | en.sahih (default) | Saheeh International |
| English | en.qarai | Ali Quli Qarai |
| Persian | fa.makarem | Naser Makarem Shirazi |
| Hindi | hi.hindi | Suhel Farooq Khan & Saifur Rahman Nadwi |
| Bengali | bn.bengali | Muhiuddin Khan |
| Indonesian | id.indonesian | Indonesian Ministry of Religious Affairs |
| Turkish | tr.diyanet | Diyanet İşleri |
| French | fr.hamidullah | Muhammad Hamidullah |
| Spanish | es.garcia | Muhammad Isa García |
| Malayalam | ml.abdulhameed | Cheriyamundam Abdul Hameed & Kunhi Mohammed Parappoor |
| Russian / Swedish / Chinese | ru.kuliev / sv.bernstrom / zh.jian | kept so v1.0.x users of those languages keep a translation |

A saved v1.0.x language code or v1.1.0 Tanzil id is carried over by `lib/first/migration_v1x.dart`.

## ⚠️ Licence — owner decision needed before publishing
Tanzil's translation terms allow **non-commercial use only**, with attribution and a
link back; some translations carry their own copyright. The app still shows
**AdMob ads** (FIRST's ad setup is kept), which can make it commercial use. Before
publishing, either get permission from Tanzil / the rights holders, remove ads, or
replace the translations with ones licensed for ad-supported apps. Not resolved in this branch.

## Duas, ziyarat and A'maal (Tawalla's data)
- The dua library is Tawalla's (`assets/duas`). Sources per text are shown in the reader: Ahlul Bayt Treasures (MIT), duas.org, duas.pro, Mafatih al-Jinan Urdu (tr. Riaz Hussain Najafi et al., via mafatih.duas.co), fzic.org, Quran verses from Tanzil (Maududi).
- **179 texts contain Urdu lines marked `"us": "hark"`**: lines that no published Urdu translation covered and that were **written for Tawalla** — they are not a published translation. Unlike v1.1.0 (which removed them), v1.2.0 **ships them labelled**: the details card says "Lines with no published Urdu: translated for this app in the style of the Mafatih Urdu", and the privacy/sources page says some Urdu dua translations were generated for this app and should be checked against published sources.
- duas.pro Urdu is shown as unattributed / not reviewed.
- **Mafatih Urdu (mafatih.duas.co) has no stated licence** — owner should confirm permission.
- A'maal by month: Mafatih al-Jinan Arabic and the Najafi Urdu translation; the English summaries were written for the app.
