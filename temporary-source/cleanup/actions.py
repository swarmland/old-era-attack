for p in ['game.gd','match.gd','hud.gd','tutorial.gd']:
 s=open(p).read().replace('\n','\nconst Cmd=preload("res://commands.gd")\n',1)
 if p=='game.gd':
  a=s.index(' if i==10 or (me%4')
  s=s[:a]+' if Cmd.shows_target(i,me%4==3):'+s[s.index('\n',a):]
  for x,y in [('issue(10','issue(Cmd.MOVE'),('issue(11)','issue(Cmd.RECALL)'),('issue(13,','issue(Cmd.AUTO_GATHER,'),('issue(2)','issue(Cmd.THIRD)'),('issue(12 if','issue(Cmd.GATHER_ONE if'),('issue((34 if e.shift_pressed else 30)+army)','issue(Cmd.march(army,e.shift_pressed))'),('issue(sim.Pop.BUILD if placement==20+sim.Pop.FIELD else placement,','issue(placement,'),('placement=20+sim.Pop.FIELD','placement=Cmd.FARM'),('issue(20+j if me%4==3 else 5+j)','issue(Cmd.production(j) if me%4==3 else Cmd.POWER+j)'),('issue(sim.Bots.RALLY','issue(Cmd.RALLY'),('issue(sim.Bots.CALL','issue(Cmd.BACKUP'),('issue(sim.Fort.REINFORCE','issue(Cmd.REINFORCE')]:s=s.replace(x,y)
 if p=='hud.gd':
  for x,y in [('20+sim.Pop.FIELD','Cmd.FARM'),('20+game.sim.Pop.FIELD','Cmd.FARM'),('game.placement-20','Cmd.production_index(game.placement)'),('game.issue(5+i)','game.issue(Cmd.POWER+i)'),('game.issue(20+j)','game.issue(Cmd.production(j))'),('game.placement=20+j','game.placement=Cmd.production(j)'),('game.placement==20+j','game.placement==Cmd.production(j)'),('game.issue(game.sim.Fort.REINFORCE','game.issue(Cmd.REINFORCE')]:s=s.replace(x,y)
 if p=='tutorial.gd':
  s=s.replace('i==13','i==Cmd.AUTO_GATHER').replace('i in range(30,34)','i>=Cmd.ADVANCE and i<Cmd.DEFEND')
 if p=='match.gd':
  i=s.index('func command(')
  j=s.index('func blocked(',i)
  old=s[i:j]
  def cut(a,b):
   part=old[old.index(a):old.index(b,old.index(a))]
   return '\n'.join(l[1:] for l in part.splitlines())+'\n'
  start='''# All input paths, including remote players and bots, use the same dispatch.
func command(id:int,action:int,p:Vector2):
 if id<0 or id>=8 or not p.is_finite() or winner>=0: return
 var a=u[id]
 if a.hp<=0: return
 p=clamp_map(p)
 match action:
  Cmd.RALLY: return Bots.rally(self,a,p)
  Cmd.BACKUP: return Bots.assist(self,a)
  Cmd.RECALL: return recall(a)
  Cmd.MOVE: return move_order(a,p)
 if a.role==3:
  if action==Cmd.AUTO_GATHER: return auto_gather(a)
  if action==Cmd.REINFORCE: return Fort.reinforce(self,a.t)
  var index=Cmd.production_index(action)
  if index>=0: return order(a,index,p)
  if Cmd.is_march(action):
   var defend=action>=Cmd.DEFEND
   var group=action-(Cmd.DEFEND if defend else Cmd.ADVANCE)
   return cast(a,Cmd.SECONDARY,p,group,defend)
  if action==Cmd.GATHER_ONE: return cast(a,Cmd.PRIMARY,p,0,false,true)
 elif action>=Cmd.POWER and action<=Cmd.FORTITUDE:
  return purchase(a,action)
 if action>=Cmd.PRIMARY and action<=Cmd.ULTIMATE: return cast(a,action,p)

func auto_gather(a):
'''+cut('  if a.blind>0',' if i==Pop.BUILD')+'''
func recall(a):
'''+cut('  if a.recall>0',' if i==10:')+'''
func move_order(a,p):
'''+cut('  interrupt(a)\n  a.goal=Fort',' if i>=20')+'''
func purchase(a,i):
'''
  buy=old[old.index(' if i in [5,6,7]'):old.index(' var group_index=0')]
  for x,y in [('i in [5,6,7] and a.role!=3','i in [Cmd.POWER,Cmd.VITALITY,Cmd.BLAST]'),('a.gold<60','a.gold<Cmd.ITEM_COST'),('a.items.size()>=4','a.items.size()>=Cmd.ITEM_LIMIT'),('a.gold-=60','a.gold-=Cmd.ITEM_COST'),('["Power","Vitality","Blast"][i-5]','Cmd.ITEMS[i-Cmd.POWER]'),('i==5','i==Cmd.POWER'),('i==6','i==Cmd.VITALITY'),('i==8 and a.role==1','i==Cmd.PRISM and a.role==1'),('[8,9]','[Cmd.STRENGTH,Cmd.FORTITUDE]'),('i==8','i==Cmd.STRENGTH')]:buy=buy.replace(x,y)
  s=s[:i]+start+buy+'\nfunc cast(a,i,p,group_index=0,defend=false,single=false):\n'+old[old.index(' if i<0 or i>3'):]+s[j:]
  s=s.replace('[[6,5,7,6],[5,8,6,5],[5,6,7,5]][a.role]','Cmd.BOT_BUILDS[a.role]').replace('item==8 else 60','item==Cmd.PRISM else Cmd.ITEM_COST').replace('a.items.size()<4','a.items.size()<Cmd.ITEM_LIMIT').replace('command(a.id,8 if a.level%2==0 else 9','command(a.id,Cmd.STRENGTH if a.level%2==0 else Cmd.FORTITUDE').replace('command(a.id,11,a.home)','command(a.id,Cmd.RECALL,a.home)')
 open(p,'w').write(s)
for p,changes in [('population.gd',[('BUILD=39','BUILD=Cmd.FARM'),('FIELD=10','FIELD=Cmd.FARM_INDEX')]),('stronghold.gd',[('REINFORCE=38','REINFORCE=Cmd.REINFORCE')]),('bots.gd',[('CALL=14','CALL=Cmd.BACKUP'),('RALLY=15','RALLY=Cmd.RALLY')])]:
 s=open(p).read().replace('\n','\nconst Cmd=preload("res://commands.gd")\n',1)
 for x,y in changes:s=s.replace(x,y)
 open(p,'w').write(s)
p='test_map.gd'
s=open(p).read().replace('g.placement==20+g.sim.Pop.FIELD','g.placement==g.sim.Pop.BUILD')
open(p,'w').write(s)
