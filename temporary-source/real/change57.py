from pathlib import Path
def edit(file,*edits):
 p=Path(file)
 s=p.read_text()
 for a,b in edits:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
edit("collapse.gd",("center.y=lerpf(center.y,.349,tip)","center.y=lerpf(center.y,.284,tip)"),(" var basis=roll*horse_start.basis.slerp(Basis.IDENTITY,buckle)",""" # Roll over the shoulder first. Let the neck and head settle a
 # fraction later than the ribs instead of rotating as one solid piece.
 var settle=smoothstep(.57,.98,t)
 var basis=Basis(Vector3.RIGHT,.047*settle)*roll*horse_start.basis.slerp(Basis.IDENTITY,buckle)"""))
edit("ejecta.gd",("const BANKS=80","const BANKS=80\nconst FLOOR_SECTORS=32"),(" mesh.generate_normals()", """ # The shallow bowl extends under the raised inner bank. Its two
 # radial bands share the same draw as the flying soil.
 for i in FLOOR_SECTORS:
  var a=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/FLOOR_SECTORS)
  var b=Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/FLOOR_SECTORS)
  mesh.set_uv2(Vector2(6.,.5))
  for v in [Vector3.ZERO,b*.21,a*.21,a*.21,b*.21,b*.46,a*.21,b*.46,a*.46]:
   mesh.set_uv(Vector2(v.x,v.z))
   mesh.add_vertex(v)
 mesh.generate_normals()"""))
edit("impacts.gd",("var terrain_heat=Vector4.ZERO","var terrain_heat=Vector4.ZERO\nvar bowls=Vector4.ZERO"),
(" terrain_burns.resize(4)"," terrain_burns.resize(4)\n bowls=Vector4.ZERO"),
("  # A cold surface","""   if e.pose.origin.y<.045 and e.time/e.rate>=.27 and e.time<.94:
    bowls[i]=1.
  # A cold surface"""),
(' world.meadow.set_shader_parameter("burn_heat",terrain_heat)',' world.meadow.set_shader_parameter("bowls",bowls)\n world.meadow.set_shader_parameter("burn_heat",terrain_heat)'),
('func render(world,events,dt,menu,tier):','''# Encode a persistent compression footprint per bank. Both endpoints
# of the horse axis come from the same frame as the contact shadow.
func press_bank(mark,mounts):
 if not mounts or mark.tint.a>=.999 and mark.has("pressed"): return
 var size=mark.pose.basis.x.length()
 for pair in mounts:
  var center=(pair[0]+pair[1])*.5-mark.pose.origin
  var weight=pair[2]
  if absf(center.y)>1.1 or center.length_squared()>pow(size*.86+1.4,2.): continue
  if mark.has("pressed") and mark.tint.a>=weight: continue
  var axis=pair[1]-pair[0]
  mark.tint=Color(.5+center.x*.1,.5+center.z*.1,atan2(axis.z,axis.x)/TAU+.5,weight)
  mark.pressed=true

func render(world,events,dt,menu,tier):'''),
('   mark.rate=1./life','   mark.erase("pressed")\n   mark.tint=Color.WHITE\n   mark.rate=1./life'),
(' var settled=0\n for e in scars:', ''' shade_terrain(world)
 var settled=0
 for index in scars.size():
  var e=scars[index]'''),
('  clods.set_instance_custom_data(settled,Color(e.time,e.seed,e.style,e.time/e.rate))','''  press_bank(e,world.formation.fallen_mounts)
  clods.set_instance_color(settled,e.tint if e.has("pressed") else Color(0.,0.,0.,0.))
  var slot=scars.size()-1-index
  var bowl=bowls[slot] if slot<terrain_count else 0.
  clods.set_instance_custom_data(settled,Color(e.time,e.seed,bowl,e.time/e.rate))'''),
(' clods.visible_instance_count=settled\n shade_terrain(world)',' clods.visible_instance_count=settled'))
edit("meadow.gdshader",("uniform vec4 burn_heat;","uniform vec4 burn_heat;\nuniform vec4 bowls;"),("  if(d>1.96) continue;","""  if(d>1.96) continue;
  // Only a matching opaque bowl can open a patch of ground.
  if(bowls[i]>.5 && d<.1444) discard;"""))
edit("ejecta.gdshader",(" if(layer>=2.){",""" float scale=length(MODEL_MATRIX[0].xyz);
 if(layer>5.5){
  float r=length(soil.xz);
  float form=smoothstep(.24,.46,seconds)*(1.-smoothstep(.57,.94,age));
  float depth=mix(.055,.0,smoothstep(.09,.415,r))*form;
  VERTEX.y=(-.042-.002)/scale-depth;
  NORMAL=normalize(vec3(-soil.x*.54*form,1.,-soil.z*.54*form));
  hot=1.-smoothstep(.32,2.45,seconds);
  if(INSTANCE_CUSTOM.z<.5) VERTEX=vec3(0.);
 }else if(layer>=2.){"""),(" NORMAL.xz=rot*NORMAL.xz;", """ NORMAL.xz=rot*NORMAL.xz;
 if(COLOR.a>.001 && layer<5.5){
  float heading=(COLOR.b-.5)*TAU;
  vec2 axis=vec2(cos(heading),sin(heading));
  vec2 delta=VERTEX.xz*scale-(COLOR.rg-.5)*10.;
  float gap=length(delta-axis*clamp(dot(delta,axis),-.84,.84));
  float pressure=COLOR.a*(1.-smoothstep(.46,1.04,gap));
  float rested=layer>=2.?1.:smoothstep(.42,.89,seconds);
  VERTEX.y=mix(VERTEX.y,min(VERTEX.y,-.039/scale),pressure*rested);
 }"""),(" if(layer>=2.){\n  float top",""" if(layer>5.5){
  float rim=smoothstep(.19,.4,length(soil.xz));
  float flakes=smoothstep(.33,.76,fleck+.31*(crack-.5));
  ALBEDO=mix(vec3(.103,.084,.065),vec3(.271,.244,.206),flakes)*(.64+.32*rim);
  EMISSION=hot*vec3(1.06,.163,.012)*smoothstep(.69,.91,fleck)*crack;
 }else if(layer>=2.){
  float top"""))
edit('test_graphics.gd',('==bank_start+80*24','==bank_start+80*24+Earth.FLOOR_SECTORS*9'),(' var ignition=fx.terrain_burns[0].z',' var ignition=fx.terrain_burns[0].z\n check(fx.bowls.x==0.,"No hole opens in the terrain during ignition")'),(' check(ignition>',' check(fx.bowls.x==1.,"Displaced soil exposes a recessed floor")\n check(ignition>'),(' check(fx.clods.visible_instance_count==0,"Replacement frost',' check(fx.bowls==Vector4.ZERO,"Frost restores the ground under a previous fire")\n check(fx.clods.visible_instance_count==0,"Replacement frost'))
