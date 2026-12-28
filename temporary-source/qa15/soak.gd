extends SceneTree
const Stream=preload("res://state_stream.gd")
const TeamView=preload("res://team_view.gd")
const Snapshot=preload("res://snapshot.gd")
const Match=preload("res://match.gd")
func _initialize():
 run.call_deferred()

func run():
 var end=Time.get_unix_time_from_datetime_string("2026-12-15T05:34:00")
 var n=0
 var count=0
 var lost=0
 var refreshes=0
 var peak=0
 var origin=Time.get_ticks_msec()
 while Time.get_unix_time_from_system()<end:
  var host=Match.new()
  host.Bots.draft(host,n%host.Bots.LINEUPS.size())
  var clients=[Match.new(),Match.new()]
  var views=[TeamView.new(),TeamView.new()]
  var channels=[Stream.new(),Stream.new()]
  var last=[-1,-1]
  var i=0
  while host.winner<0 and host.clock<4500 and Time.get_unix_time_from_system()<end:
   host.tick(.05)
   if host.winner<0: host.tick(.05)
   i+=1
   for side in 2:
    var channel=channels[side]
    var client=clients[side]
    var view=views[side].build(host,side,host.effects)
    channel.advance(view,view.effects,i*2)
    if host.winner<0 and (i+side*11)%97<3:
     lost+=1
     continue
    var packet=channel.frame(view,view.effects,last[side])
    peak=maxi(peak,packet[1].size())
    if packet[0]==-1: refreshes+=1
    if not Stream.install(client,side*4+n%4,last[side],packet,host.rallies[side]) or client.u!=view.u or client.clock!=host.clock or client.winner!=host.winner or client.effects!=view.effects:
     print("FAILED ",n," ",i," ",side," ",packet[0]," ",client.clock," ",host.clock," ",client.u==view.u," ",client.effects==view.effects)
     quit(1)
     return
    client.effects.clear()
    last[side]=2*i
   host.effects.clear()
   count+=1
   if count%600==0: print("minute ",count/600," game ",n," seconds ",roundi(host.clock)," units ",host.u.size()," skipped ",lost," full ",refreshes," max packet ",peak," memory ",OS.get_static_memory_usage())
   var delay=origin+count*100-Time.get_ticks_msec()
   if delay>0: OS.delay_msec(delay)
  print("Game ",n," clock ",host.clock," winner ",host.winner)
  n+=1
 print("DONE frames ",count*2-lost," dropped ",lost," full ",refreshes)
 quit()
