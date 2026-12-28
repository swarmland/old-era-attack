exec(open('.tmp/real/change57.py').read().split('edit("collapse.gd"')[0])
edit("world.gd",("var meadow\n","var meadow\nvar ground_cover=[]\n"))
edit("landscape.gd",(" world.pasture.build(paths,noise_map)"," world.pasture.build(paths,noise_map)\n world.ground_cover=[world.meadow,world.pasture.paint,world.blade_material]"),(" paint.set_shader_parameter(\"fade_end\",28.)"," world.ground_cover.append(paint)\n paint.set_shader_parameter(\"fade_end\",28.)"),(' s.set_material(material("field"))',' var paint=material("field")\n world.ground_cover.append(paint)\n s.set_material(paint)'))
p=Path("tracks.gd")
p.write_text(p.read_text().replace('[world.pasture.paint,world.meadow]','world.ground_cover'))
edit("impacts.gd",("for paint in [world.meadow,world.pasture.paint]:","for paint in world.ground_cover:"))
edit("field.gdshader",("uniform float fade_end=38.;",'''#include "res://tracks.gdshaderinc"
uniform int burn_count;
uniform vec4 burns[4];
uniform float fade_end=38.;'''),(' tint+=green*vec3(.046,.066,.023)*(1.-bend*.52);',''' tint+=green*vec3(.046,.066,.023)*(1.-bend*.52);
 float pressed=pressure_at(p.xz);
 VERTEX.y*=1.-pressed*.91;
 tint*=1.-pressed*.37;
 // Scatter meshes use nonuniform instance scales. Convert the soil
 // depth into blade space so even short tufts sit below the bowl.
 for(int i=0;i<burn_count;i++){
  if(burns[i].w<=0.) continue;
  vec2 delta=p.xz-burns[i].xy;
  float d=dot(delta,delta)*burns[i].z;
  if(d>2.25) continue;
  float singe=burns[i].w*(1.-smoothstep(.38,1.91,d+.27*variation));
  float flatten=burns[i].w*(1.-smoothstep(.24,1.09,d+.13*variation));
  VERTEX.y=mix(VERTEX.y,-.21/max(.01,length(MODEL_MATRIX[1].xyz)),flatten);
  tint=mix(tint,tint*vec3(.55,.29,.15),singe);
 }'''))
edit('pasture.gdshader',('   VERTEX.y=mix(VERTEX.y,-.038,pressure);\n   charred=max(charred,pressure);','''   VERTEX.y=mix(VERTEX.y,-.19,pressure);
   float singe=burns[i].w*(1.-smoothstep(.46,1.92,d+.46*(tuft-.5)));
   charred=max(charred,singe);'''))
edit("test_graphics.gd",('  "enamel","lingering",','  "enamel","field","lingering",'),(' check(fx.bowls.x==1.', ''' check(world.ground_cover.size()==5 and world.ground_cover.all(func(mat): return mat.get_shader_parameter("burn_count")==1 and mat.get_shader_parameter("track_map")==fx.tracks.map),"Meadow, pasture, litter, tufts and ferns share impact and stride data")
 check(fx.bowls.x==1.'''))
