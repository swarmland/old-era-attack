extends SceneTree
const Match=preload("res://match.gd")
const Cmd=preload("res://commands.gd")
const View=preload("res://team_view.gd")
const Snapshot=preload("res://snapshot.gd")
var options=[[],[],[],[]]
var orders=0
var swaps=0

func _initialize():
 seed(12731)
 for role in 4:
  for action in 150:
   if Cmd.allowed(role,action) and action!=Cmd.SQUAD: options[role].append(action)
 run.call_deferred()

func order(m,slot):
 var a=m.u[slot]
 var p=a.p+Vector2.from_angle(randf()*TAU)*randf_range(1.,14.)
 var cmd=options[a.role].pick_random()
 if a.role==3:
  p=m.Fort.point(a.t,randf_range(55,96),randf_range(-21,21))
  if randf()<.4:
   var units=[]
   for b in m.u.values():
    if m.RTS.controls(b,a.t) and randf()<.45: units.append(b.id)
   m.RTS.order(m,slot,units,[m.RTS.HOLD,m.RTS.AUTO,m.RTS.MARCH,m.RTS.MOVE].pick_random(),m.clamp_map(p))
   return
 if a.role==1:
  a.aim=Vector3.RIGHT.rotated(Vector3.UP,randf()*TAU)
  a.move=Vector2.from_angle(randf()*TAU)
  a.fire=randf()<.5
  a.stamp=m.clock
 if a.role in [0,2] and randf()<.55: cmd=randi()%4
 m.command(slot,cmd,p)
 orders+=1

func run():
 for draft in [2,3,4]:
  var m=Match.new()
  m.Bots.draft(m,draft)
  var client=Match.new()
  var v=View.new()
  for tick in 72000:
   if tick%200==0:
    var slot=(tick/200)%8
    m.Bots.handoff(m,slot,true)
    swaps+=1
   if tick%200<50 and tick%4==0: order(m,(tick/200)%8)
   if tick%200==50: m.Bots.handoff(m,(tick/200)%8,false)
   m.tick(.05)
   if tick%20==0:
    for side in 2:
     var view=v.build(m,side,m.effects)
     var raw=Snapshot.encode(view,view.effects)
     var data=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
     if not Snapshot.install(client,data,side*4+(tick/20)%4,m.rallies[side]) or client.u!=view.u or m.crowns[side].town.food<0 or m.banks[side].min()<0 or m.Pop.census(m,side)>120:
      print("FAILED ",draft," ",side," ",tick," ",m.banks[side]," ",m.crowns[side].town.food)
      quit(1)
      return
     client.effects.clear()
   m.effects.clear()
   if tick%6000==5999: print("draft ",draft," time ",roundi(m.clock)," orders ",orders," takeovers ",swaps," pop ",m.Pop.census(m,0),"/",m.Pop.census(m,1))
   if m.winner>=0: break
  print("COMPLETE ",draft," ",m.clock," winner ",m.winner," commands ",orders," takeovers ",swaps)
 quit()
