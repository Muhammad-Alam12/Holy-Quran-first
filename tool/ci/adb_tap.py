#!/usr/bin/env python3
"""CI only: tap the first on-screen element whose text or content-desc
matches a regex (Flutter exposes its semantics to uiautomator).
Usage: adb_tap.py REGEX [--dump-only]. Exit 1 when nothing matches."""
import html, re, subprocess, sys

def dump():
    subprocess.run(["adb", "shell", "uiautomator", "dump", "/sdcard/ui.xml"],
                   capture_output=True, timeout=60)
    return subprocess.run(["adb", "shell", "cat", "/sdcard/ui.xml"],
                          capture_output=True, text=True, timeout=60).stdout

xml = dump()
if len(sys.argv) > 2 and sys.argv[2] == "--dump-only":
    print(xml)
    sys.exit(0)
pat = re.compile(sys.argv[1], re.I)
for node in re.finditer(r"<node [^>]*>", xml):
    n = node.group(0)
    text = (re.search(r' text="([^"]*)"', n) or [None, ""])[1]
    desc = (re.search(r' content-desc="([^"]*)"', n) or [None, ""])[1]
    # uiautomator escapes '&', quotes and newlines (&amp; &#10;): match the
    # real text, so "Lives & ziyarat" and multi-line labels are found.
    label = html.unescape(f"{text} {desc}").strip()
    if label and pat.search(label):
        b = re.search(r'bounds="\[(\d+),(\d+)\]\[(\d+),(\d+)\]"', n)
        if not b:
            continue
        x1, y1, x2, y2 = map(int, b.groups())
        x, y = (x1 + x2) // 2, (y1 + y2) // 2
        print(f"tap '{label[:60]}' at {x},{y}")
        subprocess.run(["adb", "shell", "input", "tap", str(x), str(y)])
        sys.exit(0)
print(f"no element matching /{sys.argv[1]}/ on screen")
labels = [html.unescape(l) for l in re.findall(r'(?:text|content-desc)="([^"]+)"', xml)]
print("visible labels:", [l[:40] for l in labels][:40])
sys.exit(1)
