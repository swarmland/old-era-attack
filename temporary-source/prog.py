from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('commands',('MEND=60,','MEND=60,\n TRAIN_SKILL=61, RELIC=65, FORGE=71,'),(' if role==Roster.KING:\n  if action>=SHIPBUILDING',' if action>=TRAIN_SKILL and action<FORGE+ITEM_LIMIT: return Roster.click_hero(role)\n if role==Roster.KING:\n  if action>=SHIPBUILDING'))
change('replication',('VERSION=20','VERSION=21'))
p=Path('match.gd')
s=p.read_text()
s=s[:s.index(' a.gold+=gold\n',s.index('func reward'))]+''' return Progress.award(self,a,gold,xp)

'''+s[s.index('func helped'):]
p.write_text(s)
change('match',('const MAX_LEVEL=10','const Progress=preload("res://progression.gd")\nconst MAX_LEVEL=Progress.MAX_LEVEL'),('  reward(a,gold,50 if hero else (10 if temporary else 20))','''  var xp=reward(a,gold,Progress.kill_xp(a,b))
  Progress.receipt(self,a,b,gold,xp)'''),('   reward(u[id],20,25)','''   var xp=reward(u[id],20,Progress.kill_xp(u[id],b)/2)
   Progress.receipt(self,u[id],b,20,xp,true)'''),(' if t in [0,1] and k in Production.TROOPS',' if serial<Roster.SIZE and Roster.click_hero(a.role): a.merge({ranks=[0,0,0,0],forged=0})\n if t in [0,1] and k in Production.TROOPS'),(' if action>=Cmd.POWER and action<=Cmd.FORTITUDE:\n  purchase(a,action)',''' if action>=Cmd.TRAIN_SKILL and not Cmd.allowed(a.role,action): return
 if action>=Cmd.TRAIN_SKILL and action<Cmd.RELIC: return Progress.train(self,a,action-Cmd.TRAIN_SKILL)
 if action>=Cmd.FORGE: return Progress.improve(self,a,action-Cmd.FORGE)
 if action>=Cmd.RELIC or (action>=Cmd.POWER and action<=Cmd.FORTITUDE):
  if action>=Cmd.RELIC: Progress.acquire(self,a,action-Cmd.RELIC)
  else: purchase(a,action)'''),(' if a.points>0: command(a.id,Cmd.STRENGTH if a.level%2==0 else Cmd.FORTITUDE,a.p)',' if Roster.click_hero(a.role): Progress.bot(self,a)'),(' d*=Tonics.damage(self,a,b)',' d*=Tonics.damage(self,a,b)\n if b.id<Roster.SIZE and "Bastion" in b.items: d*=.92'),(' return .06 if a.p.distance_to(a.home)<9 else .018',' return (.06 if a.p.distance_to(a.home)<9 else .018)+(.01 if "Bloom" in a.items else 0.)'),(' if speed>0: speed*=Vale.speed(a.p)',''' if hero and Roster.click_hero(a.role):
  speed*=1.12 if "Striders" in a.items else 1.
  if clock>=a.get("recover_at",0.) and not a.has("return_until"): speed*=1.4
 if speed>0: speed*=Vale.speed(a.p)'''),(' hurt(a,enemy,stats[3]*',' var previous_hp=enemy.hp\n hurt(a,enemy,stats[3]*'),(' a.wait=stats[4]\n if a.k=="warrior":',''' a.wait=stats[4]
 if hero and "Quicksilver" in a.items: a.wait/=1.18
 if hero and "Fang" in a.items and a.hp>0 and not solid(enemy):
  a.hp=minf(a.cap,a.hp+maxf(0.,previous_hp-enemy.hp)*.1)
 if a.k=="warrior":'''))
for name in ['warrior','wizard','arcana','forest']:
 p=Path(name+'.gd')
 s=p.read_text().replace('extends RefCounted\n','extends RefCounted\nconst Progress=preload("res://progression.gd")\n',1)
 s=s.replace('return CRY_CD[rank(a)] if i==0 and front(a) else TIMES[a.lineage][i]', 'return Progress.cooldown(a,i,CRY_CD[rank(a)] if i==0 and front(a) else TIMES[a.lineage][i])')
 for i in ['spell.slot','s.slot','0']:
  for table in ['TIMES[a.lineage]','TIMES']:
   s=s.replace(f'a.cd[{i}]={table}[{i}]',f'a.cd[{i}]=Progress.cooldown(a,{i},{table}[{i}])')
 p.write_text(s)
