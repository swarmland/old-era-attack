p='game.gd'
s=open(p).read().replace(' if studying_map() and hud.atlas.expanded and not open: tutorial.step=Tutorial.MOVE',' if tutorial: tutorial.map_changed(open,false)').replace(' hud.atlas.water_view=not active',' hud.atlas.water_view=not active\n if tutorial: tutorial.map_changed(true,hud.atlas.water_view)')
s=s.replace('studying_map()', 'tutorial_paused()').replace('return tutorial!=null and tutorial.step==Tutorial.MAP','return tutorial!=null and tutorial.paused()')
s=s.replace('  tutorial.command(a,i,p,cd,call_ready)','''  var old_step=tutorial.step
  tutorial.command(sim,a,i,p,cd,call_ready)
  if tutorial.step!=old_step: focus_lesson()''')
s=s.replace('func _unhandled_input(e):','''func focus_lesson():
 if tutorial.step==Tutorial.SPECIAL and player_role==Roster.KING:
  var field=tutorial.farm(sim,side)
  if field: focus=field.p

func tutorial_input(e):
 if options or roster or sim.winner>=0: return false
 if comms.inspecting:
  if e is InputEventMouseMotion: tutorial.inspect(hud,e.position)
  if e is InputEventKey and e.keycode==KEY_F1 and not e.pressed and tutorial.step==Tutorial.INSPECT and tutorial.inspected:
   tutorial.step=Tutorial.MOVE
  return false
 if comms.busy(): return false
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode==KEY_H or (tutorial.step==Tutorial.DONE and e.keycode in [KEY_ENTER,KEY_KP_ENTER]):
   tutorial=null
   if hud.atlas.expanded: set_map(false)
   return true
  if e.keycode==KEY_N and tutorial.step<Tutorial.DONE:
   tutorial.skipped+=1
   if tutorial.step<=Tutorial.WATER:
    tutorial.step=Tutorial.INSPECT
    set_map(false)
   else: tutorial.step+=1
   focus_lesson()
   return true
  if e.keycode==KEY_SPACE and tutorial.step==Tutorial.SPECIAL and player_role==Roster.KING:
   focus_lesson()
   return true
 return false

func _unhandled_input(e):''')
s=s.replace(' if comms.handle(e): return',' if tutorial and tutorial_input(e): return\n if comms.handle(e): return')
a=s.index('  if tutorial and not roster and not hud.atlas.expanded:')
b=s.index('  if e.keycode==KEY_F7:',a)
s=s[:a]+s[b:]
s=s.replace('and e.keycode==KEY_L and not tutorial_paused():','and e.keycode==KEY_L and (not tutorial_paused() or tutorial.step==Tutorial.WATER):')
s=s.replace('  if e is InputEventMouseButton and e.pressed and e.button_index==1 and hud.atlas.panel.has_point(e.position) and not hud.atlas.bounds.has_point(e.position):\n   set_map(not hud.atlas.expanded)','''  if e is InputEventMouseButton and e.pressed and e.button_index==1:
   if hud.atlas.expanded and hud.atlas.switch_rect().has_point(e.position): toggle_water()
   elif hud.atlas.panel.has_point(e.position) and not hud.atlas.bounds.has_point(e.position): set_map(not hud.atlas.expanded)''')
s=s.replace('  if tutorial.step==Tutorial.SECOND and hero.role==1 and fire and hero.wait>previous_wait:\n   tutorial.step=Tutorial.BACKUP','  tutorial.shot(hero,fire,previous_wait)')
s=s.replace(' marker-=dt',' if tutorial and comms.inspecting: tutorial.inspect(hud,hud.get_local_mouse_position())\n marker-=dt')
open(p,'w').write(s)
