from pathlib import Path
p=Path('world.gd')
s=p.read_text().replace('var overhead_cover=false','var overhead_cover=false\nvar strategy_bounds=Rect2()')
s=s.replace(' var overhead_batch=cam.size>=',''' # The King looks north from a fixed angle. Include a generous border
 # for canopy, shadow casters, terrain height and interpolated poses.
 if cutaway:
  var screen=cam.get_viewport().get_visible_rect().size
  var corner=point(Vector2.ZERO)
  strategy_bounds=Rect2(corner,point(screen)-corner).abs().grow(32.)
 var overhead_batch=cam.size>=''')
s=s.replace('  var n = models[b.id]\n','''  var n = models[b.id]
  if cutaway and not strategy_bounds.has_point(b.p):
   if n.visible: n.visible=false
   if n.has_meta("instanced"): n.remove_meta("instanced")
   continue
''')
p.write_text(s)
p=Path('tactical_map.gd')
s=p.read_text().replace(' for b in actors:\n  if b.k=="dragon"', ''' # Compact-map troop dots are only a few pixels wide. Coalesce dots
 # that cover the same pixel, preserving team and selection indicators.
 var dots={}
 for b in actors:
  if b.k=="dragon"''')
s=s.replace('  if a.role==3 and game.squad_ui.ids.has(b.id):\n   ring(p,6*s,GOLD,1.4)','''  var selected=a.role==3 and game.squad_ui.ids.has(b.id)
  if not expanded and b.k in ["soldier","archer","scout","cavalry","villager"]:
   var pixel=Vector3i(roundi(p.x),roundi(p.y),b.t+3*int(selected))
   if dots.has(pixel): continue
   dots[pixel]=true
  if selected: ring(p,6*s,GOLD,1.4)''')
p.write_text(s)
