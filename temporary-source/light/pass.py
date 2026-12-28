from pathlib import Path
def patch(name,*pairs):
 p=Path(name)
 s=p.read_text()
 for a,b in pairs:
  assert a in s, a
  s=s.replace(a,b)
 p.write_text(s)
patch('landscape.gd',('var vault','var skyline\nvar vault'),(' vault=Surfaces',' skyline=Surfaces.read("res://art/surfaces/horizon.png")\n vault=Surfaces'),(' if path in ["meadow","horizon"]: m.set_shader_parameter("vault",vault)',''' if path in ["meadow","horizon","water"]:
  m.set_shader_parameter("vault",vault)
  m.set_shader_parameter("skyline",skyline)'''),(' for tile in [Rect2(-20,-66,54,11)]:\n  var step=.45',' for tile in [Rect2(-22,-68,44,22)]:\n  var step=.15'),('3. if tile.size.y==43 else 6.','.96'),(' sea.material_override=material("water")',' sea.material_override=material("water")\n world.ocean=sea.material_override'),(' env.ambient_light_energy=.59',' env.ambient_light_energy=.49'),('Color("ffdaac")','Color("ffe1bb")'),('sun.light_energy=.68','sun.light_energy=.78'),('env.fog_depth_begin=22','env.fog_depth_begin=14'),('env.fog_depth_curve=1.36','env.fog_depth_curve=1.16'))
patch('world.gd',('var range_map','var ocean:ShaderMaterial\nvar range_map'),(' detail=level',' detail=level\n ocean.set_shader_parameter("chop",level>=2)'),(' enamel.set_shader_parameter("vault",landscape.vault)',' enamel.set_shader_parameter("vault",landscape.vault)\n enamel.set_shader_parameter("skyline",landscape.skyline)'))
patch('sky_light.gdshaderinc',('uniform sampler2D vault','uniform sampler2D skyline : repeat_enable,filter_linear_mipmap;\nuniform sampler2D vault'),(' return mix(sky,vec3(.964,.86,.738),haze*.49);',''' sky=mix(sky,vec3(.924,.854,.786),haze*.44);
 // Distant ranges are a cylindrical projection shared with water and metals.
 float elevation=d.y/max(.001,length(d.xz));
 if(elevation<.42){
  vec4 peaks=textureLod(skyline,vec2(u-.2127,clamp(1.-elevation/.42,.002,.998)),lod+.35);
  float air=.27+.54*(1.-smoothstep(.0,.075,elevation));
  sky=mix(sky,peaks.rgb,peaks.a*(1.-air));
 }
 return sky;'''))
patch('range.gdshaderinc',('xz/vec2(460.8,384.)+.5','(xz+vec2(22.,68.))/vec2(44.,22.)'),('smoothstep(42.,61.,p.y+cliff*16.+grit*7.-sun*5.)*smoothstep(.29,.62,ledge)','smoothstep(11.,19.,p.y+cliff*3.+grit*3.-sun*2.5)*smoothstep(.23,.59,ledge)'),('vec3(.32,.338,.38),vec3(.55,.464,.36)','vec3(.235,.248,.27),vec3(.48,.413,.35)'),('smoothstep(3.,16.,p.y+grit*5.)','smoothstep(.3,6.,p.y+grit*2.)'),('haze*.79+.23*inversion','haze*.68+.13*inversion'))
for s in ('ridge.gdshader','ridge_low.gdshader'):
 patch(s,('*.0' if False else '*114.-1.','*30.-.16'))
patch('ridge.gdshader',('point*.157','point*.239'),('point.y-11.-grain*4.','point.y-5.-grain*4.'),('mist*.23','mist*.14'))
patch('daylight.gdshader',(' if(!terrain_rays || ray.y<.005 || ray.y>.91) return base;', ''' if(!terrain_rays || ray.y<.005 || ray.y>.91) return base;
 // Limit the expensive ray march to the actual den, including approach from sea.
 vec2 delta=vec2(0.,-57.)-origin.xz;
 float along=max(0.,dot(delta,ray.xz)/max(.01,dot(ray.xz,ray.xz)));
 if(length(delta-ray.xz*along)>25.) return base;'''),('at.y>114.', 'at.y>30.'),('*114.-1.', '*30.-.16'),(' if(abs(wp.y)>.048) return color;',''' bool ocean=terrain_rays && abs(wp.y+.75)<.035 && -p.z<100.;
 if(!ocean && abs(wp.y)>.048) return color;'''),('if(!river && !spring)', 'if(!ocean && !river && !spring)'),(' float weight=(spring?1.', ' float weight=(spring||ocean?1.'),(' float hit=0.;',''' if(ocean) weight*=.74*(1.-smoothstep(55.,98.,-p.z));
 float hit=0.;'''),('if(sample_pos.z>-.1) break;', 'if(sample_pos.z>-.1 || sample_pos.z< -150.) break;'),('if(gap>.51+.17*t) break;', 'if(gap>.51+.17*t || (ocean && t<.24)) break;'),('col=mix(vec3(l),col,.81);','col=mix(vec3(l),col,.79);'))
patch('citadel.gdshaderinc',('abs(p-vec2(293.,-156.)*sign(p.x))','abs(q-vec2(86.,0.))'))
patch('impacts.gd',(' m.custom_aabb=AABB(Vector3(-130,-12,-85),Vector3(260,40,170))',' var half=preload("res://archipelago.gd").EXTENT*.5+Vector2.ONE*16.\n m.custom_aabb=AABB(Vector3(-half.x,-12,-half.y),Vector3(half.x*2,40,half.y*2))'))
