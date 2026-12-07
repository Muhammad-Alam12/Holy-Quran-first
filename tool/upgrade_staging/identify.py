import json,glob,os,difflib,re
F='/workspace/work/Holy-Quran-first/assets/quran_data/chapters'
def load_t(id):
    d={}
    for l in open(f'/workspace/work/data/tanzil/{id}.txt',encoding='utf-8'):
        p=l.rstrip('\n').split('|',2)
        if len(p)==3 and p[0].isdigit(): d[(int(p[0]),int(p[1]))]=p[2]
    return d
def load_f(lang):
    d={}
    for s in range(1,115):
        p=f'{F}/{lang}/{s}.json' if lang else f'{F}/{s}.json'
        j=json.load(open(p,encoding='utf-8'))
        for v in j['verses']: d[(s,v['id'])]=v.get('translation','')
    return d
cands={l:[os.path.basename(x)[:-4] for x in glob.glob(f'/workspace/work/data/tanzil/{l}.*.txt')] for l in ['en','ur','bn','es','fr','id','tr']}
sample=[(1,1),(2,2),(2,255),(18,10),(36,1),(55,13),(112,1),(114,6),(3,7),(24,35)]
for lang in ['en','ur','bn','es','fr','id','tr','']:
    f=load_f(lang)
    print('==',lang or 'root', len(f))
    for c in cands[lang or 'en']:
        t=load_t(c)
        exact=sum(1 for k in f if f[k].strip()==t.get(k,'').strip())
        r=sum(difflib.SequenceMatcher(None,f[k],t.get(k,'')).ratio() for k in sample)/len(sample)
        print(f'  {c:16} exact={exact}/{len(f)} sim={r:.2f}')
