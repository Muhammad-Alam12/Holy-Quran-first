import os
import re

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()

    # Match numbers followed by .w, .h, .sp, .r (e.g., 16.w, 1.5.sp)
    # \b is used to make sure we don't match something like 16.weight (if that existed)
    new_content = re.sub(r'(\d+(?:\.\d+)?)\.(w|h|sp|r)\b', r'\1', content)
    
    # Remove imports of flutter_screenutil
    new_content = re.sub(r"import 'package:flutter_screenutil/flutter_screenutil\.dart';\s*", "", new_content)

    if new_content != content:
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(new_content)
        print(f"Restored file: {filepath}")

for root, dirs, files in os.walk('lib'):
    for file in files:
        if file.endswith('.dart'):
            process_file(os.path.join(root, file))

print("Done stripping flutter_screenutil extensions.")
