extends RefCounted
const Roster=preload("res://sim/roster.gd")
var pending_zoom=0.
var zoom_anchor=Vector2.ZERO
var slope_anchor=Vector2.INF
var anchor_height=0.
var anchor_focus=Vector2.INF
var scope_fov=75.
var pan_speed=Vector2.ZERO
var horizon_offset=0.
var last_height=INF
var follow_lift=1.
var ridge_pitch=0.
var ridge_width=0.
var ridge_lead=0.
var wall_pitch=0.
var map_pitch=0.
var cast_offset=Vector2.ZERO
var cast_goal=Vector2.ZERO
var cast_hold=0.
var cast_distance=0.
var cast_pullback=0.

# The camera always looks north. Test the two permanent curtains
# south of the focal point in the local coordinates of either city.
# Use the inside edge of the parapet to leave room for the hero's feet.
func curtain_pitch(fort,p):
 var local=p-fort.Isles.offset(0 if p.x<0. else 1)
 var x=absf(local.x)
 var flank=maxf(fort.FRONT-x,x-fort.REAR)
 if flank>=3.: return 0.
 var gap=-fort.WIDTH-local.y
 if gap< -1.5: gap+=2.*fort.WIDTH
 if gap< -1.5 or gap>=16.: return 0.
 var blend=(1.-smoothstep(.5,3.,flank))*smoothstep(-1.5,-.3,gap)
 # Approach the wall gradually and cap the angle shy of vertical.
 return minf(deg_to_rad(81.),atan2(6.1,maxf(.1,gap-1.25)))*blend

# Only the local caster's committed target can pull the frame. Keep the
# focal point through the impact, then ease back without moving the cursor.
func frame_cast(a,following,near_party,dt,cam,distance):
 if not following or a.role!=Roster.WIZARD or a.hp<=0.:
  cast_goal=Vector2.ZERO
  cast_offset=Vector2.ZERO
  cast_hold=0.
  cast_pullback=0.
  cast_distance=0.
  return Vector3.ZERO
 var spell=a.get("spell")
 if spell and spell.has("q"):
  var gap=spell.q-a.p
  # Leave nearby casts centred and keep the hero inside the middle half.
  var edge=Vector2(maxf(0.,absf(gap.x)-3.6)*signf(gap.x),maxf(0.,gap.y-1.8))
  cast_goal=(edge*.78).limit_length(1.91)
  # On narrow screens even this lead can leave the cast at the edge.
  # Project the remaining lateral displacement through the active lens.
  var screen=cam.get_viewport().get_visible_rect().size
  var half_angle=tan(deg_to_rad(cam.fov)*.5)*screen.aspect()
  var depth=distance-gap.y*cam.basis.z.z
  var required=absf(gap.x-cast_goal.x)/(.78*half_angle)
  cast_distance=clampf(required-depth,0.,4.5)
  cast_hold=.31
 else:
  cast_hold=maxf(0.,cast_hold-dt)
  if cast_hold==0.:
   cast_goal=Vector2.ZERO
   cast_distance=0.
 var rate=7. if cast_hold>0. else 5.
 cast_offset=cast_offset.lerp(cast_goal,1.-exp(-rate*dt))
 cast_pullback=lerpf(cast_pullback,cast_distance,1.-exp(-rate*dt))
 return (Vector3(cast_offset.x,0.,cast_offset.y)+cam.basis.z*cast_pullback)*near_party

func scroll_map(zoom,button,anchor):
 pending_zoom=clampf(zoom+pending_zoom+(3 if button==5 else -3),16.,88.)-zoom
 zoom_anchor=anchor
 slope_anchor=Vector2.INF

