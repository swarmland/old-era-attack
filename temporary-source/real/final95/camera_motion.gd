extends RefCounted
var pending_zoom=0.
var zoom_anchor=Vector2.ZERO
var scope_fov=75.
var pan_speed=Vector2.ZERO
var horizon_offset=0.
var last_height=INF
var follow_lift=1.

func scroll_map(zoom,button,anchor):
 pending_zoom=clampf(zoom+pending_zoom+(3 if button==5 else -3),16.,88.)-zoom
 zoom_anchor=anchor

func pan_camera(g,dt):
 var input=g.input_dir() if not (g.tutorial_paused() or g.build_open or g.panning or g.dragging_map) else Vector2.ZERO
 # Ease starts and direction changes, stop immediately for precise placement.
 pan_speed=pan_speed.lerp(input,1.-exp(-19.*dt)) if input!=Vector2.ZERO else Vector2.ZERO
 return pan_speed

func update(g,dt):
 var cam = g.world.cam
 # Both hero views look down at the terrain. Give the thin
 # ground layers more depth precision and clip distant fogged geometry.
 var follows=g.me>=0 and (g.eagle or g.Roster.click_hero(g.sim.u[g.me].role))
 cam.near=.5 if follows else .05
 cam.far=192. if g.me>=0 else 4000.
 cam.projection=Camera3D.PROJECTION_PERSPECTIVE
 cam.fov=52
 if g.me<0:
  cam.position=g.world.Isles.CITY_SHIFT+Vector3(-69.4+sin(g.elapsed*.12)*1.1,11.2,10)
  cam.look_at(g.world.Isles.CITY_SHIFT+Vector3(-85,3.3,-5))
  return
 var a = g.sim.u[g.me]
 g.world.damage.sample(a,g.sim.clock,dt,g.tutorial_paused() or (g.options and g.mode=="solo"))
 var base = Vector3(a.p.x,g.sim.Arcana.elevation(g.sim.crowns,a.p),a.p.y)
 if a.role==g.Roster.SHOOTER and not g.eagle:
  var target_fov=(26. if a.weapon==1 else 54.) if a.scope and a.hp>0 else 75.
  scope_fov=lerpf(scope_fov,target_fov,1.-exp(-29.*dt))
  if absf(scope_fov-target_fov)<.02: scope_fov=target_fov
  cam.fov=scope_fov
  cam.rotation=Vector3(g.pitch,g.yaw,0)
  # Soften small elevation changes without delaying a teleport or aiming.
  if absf(last_height-base.y)<.45:
   horizon_offset=clampf(horizon_offset+last_height-base.y,-.12,.12)*exp(-19.*dt)
  else: horizon_offset=0.
  last_height=base.y
  cam.position=base+Vector3.UP*(g.FPS.eye(a)+horizon_offset)
  g.world.damage.camera(cam,a,base,g.pitch,g.yaw)
 elif follows:
  last_height=INF
  # North stays up. All four screen corners hit the ground even at max zoom.
  g.hero_distance=lerpf(g.hero_distance,g.hero_zoom,1.-exp(-14.*dt))
  var pan=pan_camera(g,dt)
  if pan!=Vector2.ZERO: g.look_at_map(g.focus+pan*dt*g.hero_distance*2.)
  if g.following: g.focus=a.p
  else: base=Vector3(g.focus.x,g.sim.Arcana.elevation(g.sim.crowns,g.focus),g.focus.y)
  g.world.following=g.following
  # At close zoom leave room above the hero for casting and approaching
  # units. Preserve the wider view when inspecting distant ground.
  var close=1.-smoothstep(10.5,19.,g.hero_distance)
  follow_lift=1. if g.following else follow_lift*exp(-18.*dt)
  cam.fov=46.-2.*close
  cam.rotation=Vector3(-g.HERO_ANGLE,0,0)
  cam.position=base+Vector3.UP*(.85+.61*close*follow_lift)+cam.basis.z*g.hero_distance
 else:
  if pending_zoom!=0.:
   var step=pending_zoom if absf(pending_zoom)<.01 else pending_zoom*(1.-exp(-22.*dt))
   pending_zoom-=step
   g.zoom+=step
   g.focus=g.sim.clamp_map(g.focus-zoom_anchor*step)
  if not g.tutorial_paused(): g.focus=g.sim.clamp_map(g.focus+pan_camera(g,dt)*dt*g.zoom*1.08)
  else: g.focus=g.focus.lerp(a.p,minf(1,dt*12))
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  # The farthest visible ground at maximum zoom lies within 100 m.
  # A kilometre-scale frustum loses the moving shadows on WebGL.
  cam.far=112.
  cam.size=g.zoom
  cam.position=g.world.pos(g.focus)+Vector3(0,35.5,33.5)
  cam.look_at(g.world.pos(g.focus))
