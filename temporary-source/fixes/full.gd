extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 m.Bots.draft(m,0)
 var reloads=[0,0]
 var last=[0.,0.]
 var max_idle=0
 var idle=0
 var raids=[false,false]
 var archers=[false,false]
 var fleets=[false,false]
 var closest=100.
 var stacked=0
 for i in 90000:
  var prev=m.u[2].p
  m.tick(.05)
  m.effects.clear()
  if prev==m.u[2].p and m.Vale.Isles.bridge(prev) and m.u[2].hp>0: idle+=1
  else: idle=0
  max_idle=maxi(idle,max_idle)
  if m.u[4].hp>0 and m.u[5].hp>0:
   var gap=m.u[4].p.distance_to(m.u[5].p)
   closest=minf(closest,gap)
   if gap<.6: stacked+=1
  for t in 2:
   var a=m.u[1+t*4]
   if a.loading>last[t]: reloads[t]+=1
   last[t]=a.loading
   if m.Dragon.awake(m) and a.p.distance_to(m.Dragon.DEN)<m.Dragon.RADIUS: raids[t]=true
   if i%20==0:
    if m.has(t,"archer"): archers[t]=true
    if m.has(t,"transport"): fleets[t]=true
  if i%2400==2399 or m.winner>=0:
   print(roundi(m.clock)," winner ",m.winner," reloads ",reloads," bridge idle ",max_idle*.05," gap ",closest," stacked ",stacked," archers ",archers," raid ",raids," navy ",fleets," ",m.expeditions)
  if m.winner>=0: break
 quit()
