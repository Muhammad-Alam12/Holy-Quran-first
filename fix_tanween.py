import os
import json
import glob

replacements = {
    '\u065E': '\u064C', # Fatha with Two Dots -> Dammatan
    '\u0657': '\u064B', # Inverted Damma -> Fathatan
    '\u0656': '\u064D', # Subscript Alef -> Kasratan
}

def process_file(file_path):
    with open(file_path, 'r', encoding='utf-8') as f:
        content = f.read()

    changed = False
    for old_char, new_char in replacements.items():
        if old_char in content:
            changed = True
            content = content.replace(old_char, new_char)
            
    if changed:
        with open(file_path, 'w', encoding='utf-8') as f:
            f.write(content)
        return True
    return False

def main():
    root_dir = 'assets/quran_data/chapters'
    count = 0
    for root, dirs, files in os.walk(root_dir):
        for file in files:
            if file.endswith('.json'):
                path = os.path.join(root, file)
                if process_file(path):
                    count += 1
    print(f"Fixed tanween symbols in {count} JSON files.")

if __name__ == "__main__":
    main()
