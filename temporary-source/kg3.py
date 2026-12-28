from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('bots',(' if human and a.role==Roster.KING and sim.expeditions[a.t]:',''' if human and a.role==Roster.KING and sim.clock==0.:
  sim.give_order(a.t,0,sim.Fort.point(a.t,sim.Fort.MUSTER),true)
 if human and a.role==Roster.KING and sim.expeditions[a.t]:'''),
('  if sim.Pop.farming(sim,worker): continue','  if worker.has("directive") or sim.Pop.farming(sim,worker): continue'))
change('production',(' if origin and origin.has("rally_point"):\n  sim.RTS.assign(sim,king,recruit,sim.RTS.MARCH,origin.rally_point,-1)',''' if origin:
  if origin.has("rally_point"): sim.RTS.assign(sim,king,recruit,sim.RTS.MARCH,origin.rally_point,-1)
  elif recruit.k in TROOPS: sim.RTS.assign(sim,king,recruit,sim.RTS.HOLD,p,-1)'''))
change('navy',('if hold.size()<BERTHS and b.k in ["soldier","archer","scout","cavalry"]: hold.append(b)','''if hold.size()<BERTHS and b.k in ["soldier","archer","scout","cavalry"]: hold.append(b)
  # Only embark villagers deliberately parked on the beach.
  for b in sim.u.values():
   if hold.size()>=BERTHS or (hold.size() and hold[0].k=="siege"): break
   if not sim.RTS.controls(b,ship.t) or b.k!="villager" or b.cargo>0: continue
   if b.get("directive",{}).get("verb",-1)==sim.RTS.HOLD and ship.p.distance_squared_to(b.p)<=REACH*REACH: hold.append(b)'''))
change('rts_controls',('var previous=PackedInt32Array()','''var previous=PackedInt32Array()
var last_worker=-1

func next_worker(g):
 var found=null
 for b in g.sim.u.values():
  if b.k!="villager" or not RTS.controls(b,g.side): continue
  if not found: found=b
  if b.id>last_worker:
   found=b
   break
 if found:
  clear()
  last_worker=found.id
  ids.append(found.id)
  g.focus=found.p
  g.placement=-1'''),
(' if e.keycode==KEY_T: clear()', ''' if e.keycode==KEY_N:
  next_worker(g)
  return true
 if e.keycode==KEY_T: clear()'''),
('  if h.order_box(0).has_point(p): train(g,P.VILLAGER)','  if h.order_box(0).has_point(p): train(g,P.VILLAGER)'),
('  if e.ctrl_pressed:', '  if e.ctrl_pressed:'),
(' if ids.size() and RTS.centre(g.sim.u.get(ids[0]),g.side): ids.clear()', ' if ids.size() and RTS.centre(g.sim.u.get(ids[0]),g.side): ids.clear()'),
(' for k in counts: names.append("%d %s"%[counts[k],k.capitalize()])',''' for k in counts:
  var title=k.capitalize()
  if counts[k]>1 and k not in ["siege","cavalry"]: title+="s"
  names.append("%d %s"%[counts[k],title])'''),
('  if i==3 and workers: h.explain', '  if i==3 and workers: h.explain'))
change('king_hud',(' h.label(x+348,y+25,"T",14,h.FAINT,h.bold)',''' var workers=Rect2(x+293,y+6,100,26)
 h.draw_rect(workers,Color(h.GOLD,.18 if h.hovered(workers) else .07))
 h.glyph("villager",x+309,y+19,h.GOLD,.74)
 h.label(x+324,y+24,"Next   N",14,h.IVORY,h.bold)
 h.explain(workers,"Next villager   ·   N","Select a worker to gather, farm or settle. Drag a box to select several.")'''),
(' var game=h.game\n\n for j in 4:', ''' var game=h.game
 if Rect2(h.army_bounds().position+Vector2(293,6),Vector2(100,26)).has_point(p):
  game.squad_ui.next_worker(game)
  return
 for j in 4:'''))
change('hud',('WASD pans. Click a troop to select its group. T cycles.', 'Drag to select. Right-click for orders. N finds workers.'))
change('tutorial',('Click a unit to select its group. Right-click to advance.', 'Drag to select troops. Right-click to move. Esc clears selection.'),('Your villagers will find nearby unguarded sites.', 'N selects a villager. Right-click a resource or farm.'))
change('game',(' if not dedicated: queue_effects(first)\n\nfunc _unit_command', ' if not dedicated: queue_effects(first)\n return accepted\n\nfunc _unit_command'),(' RTS.order(sim,slot,ids,verb,p,target,index)',' var accepted=RTS.order(sim,slot,ids,verb,p,target,index)'),(' else: _local_units(me,squad_ui.ids,verb,p,target,index)',''' else:
  if not _local_units(me,squad_ui.ids,verb,p,target,index): return
  if tutorial:
   var action={RTS.AUTO:Cmd.AUTO_GATHER,RTS.MOVE:Cmd.ADVANCE,RTS.MARCH:Cmd.ADVANCE,RTS.WORK:Cmd.GATHER}.get(verb,-1)
   if action>=0:
    tutorial.command(sim,sim.u[me],action,p,[],0.,true)
    focus_lesson()'''))
