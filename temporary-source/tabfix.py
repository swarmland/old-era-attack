from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("comms",('and not game.options and not game.roster','and not game.build_open and not game.options and not game.roster'),('''# LineEdit normally consumes Escape before gameplay sees it.
func _input(e):
 if entry.visible and e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE:
  close()
  get_viewport().set_input_as_handled()''','''# Intercept focus traversal while typing so Tab never strands an open chat.
func _input(e):
 if entry.visible and e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_TAB]:
  if e.keycode==KEY_ESCAPE: close()
  get_viewport().set_input_as_handled()'''))
change('test_comms',('check(not host.roster and not host.wants_fire(),"Typing blocks commands")','check(chat.entry.has_focus() and not host.roster and not host.wants_fire(),"Tab preserves chat focus while typing")'),(' ally.comms.send("Team only",false)',''' host.sim.reward(host.sim.u[4],300,100)
 rival.issue(rival.Cmd.TRAIN_SKILL,start)
 rival.issue(rival.Cmd.RELIC,start)
 rival.issue(rival.Cmd.FORGE,start)
 for i in 100:
  await process_frame
  if rival.sim.u[4].forged==1: break
 var built=rival.sim.u[4]
 check(built.ranks[0]==1 and built.points==0 and built.forged==1 and built.items==["Striders"],"Host confirms skill, purchase and forge")
 check(not ally.sim.u[4].has("ranks") and not ally.sim.u[4].has("forged"),"Build choices stay on the friendly stream")
 ally.comms.send("Team only",false)'''))
