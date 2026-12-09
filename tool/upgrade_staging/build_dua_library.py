import json,gzip,glob,collections
S='/workspace/work/holy-quran/assets/duas'; O='/workspace/work/Holy-Quran-first/assets/dua_library'
idx=json.load(open(f'{S}/index.json'))
items=[];texts={};dropped=collections.Counter();kept=collections.Counter()
for it in idx['items']:
    d=json.load(open(f'{S}/texts/{it["id"]}.json'))
    rows=[]
    for r in d['rows']:
        u=r.get('u','') or ''; us=r.get('us')
        if us=='hark' and u:
            dropped[it['id']]+=1; u=''; us=None   # AI-authored Urdu in reference app: not transferred
        if u: kept[us]+=1
        row={k:v for k,v in (('n',r.get('n')),('a',r.get('a','')),('t',r.get('t','')),('e',r.get('e','')),('u',u),('us',us),('h',r.get('h')),('i',r.get('i'))) if v}
        rows.append(row)
    texts[str(it['id'])]=rows
    src_ur=[s for s in it.get('src_ur',[]) if s!='hark']
    items.append({k:v for k,v in {'id':it['id'],'name':it['name'],'name_ur':it.get('name_ur'),'name_ar':it.get('name_ar'),'category':it['category'],'lines':it['lines'],'src_ref':it.get('src_ref'),'src_ur':src_ur,'src_ur_page':it.get('src_ur_page'),'urdu_lines_removed':dropped.get(it['id'],0)}.items() if v not in (None,[],0)})
def w(p,o):
    with gzip.GzipFile(p,'wb',9,mtime=0) as f: f.write(json.dumps(o,ensure_ascii=False,separators=(',',':')).encode())
src=dict(idx['source']); src['note']='Transferred read-only from the Tawalla reference app (assets/duas, v1.4.1, commit 1a532ad). Urdu lines that the reference app marked as authored by "hark" (not from a published translation) were removed and fall back to English.'
w(f'{O}/index.json.gz',{'source':src,'items':items})
w(f'{O}/texts.json.gz',texts)
print(len(items),'items; urdu lines removed',sum(dropped.values()),'in',len(dropped),'texts; kept urdu by source',dict(kept))
json.dump({'removed_per_text':dropped,'kept':kept},open('dua_library_urdu_audit.json','w'),indent=1)
