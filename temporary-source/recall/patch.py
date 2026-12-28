from pathlib import Path
def edit(file,*pairs):
 p=Path(file)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('resurrection.gd',('const REACH=', '''const Progress=preload("res://progression.gd")
const Cmd=preload("res://commands.gd")
const MIN_DELAY=60.
const MAX_DELAY=100.
const REACH='''),(''' # Shooters progress through their four paid item slots instead of XP.
 var rank=hero.items.size()*2 if hero.role==Roster.SHOOTER else hero.level-1
 return 12.+2.*clampi(rank,0,9)''',''' # Lock a whole-second deadline on death. Shooters earn gear instead of XP.
 var progress=float(hero.items.size())/Cmd.ITEM_LIMIT if hero.role==Roster.SHOOTER else float(hero.level-1)/(Progress.MAX_LEVEL-1)
 return roundf(lerpf(MIN_DELAY,MAX_DELAY,clampf(progress,0.,1.)))'''),('static func follow(sim,b):','''static func deliver(sim,a,b):
 sim.note(a,"Rescue   ·   %ds saved"%ceili(b.respawn))
 sim.note(b,"Rescued by "+sim.ROLES[a.role].capitalize())
 revive(sim,b)

static func follow(sim,b):'''),('''  sim.note(a,"Rescue   ·   %ds saved"%ceili(b.respawn))
  sim.note(b,"Rescued by "+sim.ROLES[a.role].capitalize())
  revive(sim,b)''','''  deliver(sim,a,b)'''),('''  if b.respawn<3.+b.p.distance_to(home)/5.: continue''','''  var walk_time=b.p.distance_to(home)/5.'''),('''   b.carrier=a.id
   follow(sim,b)
   break''','''   var recall=walk_time>sim.RECALL_SECONDS and a.return_cd<=0 and sim.has(a.t,"palace")
   if b.respawn<= (sim.RECALL_SECONDS if recall else walk_time)+.5: continue
   b.carrier=a.id
   follow(sim,b)
   if recall and fallen(b): sim.command(a.id,Cmd.RECALL,home)
   break'''))
edit('match.gd',(' if Rescue.carried(self,a): return note(a,"G   Drop your teammate before recalling")\n',''),('''  var arrival=Fort.point(a.t,76.5,(a.role-1)*1.5) if crowns[a.t].fort.alarm>clock and a.role!=3 else a.home''','''  # Resolve the passenger at completion. They may have been dropped or
  # revived during the channel. A rescue takes priority over the gate alarm.
  var passenger=Rescue.carried(self,a)
  var defend=not passenger and crowns[a.t].fort.alarm>clock and a.role!=Roster.KING
  var arrival=Fort.point(a.t,76.5,(a.role-1)*1.5) if defend else a.home'''),('  note(a,"Back at the palace")','''  # Crowding can move the carrier just outside the walk-in shrine radius.
  if passenger: Rescue.deliver(self,a,passenger)
  else: note(a,"Back at the palace")'''))
edit("rescue_hud.gd",(" if not carried and not nearby: return"," if a.recall>0 or (not carried and not nearby): return"),('  text="Drop   ·   Shrine %dm"%ceili(a.p.distance_to(home))','''  text="Drop   ·   B  Recall" if a.return_cd<=0 else "Drop   ·   B in %ds"%ceili(a.return_cd)'''),('return "G   Allies can carry you to the shrine"','return "Allies can carry you (G) and recall (B)"'),(' var helper=sim.u[a.carrier]',' var helper=sim.u[a.carrier]\n if helper.recall>0: return "%s recalling you   ·   %.1fs"%[h.role_names[helper.role],helper.recall]'))
edit('hud.gd',('  label(mid,size.y-229,"Recalling   ·   %.1fs"%a.recall,17,IVORY,bold,true)','''  var passenger=sim.Rescue.carried(sim,a)
  var caption="Recalling with "+role_names[passenger.role] if passenger else "Recalling"
  label(mid,size.y-229,caption+"   ·   %.1fs"%a.recall,17,IVORY,bold,true)'''),('Channel for 3s. A fresh alarm or gate breach refreshes hero recall. Press B again to cancel.','Channel for 3s. Carry a fallen ally to revive them on arrival. Press B again to cancel.'))
edit('README.md',('**12 seconds at level 1**, plus two seconds per level, up to **30 seconds at level 10**. Shooters have no levels, so they wait 12 seconds plus four seconds per equipped item, up to 28 seconds.', '**60 seconds at level 1**, rising linearly to **100 seconds at level 30**, rounded to the nearest second. Shooters have no levels, so they wait 60 seconds plus 10 seconds per equipped armor piece, up to 100 seconds.'),('Recall is unavailable until you deliver or drop them.', 'Or press **B** while carrying them to recall together. Finish the three-second channel to revive them immediately, even during a castle alarm. An interrupted recall leaves them in your care.'))
