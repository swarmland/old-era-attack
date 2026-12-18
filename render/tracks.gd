extends RefCounted
# World-aligned pressure field shared by both grass LODs and the meadow.
# Rebuild only from the current bounded footprint pool. No readback.
const SIZE=256
const SPAN=48.
const LEVELS=8
const DIRECTIONS=8
const MAX_STAMPS=192
const RECOVERY=11.
# Position, brush type and expiry. This bounded ground history outlives
# the short airborne dust pool without adding meshes or scene nodes.
var stamps:Array[Vector4]=[]
var elapsed=0.
var field=Image.create(SIZE,SIZE,false,Image.FORMAT_RGBA8)
var map:ImageTexture
var brushes=[]
var origin=Vector2.ZERO
var active=false
var wait=0.

func setup(world):
 # Build directional tread brushes once. The footprint pool stores the
 # brush index, so aging and camera changes still take one blit per mark.
 for kind in 2:
  var width=7 if kind else 5
  for direction in DIRECTIONS:
   var angle=direction*TAU/DIRECTIONS
   for step in LEVELS:
    var brush=Image.create(width,width,false,Image.FORMAT_RGBA8)
    for y in width:
     for x in width:
      var d=(Vector2(x+.5,y+.5)*2./width-Vector2.ONE).rotated(angle)
      # Spread the displaced turf around a planted foot. Overlapping
      # passes compress the remaining grass between successive steps.
      var sole=Vector2(d.x*1.32,(d.y+.1)*.87)
      var press=1.-smoothstep(.27,.97,sole.length())
      var toe=Vector2((d.x-.08)*2.45,(d.y-.33)*1.15)
      var scuff=.61*(1.-smoothstep(.08,.63,toe.length()))
      var pressure=maxf(press,scuff)*(1.-float(step)/LEVELS)
      brush.set_pixel(x,y,Color(1.,1.,1.,pressure))
    brushes.append(brush)
 field.fill(Color.BLACK)
 map=ImageTexture.create_from_image(field)
 for mat in world.cover_materials:
  mat.set_shader_parameter("track_map",map)
  mat.set_shader_parameter("track_span",SPAN)

func stamp(at,mounted,yaw=0.):
 if stamps.size()>=MAX_STAMPS: stamps.pop_front()
 var facing=posmod(roundi(yaw*DIRECTIONS/TAU),DIRECTIONS)
 stamps.append(Vector4(at.x,at.z,int(mounted)*DIRECTIONS+facing,elapsed+RECOVERY))

func update(world,dt):
 elapsed+=dt
 while not stamps.is_empty() and stamps.front().w<=elapsed: stamps.pop_front()
 var show=not stamps.is_empty() and world.pasture.distant.visible
 if active!=show:
  active=show
  for mat in world.cover_materials: mat.set_shader_parameter("show_tracks",show)
  wait=0.
 if not active: return
 wait-=dt
 if wait>0.: return
 wait=.066
 var center=world.pasture.position
 origin=Vector2(center.x,center.z).snapped(Vector2.ONE*SPAN/SIZE)-Vector2.ONE*SPAN*.5
 field.fill(Color.BLACK)
 for e in stamps:
  var xy=(Vector2(e.x,e.y)-origin)*(SIZE/SPAN)
  if xy.x<0. or xy.y<0. or xy.x>=SIZE or xy.y>=SIZE: continue
  var age=clampf(1.-(e.w-elapsed)/RECOVERY,0.,1.)
  var brush=brushes[int(e.z)*LEVELS+mini(LEVELS-1,int(age*age*LEVELS))]
  var size=brush.get_size()
  field.blend_rect(brush,Rect2i(Vector2i.ZERO,size),Vector2i(xy)-size/2)
 map.update(field)
 for mat in world.cover_materials: mat.set_shader_parameter("track_origin",origin)
