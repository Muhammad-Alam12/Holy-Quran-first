import os
HERE=os.path.dirname(os.path.abspath(__file__))
REPO=os.path.abspath(os.path.join(HERE,'..','..'))
import re, os, json, glob
ROOT=os.path.join(REPO,'lib')
def dart_unescape(s):
    return s.replace("\\'", "'").replace('\\"','"').replace('\\n','\n').replace('\\$','$').replace('\\\\','\\')
# literal (possibly adjacent concatenated) followed by .tr / .trParams
lit = r"(?:'(?:[^'\\\n]|\\.)*'|\"(?:[^\"\\\n]|\\.)*\")"
pat = re.compile(r"((?:%s\s*)+)\s*\.tr(?:Params)?\b" % lit)
keys=set()
for f in glob.glob(ROOT+'/**/*.dart', recursive=True):
    if '/i18n/' in f: continue
    src=open(f).read()
    for m in pat.finditer(src):
        parts=re.findall(lit, m.group(1))
        # only the last run of adjacent literals belongs to the key: ensure contiguous
        k=''.join(dart_unescape(p[1:-1]) for p in parts)
        if '$' in k and '\\$' not in m.group(1):
            continue  # interpolated - skip
        keys.add(k)
# urdu maps
def parse_map(path):
    src=open(path).read()
    out={}
    # entries: 'key': 'value', possibly with adjacent literals and line breaks
    entry=re.compile(r"((?:%s\s*)+):\s*((?:%s\s*)+)," % (lit,lit))
    for m in entry.finditer(src):
        k=''.join(dart_unescape(p[1:-1]) for p in re.findall(lit,m.group(1)))
        v=''.join(dart_unescape(p[1:-1]) for p in re.findall(lit,m.group(2)))
        out[k]=v
    return out
ur_ui={}
for n in ['urdu_strings.dart','urdu_legal.dart','urdu_v130.dart','urdu_v131.dart','urdu_v140.dart']:
    ur_ui.update(parse_map(ROOT+'/core/i18n/'+n))
ur_content=parse_map(ROOT+'/core/i18n/urdu_content.dart')
json.dump({'tr_keys':sorted(keys),'ur_ui':ur_ui,'ur_content':ur_content},open(os.path.join(HERE,'extracted.json'),'w'),ensure_ascii=False,indent=0)
print('tr literal keys',len(keys),'ur_ui',len(ur_ui),'ur_content',len(ur_content))
missing=[k for k in keys if k not in ur_ui and k not in ur_content]
print('tr keys without urdu',len(missing))
for k in missing[:80]: print(repr(k))
