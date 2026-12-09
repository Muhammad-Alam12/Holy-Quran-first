import json,unicodedata,collections
F='/workspace/work/Holy-Quran-first/assets/quran_data/chapters'
T={}
for l in open('tanzil/quran-uthmani.txt',encoding='utf-8'):
    p=l.rstrip('\n').split('|',2)
    if len(p)==3 and p[0].isdigit(): T[(int(p[0]),int(p[1]))]=p[2]
idx=json.load(open('/workspace/work/Holy-Quran-first/assets/quran_data/surahs_index.json'))
A={};dirs=['']+['en','ur','bn','es','fr','id','tr','ru','sv','zh']
incons=0
for s in range(1,115):
    base=json.load(open(f'{F}/{s}.json',encoding='utf-8'))
    for v in base['verses']: A[(s,v['id'])]=v['text']
    for d in dirs[1:]:
        j=json.load(open(f'{F}/{d}/{s}.json',encoding='utf-8'))
        for v in j['verses']:
            if v['text']!=A[(s,v['id'])]: incons+=1
print('verses',len(A),'tanzil',len(T),'cross-lang arabic mismatches',incons)
print('index count',len(idx), 'sum ayahs', sum(x['total_verses'] for x in idx))
fc=collections.Counter(); tc=collections.Counter()
for k in A: fc.update(A[k])
for k in T: tc.update(T[k])
allc=sorted(set(fc)|set(tc))
for c in allc:
    if not c.isspace() and (fc[c]!=tc[c]):
        print(f'U+{ord(c):04X} {unicodedata.name(c,"?"):45} first={fc[c]:7} tanzil={tc[c]:7}')
