extends "res://benchmark.gd"
const Before=preload("res://.tmp/opt/original.gd")
func run():
 for mode in ["opening","army","muster","battle"]:
  var cases=[Before.new(),Match.new()]
  var times=[[],[]]
  for m in cases:
   if mode=="army": populate(m)
   if mode=="muster": muster(m)
   if mode=="battle": battle(m,260)
  for i in 300:
   for j in 2:
    var id=(i+j)%2
    var m=cases[id]
    var time=Time.get_ticks_usec()
    m.tick(.05)
    times[id].append(Time.get_ticks_usec()-time)
   if cases[0].effects!=cases[1].effects or cases[0].u!=cases[1].u or cases[0].strikes!=cases[1].strikes:
    print("DIVERGED ",mode," ",i)
    quit(1)
    return
   for m in cases: m.effects.clear()
  stats(mode+" before",times[0])
  stats(mode+" after",times[1])
 quit()
