import json,unicodedata,re,difflib
F='/workspace/work/Holy-Quran-first/assets/quran_data/chapters'
A={};Q={};E={}
for s in range(1,115):
    for v in json.load(open(f'{F}/{s}.json',encoding='utf-8'))['verses']: A[(s,v['id'])]=v['text']
    for v in json.load(open(f'quranenc/{s}.json'))['result']: Q[(s,int(v['aya']))]=v['arabic_text']; E[(s,int(v['aya']))]=v['translation']
print(len(A),len(Q))
exact=sum(A[k]==Q.get(k) for k in A); print('exact vs QuranEnc KFGQPC:',exact)
nfc=sum(unicodedata.normalize('NFC',A[k])==unicodedata.normalize('NFC',Q[k]) for k in A); print('NFC-equal:',nfc)
diff=[k for k in A if unicodedata.normalize('NFC',A[k])!=unicodedata.normalize('NFC',Q[k])]
print('diffs',len(diff))
for k in diff[:15]:
    a,q=A[k],Q[k]
    sm=difflib.SequenceMatcher(None,a,q)
    ops=[(t,' '.join(f'{ord(c):04X}' for c in a[i1:i2]),' '.join(f'{ord(c):04X}' for c in q[j1:j2])) for t,i1,i2,j1,j2 in sm.get_opcodes() if t!='equal']
    print(k,ops[:6])
fe=json.load(open(f'{F}/en/1.json'))
MAP={0x0657:0x064B,0x065E:0x064C,0x0656:0x064D,0x00A0:0x20}
def norm(t):
    t=unicodedata.normalize('NFC',t).translate(MAP).replace('\u0640','')
    t=re.sub(r'\s+',' ',t).strip(); return t
d2=[k for k in A if norm(A[k])!=norm(Q[k])]
print('residual after encoding-equivalence normalisation:',len(d2))
import collections; C=collections.Counter()
for k in d2:
    sm=difflib.SequenceMatcher(None,norm(A[k]),norm(Q[k]),autojunk=False)
    for t,i1,i2,j1,j2 in sm.get_opcodes():
        if t!='equal': C[(t,' '.join(f'{ord(c):04X}' for c in norm(A[k])[i1:i2]),' '.join(f'{ord(c):04X}' for c in norm(Q[k])[j1:j2]))]+=1
for x,n in C.most_common(40): print(n,x)
json.dump([list(k) for k in d2],open('residual.json','w'))
def norm2(t):
    t=norm(t)
    out=[];cur=''
    for ch in t:
        if unicodedata.category(ch)=='Mn' and cur: cur+=ch
        else:
            if cur: out.append(cur[0]+''.join(sorted(cur[1:])))
            cur=ch
    if cur: out.append(cur[0]+''.join(sorted(cur[1:])))
    t=''.join(out)
    t=re.sub(r' ?([\u06D6-\u06DC\u06E9\u06DE]) ?',r' \1 ',t); t=re.sub(r'\s+',' ',t).strip()
    return t
d3=[k for k in A if norm2(A[k])!=norm2(Q[k])]
print('residual after mark-order + stop-sign spacing normalisation:',len(d3))
for k in d3:
    sm=difflib.SequenceMatcher(None,norm2(A[k]),norm2(Q[k]),autojunk=False)
    a,q=norm2(A[k]),norm2(Q[k])
    print(k,[(t,a[max(0,i1-6):i2+6],q[max(0,j1-6):j2+6],' '.join(f'{ord(c):04X}' for c in a[i1:i2]),' '.join(f'{ord(c):04X}' for c in q[j1:j2])) for t,i1,i2,j1,j2 in sm.get_opcodes() if t!='equal'])
