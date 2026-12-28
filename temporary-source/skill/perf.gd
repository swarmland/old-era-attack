extends "res://navigation.gd"
var us=0
var failed=0
var grids_built=0
var hits=0
var counted={}
func make_grid(sim,radius,mask,uses_gate):
 grids_built+=1
 return super.make_grid(sim,radius,mask,uses_gate)
func invalidate():
 counted.clear()
 super.invalidate()
func plan(sim,a,goal):
 var now=Time.get_ticks_usec()
 super.plan(sim,a,goal)
 var time=Time.get_ticks_usec()-now
 us+=time
 if not a.id in routes:return
 var key=[cell(a.p),cell(goal),routes[a.id].mask,a.r,a.k]
 if key in counted:hits+=1
 counted[key]=true
 if not routes[a.id].points:failed+=1
 if time>45000: print("COST ",time," ",a.id," ",key)
