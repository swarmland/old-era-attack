from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('game',('''func build_or_pan(e):
 if build_open:
  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.Build.click(hud,e.position)
  return true''','''func pan_input(e):'''),('  build_or_pan(e)\n  return','  if e is InputEventMouseButton and e.pressed and e.button_index==1: hud.Build.click(hud,e.position)\n  return'),(' if build_or_pan(e) or map_input(e):',' if pan_input(e) or map_input(e):'),(' return not comms.busy() and not options and not roster',' return not build_open and not comms.busy() and not options and not roster'),(' if me>=0 and player_role==Roster.WIZARD and (not comms.busy()', ' if not build_open and me>=0 and player_role==Roster.WIZARD and (not comms.busy()'),(' focus=sim.clamp_map(p)\n following=false',' focus=p.clamp(-sim.Vale.LIMIT,sim.Vale.LIMIT)\n following=false'),('  var pan=input_dir() if not tutorial_paused() and not build_open else Vector2.ZERO','  var pan=input_dir() if not tutorial_paused() and not build_open and not panning and not dragging_map else Vector2.ZERO'))
change('hud',(' if tonics:\n  Tonics.draw(self,a)\n  explain(Rect2(18,78,259,40),"Tonics","Choose one temporary boost. Your four equipped items stay in place.")\n else: explain', ''' if tonics: Tonics.draw(self,a)
 if Roster.click_hero(a.role): explain(Rect2(18,78,259,40),"Build   ·   K","Rank up skills, compare all nine items, or forge your gear.")
 else: explain'''))
change('build_hud',('var status="MAX" if not gate else ("+ Rank" if ready else "Lv %d"%gate)','var status="MAX" if not gate else ("+ Rank" if ready else ("Lv %d"%gate if a.level<gate else "1 point"))'),('"%d points"%a.points','"%d point%s"%[a.points,"" if a.points==1 else "s"]'),(' if h.Roster.click_hero(a.role) and not g.following:', ' if h.Roster.click_hero(a.role) and not g.following and not h.atlas.expanded and not a.get("spell",{}):'))
change('test_motion',(' var opponent=sim.u[4]', ''' var tree=sim.spawn("tree",2,mage.p+Vector2.DOWN*2.)
 var rock=sim.spawn("mountain",2,mage.p+Vector2.DOWN*3.)
 world.render(sim,2,.5)
 var canopy=world.models[tree.id]
 check(canopy.visible and canopy.scale.y>.75 and world.models[rock.id].visible,"Resources between hero and camera stay visible at full size")
 game.look_at_map(Vector2(22,34))
 game.camera(.1)
 world.render(sim,2,.5)
 check(world.point(game.hud.size*.5).distance_to(game.focus)<2.,"Remote camera stays at the inspected location after rendering")
 game.following=true
 game.camera(.1)
 sim.u.erase(tree.id)
 sim.u.erase(rock.id)
 var opponent=sim.u[4]'''))
change('test_map',(' key(KEY_TAB)\n check(g.roster',' key(KEY_T)\n check(g.army==1 and not g.roster,"T cycles King groups")\n key(KEY_T)\n key(KEY_T)\n key(KEY_T)\n key(KEY_TAB)\n check(g.roster'),(' check(g.following,"Space recenters")',''' check(g.following,"Space recenters")
 mouse(Vector2(650,430),MOUSE_BUTTON_MIDDLE)
 e.position=Vector2(710,430)
 e.relative=Vector2(60,0)
 g._unhandled_input(e)
 mouse(e.position,MOUSE_BUTTON_MIDDLE,false)
 check(not g.following and g.focus.x<g.sim.u[0].p.x and g.sim.u[0].goal==before,"Drag the terrain without walking")
 key(KEY_SPACE)'''))
