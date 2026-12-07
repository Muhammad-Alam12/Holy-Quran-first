# TRANSLATIONS — Quran translations and dua texts

## Quran translations (all from Tanzil.net)
Every file in `assets/quran_data/translations/` is a verbatim, gzip-compressed copy of Tanzil's plain-text download (`https://tanzil.net/trans/?transID=<id>&type=txt-2`) including Tanzil's own header. Nothing was machine-translated, edited or guessed. Each has 6236 aligned non-empty lines (unit-tested).

| Language | Tanzil id | Translator |
|---|---|---|
| Urdu | ur.maududi (default) | Abul A'ala Maududi |
| Urdu | ur.najafi | Muhammad Hussain Najafi (Shia) |
| English | en.sahih (default) | Saheeh International |
| English | en.qarai | Ali Quli Qarai (Shia) |
| Persian | fa.makarem | Naser Makarem Shirazi (Shia) |
| Hindi | hi.hindi | Suhel Farooq Khan & Saifur Rahman Nadwi |
| Bengali | bn.bengali | Muhiuddin Khan |
| Indonesian | id.indonesian | Indonesian Ministry of Religious Affairs |
| Turkish | tr.diyanet | Diyanet İşleri |
| French | fr.hamidullah | Muhammad Hamidullah |
| Spanish | es.garcia | Muhammad Isa García |
| Malayalam | ml.abdulhameed | Cheriyamundam Abdul Hameed & Kunhi Mohammed Parappoor |
| Russian / Swedish / Chinese | ru.kuliev / sv.bernstrom / zh.jian | kept so v1.0.x users of those languages keep a translation |

Attribution: the reader shows the translator and a link to the Tanzil source page; Tanzil's page is https://tanzil.net/trans/ .

## ⚠️ Licence warning — owner decision needed before publishing
Tanzil's translation terms allow **non-commercial use only** with attribution and a link back, and some translations carry their own copyright. FIRST shows **AdMob ads**, which can make it commercial use. Before publishing v1.1.0 to Google Play the owner should either (a) get permission from Tanzil / the rights holders, (b) remove ads, or (c) replace translations with ones whose licence permits ad-supported apps. This was not resolved in the branch.

## Dua & Ziyarat library (from SECOND)
- 418 texts transferred read-only from SECOND (`assets/duas`, v1.4.1, commit 1a532ad). SECOND's own source list: Ahlul Bayt Treasures (MIT), duas.pro, duas.org, Mafatih al-Jinan Urdu (Najafi et al., via mafatih.duas.co), fzic.org.
- Urdu lines kept by source: mafatih.duas.co 13,883; fzic.org 599; Quran 27.
- **Mafatih Urdu (mafatih.duas.co) has no stated licence** — owner should confirm permission before publishing.
- **AI-authored Urdu excluded:** 1,460 Urdu lines in 179 texts that SECOND marked as written by "hark" (not from a published translation) were removed; those lines show English instead.
- FIRST's own original dua/ziyarat files were not changed.
