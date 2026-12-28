from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("commands",("PRONE=112,","PRONE=112, SQUAD=113,"),("if action==MOVE: return not Roster.mouse_look(role)","if action==MOVE: return Roster.click_hero(role)"),("if action>=SHIPBUILDING and action<=BOARD: return true","if action==SQUAD or (action>=SHIPBUILDING and action<=BOARD): return true"))
change("replication",("VERSION=22","VERSION=23"))
change("match",("const Tonics=",'''const RTS=preload("res://rts.gd")
const Tonics='''),('"king":[3600,4,','"king":[3600,0,'),('"academy","farm"]','"academy","farm","settlement","foundation"]'),(' "farm":[300',' "settlement":[720,0,0,0,1,3.],"foundation":[210,0,0,0,1,2.5],\n "farm":[300'),
(' Kingdoms.set_order(crowns[t],index,p,defend)',''' Kingdoms.set_order(crowns[t],index,p,defend)
 for b in u.values():
  if b.t==t and b.k in Production.TROOPS and index in [0,Kingdoms.group(b.k)]: b.erase("directive")'''),
('if a.p==p or speed<=0:', 'if a.k=="king" or a.p==p or speed<=0:'),('if a.k=="king" or a.has("royal"):', 'if a.has("royal"):'),
('func direct_step(a,p,dt,speed):','func direct_step(a,p,dt,speed):\n if a.k=="king": return false'),
('func separate_hero(a):','func separate_hero(a):\n if a.k=="king": return'),
('func move_order(a,p):','func move_order(a,p):\n if a.k=="king": return'),('a.goal=Fort.constrain(self,a,p) if a.k=="king" else p','a.goal=p'),
('   move_order(a,a.home)\n',''),
('  if index>=0: return Production.order(self,a,index,p)','''  if index>=Production.ARMORY and humans.has(id): return RTS.build(self,a,[],index,p)
  if index>=0: return Production.order(self,a,index,p)'''),
('  Vale.work(self,a,dt,speed)','  Vale.work(self,a,dt,speed)'),
(' if a.k=="villager":\n  Vale.work',' if a.has("directive"): return RTS.step(self,a,dt,speed,stats)\n if a.k=="villager":\n  Vale.work'),
('   worker.job=site.id','   worker.erase("directive")\n   worker.job=site.id'),('  nearest.job=site.id','  nearest.erase("directive")\n  nearest.job=site.id'),('   Vale.auto_assign(self,worker)','   worker.erase("directive")\n   Vale.auto_assign(self,worker)'))
change("stronghold",('return q.clamp(point(a.t,81.,-7.)-Vector2(2.,0.),point(a.t,81.,7.)+Vector2(2.,0.))','return a.p'))
change("bots",('  a.goal=a.home','''  for worker in sim.u.values():
   if worker.t==a.t and worker.k=="villager" and worker.get("directive",{}).get("verb",-1)!=sim.RTS.BUILD: worker.erase("directive")
  a.goal=a.home'''))
change("production",(' if p.distance_to(sim.Fort.point(t,sim.Fort.KEEP))>27: return "Build within 27 m of your keep"',''' if p.distance_to(sim.Fort.point(t,sim.Fort.KEEP))>27:
  for town in sim.u.values():
   if town.k=="settlement" and town.t==t and town.hp>0 and town.p.distance_to(p)<=27.:
    return "" if sim.open_space(p,radius(sim,index)) else "Choose open ground"
  return "Build near a keep or settlement"'''),
('  if not worker: worker=b','  if b.has("directive"): continue\n  if not worker: worker=b'),
('func order(sim,king,index:int,p:Vector2) -> bool:', 'func order(sim,king,index:int,p:Vector2,origin=null,chosen=null) -> bool:'),
('    replaced_unit=conversion_worker(sim,king)','    replaced_unit=chosen if chosen else conversion_worker(sim,king)'),
('  sim.muster_index[t]=(sim.muster_index[t]+1)%MUSTER_OFFSETS.size()\n  p=sim.Fort.point(t,sim.Fort.MUSTER,offset)','''  p=sim.Fort.point(t,sim.Fort.MUSTER,offset)
  if origin and origin.k!="palace":
   var found=false
   for i in 16:
    p=origin.p+Vector2.from_angle((i+offset)*PI/8.)*(origin.r+1.6)
    if sim.open_space(p,radius(sim,index)) and sim.clamp_map(p)==p:
     found=true
     break
   if not found:
    sim.note(king,"Clear the muster area")
    return false
  sim.muster_index[t]=(sim.muster_index[t]+1)%MUSTER_OFFSETS.size()'''),
(' sim.spawn(item.kind,t,p)',''' var recruit=sim.spawn(item.kind,t,p)
 if origin and origin.has("rally_point"):
  sim.RTS.assign(sim,king,recruit,sim.RTS.MARCH,origin.rally_point,-1)'''))
change("world",('  var model_key=b.k+str(variant)','''  var model_key=b.k+str(variant)
  if b.k=="settlement": model_key="palace"+str(b.t+2*sim.crowns[b.t].race)
  if b.k=="foundation": model_key="armory"+str(b.t+2*sim.crowns[b.t].race)'''),('   if b.has("gate"): node.scale','''   if b.k=="settlement": node.scale*=.69
   if b.k=="foundation": node.scale*=Vector3(.85,.24,.85)
   if b.has("gate"): node.scale'''))
