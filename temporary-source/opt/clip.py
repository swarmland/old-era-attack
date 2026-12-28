from pathlib import Path
p=Path('world.gd')
s=p.read_text().replace(' var strategy_bounds=Rect2()',''' # The opaque fog ends at 178 m. Use a conservative border beyond it
 # for shadows, oversized scenery and interpolated actors. In hero view
 # the top ray also hits ground, so most of the valley is out of frame.
 var bounds=Rect2()
 var clipped=not menu''').replace('  strategy_bounds=Rect2(corner,point(screen)-corner).abs().grow(32.)','''  bounds=Rect2(corner,point(screen)-corner).abs().grow(32.)
 elif clipped:
  var eye_xz=Vector2(cam.position.x,cam.position.z)
  bounds=Rect2(eye_xz,Vector2.ZERO).grow(211.)
  if Roster.click_hero(role) or eagle:
   # A 46 degree follow lens tilted down 37 degrees. Include the
   # tallest roof and every caster within the shadow distance.
   var size=cam.get_viewport().get_visible_rect().size
   var ray=cam.project_ray_normal(Vector2.ZERO)
   if ray.y<-.07:
    var span=Vector2(ray.x,ray.z).length()*cam.position.y/-ray.y
    bounds=Rect2(eye_xz,Vector2.ZERO).grow(maxf(86.,span+32.))''').replace(' for b in units:\n  if b.hp<=0 and b.t!=t and not models.has(b.id): continue',''' for b in units:
  var existing=models.get(b.id)
  if b.hp<=0 and b.t!=t and not existing: continue
  var outside=clipped and not bounds.has_point(b.p)
  if outside and existing and b.id>=Roster.SIZE and not b.has("royal"):
   if existing.visible: existing.visible=false
   if existing.has_meta("instanced"): existing.remove_meta("instanced")
   continue''').replace('  if models.has(b.id) and models[b.id].get_meta("variant")!=visual_variant:\n   models[b.id].queue_free()\n   models.erase(b.id)\n  if not models.has(b.id):','''  if existing and existing.get_meta("variant")!=visual_variant:
   existing.queue_free()
   existing=null
  if not existing:''').replace('   models[b.id]=node\n  var n = models[b.id]\n  if cutaway and not strategy_bounds.has_point(b.p):','''   models[b.id]=node
   existing=node
  var n=existing
  if outside:''')
p.write_text(s)
