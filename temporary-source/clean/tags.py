from pathlib import Path
def read(k): return Path(k+'.gd').read_text()
def save(k,s): Path(k+'.gd').write_text(s)
s=read("hud").replace('func draw_world_labels(sim,a):','''# Use the exact painted rectangle. A raised map pin can be several metres
# from its resource when projected back onto the ground.
var site_pins={}

func pinned_resource(pixel):
 if atlas.expanded or atlas.panel.has_point(pixel) or king_panel_at(pixel): return null
 for id in site_pins:
  if not site_pins[id].has_point(pixel): continue
  var site=game.sim.u.get(id)
  if site and site.hp>0 and site.k in game.sim.SITES: return site
 return null

func draw_world_labels(sim,a):
 site_pins.clear()''')
s=s.replace('if r==3 and not atlas.expanded and game.placement<0 and (b.rich or b.k!="tree"):','if r==3 and not atlas.expanded and game.placement in [-1,Cmd.GATHER] and (b.rich or b.k!="tree"):')
s=s.replace('    if at.y>83 and at.y<bottom-145 and at.x>280 and (at.x<size.x-365 or at.y>260):','''    var visible_pin=at.y>83 and at.y<bottom-145 and at.x>280 and (at.x<size.x-365 or at.y>260)
    if focused(): visible_pin=at.y>114 and at.y<bottom-155 and at.x>20 and at.x<size.x-20 and not atlas.panel.grow(18).has_point(at)
    if visible_pin:''').replace('     draw_rect(Rect2(at.x-18,at.y-18,36,36),GOLD if b.rich else FAINT,false,1.5)','''     var pin=Rect2(at.x-18,at.y-18,36,36)
     site_pins[b.id]=pin
     draw_rect(pin,TEAMS[0] if pin.has_point(pointer) else (GOLD if b.rich else FAINT),false,1.5)''')
s=s.replace('    var site=sim.Vale.closest(sim,game.aim_point())\n    var farm=sim.Pop.field_at(sim,a.t,game.aim_point())','''    var pin=pinned_resource(cursor)
    var site=pin if pin else sim.Vale.closest(sim,game.aim_point())
    var farm=null if pin else sim.Pop.field_at(sim,a.t,game.aim_point())''')
s=s.replace('    var at=cam.unproject_position(game.world.pos(b.p,3.7))','    var at=cam.unproject_position(game.world.pos(b.p,3.7))')
save("hud",s)
s=read('game').replace('  var p=world.point(e.position)\n  if placement>=0','''  var p=world.point(e.position)
  var pin=hud.pinned_resource(e.position)
  if pin and placement==Cmd.GATHER: p=pin.p
  if placement>=0''')
s=s.replace('   if squad_ui.ids.size(): squad_ui.context(self,p,e.shift_pressed)\n   else: issue(Cmd.march(army,e.shift_pressed),p)','''   if pin and squad_ui.worker(self): squad_ui.context(self,pin.p)
   elif squad_ui.ids.size(): squad_ui.context(self,p,e.shift_pressed)
   elif pin: issue(Cmd.GATHER_ONE,pin.p)
   else: issue(Cmd.march(army,e.shift_pressed),p)''')
s=s.replace(' if e.keycode==KEY_Q and not atlas.expanded:\n  issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER)',''' if e.keycode==KEY_Q and not atlas.expanded:
  var pin=hud.pinned_resource(get_viewport().get_mouse_position())
  issue(Cmd.GATHER_ONE if e.shift_pressed else Cmd.GATHER,pin.p if pin else aim_point())''')
save('game',s)
s=read('rts_controls').replace('  context(g,g.aim_point())','  var pin=g.hud.pinned_resource(g.get_viewport().get_mouse_position())\n  context(g,pin.p if pin and worker(g) else g.aim_point())')
save('rts_controls',s)
s=read('rts_hud').replace('  var target=ui.context_target(g,g.world.point(h.pointer))','  var pin=h.pinned_resource(h.pointer) if ui.worker(g) else null\n  var target=pin if pin else ui.context_target(g,g.world.point(h.pointer))')
s=s.replace('  elif b.k=="villager" and sim.u.has(b.job):','  elif b.k=="villager" and sim.u.has(b.job):')
save('rts_hud',s)
s=read('test_king_ui').replace(' var field=sim.u.values()', ''' var gold=sim.u.values().filter(func(b):return b.k==sim.SITES[0] and b.hp>0 and not sim.Vale.guarded(sim,b))[0]
 var pin=Rect2(h.size*.5,Vector2(36,36))
 h.site_pins[gold.id]=pin
 ui.select(g,PackedInt32Array([worker.id]),false)
 mouse(pin.get_center(),2)
 check(worker.job==gold.id,"Raised resource pin dispatches to the deposit instead of the ground behind it")
 h.site_pins.clear()
 var field=sim.u.values()''')
save('test_king_ui',s)
p=Path('README.md');s=p.read_text().replace('**WASD** pans the camera, the wheel zooms and **Space** returns to the castle.', 'Pan with **WASD** or drag with the middle mouse button. The wheel zooms toward the pointer. **Space** returns to the castle.')
s=s.replace('**N** finds the next villager.','''**N** finds the next villager. **Shift + N** cycles idle villagers.
- In the compact HUD, click a resource counter to select its workers. Click again to locate them. The clock selects idle villagers and the wheat with a worker selects farmers. Right-click a floating resource pin to assign selected villagers, or send one worker with no selection.
- The number beside the drag box previews your selection. The cards above the commands show each unit type’s count and combined health. Click a card to isolate that type or **Shift-click** to drop it. Click the selection summary to center the camera on the first unit.''')
s=s.replace('Plain numbers still train or build.', 'Plain numbers still train or build. In the compact HUD, click **+** to save a group and click its number to recall it. **Ctrl-click** overwrites the group or removes it when nothing is selected.')
s=s.replace('Right-click cancels placement. Construction is paid once.', 'The projected footprint turns red when the site, labor or resources are unsuitable. Right-click cancels placement. Construction is paid once.')
p.write_text(s)
