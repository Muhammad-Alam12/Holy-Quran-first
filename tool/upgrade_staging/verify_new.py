import json,gzip
exec(open('audit2.py').read().split("print(len(A),len(Q))")[0])
N=json.loads(gzip.open('/workspace/work/Holy-Quran-first/assets/quran_data/text/quran_kfgqpc_hafs.json.gz').read())['surahs']
src=open('audit2.py').read()
exec(src[src.find('MAP='):src.find('d2=')]); exec(src[src.find('def norm2'):src.find('d3=')])
B={(s+1,i+1):t for s,a in enumerate(N) for i,t in enumerate(a)}
changed=[k for k in A if A[k]!=B[k]]; print('changed verses',changed)
res=[k for k in B if norm2(B[k])!=norm2(Q[k])]; print('residual vs QuranEnc',res)
