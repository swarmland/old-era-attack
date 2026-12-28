extends SceneTree
const Match=preload("res://match.gd")
const P=preload("res://production.gd")
const PAIRS=preload("res://balance.gd").PAIRS
func _initialize():
 run.call_deferred()
func run():
 var pair=int(OS.get_cmdline_user_args()[0])
 var swap=int(OS.get_cmdline_user_args()[1])
 var m=Match.new()
 for t in 2:
  var roles=PAIRS[pair][t^swap]
  for role in 3: m.u[4*t+role].lineage=int(roles[role])
  m.claim_crown(t,int(roles[3]))
 var records={}
 var errors=[{},{}]
 for step in 90000:
  m.tick(.05)
  m.effects.clear()
  if m.winner>=0: break
  if step%20!=0: continue
  var now=step/20
  if now<2200: continue
  for b in m.u.values():
   if b.k!="siege": continue
   var d=roundi(b.p.distance_to(m.Fort.point(1-b.t,m.Fort.KEEP)))
   if not records.has(b.id): records[b.id]={team=b.t,born=now,first=d,best=d}
   var r=records[b.id]
   r.last=now
   r.best=mini(r.best,d)
   r.end=d
   r.hp=roundi(b.hp)
   r.point=Vector2i(b.p)
  for t in 2:
   var fort=m.crowns[t].fort
   if not fort.ready: continue
   if now%16==15:
    var e=P.prerequisite_error(m,t,P.SIEGE)
    errors[t][e]=errors[t].get(e,0)+1
   if now%120==0:
    print(now," t",t," ",m.Pop.census(m,t),"/",m.Pop.capacity(m,t)," bank ",m.banks[t]," fleet ",m.expeditions[t]," guard ",m.crowns[t].guard)
 print("SUMMARY ",m.clock," ",m.winner," ",errors)
 for id in records: print(id," ",records[id])
 quit()
