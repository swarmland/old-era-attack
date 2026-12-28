extends SceneTree
const Match=preload("res://match.gd")
const Cmd=preload("res://commands.gd")
const RTS=preload("res://rts.gd")
const View=preload("res://team_view.gd")
const Stream=preload("res://state_stream.gd")
var failures={}
var checks=0
var orders=0
func expect(ok,reason):
 checks+=1
 if not ok: failures[reason]=failures.get(reason,0)+1

func _init():
 seed(271828)
 for round_id in 4:
  var m=Match.new()
  var views=[View.new(),View.new()]
  var streams=[Stream.new(),Stream.new()]
  var clients=[Match.new(),Match.new()]
  for id in 8:
   var b=m.u[id]
   m.Loadouts.take_seat(m,id,(round_id+b.t)%m.Loadouts.count(b.role))
   if b.role!=3:
    b.p=Vector2(-5+10*b.t,(b.role-1)*3)
    b.goal=b.p
    b.gold=600
    if b.role!=1: m.reward(b,0,900)
   else:
    m.banks[b.t]=[500,500,200,100]
    m.command(id,Cmd.BUILD,m.Fort.point(b.t,82,-18*(1-2*b.t)))
  for i in 600:
   for id in 8:
    var b=m.u[id]
    if b.hp<=0: continue
    var aim=m.u[(id+4)%8].p
    if b.role==1:
     b.aim=Vector3(1-2*b.t,0.,0.)
     b.stamp=m.clock
     b.fire=i%12<9
     if i%35==0: m.command(id,[Cmd.SELECT,Cmd.SELECT+4,Cmd.NEXT_WEAPON,Cmd.PRONE,Cmd.RELOAD,Cmd.JUMP].pick_random(),aim)
    elif b.role==3:
     if i%100==0:
      var selected=[]
      for u in m.u.values():
       if RTS.controls(u,b.t) and u.k!="villager": selected.append(u.id)
      RTS.order(m,id,selected,RTS.MARCH,m.Fort.point(b.t,61,randf_range(-8,8)))
      m.command(id,Cmd.TRAIN,Vector2.ZERO)
    elif i%8==0:
     var act=[0,1,2,3,Cmd.MOVE,Cmd.TRAIN_SKILL+randi_range(0,3),Cmd.RELIC+randi_range(0,5)].pick_random()
     m.command(id,act,aim)
     orders+=1
   m.tick(.05)
   for t in 2:
    expect(m.u[3+t*4].p==m.u[3+t*4].home,"king moved")
    expect(m.banks[t].min()>=0,"negative resources")
    var shooter=m.u[t*4+1]
    expect(shooter.ammo.min()>=0 and shooter.reserve.min()>=0,"negative ammo")
    if i%10==0:
     var view=views[t].build(m,t,[])
     var stream=streams[t]
     var prev=stream.tick
     stream.advance(view,[],i+1)
     var packet=stream.frame(view,[],prev)
     var client=clients[t]
     expect(Stream.install(client,t*4,prev,packet,{}),"install")
     for u in client.u.values():
      expect(u.p.is_finite(),"invalid position")
      if u.t==1-t: expect(not u.has("directive") and not u.has("items"),"private enemy data")
   m.effects.clear()
  print("ROUND ",round_id," checks ",checks," failures ",failures)
 print("ATTEMPTED HERO ORDERS ",orders)
 quit(int(not failures.is_empty()))
