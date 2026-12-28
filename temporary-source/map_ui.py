s=open('.tmp/map_before/hud.gd').read().replace('var game','var game\nvar atlas=preload("res://tactical_map.gd").new(self)')
s=s[:s.index(' var map_at')]+s[s.index(' for b in sim.u.values():'):]
s=s[:s.index('  var pos = map_at')]+'''  if b.k in sim.SITES: continue
  var c = TEAMS[b.t] if b.id!=a.id else Color.WHITE
'''+s[s.index('  var p = game.world.pos'):]
s=s.replace(' if a.blind>0:', ' atlas.draw()\n if a.blind>0:')
s=s.replace(' frame(18,19,236,64)',' frame(18,18,259,49)').replace(' label(32,45,game.mode.to_upper()+"    /    "+str(sim.humans.size())+"  OF  8  HUMAN",15,GOLD,bold)',' label(32,49,game.mode.to_upper()+"    "+str(sim.humans.size())+" / 8",16,GOLD,bold)').replace('label(32,68,"Esc   ·   Leave match",15,FAINT)','label(161,49,"Esc   Leave",15,FAINT)')
s=s.replace('frame(18,96,278,398)','frame(18,79,278,415)').replace('frame(18,92,259,128)','frame(18,79,259,122)')
s=s.replace('label(32,119,"SHOP    /    %dg     ·     %d/4"%[a.gold,a.items.size()],16,GOLD,bold)','label(32,107,"Armory",21,IVORY,title)\n  label(174,106,"%d gold"%a.gold,17,GOLD,bold)').replace('label(32,148,"1   Power        2   Vitality",16)','label(32,135,"1  Power       2  Vitality",16)').replace('label(32,174,"3   Blast radius     ·    60g each",16)','label(32,161,"3  Blast radius     ·    60g each",16)').replace('label(32,202,"  ".join(a.items) if a.items else "Slots empty",13,FAINT)','label(32,186,"  ".join(a.items) if a.items else "4 slots available",13,FAINT)')
s=s.replace(' if b.hp<=0 or not game.world.models.has(b.id): continue',' if b.hp<=0 or not game.world.models.has(b.id): continue')
s=s.replace('  if q.y<70 or q.y>bottom-134: continue','  if q.y<90 or q.y>bottom-134: continue')
open('hud.gd','w').write(s)
s=open('.tmp/map_before/game.gd').read().replace('var marker = 0.', 'var marker = 0.\nvar dragging_map=false\nvar suppress_fire=false')
s=s.replace('func reset(msg=""):', '''func set_map(open):
 hud.atlas.expanded=open
 hud.atlas.layout()
 dragging_map=false
 if me>=0 and me%4 in [1,2]:
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE if open else Input.MOUSE_MODE_CAPTURED
  suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func reset(msg=""):
 set_map(false)''')
s=s.replace('func input_dir():','func input_dir():\n if hud.atlas.expanded: return Vector2.ZERO')
s=s.replace(' return world.point(get_viewport().get_mouse_position())',''' var cursor=get_viewport().get_mouse_position()
 if hud.atlas.bounds.has_point(cursor): return sim.clamp_map(hud.atlas.unproject(cursor))
 return world.point(cursor)''')
s=s.replace('func issue(i):\n var p = aim_point()', '''func issue(i,p=aim_point()):''')
s=s.replace('  if mode!="menu": reset()', '  if hud.atlas.expanded: set_map(false)\n  elif mode!="menu": reset()')
s=s.replace(' if sim.winner>=0: return\n if e is InputEventMouseMotion', ''' if sim.winner>=0: return
 if e is InputEventKey and e.pressed and not e.echo and e.keycode==KEY_M:
  set_map(not hud.atlas.expanded)
  return
 if e is InputEventMouseButton and not e.pressed and e.button_index==1:
  dragging_map=false
  suppress_fire=false
 var atlas=hud.atlas
 if atlas.expanded or me%4 in [0,3]:
  if e is InputEventMouseMotion and dragging_map:
   focus=sim.clamp_map(atlas.unproject(e.position))
   return
  if e is InputEventMouseButton and e.pressed:
   if atlas.bounds.has_point(e.position):
    var p=sim.clamp_map(atlas.unproject(e.position))
    if me%4==3 and e.button_index==1:
     focus=p
     dragging_map=true
    elif me%4 in [0,3] and e.button_index in [1,2]:
     issue(10,p)
    elif me%4==3 and e.button_index in [4,5]:
     zoom=clampf(zoom+(3 if e.button_index==5 else -3),16,61)
    return
   if atlas.panel.has_point(e.position) or atlas.expanded:
    if e.button_index==1: set_map(not atlas.expanded)
    return
 if atlas.expanded: return
 if e is InputEventMouseMotion''')
s=s.replace('   var fire = Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)','   var fire = not hud.atlas.expanded and not suppress_fire and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)')
s=s.replace(' camera(dt)\n if me>=0:', ' if hud.atlas.expanded and sim.winner>=0: set_map(false)\n camera(dt)\n if me>=0:')
open('game.gd','w').write(s)
