# Builds FIRST's new Quran assets. Arabic text = FIRST's own KFGQPC text (unchanged except 3 audited fixes).
import json,gzip,os,shutil,unicodedata
FIRST='/workspace/work/Holy-Quran-first'
CH=f'{FIRST}/assets/quran_data/chapters'
OUT=f'{FIRST}/assets/quran_data'
Q={}
for s in range(1,115):
    for v in json.load(open(f'quranenc/{s}.json'))['result']: Q[(s,int(v['aya']))]=v['arabic_text']
FIX={(2,72):None,(37,164):None,(41,47):None}
arabic=[];translit=[]
fixlog=[]
for s in range(1,115):
    j=json.load(open(f'{CH}/{s}.json',encoding='utf-8'))
    a=[];t=[]
    for v in j['verses']:
        txt=v['text']
        if (s,v['id'])==(2,72):
            new=txt.replace('\u2009',''); assert new!=txt; fixlog.append(((s,v['id']),txt,new)); txt=new
        if (s,v['id']) in [(37,164),(41,47)]:
            P='\u0645\u064E\u0627\u0645\u0650\u0646\u0651\u064E\u0627'
            def sp(w):
                k=w.find(P)
                return w if k<0 or len(w)-k>len(P)+1 else w[:k+3]+' '+w[k+3:]
            new=' '.join(sp(w) for w in txt.split(' ')); assert new!=txt and new.count(' ')==txt.count(' ')+1; fixlog.append(((s,v['id']),txt,new)); txt=new
        a.append(txt); t.append(v.get('transliteration',''))
    arabic.append(a); translit.append(t)
assert sum(len(x) for x in arabic)==6236
def wgz(path,obj):
    data=json.dumps(obj,ensure_ascii=False,separators=(',',':')).encode()
    with gzip.GzipFile(path,'wb',compresslevel=9,mtime=0) as f: f.write(data)
os.makedirs(f'{OUT}/text',exist_ok=True); os.makedirs(f'{OUT}/translations',exist_ok=True)
wgz(f'{OUT}/text/quran_kfgqpc_hafs.json.gz',{'source':"King Fahd Glorious Qur'an Printing Complex (KFGQPC) Hafs Uthmanic text as shipped in v1.0.4; audited against QuranEnc (KFGQPC) and Tanzil Uthmani 1.1",'surahs':arabic})
wgz(f'{OUT}/text/transliteration.json.gz',{'source':'Transliteration as shipped in v1.0.4 (unchanged)','surahs':translit})
IDS=['ur.maududi','ur.najafi','en.sahih','en.qarai','fa.makarem','hi.hindi','bn.bengali','id.indonesian','tr.diyanet','fr.hamidullah','es.garcia','ml.abdulhameed','ru.kuliev','sv.bernstrom','zh.jian']
for i in IDS:
    raw=open(f'tanzil/{i}.txt','rb').read()
    # verify completeness
    lines=[l for l in raw.decode().split('\n') if l and not l.startswith('#')]
    assert len(lines)==6236,(i,len(lines))
    with gzip.GzipFile(f'{OUT}/translations/{i}.txt.gz','wb',compresslevel=9,mtime=0) as f: f.write(raw)  # verbatim, incl. Tanzil header
json.dump([[list(k),o,n] for k,o,n in fixlog],open('fixlog.json','w'),ensure_ascii=False,indent=1)
print('ok',fixlog and len(fixlog))
