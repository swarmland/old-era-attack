extends SceneTree
const Match=preload("res://sim/match.gd")
const R=preload("res://sim/rts.gd")
const W=R.Wall
var errors=0

func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  errors+=1
  push_error(msg)

func _init():
 for t in 2: exercise(t)
 quit(int(errors>0))

func exercise(t):
 var m=Match.new()
 var id=m.Roster.king(t)
 m.Loadouts.take_seat(m,id,t)
 var walls=m.u.values().filter(func(b):return b.k=="rampart" and b.t==t)
 check(walls.size()==4 and walls.all(func(b):return b.life<0 and b.hp==W.HEALTH and m.solid(b)),"Permanent gate flanks")
 var worker=m.u.values().filter(func(b):return b.t==t and b.k=="villager")[0]
 var ids=[worker.id]
 var sign_x=1-2*t
 var start=m.Fort.point(t,82,-18*sign_x)
 var end=m.Fort.point(t,89.2,-18*sign_x)
 var code=W.shape(start,end)
 var bank=m.banks[t]
 check(not R.order(m,id,ids,R.WALL,start,-1,code) and bank[2]==85,"No partial line on low stone")
 bank[2]=300
 check(not R.order(m,id,ids,R.WALL,start,-1,64) and not R.order(m,id-1,ids,R.WALL,start,-1,code),"Reject forged length and hero orders")
 check(not R.order(m,id,ids,R.WALL,m.Fort.point(t,66),-1,0),"Protect the gate road")
 var enemy=m.spawn("soldier",1-t,end)
 check(not R.order(m,id,ids,R.WALL,start,-1,code) and bank[2]==300,"Blocked endpoint rejects whole order")
 enemy.hp=0
 worker.p=start
 check(R.order(m,id,ids,R.WALL,start,-1,code) and bank[1]==55 and bank[2]==195,"Three sections paid once")
 check(worker.p!=start and worker.get("directive",{}).get("pending",[]).size()==2,"Builder steps clear of future line")
 for i in 1000:
  if not worker.has("directive"): break
  m.navigation.begin_turn()
  m.tick_unit(worker,.05)
 var completed=m.u.values().filter(func(b):return b.t==t and b.k=="rampart" and b.p.distance_to(start)<8.)
 check(completed.size()==3 and not worker.has("directive"),"One villager finishes the line in sequence")
 if completed.size()!=3: return
 var next=end+Vector2.LEFT*sign_x*W.STEP
 check(W.snap(m,t,next+Vector2(.6,.2)).is_equal_approx(next),"Extend an existing wall without a seam")
 var center=completed[1]
 var before=center.p+Vector2.UP*4
 var after=center.p+Vector2.DOWN*4
 var siege=m.spawn("siege",1-t,before)
 var target=m.spawn("soldier",t,after)
 check(m.blocked(siege,target) and m.overlaps_solid(siege,center.p),"Wall blocks sight and movement")
 check(W.obstruction(m,siege,target)==center,"Siege must breach the first wall in its path")
 for i in 12: m.basic_attack(siege,center,m.STATS.siege,false)
 check(center.hp>0,"Stone holds for twelve ordinary siege hits")
 m.basic_attack(siege,center,m.STATS.siege,false)
 check(center.hp<=0 and not m.blocked(siege,target) and not m.overlaps_solid(siege,center.p),"Breach opens a walkable gap")