# The height difference between focus and cursor contributes to screen
# position on a hill. Solve the projected vertical offset at the new zoom.
func anchor_slope(g,axis):
 var tile=g.world.pos(slope_anchor)
 var focus=g.focus
 var previous=0.
 var previous_error=0.
 for i in 6:
  var error=(tile-g.world.pos(focus)).dot(axis)-anchor_height*g.zoom
  if absf(error)<.0001: break
  var gradient=-axis.z
  if i>0 and absf(focus.y-previous)>.00001:
   gradient=maxf(.08,(error-previous_error)/(focus.y-previous))
  previous=focus.y
  previous_error=error
  focus.y-=error/gradient
 g.focus=g.sim.clamp_map(focus)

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
 if g.me<0 or follows or g.sim.u[g.me].role==Roster.SHOOTER: map_pitch=0.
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
  # Ease down toward the party at close range. Keep the top ray at
  # least four degrees below horizontal throughout the zoom arc.
  # One wheel step returns the previous tactical framing. Blend over
  # the zoom animation rather than snapping pitch at the threshold.
  var near_party=1.-smoothstep(g.HERO_DISTANCE,g.HERO_DISTANCE+2.,g.hero_distance)
  # When the ground rises toward the lens, a rank standing behind
  # the hero can completely hide them. Look over the near shoulder
  # and widen the frame while keeping the same focus and zoom.
  var pitch_goal=0.
  var lead_goal=0.
  if g.following and close>0.:
   var near_height=g.sim.Arcana.elevation(g.sim.crowns,a.p+Vector2(0.,2.))
   pitch_goal=close*smoothstep(0.,.7,near_height)*smoothstep(-.54,.89,near_height-base.y)
   # Leave headroom for a rider approaching from further uphill.
   # Measure the ground a rank beyond the hero, never individual units.
   if base.y>.0:
    var uphill=g.sim.Arcana.elevation(g.sim.crowns,a.p-Vector2(0.,4.))
    lead_goal=close*smoothstep(.0,.8,base.y)*smoothstep(.76,2.34,uphill-base.y)
  ridge_lead=lerpf(ridge_lead,lead_goal,1.-exp(-7.*dt))
  ridge_pitch=lerpf(ridge_pitch,pitch_goal,1.-exp(-7.*dt))
  ridge_width=lerpf(ridge_width,smoothstep(.3,2.8,base.y)*follow_lift,1.-exp(-9.*dt))
  var clearance=close*(.58*ridge_width+.42*ridge_pitch)
  # A steep reverse slope projects several ranks into the same row.
  # Increase clearance only at close range while following the hero.
  var overlook=ridge_pitch*ridge_width*close
  cam.fov=46.-2.*close-6.*near_party+6.*clearance+5.*overlook
  cam.rotation=Vector3(-lerpf(g.HERO_ANGLE,deg_to_rad(23.5),near_party)-deg_to_rad(32.)*ridge_pitch-deg_to_rad(3.)*clearance-deg_to_rad(17.)*overlook,0,0)
  # Looking down the falling side of a summit compresses the rear
  # ranks against the skyline. Show their footing without adding pitch
  # on the reverse slope, where the near shoulder already lifts the lens.
  var downhill=maxf(0.,ridge_width-1.54*ridge_pitch)*close
  cam.rotation.x-=deg_to_rad(5.)*downhill
  # Preserve space for the front rank as well as the rider on
  # the crest. Dolly along the lens axis to keep the target fixed.
  var ridge_distance=2.24*downhill+1.52*ridge_lead
  # Let the framing settle towards the front rank except where the
  # far bank rises sharply enough to put their opponents out of view.
  base.y+=1.02*ridge_lead-1.1*downhill
  var wall_goal=curtain_pitch(g.sim.Fort,a.p) if g.following else 0.
  wall_pitch=lerpf(wall_pitch,wall_goal,1.-exp(-dt*(19. if wall_goal>wall_pitch else 9.)))
  cam.rotation.x=minf(cam.rotation.x,-wall_pitch)
  # In inspection mode the centre ray should meet the selected ground
  # point. Remove the entire framing offset, including its base height.
  base+=frame_cast(a,g.following,near_party,dt,cam,g.hero_distance)
  cam.position=base+Vector3.UP*((.85+.61*close+.12*near_party)*follow_lift)+cam.basis.z*(g.hero_distance+ridge_distance)
 else:
  # A new focus from the minimap or a shortcut supersedes zoom.
  if g.focus!=anchor_focus or not g.world.arcana.crowns: slope_anchor=Vector2.INF
  var zooming=pending_zoom!=0.
  var pan=pan_camera(g,dt) if not g.tutorial_paused() else Vector2.ZERO
  if zooming:
   if g.world.arcana.crowns and zoom_anchor!=Vector2.ZERO and not slope_anchor.is_finite():
    slope_anchor=g.focus+zoom_anchor*g.zoom
    anchor_height=(g.world.pos(slope_anchor)-g.world.pos(g.focus)).dot(cam.basis.y)/g.zoom
   var step=pending_zoom if absf(pending_zoom)<.01 else pending_zoom*(1.-exp(-22.*dt))
   pending_zoom-=step
   g.zoom+=step
   g.focus=g.sim.clamp_map(g.focus-zoom_anchor*step)
  if not g.tutorial_paused(): g.focus=g.sim.clamp_map(g.focus+pan*dt*g.zoom*1.08)
  else: g.focus=g.focus.lerp(a.p,minf(1,dt*12))
  cam.projection=Camera3D.PROJECTION_ORTHOGONAL
  # The farthest visible ground at maximum zoom lies within 100 m.
  # A kilometre-scale frustum loses the moving shadows on WebGL.
  cam.far=112.
  cam.size=g.zoom
  # Lift the sight line over the near shoulder of a visible peak.
  # Rotate about the focus so the centre ray stays on the same ground.
  var focus=g.world.pos(g.focus)
  var angle=0.
  if g.world.arcana.crowns and g.zoom<53.:
   var far_y=g.world.arcana.height(g.focus-Vector2(0.,3.))
   var near_y=g.world.arcana.height(g.focus+Vector2(0.,2.))
   var grade=smoothstep(.14,1.68,near_y-far_y)
   angle=deg_to_rad(24.)*grade*(1.-smoothstep(29.,53.,g.zoom))
  map_pitch=lerpf(map_pitch,angle,1.-exp(-8.*dt))
  var arm=Vector3(0,35.5,33.5).rotated(Vector3.RIGHT,-map_pitch)
  # The lens can settle later than the zoom. Keep the cursor anchored
  # until the pitch has caught up, including the last fraction of a step.
  if slope_anchor.is_finite():
   if pan!=Vector2.ZERO or g.panning or g.dragging_map or g.tutorial_paused():
    slope_anchor=Vector2.INF
   else:
    anchor_slope(g,arm.cross(Vector3.RIGHT).normalized())
    anchor_focus=g.focus
    if not zooming and absf(map_pitch-angle)<.0001: slope_anchor=Vector2.INF
    focus=g.world.pos(g.focus)
  cam.position=focus+arm
  cam.look_at(focus)
