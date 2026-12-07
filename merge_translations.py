import json
import os

def merge_translations():
    # Paths
    quran_en_path = '../quran-json-main 2/dist/quran_en.json'
    chapters_dir = 'assets/quran_data/chapters'

    print(f"Loading translations from {quran_en_path}...")
    with open(quran_en_path, 'r', encoding='utf-8') as f:
        quran_en = json.load(f)

    # Create map of surah_id -> list of verses (with translations)
    # quran_en is a list of Surahs
    translation_map = {}
    for surah in quran_en:
        surah_id = surah['id']
        translation_map[surah_id] = {v['id']: v['translation'] for v in surah['verses']}

    print("Merging translations into chapter files...")
    files = os.listdir(chapters_dir)
    count = 0
    for filename in files:
        if filename.endswith('.json'):
            file_path = os.path.join(chapters_dir, filename)
            
            # Read chapter file
            with open(file_path, 'r', encoding='utf-8') as f:
                chapter_data = json.load(f)
            
            print(f"Processing {filename}: Type={type(chapter_data)}")
            if isinstance(chapter_data, list):
                 print(f"Warning: {filename} contains a list, expected a dict. Skipping or handling differs.")
                 continue

            surah_id = chapter_data['id']
            
            if surah_id in translation_map:
                surah_translations = translation_map[surah_id]
                
                # Update verses
                for verse in chapter_data['verses']:
                    verse_id = verse['id']
                    if verse_id in surah_translations:
                        verse['translation'] = surah_translations[verse_id]
                
                # Save back
                with open(file_path, 'w', encoding='utf-8') as f:
                    json.dump(chapter_data, f, ensure_ascii=False, indent=None) # Minified to save space? Or indent=2 for readability? using None for size.
                
                count += 1

    print(f"Successfully merged translations into {count} chapter files.")

if __name__ == "__main__":
    merge_translations()
