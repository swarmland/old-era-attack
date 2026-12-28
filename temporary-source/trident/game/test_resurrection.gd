extends SceneTree
const Match=preload("res://match.gd")
const Rescue=preload("res://resurrection.gd")
const Cmd=preload("res://commands.gd")
const Stream=preload("res://replication.gd")
const Snapshot=preload("res://snapshot.gd")
const View=preload("res://team_view.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func party():
 var m=Match.new()
 for i in 8: m.humans[i]=true
 m.u[0].p=m.Fort.point(0,42.)
 m.u[2].p=m.Fort.point(0,44.)
 m.u[2].level=7
 m.u[2].mana=5
 m.u[2].wait=.8
 m.hurt(m.u[4],m.u[2],3*m.u[2].cap)
 return m

func test_timer():
 var m=party()
 var b=m.u[2]
 check(b.respawn==68 and b.respawn_time==68,"Level seven locks a 68 second timer")
 b.level=8
 check(b.hit>0,"Fatal damage still gives one impact cue")
 for i in 4: m.tick_unit(b,.05)
 check(b.hit==0,"A body cannot sustain combat music after its hit flash expires")
 for i in 1355: m.tick_unit(b,.05)
 check(b.hp==0 and b.respawn>0,"Posthumous level change leaves deadline alone")
 m.tick_unit(b,.05)
 check(b.p==b.home and b.hp==b.cap and b.mana==100 and b.shield==3 and b.respawn==0,"Natural revival restores the hero on schedule")
 var shooter=m.u[5]
 for count in range(m.Armor.NAMES.size()+1):
  shooter.items=m.Armor.NAMES.slice(0,count)
  check(Rescue.delay(shooter)==60.+count*10.,"Shooter delay with %d armor pieces"%count)
 m.hurt(m.u[0],shooter,shooter.cap)
 check(shooter.respawn==100 and shooter.level==1,"Shooter gear determines delay without granting levels")
 check(Rescue.shrine(1).distance_to(shooter.home)<=Rescue.RADIUS,"East spawn is also on the shrine")

func test_delivery():
 var m=party()
 var a=m.u[0]
 var b=m.u[2]
 var helper=m.u[1]
 m.command(1,Cmd.RESCUE,b.p)
 check(not b.has("carrier"),"Client coordinates cannot fake pickup range")
 m.u[4].p=b.p
 m.command(4,Cmd.RESCUE,b.p)
 m.u[3].p=b.p
 m.command(3,Cmd.RESCUE,b.p)
 check(not b.has("carrier"),"Enemies and Kings cannot take the body")
 m.command(0,Cmd.RECALL,a.p)
 m.command(0,Cmd.RESCUE,Vector2.ZERO)
 check(b.carrier==0 and a.recall==0,"Picking up interrupts recall")
 m.command(0,Cmd.RECALL,a.p)
 check(a.recall==m.RECALL_SECONDS and b.hp==0,"Recall starts with the passenger still down")
 m.command(0,Cmd.RECALL,a.p)
 check(a.recall==0 and b.carrier==0,"Canceling recall retains the passenger")
 helper.p=a.p
 m.command(1,Cmd.RESCUE,b.p)
 check(b.carrier==0,"Second rescuer cannot steal the body")
 a.p=Rescue.shrine(1)
 Rescue.update(m)
 check(b.hp==0 and b.p==a.p,"Wrong shrine does not revive")
 m.command(0,Cmd.RESCUE,a.p)
 check(b.p==a.p and not b.has("carrier"),"Manual drop leaves the body in place")
 helper.p=a.p
 m.command(1,Cmd.RESCUE,b.p)
 helper.p=Rescue.shrine(0)+Vector2.RIGHT*3.
 Rescue.update(m)
 check(b.hp==b.cap and b.p==b.home and b.mana==100 and b.shield==3,"Delivery immediately restores hero at own shrine")
 check(b.hit==0 and b.wait==0,"Immediate delivery clears fatal impact and previous attack delay")
 check(b.deaths==1 and b.level==7 and b.respawn==0 and not b.has("carrier"),"Delivery preserves progression and consumes one death")
 check(not Rescue.carried(m,helper),"Carrier is released")
 check(m.Production.placement_error(m,0,m.Production.ARMORY,Rescue.shrine(0)).contains("shrine"),"Construction protects the revival area")

func test_recall():
 var m=party()
 var a=m.u[0]
 var b=m.u[2]
 m.command(0,Cmd.RESCUE,a.p)
 a.return_cd=1.
 m.command(0,Cmd.RECALL,a.p)
 check(a.recall==0 and b.carrier==0,"Carrying respects recall cooldown")
 a.return_cd=0.
 m.command(0,Cmd.RECALL,a.p)
 m.hurt(m.u[4],a,10.)
 check(a.recall==0 and b.carrier==0 and b.hp==0,"Damage breaks the channel without losing the passenger")
 m.crowns[0].fort.alarm=m.clock+10.
 m.command(0,Cmd.RECALL,a.p)
 for i in 59: m.tick(.05)
 check(b.hp==0 and b.carrier==0 and b.respawn<66.,"Body timer keeps running during recall")
 m.tick(.05)
 check(b.hp==b.cap and b.respawn==0 and not b.has("carrier") and b.shield>0.,"Completed recall revives a carried ally during an alarm")
 check(a.return_cd>0 and a.p.distance_to(a.home)<4. and b.p.distance_to(b.home)<4.,"Both arrive at home and recall goes on cooldown")
 m=party()
 a=m.u[0]
 b=m.u[2]
 m.command(0,Cmd.RESCUE,a.p)
 m.command(0,Cmd.RECALL,a.p)
 m.command(0,Cmd.RESCUE,a.p)
 var dropped=b.p
 m.channel(a,m.RECALL_SECONDS)
 check(b.hp==0 and not b.has("carrier") and b.p==dropped,"Dropping mid-channel leaves the body behind")
 m=party()
 a=m.u[0]
 b=m.u[2]
 m.command(0,Cmd.RESCUE,a.p)
 m.command(0,Cmd.RECALL,a.p)
 b.respawn=.1
 m.tick_unit(b,.1)
 b.hp-=25
 m.channel(a,m.RECALL_SECONDS)
 check(b.hp==b.cap-25,"Natural revival during recall cannot revive twice")

func test_interruptions():
 var m=party()
 var a=m.u[0]
 var b=m.u[2]
 m.command(0,Cmd.RESCUE,a.p)
 a.p=Vector2(-28,5)
 m.hurt(m.u[4],a,a.cap)
 check(not b.has("carrier") and b.p==a.p and b.respawn==68,"Carrier death drops the body without extending its timer")
 m.command(0,Cmd.RESCUE,a.p)
 check(not b.has("carrier"),"Fallen players cannot rescue")
 m.u[1].p=a.p
 m.command(1,Cmd.RESCUE,a.p)
 var passenger=Rescue.carried(m,m.u[1])
 check(passenger!=null and a.has("carrier")!=b.has("carrier"),"One teammate per trip")
 m.tick_unit(passenger,passenger.respawn)
 check(passenger.hp>0 and not Rescue.carried(m,m.u[1]),"Timeout in transit revives normally")
 m=party()
 m.Bots.handoff(m,0,false)
 Rescue.update(m)
 check(m.u[2].get("carrier")==0 and m.u[0].recall>0,"Nearby bot volunteers and recalls on a long trip")
 var start=m.u[2].respawn
 for step in 160:
  m.tick(.05)
  if m.u[2].hp>0: break
 check(m.u[2].hp>0 and m.clock<start,"Bot recalls a passenger to the shrine")

 m=party()
 m.Bots.handoff(m,0,false)
 m.u[0].return_cd=24.
 Rescue.update(m)
 for step in 200:
  m.tick(.05)
  if m.u[2].hp>0: break
 check(m.u[2].hp>0 and m.u[0].return_cd<24.,"Bot walks to the shrine when recall is cooling down")

func test_network():
 var m=party()
 var stream=Stream.new(0.)
 check(stream.allow_action(1,Cmd.RESCUE,Vector2.ZERO,0.) and not stream.allow_action(3,Cmd.RESCUE,Vector2.ZERO,0.),"Network restricts rescue to field roles")
 m.command(0,Cmd.RESCUE,Vector2.ZERO)
 var view=View.new().build(m,0,[])
 var raw=Snapshot.encode(view,[])
 var state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 var client=Match.new()
 check(Snapshot.install(client,state,2,{}) and client.u[2].carrier==0 and client.u[2].respawn==68,"A teammate joining in transit gets the rescue link and timer")
 var enemy=View.new().build(m,1,[])
 check(not enemy.u[2].has("carrier") and not enemy.u[2].has("respawn"),"Opponent never gets private rescue state")
 state[0][2].carrier=4
 check(not Snapshot.install(client,state,2,{}),"Cross-team carrier rejected")

func _initialize():
 test_timer()
 test_delivery()
 test_recall()
 test_interruptions()
 test_network()
 quit(failures)
