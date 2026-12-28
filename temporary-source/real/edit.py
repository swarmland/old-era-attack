def edit(f,*changes):
 s=open(f).read()
 for a,b in changes:
  assert a in s,a
  s=s.replace(a,b)
 open(f,'w').write(s)
edit('architecture.gd',('func scaffold(lifts):','''func scaffold(lifts):
 # Offcuts and staged masonry are consumed as each lift goes up.
 for i in range(4-lifts):
  for j in 3:
   var x=-2.39-.154*j
   var base=Vector3(x,.072+.129*i,-.38+.083*sin(i+j))
   timber(base-Vector3.BACK*.94,base+Vector3.BACK*(.86+.16*cos(i-j)),.13,.139)
 for i in range(4-lifts):
  for j in range(4-i):
   box("a99385",2.44,i*.198,(j-1.5)*.42,.39,.196,.404,.052*sin(j+i))'''))
edit('world.gd',('var shade = PlaneMesh.new()', '''var shade = PlaneMesh.new()
var skirts={}

func foundation_skirt(node,kind):
 if not skirts.has(kind):
  var half=Vector2(2.,1.6)
  var patch=PlaneMesh.new()
  patch.size=half*2.+Vector2.ONE*4.6
  var paint=ShaderMaterial.new()
  paint.shader=preload("res://foundation_skirt.gdshader")
  paint.set_shader_parameter("half_span",half)
  paint.set_shader_parameter("working",kind=="foundation")
  paint.set_shader_parameter("noise_map",plinth_grain)
  Surfaces.bind(paint,"soil","res://art/surfaces/"+Surfaces.MAPS.soil+"_diff_1k.jpg")
  paint.render_priority=-4
  patch.material=paint
  skirts[kind]=patch
 var pad=mesh_node(skirts[kind],Vector3.UP*.023,node)
 pad.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 pad.visibility_range_end=85.
'''),('   node.set_meta("variant",visual_variant)','''   if b.get("blueprint",b.k) in Architecture.HALLS:
    foundation_skirt(node,"foundation" if b.k=="foundation" else "hall")
   node.set_meta("variant",visual_variant)'''),('  if menu and b.k in formation.TROOPS and not b.has("royal"): formation.contact(n,b.k in ["cavalry","scout"])\n',''),('   if batchable:\n    formation.contact(n,b.k in ["cavalry","scout"])','   if b.k in formation.TROOPS and not b.has("royal"): formation.contact(n,b.k in ["cavalry","scout"])\n   if batchable:'))
edit('canopy.gdshader',('  NORMAL=normalize(NORMAL*sign(dot(NORMAL,up)+.0001)+.48*up);','''  // Distinct sprays catch the light even when their cards share a normal.
  vec3 spray_axis=mat3(VIEW_MATRIX)*vec3(leaf.r-leaf.b,value-.41,leaf.g-leaf.b);
  NORMAL=normalize(NORMAL*sign(dot(NORMAL,up)+.0001)+.33*up+.69*spray_axis);'''),('(.085+pow(glow,4.)*.56)*openness','(.125+pow(glow,4.)*.42)*openness+vec3(.026,.034,.041)*(1.-openness)'))
edit('pasture.gdshader',('  float height=cover*','''  // Vary heights across tussocks and interrupt even rows in grazed patches.
  float tuft=textureLod(noise_map,p*.17+vec2(.37,.25),1.).r;
  float patch_height=mix(.38,1.29,smoothstep(.23,.7,tuft+.19*(grain-.5)));
  float height=patch_height*cover*'''),('  leaf=mix(leaf,vec3(.96,.806,.466),head*.85);','''  leaf*=mix(vec3(1.13,.99,.85),vec3(.81,.91,.87),tuft);
  leaf=mix(leaf,vec3(.96,.806,.466),head*.85);'''))
edit('landscape.gd',('env.fog_depth_begin=14','env.fog_depth_begin=8'),('env.fog_depth_curve=1.16','env.fog_depth_curve=1.39'),('env.ambient_light_energy=.535','env.ambient_light_energy=.49'),('sun.light_energy=.78','sun.light_energy=.86'))
edit('daylight.gdshader',('float range_fade=1.-smoothstep(50.,92.,-p.z);','float range_fade=1.-smoothstep(54.,96.,-p.z);'),('min(.405,.153*sum','min(.49,.186*sum'),(' col=mix(vec3(l),col,.84);',' col=mix(vec3(l),col,.77);'),(' col=col*(1.09-.09*col);',' col=col*(1.065-.085*col);'))
edit('enamel.gdshader',('  base*=.31+1.43*rock;', '''  // Break the identical outlines of consecutive sunlit battlements.
  float runoff=texture(noise_map,ground*.11+vec2(.22,.31)).r;
  float crust=smoothstep(.49,.73,runoff*.61+grain*.39);
  base*=mix(vec3(1.04,1.,.95),vec3(.63,.69,.615),crust*.76);
  base*=.31+1.43*rock;'''),('  base*=.37+1.55*texture(cliff_diff,map_uv).rgb;', '''  vec3 mineral=texture(cliff_diff,map_uv).rgb;
  float fault=texture(noise_map,vec2(p.x+p.z,p.y*3.4+p.x*.51)*.27).r;
  base*=(.18+1.98*mineral)*(.67+.56*fault);'''))
