from pathlib import Path
def edit(f,a,b):
 p=Path(f)
 s=p.read_text()
 assert s.count(a)==1,(f,a)
 p.write_text(s.replace(a,b))
edit("gait.gd","var previous_hp=-1.","var previous_hp=-1.\nvar before_hit=-1.")
edit("gait.gd","  previous_hp=-1.\n  momentum","  previous_hp=-1.\n  before_hit=-1.\n  momentum")
edit("gait.gd","func sample_hit(unit,dt):",'''# Keep the just-lost interval visible through the first stagger beat.
# A second strike starts from the remaining trail, never from full health.
func damage_trail(hp):
 if hit_time>=.65 or hp>=before_hit: return hp
 return lerpf(before_hit,hp,smoothstep(.19,.65,hit_time))

func sample_hit(unit,dt):''')
edit("gait.gd"," if unit.hit>last_hit:\n  hit_time=0.",""" if unit.hit>last_hit:
  before_hit=damage_trail(previous_hp) if previous_hp>unit.get("hp",previous_hp) else -1.
  hit_time=0.""")
edit("hud.gd","  bar(q.x-w/2,q.y,w,3 if compact else 5,b.hp/b.cap,c)",'''  var thickness=4 if compact else 5
  bar(q.x-w/2,q.y,w,thickness,b.hp/b.cap,c)
  var model=game.world.models.get(b.id)
  if model is preload("res://gait.gd") and model.hit_time<.65:
   var remaining=bar_width(w,b.hp/b.cap)
   var loss=bar_width(w,model.damage_trail(b.hp)/b.cap)-remaining
   if loss>.5:
    var ember=Color("fff3bc").lerp(Color("dc7735"),smoothstep(.05,.46,model.hit_time))
    box(q.x-w/2+remaining,q.y,loss,thickness,ember)''')
edit('test_motion.gd',' var small=rig.impact_strength',''' check(rig.damage_trail(97.)==100.,"Health bar remembers the exact lost interval")
 check(rig.damage_trail(103.)==103.,"Healing never shows a negative damage segment")
 var small=rig.impact_strength''')
edit('test_motion.gd',' check(rig.inertia.length()<.001,"Braking settles at rest")',''' check(rig.damage_trail(97.)==97.,"The health trail clears after recovery")
 check(rig.inertia.length()<.001,"Braking settles at rest")''')
edit("impacts.gd","tracks.stamp(at,mounted)","tracks.stamp(at,mounted,yaw)")
edit("tracks.gd","const LEVELS=8","const LEVELS=8\nconst DIRECTIONS=8")
p=Path("tracks.gd")
s=p.read_text()
a=s.index(" for kind in 2:")
b=s.index(" field.fill(Color.BLACK)")
s=s[:a]+''' # Build directional tread brushes once. The footprint pool stores the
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
      var sole=Vector2(d.x*1.72,d.y+.1)
      var press=1.-smoothstep(.2,.85,sole.length())
      var toe=Vector2((d.x-.08)*2.45,(d.y-.33)*1.15)
      var scuff=.61*(1.-smoothstep(.08,.63,toe.length()))
      var pressure=maxf(press,scuff)*(1.-float(step)/LEVELS)
      brush.set_pixel(x,y,Color(1.,1.,1.,pressure))
    brushes.append(brush)
'''+s[b:]
p.write_text(s)
edit("tracks.gd","func stamp(at,mounted):","func stamp(at,mounted,yaw=0.):")
edit("tracks.gd"," stamps.append(Vector4(at.x,at.z,float(mounted),elapsed+RECOVERY))",""" var facing=posmod(roundi(yaw*DIRECTIONS/TAU),DIRECTIONS)
 stamps.append(Vector4(at.x,at.z,int(mounted)*DIRECTIONS+facing,elapsed+RECOVERY))""")
edit('test_graphics.gd',' check(field.field.get_pixelv(sample).r>.9,',''' var toe=field.brushes[field.DIRECTIONS*field.LEVELS]
 var turned=field.brushes[(field.DIRECTIONS+2)*field.LEVELS]
 check(toe.get_pixel(3,5).r>toe.get_pixel(5,3).r and turned.get_pixel(3,5).r<turned.get_pixel(5,3).r,"Bent turf follows the direction of the hoof")
 check(field.field.get_pixelv(sample).r>.9,'''.replace('.r>', '.a>').replace('.r and','.a and').replace('.r<','.a<').replace('.r,"Bent','.a,"Bent'))
