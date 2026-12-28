from pathlib import Path
p=Path('rts_hud.gd')
s=p.read_text().replace('static func orders(h,sim,a,cam):','''# Keep the order readable across pale paving without drawing a dark
# uninterrupted stripe over the combatants. Only a visible impact near
# the segment can attenuate it. The destination marker stays opaque.
static func route(h,cam,start,end,tint):
 var span=end-start
 var length=span.length()
 if length<1.: return
 var axis=span/length
 var events=[]
 for strike in h.game.world.impacts.bursts:
  var center=cam.unproject_position(strike.pose.origin)
  var radius=clampf(strike.pose.basis.x.length()*h.size.y/h.game.zoom,14.,92.)
  var distance=center.distance_to(Geometry2D.get_closest_point_to_segment(center,start,end))
  if distance>=radius: continue
  events.append(Vector4(center.x,center.y,radius,1.-smoothstep(.38,.93,strike.time)))
 var count=ceili(length/15.)
 for i in count:
  var a=start+axis*(i*15.)
  var b=start+axis*minf(length,i*15.+8.)
  var center=(a+b)*.5
  var opacity=1.
  for event in events:
   var d=center.distance_to(Vector2(event.x,event.y))/event.z
   opacity=minf(opacity,1.-.72*event.w*(1.-smoothstep(.31,1.,d)))
  h.draw_line(a-axis,b+axis,Color(h.INK,.79*opacity),4.3,true)
  h.draw_line(a,b,Color(tint.lightened(.23),opacity),2.2,true)

static func orders(h,sim,a,cam):''')
a=s.index('  # A continuous dark backing')
b=s.index('  if screen.has_point(end):',a)
s=s[:a]+'''  route(h,cam,start+dir*10.,end-dir*12.,tint)
'''+s[b:]
p.write_text(s)
p=Path('hud.gd')
s=p.read_text().replace('   # Keep the centre open so a packed group still shows the horses.\n   for side in [0.,PI]:\n    draw_arc(at,ring,side+.38,side+PI-.38,16,Color("71ffedce"),1.45,true)','''   # Foreshorten the circle with the terrain plane. Leave the upper
   # middle clear for the legs of the unit standing on it.
   var tilt=clampf(absf(cam.global_basis.z.y),.55,1.)
   draw_set_transform(at,0.,Vector2(1.,tilt))
   draw_arc(Vector2.ZERO,ring,.03,PI-.03,22,Color("79ffefde"),1.63,true)
   for angle in [PI+.08,TAU-.68]:
    draw_arc(Vector2.ZERO,ring,angle,angle+.6,6,Color("79ffefae"),1.32,true)
   draw_set_transform(Vector2.ZERO)''')
p.write_text(s)
