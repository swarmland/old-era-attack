from pathlib import Path
import re
p=Path('fleet_hud.gd')
s=p.read_text().replace('const PANEL=Rect2(18,752,259,128)','const TOP=520\nconst PANEL=Rect2(18,TOP,259,128)')
s=re.sub(r'\b(752|756|790|773|779|772|778|807|837|866|861)\b',lambda m:'TOP+'+str(int(m[0])-752) if int(m[0])!=752 else 'TOP',s)
p.write_text(s)
p=Path("comms.gd")
s=p.read_text().replace('  KEY_J: voice.toggle()','  KEY_J:\n   if game.player_role==Roster.KING and not e.shift_pressed: return false\n   voice.toggle()')
i=s.index('   voice.stop_mic()',s.index('  KEY_ENTER,KEY_KP_ENTER,KEY_C:'))
j=s.index('  _: return false',i)
s=s[:i]+'''   open_chat(e.shift_pressed,e.keycode==KEY_C)
'''+s[j:]
s=s.replace('func inform(msg):','''func open_chat(all_chat=false,calls=false):
 voice.stop_mic()
 game.dragging_map=false
 game.placement=-1
 cursor=game.hud.get_local_mouse_position()
 wheel=calls
 offset=Vector2.ZERO
 if wheel: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 else:
  everyone=all_chat
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  entry.placeholder_text="Message everyone" if everyone else "Message teammates"
  entry.show()
  entry.grab_focus()

func inform(msg):''')
p.write_text(s)
p=Path('voice.gd')
s=p.read_text().replace('func start_mic():','func shortcut():\n return "Shift + J" if game.player_role==Roster.KING else "J"\n\nfunc start_mic():').replace('"Voice off   ·   J to enable"','"Voice off   ·   "+shortcut()+" to enable"')
p.write_text(s)
p=Path("game.gd")
s=p.read_text().replace('and Rect2(18,18,259,48).has_point(e.position):','and hud.SHORTCUTS.has_point(e.position):').replace('  if e.position.x>=207: set_options(true)','  if hud.CHAT_BUTTON.has_point(e.position): comms.open_chat(e.shift_pressed)\n  elif e.position.x>=hud.CHAT_BUTTON.end.x: set_options(true)')
p.write_text(s)
p=Path("hud.gd")
s=p.read_text().replace('if Rect2(18,18,259,48).has_point(p)','if SHORTCUTS.has_point(p)')
i=s.index(' frame(18,18,259,48)',s.index('func sidebar(a,sim)'))
j=s.index(' if a.role==3:',i)
s=s[:i]+''' frame(SHORTCUTS.position.x,SHORTCUTS.position.y,SHORTCUTS.size.x,SHORTCUTS.size.y)
 glyph("roster",40,42,TEAMS[a.t],.84)
 label(60,48,"%d/8"%sim.humans.size(),15,IVORY,bold)
 keycap(96,31,"T")
 box(128,29,1,26,LINE)
 glyph("chat",148,42,GOLD if hovered(CHAT_BUTTON) else FAINT,.78)
 label(164,47,"Enter",13,IVORY,bold)
 box(206,29,1,26,LINE)
 label(214,48,"Esc",14,FAINT,bold)
 for j in 3: box(248,37+j*5,14,2,FAINT)
 var voice=game.comms.voice
 var help="Shift + Enter sends to everyone. Hold C for quick calls."
 if game.mode!="solo":
  help+=" Hold X to talk. "+voice.shortcut()+" toggles voice."
  if voice.muted: diamond(156,32,4,TEAMS[1])
 explain(Rect2(18,18,111,48),"Roster   ·   T","%s   ·   %d humans and %d bots. View both teams."%[game.mode.capitalize(),sim.humans.size(),8-sim.humans.size()])
 explain(CHAT_BUTTON,"Team chat   ·   Enter",help)
 explain(Rect2(207,18,70,48),"Match menu   ·   Esc","Role guide, sound, graphics and HUD options.")
''' +s[j:]
i=s.index(' elif not focused():',s.index('func draw_comms'))
s=s[:i]+s[s.index(' var talking=',i):]
s=s.replace('var end=size.y-182-(80 if chat.entry.visible else 34)-34','var end=size.y-182-(80 if chat.entry.visible else 0)-34')
p.write_text(s)
p=Path('test_map.gd')
p.write_text(p.read_text().replace('mouse(Vector2(90,435),1)','mouse(g.hud.production_row(g.hud.Production.ARMORY).get_center(),1)').replace('mouse(Vector2(g.hud.size.x-227,431),1)','mouse(g.hud.village_action(0).get_center(),1)'))
