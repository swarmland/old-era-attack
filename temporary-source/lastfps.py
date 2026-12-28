from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("game",('if e.keycode==KEY_Z and (player_role!=Roster.SHOOTER or e.shift_pressed)','if e.keycode==KEY_Z and (player_role!=Roster.SHOOTER or e.shift_pressed or hud.atlas.expanded)'),('not world.in_sight(b.p): continue','not world.sight.detects(b): continue'),(' if a.role==Roster.SHOOTER:\n  var forward',' if eagle: return world.point(get_viewport().get_mouse_position())\n if a.role==Roster.SHOOTER:\n  var forward'))
change('world',('a.t==team or in_sight(a.p)','a.t==team or sight.detects(a)'),('hero.t==team or in_sight(hero.p)','hero.t==team or sight.detects(hero)'))
change('tactical_map',('  if a.role==3 and not water_view:', '''  if a.role==Roster.SHOOTER: hint="Click   Inspect" if game.eagle else "F   Eagle view     ·     Teal bags   Supply chests"
  if a.role==3 and not water_view:'''))
change("shooter_hud",(' var col=Roster.COLORS[a.lineage]', ''' if h.game.eagle: return
 if a.weapon in A.BOMBS and a.ammo[a.weapon]>0 and not h.game.build_open:
  for short_throw in [false,true]:
   var point=h.game.world.pos(A.landing(sim,a,short_throw),.16)
   var cam=h.game.world.cam
   if cam.is_position_behind(point): continue
   var at=cam.unproject_position(point)
   var hue=h.TEAMS[0] if short_throw else h.GOLD
   h.draw_arc(at,9,0,TAU,24,h.INK,4.,true)
   h.draw_arc(at,9,0,TAU,24,hue,2.,true)
   h.diamond(at.x,at.y,3,hue)
 var col=Roster.COLORS[a.lineage]'''),('  if a.finish: txt+="  KO"\n  elif a.critical: txt+="  HEADSHOT"','  if a.critical: txt+="  HEADSHOT"\n  if a.finish: txt+="  KO"'),(' elif bomb: hint_text="LMB   Throw    ·    RMB   Lob"',' elif bomb: hint_text="LMB   Gold throw    ·    RMB   Teal lob"'),(' if a.loading>0: state="RELOAD"',' if a.loading>0: state="RELOAD"'))
change("test_arsenal",(' var near=Gear.landing',''' var wall=m.spawn("wall",1,Vector2(4,0))
 check(Gear.landing(m,a,false).x<4.,"Solid wall stops a low throw")
 wall.hp=0.
 var near=Gear.landing'''))
