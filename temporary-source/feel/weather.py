exec(open('.tmp/feel/edit.py').read().split("edit('gait")[0])
edit('impacts.gd',('var bursts=[]','''const SCARS=[0,0,8,16]
var scars=[]
var ground_marks:MultiMesh
var smoke:MultiMesh
var stacks=0
var bursts=[]'''),(' cloud=batch(world,variant',''' var wisps=cards(5,preload("res://lingering.gdshader"),noise)
 ground_marks=batch(world,wisps,SCARS.back())
 smoke=batch(world,wisps,24)
 cloud=batch(world,variant'''),('func emit(pool','''func start_smoke():
 stacks=0

func chimney(at,size,seed,kind,opacity):
 if stacks>=smoke.instance_count: return
 smoke.set_instance_transform(stacks,Transform3D(Basis.from_scale(Vector3.ONE*size),at))
 smoke.set_instance_custom_data(stacks,Color(0.,seed,kind,opacity))
 stacks+=1

func building_smoke(node,b):
 var seed=fposmod(b.id*.618034,1.)
 # Local offsets match the two pots defined by Architecture.hall().
 if b.k=="armory":
  for z in [-.225,.225]:
   chimney(node.transform*Vector3(-1.,5.47,z),.73,seed+z,6,.42)
 var damage=1.-smoothstep(.09,.62,b.hp/maxf(b.cap,1.))
 if damage<=.01: return
 var bounds=node.mesh.get_aabb()
 var top=bounds.get_center()+Vector3.UP*bounds.size.y*.16
 chimney(node.transform*top,1.38,seed,7,damage*.93)

func scorch(world,at,radius,style):
 if style not in [Style.FIRE,Style.FROST] or radius<1.: return
 if world.Isles.region(at)<0 or preload("res://vale.gd").submerged(at): return
 var center=world.pos(at,.042)
 var size=clampf(radius*.84,.8,3.6)
 for mark in scars:
  if mark.pose.origin.distance_squared_to(center)<.68:
   mark.time=0.
   mark.style=style
   mark.pose.basis=Basis.from_scale(Vector3.ONE*size)
   return
 emit(scars,Transform3D(Basis.from_scale(Vector3.ONE*size),center),Color.WHITE,style,4.8)

func emit(pool'''),('  wakes.clear()','  wakes.clear()\n  scars.clear()'),('    emit(bursts,pose,e[2],style,duration)','    emit(bursts,pose,e[2],style,duration)\n    if tier>=2: scorch(world,e[1],radius,style)'),(' animate(bursts,cloud',''' smoke.visible_instance_count=stacks if tier>=2 and not menu else 0
 animate(scars,ground_marks,SCARS[tier],dt)
 animate(bursts,cloud'''),(' illuminate(tier,world.dragon_mouth,heat)',''' illuminate(tier,world.dragon_mouth,heat)
 scatter(world)'''))
p=Path("impacts.gd")
p.write_text(p.read_text()+'''
# One scattering volume, driven by the strongest nearby light. Use the
# existing depth pass so walls between the camera and the light occlude it.
func scatter(world):
 var post=world.daylight.mesh.material
 var best=0.
 var chosen
 for light in lights:
  if not light.visible: continue
  var weight=light.light_energy/(9.+world.cam.position.distance_squared_to(light.position))
  if weight>best:
   best=weight
   chosen=light
 if not chosen:
  post.set_shader_parameter("glow",Vector4.ZERO)
  return
 var p=chosen.position
 post.set_shader_parameter("glow",Vector4(p.x,p.y,p.z,chosen.omni_range*.68))
 var tint=chosen.light_color
 post.set_shader_parameter("glow_color",Vector3(tint.r,tint.g,tint.b)*chosen.light_energy*.065)
''')
edit('daylight.gdshader',('uniform int samples=12;', '''uniform vec4 glow;
uniform vec3 glow_color;
uniform int samples=12;'''),(' // Gentle highlight rolloff',''' // Integrate a soft sphere along the visible portion of each ray.
 // The King's orthographic rays have independent origins.
 if(glow.w>.0){
  vec3 axis=mix(normalize(p),vec3(0.,0.,-1.),ortho);
  vec3 start=vec3(p.xy*ortho,0.);
  vec3 delta=(VIEW_MATRIX*vec4(glow.xyz,1.)).xyz-start;
  float along=dot(axis,delta);
  vec3 radial=delta-axis*along;
  float spread=max(0.,1.-dot(radial,radial)/(glow.w*glow.w));
  float half_span=glow.w*sqrt(spread);
  float segment=min(length(p-start),along+half_span)-max(0.,along-half_span);
  col+=glow_color*spread*spread*max(segment,0.)/(2.*glow.w);
 }
 // Gentle highlight rolloff'''))
