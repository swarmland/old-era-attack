from pathlib import Path
p=Path('footprints.gdshader')
s=p.read_text().replace('  float t=min(1.,seconds*1.72);\n  p.xz+=t*vec2(.36+.29*seed,.35*seed-.19);\n  p.y+=.08+t*(.45+.36*seed);\n  p+=mat3(INV_VIEW_MATRIX)*vec3(q*(.17+t*.42)*(.87+.27*mounted)*(1.-step(.59,seconds)),0.);','''  // A heavy puff breaks off behind the heel before the finer dust
  // drifts with the breeze. Both share the footprint transform.
  float plume=step(1.5,layer);
  float life=mix(.39,.87,plume);
  float t=min(1.,seconds/life);
  vec2 forward=MODEL_MATRIX[2].xz;
  vec2 side=MODEL_MATRIX[0].xz;
  float loose=fract(seed*19.73);
  float spread=mix(.12,.31,plume);
  p.xz-=forward*(.06+(.18+.21*mounted+.19*loose)*t*(2.-t));
  p.xz+=side*(loose-.5)*spread*(1.+t)+vec2(.41,.13)*seconds*plume;
  p.y+=.08+mix(.19*sin(t*PI),(.47+.26*seed)*sqrt(t),plume);
  float birth=smoothstep(.015,.12,seconds);
  float extent=mix(.154+.19*t,.21+.47*t,plume)*(.84+.28*mounted+.23*loose);
  vec2 sheet=q*vec2(extent,extent*mix(.56,.82,plume))*birth;
  if(seconds>=life) sheet=vec2(0.);
  p+=mat3(INV_VIEW_MATRIX)*vec3(sheet,0.);''').replace('  ALBEDO=mix(vec3(.72,.57,.36),vec3(.79,.715,.59),stone);\n  ALPHA=(.68+.35*mounted)*smoothstep(.16,.7,grit)*(1.-smoothstep(.11,1.,edge))*(1.-smoothstep(.09,.59,seconds));','''  float plume=step(1.5,layer);
  float drift=texture(noise_map,UV*.17+vec2(seed,.19*seconds)).r;
  float puff=smoothstep(.21,.64,.48*grit+.52*drift);
  float fade=1.-smoothstep(.12,mix(.39,.87,plume),seconds);
  vec3 dust=mix(vec3(.53,.381,.231),vec3(.94,.79,.54),puff);
  ALBEDO=mix(dust,vec3(.77,.72,.63),stone);
  ALPHA=(.84+.13*mounted)*puff*(1.-smoothstep(.03,1.,edge))*fade*(1.-.42*stone);''')
p.write_text(s)
p=Path('impacts.gd')
s=p.read_text().replace('cards(2,preload("res://footprints.gdshader")','cards(3,preload("res://footprints.gdshader")')
p.write_text(s)
p=Path('test_graphics.gd')
s=p.read_text().replace(' var field=fx.tracks',' check(fx.prints_mesh.mesh.surface_get_array_len(0)==18,"The tread, heel puff and windblown dust use one footprint instance")\n var field=fx.tracks')
p.write_text(s)
p=Path('.tmp/real/capture.cjs')
p.write_text(p.read_text().replace("process.argv[2]===\'commandfight67\'?", "process.argv[2]==='commandfight68'?'/kicks.gd':process.argv[2]==='commandfight67'?"))
p=Path('.tmp/real/dispatch.gd')
s=p.read_text().replace('   print("FX ",','''   var ages=g.world.impacts.prints.map(func(step): return g.world.impacts.print_clock-step.start)
   print("PRINTS ",ages.size()," recent ",ages.filter(func(age): return age<.87).size())
   print("FX ",''')
Path('.tmp/real/kicks.gd').write_text(s)
