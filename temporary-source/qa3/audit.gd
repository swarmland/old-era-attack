extends SceneTree
const M=preload("res://match.gd")
var seen={}
var m
var tracks={}
func flag(kind,b,detail=""):
 var label=kind+" "+b.k+" "+str(b.t)
 if seen.has(label): return
 seen[label]=true
 print("FIND ",int(m.clock)," ",kind," ",b.id," ",b.k," ",b.t," ",b.p," ",detail)
func inspect():
 for t in 2:
  var king=m.u[t*4+3]
  if m.Pop.census(m,t)>90 or m.banks[t].min()<0 or m.crowns[t].town.food<0: flag("resources",king)
  if king.p!=king.home: flag("king moved",king,king.home)
 for s in m.strikes:
  if not m.u.has(s.source): flag("lost source",m.u[0],s)
 for b in m.u.values():
  if not b.p.is_finite() or not is_finite(b.hp) or b.hp>b.cap+.01 or b.hp<0: flag("health/position",b,[b.hp,b.cap])
  if b.id<8:
   if b.hp>0 and (b.respawn>0 or b.has("carrier")): flag("dead alive",b)
   if b.mana<-.001 or b.gold<0: flag("negative",b)
   if b.has("ranks") and (b.ranks.reduce(func(a,c):return a+c,0)+b.points>b.level): flag("points",b)
  if b.hp<=0: continue
  if b.k=="foundation" and m.clock-tracks.get(b.id,[m.clock])[0]>120: flag("stalled foundation",b,b.blueprint)
  if b.k not in ["villager","soldier","archer","scout","warrior","wizard","shooter","cavalry","siege","foundation"]: continue
  if not m.Vale.Isles.walkable(b.p): flag("off land",b)
  if not tracks.has(b.id) or tracks[b.id][1].distance_to(b.p)>.5 or b.hit>0 or b.wait>0: tracks[b.id]=[m.clock,b.p]
  elif m.clock-tracks[b.id][0]>60 and b.p.distance_to(b.goal)>4.: flag("stuck",b,[b.goal,b.job,b.get("directive"),m.navigation.routes.get(b.id)])
func _initialize():
 for draft in 6:
  m=M.new()
  tracks.clear()
  seen.clear()
  m.Bots.draft(m,draft)
  for step in 90000:
   m.tick(.05)
   if step%20==0: inspect()
   m.effects.clear()
   if step%12000==0: print("At ",draft," ",int(m.clock)," ",m.u.size()," ",m.Pop.census(m,0)," ",m.Pop.census(m,1))
   if m.winner>=0: break
  print("Result ",draft," ",m.winner," ",m.clock," ",seen.size())
 quit()
