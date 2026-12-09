import os
HERE=os.path.dirname(os.path.abspath(__file__))
REPO=os.path.abspath(os.path.join(HERE,'..','..'))
import json, re, os, sys, time, urllib.request, urllib.parse
D=HERE
CACHE=D+'/mt_cache.json'
cache=json.load(open(CACHE)) if os.path.exists(CACHE) else {}
proxy=urllib.request.ProxyHandler()  # honours HTTPS_PROXY if set
opener=urllib.request.build_opener(proxy)
PH=re.compile(r'@[A-Za-z_]+')
# Proper names / transliterated Islamic terms kept as written (MT mangles them).
GLOSS=["Nahj al-Balagha","Mafatih al-Jinan","Sahifa Sajjadiya","Ahlul Bayt Treasures","ThaqalaynData","Ask Noor","Tanzil.net","Umm al-Qura","al-Kafi","Al-Kafi","Masumeen","A'maal","a'maal","a'mal","A'mal","Groq","AdMob","Firebase","duas.pro","wikishia"]
GRX=re.compile('|'.join(re.escape(g) for g in sorted(GLOSS,key=len,reverse=True)))
def protect(s):
    toks=PH.findall(s)+GRX.findall(s); out=s
    for t in PH.findall(s): pass
    out=s; toks=[]
    def rep(m):
        toks.append(m.group(0)); return '{%d}'%(len(toks)-1)
    out=re.sub(PH.pattern+'|'+GRX.pattern,rep,s)
    return out,toks
def restore(s,toks):
    for i,t in enumerate(toks):
        # tolerate spaces inserted inside braces
        s=re.sub(r'\{\s*%d\s*\}'%i,lambda m:t,s,count=1)
    return s
def call(lang, texts):
    body=urllib.parse.urlencode([('q',t) for t in texts]).encode()
    url='https://clients5.google.com/translate_a/t?client=dict-chrome-ex&sl=en&tl='+lang
    for attempt in range(5):
        try:
            r=opener.open(urllib.request.Request(url,data=body,headers={'Content-Type':'application/x-www-form-urlencoded'}),timeout=40)
            res=json.loads(r.read().decode())
            out=[]
            for x in res:
                out.append(x if isinstance(x,str) else x[0])
            if len(out)==len(texts): return out
        except Exception as e:
            print('err',lang,e,file=sys.stderr); time.sleep(3*(attempt+1))
    return None
def translate(lang, strings):
    todo=[s for s in strings if f'{lang}\x00{s}' not in cache]
    batch=[];size=0
    def flush():
        nonlocal batch,size
        if not batch: return
        prot=[protect(s) for s in batch]
        res=call(lang,[p[0] for p in prot])
        if res:
            for s,(p,toks),r in zip(batch,prot,res):
                rr=restore(r,toks)
                ok=all(t in rr for t in toks)
                cache[f'{lang}\x00{s}']=rr if ok else None
        batch=[];size=0
        json.dump(cache,open(CACHE,'w'),ensure_ascii=False)
        time.sleep(0.3)
    for s in todo:
        if size+len(s)>3500: flush()
        batch.append(s); size+=len(s)
    flush()
    return {s:cache.get(f'{lang}\x00{s}') for s in strings}
if __name__=='__main__':
    lang=sys.argv[1]; src=json.load(open(sys.argv[2]))
    r=translate(lang,src)
    print(lang,'done',sum(1 for v in r.values() if v),'/',len(r))
