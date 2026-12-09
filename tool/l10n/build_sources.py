import os
HERE=os.path.dirname(os.path.abspath(__file__))
REPO=os.path.abspath(os.path.join(HERE,'..','..'))
import json,re
d=json.load(open(os.path.join(HERE,'extracted.json')))
english={'language.en':'English','language.ur':'Urdu','compass.N':'N','compass.E':'E','compass.S':'S','compass.W':'W','list.comma':',','daypart.morning':'AM','daypart.noon':'PM','daypart.afternoon':'PM','daypart.evening':'PM','daypart.night':'PM'}
extra=['Dua','Tasbih','Qibla','Calendar','Settings','Quran','More','Search','Prayer Times',"A'maal by month",'14 Masumeen','Library','Bookmarks','AI guide','My alarms','Saved','Shia Quran and Dua App','Birth','Today','Recommended','Language','Nights','Special','Eid','Martyrdom','The Two Weighty Things: the Book of Allah and the Ahl al-Bayt (peace be upon them)','Al-Thaqalayn']
ui={}
for k in set(d['ur_ui'])|set(d['tr_keys'])|set(extra):
    ui[k]=english.get(k,k)
for k,v in english.items(): ui[k]=v
ev=json.load(open(os.path.join(REPO,'assets/data/shia_events.json')))
content={}
for e in ev:
    for k in ['title_en','explanation','disputed']:
        if e.get(k): content[e[k]]=e[k]
for v in ['Prophet Muhammad (s)','Lady Fatima al-Zahra (a)','Imam Ali (a)','Imam Hasan (a)','Imam Husayn (a)','Imam Zayn al-Abidin (a)','Imam Muhammad al-Baqir (a)',"Imam Ja'far al-Sadiq (a)",'Imam Musa al-Kazim (a)','Imam Ali al-Rida (a)','Imam Muhammad al-Jawad (a)','Imam Ali al-Hadi (a)','Imam Hasan al-Askari (a)','Imam al-Mahdi (aj)']:
    content[v]=v
json.dump({'ui':ui,'content':content},open(os.path.join(HERE,'sources.json'),'w'),ensure_ascii=False,indent=0)
src=sorted(set(ui.values())|set(content.values()))
src=[s for s in src if re.search('[A-Za-z]',s)]
json.dump(src,open(os.path.join(HERE,'to_translate.json'),'w'),ensure_ascii=False)
print(len(ui),len(content),len(src),sum(map(len,src)))
