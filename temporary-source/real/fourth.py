exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('landscape.gd',('func scree(world):','''func summit_fragments():
 # One shared draw for both spell sites. Keep fragments small and
 # concentrated near the foot of the slope, away from the crown.
 var before=rng.state
 rng.seed=2946
 var s=SurfaceTool.new()
 s.begin(Mesh.PRIMITIVE_TRIANGLES)
 s.set_smooth_group(-1)
 var radius=preload("res://arcana.gd").RANGE
 for i in 28:
  var a=i*2.4
  var ray=Vector3(cos(a),0.,sin(a))
  var center=ray*radius*rangef(.53,.92)
  for j in 7:
   var width=rangef(.13,.37) if j==0 else rangef(.043,.18)
   var p=center+ray*rangef(-.6,.85)+ray.cross(Vector3.UP)*rangef(-.55,.55)
   stone(s,p,width,width*1.36,width*rangef(.84,1.49),a)
 s.generate_normals()
 s.index()
 rng.state=before
 return s.commit()

func scree(world):'''))
edit('world.gd',(' landscape.setup(self)',' landscape.setup(self)\n arcana.fragments=landscape.summit_fragments()'),('field(index,altar,sim.Rescue.RADIUS,sim.Rescue.LIGHT,.9 if carrying else .12,true)','field(index,altar,sim.Rescue.RADIUS,sim.Rescue.LIGHT,.9 if carrying else .12,true,not carrying)'),('func field(index,p,r,col,progress,objective):','func field(index,p,r,col,progress,objective,quiet=false):'),(' obj.material_override.set_shader_parameter("shrine",objective)',' obj.material_override.set_shader_parameter("shrine",objective)\n obj.material_override.set_shader_parameter("quiet",quiet)'))
edit('telegraph.gdshader',('uniform bool shrine=false;','uniform bool shrine=false;\nuniform bool quiet=false;'),(' ALPHA=cut*',' ALPHA=(quiet?.48:1.)*cut*'))
edit('arcana_art.gd',('var peaks={}','var peaks={}\nvar fragments:ArrayMesh'),('   peaks[side].extra_cull_margin=A.HEIGHT','''   peaks[side].extra_cull_margin=A.HEIGHT
   if fragments:
    var chips=world.mesh_node(fragments,Vector3.ZERO,peaks[side])
    chips.extra_cull_margin=A.HEIGHT
    chips.material_override=mat.duplicate()
    chips.material_override.set_shader_parameter("fragmented",true)'''),('  node.mesh.material.set_shader_parameter("count",tunnels.size())','''  var count=tunnels.size()
  node.mesh.material.set_shader_parameter("count",count)'''),('  node.mesh.material.set_shader_parameter("passages",tunnels)','''  node.mesh.material.set_shader_parameter("passages",tunnels)
  if fragments:
   var chips=node.get_child(0)
   chips.visible=world.detail>=2
   chips.material_override.set_shader_parameter("count",count)
   chips.material_override.set_shader_parameter("passages",tunnels)'''))
edit('summit.gdshader',('uniform float radius;', 'uniform bool fragmented=false;\nuniform float radius;'),(' VERTEX.y=height*slope*slope;', ' VERTEX.y=height*slope*slope+(fragmented?VERTEX.y:0.);'),(' slope_normal=normalize(vec3(gradient.x,1.,gradient.y));',''' slope_normal=normalize(vec3(gradient.x,1.,gradient.y));
 if(fragmented) slope_normal=normalize(NORMAL+.47*slope_normal);'''),('local.y*.47+local.x*.076','local.y*.117+local.x*.032'),(' rock*=mix(vec3(.48,.42,.39),vec3(1.44,1.33,1.15),joint);',''' rock*=mix(vec3(.78,.72,.68),vec3(1.19,1.14,1.03),joint);
 rock*=mix(vec3(.74,.75,.76),vec3(1.13,1.1,1.),rubble);'''),(' ALBEDO=mix(mix(rock',' ALBEDO=mix(mix(rock'),(' NORMAL=mat3(VIEW_MATRIX)*normalize(mix(n,axis,.66*snow));',''' if(fragmented) ALBEDO=rock*vec3(.71,.68,.63);
 NORMAL=mat3(VIEW_MATRIX)*normalize(mix(n,axis,.66*snow));'''))
edit('.tmp/real/view.gd',('   m.hurt(m.u[0],m.u[7],999999.)\n   m.winner=0','''   m.crowns[0].fort.ready=true
   var fort=m.crowns[1].fort
   m.u[fort.gate].hp=0.
   for guard in fort.watch: m.u[guard].hp=0.
   m.u[0].p=m.u[7].p
   m.hurt(m.u[0],m.u[7],999999.)
   print("final ",m.winner," king ",m.king_alive(1))'''))
