extends RefCounted
var chests={}
var clouds=[]
var orbs=[]

func crate(world):
 var root=Node3D.new()
 world.add_child(root)
 for i in 6:
  var box=BoxMesh.new()
  box.size=[Vector3(1.12,.53,.68),Vector3(1.17,.15,.73),Vector3(.09,.72,.76),Vector3(.09,.72,.76),Vector3(.32,.08,.78),Vector3(.08,.32,.78)][i]
  var part=world.mesh_node(box,Vector3([0.,0.,-.42,.42,0.,0.][i],[.29,.65,.38,.38,.33,.33][i],0.),root)
  part.material_override=world.mat([Color("59372b"),Color("96603c"),Color("c79343"),Color("c79343"),Color("4de2d0"),Color("4de2d0")][i])
  if i>=4: part.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 return root

func sphere(world,pool,index,cloud):
 if index==pool.size():
  var mesh=SphereMesh.new()
  mesh.radial_segments=16
  mesh.rings=8
  var node=world.mesh_node(mesh,Vector3.ZERO)
  node.material_override=world.mat(Color("687785"))
  node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  if cloud:
   node.mesh=QuadMesh.new()
   var fog=ShaderMaterial.new()
   fog.shader=preload("res://render/shaders/veil_smoke.gdshader")
   fog.set_shader_parameter("phase",float(index)*3.7)
   node.material_override=fog
  else: node.material_override.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
  pool.append(node)
 pool[index].visible=true
 return pool[index]

func draw(world,sim,me):
 var observer=sim.u.get(me)
 var fog_count=0
 var orb_count=0
 for chest in chests.values(): chest.visible=false
 if observer and observer.role==1:
  for site in sim.u.values():
   if not sim.Gear.cache(site) or site.p.distance_squared_to(observer.p)>48.*48.: continue
   if observer.get("caches",{}).get(site.id,0.)>sim.clock: continue
   if not chests.has(site.id): chests[site.id]=crate(world)
   var chest=chests[site.id]
   chest.visible=true
   chest.position=world.pos(sim.Gear.chest_point(site))
 for s in sim.strikes:
  if not observer or (sim.strike_team(s)!=observer.t and not world.in_sight(s.p)): continue
  var t=clampf(1.-(s.ends-sim.clock)/s.duration,0.,1.)
  if s.get("cloud",false):
   var fade=smoothstep(0.,.05,t)*(1.-smoothstep(.87,1.,t))
   for i in (4 if world.detail<2 else 8):
    var cloud=sphere(world,clouds,fog_count,true)
    fog_count+=1
    var offset=Vector2.from_angle(i*2.4+t*1.5)*(.52*s.r if i else 0.)
    cloud.position=world.pos(s.p+offset,1.3+.55*sin(i*5.+t*8.))
    cloud.scale=Vector3.ONE*s.r*(1.65 if i else 2.15)*(.4+.6*fade)
    cloud.material_override.set_shader_parameter("opacity",fade)
  elif s.has("orb") and s.has("origin"):
   var orb=sphere(world,orbs,orb_count,false)
   orb_count+=1
   var f=minf(1.,t*1.4)
   var height=1.55*(1.-f)+9.*f*(1.-f)+.36*absf(sin(maxf(0.,t-.714)*11.))
   orb.position=world.pos(s.origin.lerp(s.p,f),height+.17)
   orb.scale=Vector3.ONE*(.34+.07*sin(40.*t))
   orb.material_override.albedo_color={2:Color.ORANGE_RED,3:Color.LIGHT_CYAN,6:Color.SLATE_GRAY}[s.orb]
 for i in range(fog_count,clouds.size()): clouds[i].visible=false
 for i in range(orb_count,orbs.size()): orbs[i].visible=false
