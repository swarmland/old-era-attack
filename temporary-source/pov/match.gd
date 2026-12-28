extends SceneTree
const Match=preload("res://match.gd")
const Stream=preload("res://state_stream.gd")
const D="res://.tmp/pov/"
func _initialize():
 var m=Match.new()
 m.Bots.draft(m,0)
 var out=FileAccess.open(D+"game.bin",FileAccess.WRITE)
 var log_file=FileAccess.open(D+"trace.jsonl",FileAccess.WRITE)
 var stream=Stream.new()
 var start=Time.get_ticks_msec()
 var frame=0
 var attacks=[0,0,0,0,0,0,0,0]
 var waits=attacks.duplicate()
 while m.clock<7200:
  if frame>0:
   for i in 2:
    m.tick(.05)
    for id in 8:
     if m.u[id].wait>waits[id]+.01: attacks[id]+=1
     waits[id]=m.u[id].wait
    if m.winner>=0: break
  stream.advance(m,m.effects,frame*2)
  var packet=stream.frame(m,m.effects,frame*2-2)
  out.store_var(packet)
  m.effects.clear()
  if frame%10==0 or m.winner>=0:
   var record={time=m.clock,winner=m.winner,heroes=[],cities=[],strikes=m.strikes.size(),dragon=m.raid.owner,shrine=m.shrine.owner,units=m.u.size(),attacks=attacks}
   for id in 8:
    var b=m.u[id]
    record.heroes.append([b.p.x,b.p.y,b.hp,b.task,b.deaths,b.kills,b.level,b.face,b.get("ammo",0),b.wait,b.mana,b.get("spell",{}).get("action",-1),b.respawn])
   for t in 2:
    var f=m.crowns[t].fort
    record.cities.append([m.banks[t],m.Pop.census(m,t),f.age,f.ready,f.study,f.held,m.u[f.keep].hp,m.u.get(f.gate,{}).get("hp",0),m.crowns[t].town.food,m.crowns[t].town.losses,f.supply,f.sites.size()])
   log_file.store_line(JSON.stringify(record))
   if frame%300==0 or m.winner>=0:
    log_file.flush()
    out.flush()
    print("FRAME ",frame," seconds ",roundi(m.clock)," winner ",m.winner," units ",m.u.size()," size ",out.get_position()," elapsed ",(Time.get_ticks_msec()-start)/1000.," study ",record.cities[0][4]," / ",record.cities[1][4])
  if m.winner>=0: break
  frame+=1
 out.close()
 log_file.close()
 quit()
