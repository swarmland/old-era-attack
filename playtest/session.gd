extends SceneTree
const Match=preload("res://sim/match.gd")
const Stream=preload("res://net/state_stream.gd")
const ARCHIVE="res://recordings/squad/"
const PAUSES=[0,240,1100,2160,2390,2700,3300,3900]
var pilot=preload("res://playtest/controller.gd").new()

func _initialize():
 var args=OS.get_cmdline_user_args()
 if args.is_empty() or not args[0].is_valid_identifier():
  push_error("Supply a fresh local session name after --")
  quit(1)
  return
 var folder="res://recordings/"+args[0]+"/"
 var repeat_tape="--repeat" in args
 var source=ARCHIVE if repeat_tape else folder
 DirAccess.make_dir_recursive_absolute(folder)
 var m=Match.new()
 m.Bots.draft(m,0)
 for id in 4: m.Bots.handoff(m,id,true)
 if FileAccess.file_exists(folder+"game.bin"):
  push_error("Choose an empty recording directory")
  quit(1)
  return
 var out=FileAccess.open(folder+"game.bin",FileAccess.WRITE)
 var log_file=FileAccess.open(folder+"trace.jsonl",FileAccess.WRITE)
 if not out or not log_file:
  push_error("Could not open the output files in "+folder)
  quit(1)
  return
 var stream=Stream.new()
 for tick in 90001:
  if tick%2==0 or m.winner>=0:
   stream.advance(m,m.effects,tick)
   out.store_var(stream.frame(m,m.effects,tick-2))
   m.effects.clear()
  if tick%20==0 or m.winner>=0:
   var r=report(m)
   log_file.store_line(JSON.stringify(r))
   if tick%1200==0 or m.winner>=0:
    log_file.flush()
    out.flush()
    print(JSON.stringify(r))
   if m.winner>=0: break
   var second=int(tick/20)
   var checkpoint=second in PAUSES if repeat_tape else second%90==0 or second in [2180,2390]
   if checkpoint:
    out.flush()
    log_file.flush()
    var path=source+str(second)+".json"
    var needed=not repeat_tape or FileAccess.file_exists(path) or pilot.orders.is_empty()
    if needed: print("WAIT ",path)
    while needed:
     if FileAccess.file_exists(folder+"stop"):
      quit(1)
      return
     if FileAccess.file_exists(path):
      var batch=JSON.parse_string(FileAccess.get_file_as_string(path))
      if pilot.valid(batch):
       pilot.accept(batch)
       break
      push_error("Invalid orders in "+path)
      quit(1)
      return
     OS.delay_msec(300)
  pilot.update(m,tick)
  m.tick(.05)
 print("END ",m.clock," ",m.winner)
 quit()

func report(m):
 var f=m.crowns[0].fort
 var t=m.crowns[0].town
 var r={s=roundi(m.clock),winner=m.winner,objectives=pilot.intent,clear=pilot.clear.keys(),commands=pilot.counters,
  bank=m.banks[0],food=t.food,population=m.Pop.census(m,0),capacity=m.Pop.capacity(m,0),study=roundi(f.study),supply=f.supply,held=f.held,ready=f.ready,forces={},heroes=[],
  dragon=m.raid.owner,shrine=m.shrine.owner,keep=[],gate=[],
  shrine_site=[m.shrine.p.x,m.shrine.p.y],opens=m.shrine.opens,alarm=f.alarm>m.clock,visible=[]}
 var team=pilot.view.build(m,0,[])
 for id in range(4,8):
  var enemy=team.u[id]
  if enemy.hp>0: r.visible.append([id,roundi(enemy.p.x),roundi(enemy.p.y),roundi(enemy.hp/enemy.cap*100)])
 for team in 2:
  var fort=m.crowns[team].fort
  r.keep.append(roundi(m.u[fort.keep].hp))
  r.gate.append(roundi(m.u.get(fort.gate,{}).get("hp",0)))
 for b in m.u.values():
  if b.t==0 and b.hp>0: r.forces[b.k]=r.forces.get(b.k,0)+1
 for id in 3:
  var a=m.u[id]
  r.heroes.append([roundi(a.p.x),roundi(a.p.y),roundi(100*a.hp/a.cap),a.level,a.kills,a.deaths,a.get("ammo",[]),a.items])
 return r
