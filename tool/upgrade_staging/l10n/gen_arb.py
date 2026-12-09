import json,importlib.util,re,sys
def load(l):
    sp=importlib.util.spec_from_file_location(l,f'{l}.py'); m=importlib.util.module_from_spec(sp); sp.loader.exec_module(m); return m.S
en=load('en'); langs=['en','ur','ar','fa','hi','bn','id','tr','fr','ml']
ph=re.compile(r'\{(\w+)(?:,|\})')
report={}
for l in langs:
    S=load(l); out={'@@locale':l}
    missing=[k for k in en if k not in S]; extra=[k for k in S if k not in en]
    for k in en:
        if k in S: out[k]=S[k]
        if l=='en':
            ps=sorted(set(ph.findall(en[k])) - {'plural','other'})
            meta={}
            if ps: meta['placeholders']={p:({'type':'int'} if p in('count','year','number','minutes') else {'type':'String'}) for p in ps}
            if meta: out['@'+k]=meta
        else:
            if k in S and set(ph.findall(S[k]))!=set(ph.findall(en[k])): print('PLACEHOLDER MISMATCH',l,k)
    report[l]={'keys':len(en),'translated':len(en)-len(missing),'missing':missing,'extra':extra}
    json.dump(out,open(f'arb/app_{l}.arb','w'),ensure_ascii=False,indent=1)
json.dump(report,open('l10n_coverage.json','w'),indent=1)
for l in langs: print(l,report[l]['translated'],'/',report[l]['keys'],report[l]['missing'][:5],report[l]['extra'][:5])
