p='tactical_map.gd'
s=open('.tmp/ui/'+p).read()
layer=open('.tmp/ui/layer').read().replace('var name=["Northwest","Northeast","Southwest","Southeast"][i]','var name=("North" if b.p.y<0 else "South")+("west" if b.p.x<0 else "east")').replace('y+542','y+536').replace('y+566','y+559').replace('y+609','y+586').replace(' if a.role==3: hud.label(x+4,y+634,"Click a row to inspect",15,PAPER,hud.bold)','')
s=s.replace('func draw():',layer+'func draw():').replace(' draw_units(a)\n rally_flags(a)',' if expanded and water_view: water_layer(a)\n else: draw_units(a)\n rally_flags(a)')
s=s.replace('  draw_legend(a)','''  if not water_view: draw_legend(a)
  var switch=switch_rect()
  var hover=switch.has_point(hud.get_local_mouse_position())
  hud.draw_rect(switch,Color("24475a") if hover else hud.PANEL)
  hud.draw_rect(switch,WATER if water_view else hud.LINE,false,1.)
  hud.keycap(switch.position.x+8,switch.position.y+7,"L",WATER)
  hud.label(switch.position.x+42,switch.position.y+24,"Battlefield" if water_view else "Water",16,PAPER,hud.bold)''')
s=s.replace('  hud.label(x+380,y+44,hover_text if hover_text!="" else details,16,GOLD if hover_text!="" else MUTED,hud.bold)','''  if water_view: details="Water sources   /   "+("Click a spring row to inspect" if a.role==3 else "Select a spring and rally your team")
  var summary=hover_text if hover_text!="" else details
  var font_size=16
  while font_size>12 and hud.bold.get_string_size(summary,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x>panel.size.x-660: font_size-=1
  hud.label(x+368,y+44,summary,font_size,GOLD if hover_text!="" else MUTED,hud.bold)''')
open(p,'w').write(s)
p='game.gd'
s=open('.tmp/ui/'+p).read().replace(' hud.atlas.expanded=open',' hud.atlas.expanded=open\n if not open: hud.atlas.water_view=false')
s=s.replace('func set_roster(open):','''func toggle_water():
 var active=hud.atlas.expanded and hud.atlas.water_view
 set_map(true)
 hud.atlas.water_view=not active

func set_roster(open):''')
s=s.replace(' if hud.atlas.bounds.has_point(cursor): return sim.clamp_map',' var spring=hud.atlas.spring_at(cursor)\n if spring: return spring.p\n if hud.atlas.bounds.has_point(cursor): return sim.clamp_map')
s=s.replace('func rally_at(cursor):\n if hud.atlas.bounds','func rally_at(cursor):\n var spring=hud.atlas.spring_at(cursor)\n if spring: issue(sim.Bots.RALLY,spring.p)\n elif hud.atlas.bounds')
s=s.replace(' if studying_map():\n  if e is InputEventMouseButton',''' if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_L and not studying_map():
  toggle_water()
  return
 if studying_map():
  if e is InputEventMouseButton''')
s=s.replace('   if atlas.bounds.has_point(e.position):','''   if atlas.expanded:
    if e.button_index==1 and atlas.switch_rect().has_point(e.position):
     toggle_water()
     return
    var spring=atlas.spring_at(e.position)
    if spring and not atlas.bounds.has_point(e.position):
     if e.button_index==1 and me%4==3:
      focus=spring.p
      set_map(false)
     elif e.button_index==MOUSE_BUTTON_MIDDLE: rally_at(e.position)
     return
   if atlas.bounds.has_point(e.position):''')
s=s.replace('   if atlas.bounds.has_point(cursor): issue(12 if e.shift_pressed else 0,atlas.unproject(cursor))','''   var spring=atlas.spring_at(cursor)
   if spring: issue(12 if e.shift_pressed else 0,spring.p)
   elif atlas.bounds.has_point(cursor): issue(12 if e.shift_pressed else 0,atlas.unproject(cursor))''')
open(p,'w').write(s)
