import json
import os

source_file = '../quran-json-main 2/dist/quran.json'
output_file = 'assets/quran_data/surahs_index.json'

try:
    with open(source_file, 'r', encoding='utf-8') as f:
        data = json.load(f)

    # Extract metadata only
    index_data = []
    for surah in data:
        index_data.append({
            'id': surah['id'],
            'name': surah['name'],
            'transliteration': surah['transliteration'],
            'type': surah['type'],
            'total_verses': surah['total_verses']
        })

    with open(output_file, 'w', encoding='utf-8') as f:
        json.dump(index_data, f, ensure_ascii=False)

    print(f"Successfully generated {output_file} with {len(index_data)} entries.")

except Exception as e:
    print(f"Error: {e}")
