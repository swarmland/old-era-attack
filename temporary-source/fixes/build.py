from pathlib import Path
def edit(name,a,b):
 p=Path(name+'.gd')
 s=p.read_text()
 assert a in s,a
 p.write_text(s.replace(a,b))
edit('production',' var town=sim.crowns[t].town\n var error=', ' if item.source==BUILDING: return sim.RTS.build(sim,king,[],index,p)\n var town=sim.crowns[t].town\n var error=')
edit('production','   BUILDING: error=placement_error(sim,t,index,p)\n','')
p=Path('production.gd')
s=p.read_text()
a=s.index(' if item.source!=BUILDING:')
b=s.index(' if use_idle:',a)
s=s[:a]+''.join(x[1:] for x in s[a:b].splitlines(True)[1:])+s[b:]
p.write_text(s)
edit('match','  if index>=Production.ARMORY and humans.has(id): return RTS.build(self,a,[],index,p)\n','')
edit('stronghold','if b.t==t and b.k=="villager" and b.cargo==0:', 'if b.t==t and b.k=="villager" and b.cargo==0 and not b.has("directive"):')
edit('rts','static func build(sim,king,units,index,p):','''static func available_builder(sim,t,p):
 var worker=null
 var best=INF
 for b in sim.u.values():
  if not controls(b,t) or b.k!="villager" or b.has("directive"): continue
  var cost=b.p.distance_to(p)+(500. if b.manual or sim.Pop.farming(sim,b) else 0.)
  if cost<best:
   worker=b
   best=cost
 return worker

static func build(sim,king,units,index,p):''')
edit('rts','''  var best=INF
  for b in sim.u.values():
   if not controls(b,t) or b.k!="villager" or b.has("directive"): continue
   var cost=b.p.distance_to(p)+(500. if b.manual or sim.Pop.farming(sim,b) else 0.)
   if cost<best:
    workers=[b]
    best=cost''','''  var worker=available_builder(sim,t,p)
  if worker: workers.append(worker)''')
edit('rts',' site.hp=0\n var building=sim.spawn(site.blueprint,b.t,site.p)',''' # Damage is proportional because the completed structure has a different cap.
 var remaining=site.hp/site.cap
 site.hp=0
 var building=sim.spawn(site.blueprint,b.t,site.p)
 building.hp=building.cap*remaining''')
edit('bots','# Computer rulers use the same prices, placement checks and prerequisites as players.', '''# Recover interrupted work before spending on a new building. A foundation
# reserves its blueprint but never satisfies training requirements.
static func resume_projects(sim,king):
 var pending={}
 var staffed={}
 var projects=[]
 for b in sim.u.values():
  if b.t!=king.t or b.hp<=0: continue
  if b.k=="foundation":
   projects.append(b)
   pending[b.blueprint]=true
  elif b.k=="villager" and b.get("directive",{}).get("verb",-1)==sim.RTS.BUILD:
   staffed[b.directive.target]=true
 for site in projects:
  if staffed.has(site.id): continue
  var worker=sim.RTS.available_builder(sim,king.t,site.p)
  if not worker: break
  sim.RTS.assign(sim,king,worker,sim.RTS.BUILD,site.p,site.id)
 return pending

# Computer rulers use the same prices, placement checks and prerequisites as players.''')
edit('bots',' if not sim.has(t,"armory"):\n  Production.order', ''' var pending=resume_projects(sim,king)
 if not sim.has(t,"armory"):
  if not pending.has("armory"): Production.order''')
edit('bots','elif not sim.has(t,"academy") and Production.affordable','elif not sim.has(t,"academy") and not pending.has("academy") and Production.affordable')
edit('bots','elif not sim.has(t,"stable") and race==Roster.Race.HUMAN and Production.affordable','elif not sim.has(t,"stable") and not pending.has("stable") and race==Roster.Race.HUMAN and Production.affordable')
edit('population','  if b.t==t and b.hp>0 and b.k=="farm": farms+=1','  if b.t==t and b.hp>0 and (b.k=="farm" or b.get("blueprint","")=="farm"): farms+=1')
edit('test_production',' check(m.serial==serial+1 and m.u[serial].k==KINDS[index] and m.banks[t]==[0,0,0,55],name+" exact price")',''' var created=m.u[serial]
 if index>=Production.ARMORY: check(created.k=="foundation" and created.progress==0.,name+" requires labor")
 check(m.serial==serial+1 and created.get("blueprint",created.k)==KINDS[index] and m.banks[t]==[0,0,0,55],name+" exact price")''')
edit('test','func _init():','''func complete(m,action,p):
 var serial=m.serial
 if not m.command(3,action,p): return false
 for tick in 600:
  m.navigation.begin_turn()
  for b in m.u.values():
   if b.k=="villager" and b.has("directive"): m.tick_unit(b,.05)
  if m.u[serial].hp<=0: return true
 return false

func _init():''')
edit('test',' m.command(3,26,city)',' check(complete(m,26,city),"Armory construction finishes")')
edit('test',' m.command(3,27,m.Fort.point(0,86,14))',' check(complete(m,27,m.Fort.point(0,86,14)),"Stable construction finishes")')
edit('test',' m.command(3,28,m.Fort.point(0,86,-14))',' check(complete(m,28,m.Fort.point(0,86,-14)),"University construction finishes")')
edit('test_population',' m.command(3,26,m.Fort.point(0,82,-18))',' m.spawn("armory",0,m.Fort.point(0,82,-18))')
edit('test_population',' for i in 9: m.Pop.govern(m,0)',''' for i in 9:
  if not m.Pop.govern(m,0): break
  var field=m.u[m.serial-1]
  for step in 600:
   m.navigation.begin_turn()
   for worker in [m.u[10],m.u[13]]:
    if worker.has("directive"): m.tick_unit(worker,.05)
   if field.hp<=0: break''')
edit('test_king',' check(m.has(0,"armory") and m.banks[0][1]==35 and m.banks[0][0]<140,"Bot pays construction and training")',''' var project=m.u.values().filter(func(b):return b.k=="foundation")[0]
 check(not m.has(0,"armory") and project.blueprint=="armory" and m.banks[0][1]==35 and m.banks[0][0]<140,"Bot pays for a staffed site and training")
 var builder=m.u.values().filter(func(b):return b.has("directive"))[0]
 builder.hp=0
 m.govern(0)
 check(m.banks[0][1]==35,"Bot replaces a fallen builder without paying twice")
 for i in 600:
  m.navigation.begin_turn()
  for b in m.u.values():
   if b.hp>0 and b.has("directive"): m.tick_unit(b,.05)
  if m.has(0,"armory"): break
 check(m.has(0,"armory") and project.hp==0,"Replacement villager completes bot armory")''')
edit('test_rts',' var progress=project.progress',''' m.hurt(m.u[m.Roster.king(1-t)],project,100)
 var remaining=project.hp/project.cap
 check(remaining>0. and remaining<1.,"Foundation can be damaged")
 var progress=project.progress''')
edit('test_rts',' if hall.k!="settlement": return',' if hall.k!="settlement": return\n check(is_equal_approx(hall.hp/hall.cap,remaining),"Construction preserves damage through pause and completion")')
