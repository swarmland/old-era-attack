from helpers import edit
edit('test_resurrection.gd',('respawn==24','respawn==68'),('respawn_time==24','respawn_time==68'),('a 24 second','a 68 second'),('for i in 475:', 'for i in 1355:'),('shooter.respawn==28','shooter.respawn==100'),(' check(a.recall==0,"Recall cannot bypass transport")',''' check(a.recall==m.RECALL_SECONDS and b.hp==0,"Recall starts with the passenger still down")
 m.command(0,Cmd.RECALL,a.p)
 check(a.recall==0 and b.carrier==0,"Canceling recall retains the passenger")'''),('func test_interruptions():','''func test_recall():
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

func test_interruptions():'''),(' check(m.u[2].get("carrier")==0,"Available nearby bot volunteers")',''' check(m.u[2].get("carrier")==0 and m.u[0].recall>0,"Nearby bot volunteers and recalls on a long trip")'''),('Bot completes a real walk to the shrine','Bot recalls a passenger to the shrine'),(' test_delivery()\n',' test_delivery()\n test_recall()\n'))
edit('test_king.gd',('respawn==12','respawn==60'))
edit('test_stronghold.gd',(' for level in [1,2,5,9,10]:',' var delays={1:60,2:61,5:66,9:71,10:72,15:79,20:86,29:99,30:100}\n for level in delays:'),('respawn==10+2*level','respawn==delays[level]'))
edit('test_comms.gd',(' helper.p=server.sim.Rescue.shrine(0)\n for i in 120:', ''' rival.issue(rival.Cmd.RECALL,Vector2.ZERO)
 var deadline=Time.get_ticks_msec()+6000
 while Time.get_ticks_msec()<deadline:'''),('Shrine delivery clears the rescue link over ENet','Recall delivery clears the rescue link over ENet'))
