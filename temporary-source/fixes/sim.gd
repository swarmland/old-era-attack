extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 m.Bots.draft(m,0)
 var attacks=[0,0,0,0,0,0,0,0]
 var reloads=[0,0]
 var last=[0.,0.]
 var max_idle=0
 var idle=0
 for i in 6000:
  var prev=m.u[2].p
  var waits=[]
  for id in 8: waits.append(m.u[id].wait)
  m.tick(.05)
  m.effects.clear()
  if prev==m.u[2].p and m.Vale.Isles.bridge(prev): idle+=1
  else: idle=0
  max_idle=maxi(idle,max_idle)
  for id in 8:
   if m.u[id].wait>waits[id]: attacks[id]+=1
  for t in 2:
   var a=m.u[1+t*4]
   if a.loading>last[t]: reloads[t]+=1
   last[t]=a.loading
  if i%600==599: print(roundi(m.clock)," mage ",m.u[2].p," attacks ",attacks," reloads ",reloads," bridge idle ",max_idle*.05)
 quit()
