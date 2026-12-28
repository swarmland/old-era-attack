from summary import *
import csv
rows=trace()
out=Path('../../recordings/vale-5048')
tasks=['Advance','Shrine','Escort','Rule city','Defend castle','Rally','Clear camp','Storm gate','Dragon raid']
sides=['Tide','Ember']
roles=['Warrior','Shooter','Wizard','King']
with (out/'timeline.csv').open('w') as f:
 w=csv.writer(f)
 w.writerow(['seconds','team','role','x','z','hp','task','deaths','kills','level','attack_timer_starts','primary_ammo','casting_action','keep_hp','gate_hp','population','idle_residents_last_2s_sample','gold','wood','stone','water','food','age_index','shipbuilding_last_2s_sample','shrine','dragon','winner'])
 audits=[json.loads(l) for l in open('audit.jsonl')]
 assert all(a['s']==2*j for j,a in enumerate(audits))
 for t,r in enumerate(rows):
  for i,h in enumerate(r['heroes']):
   u=i//4
   a=audits[t//2]['teams'][u]
   c=r['cities'][u]
   w.writerow([t,sides[u],roles[i%4],round(h[0],5),round(h[1],5),round(h[2],2),tasks[h[3]],*h[4:7],r['attacks'][i],h[8][0] if i%4==1 else '',h[11] if h[11]>=0 else '',round(c[6],2),round(c[7],2),c[1],a['idle'],*c[0],c[8],c[2],a['boats'],*[sides[r[k]] if r[k]>=0 else '' for k in ['shrine','dragon','winner']]])
print('rows',len(rows)*8)
for t in [44,92,120,240,900,1800,2200,2400,2624]:
 print(t,rows[t]['heroes'][2][3],round(math.dist(rows[t]['heroes'][5][:2],rows[t]['heroes'][6][:2]),2))
