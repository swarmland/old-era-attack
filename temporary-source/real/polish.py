exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('canopy.gdshader',('  if(grain>mix(.32,1.,visibility)) discard;','''  float foreground=smoothstep(.37,.76,-VERTEX.z/hero_depth);
  if(grain>mix(.14,1.,visibility)*mix(.06,1.,foreground)) discard;'''))
edit('arc.gdshader',('  float crease=detailed?smoothstep(.24,.76,texture_set.a):.5;','''  float crease=detailed?smoothstep(.24,.76,texture_set.a):.5;
  // A rolled cuff, saddle stitching and compressed folds follow the
  // glove in object space. Fade fine thread at grazing angles.
  vec2 leather_uv=vec2(local.z+.43*local.x,local.y+.21*local.x);
  float fold=leather_uv.y+.003*sin(leather_uv.x*97.)+.0014*grain;
  float seam=abs(fract(fold*9.6+.14)-.5);
  float aa=min(.22,fwidth(fold)*9.6);
  float thread=1.-smoothstep(.007,.018+aa,abs(seam-.042));
  thread*=smoothstep(-.23,.27,sin(leather_uv.x*646.))*(1.-smoothstep(.009,.04,aa));
  float gather=1.-smoothstep(.009,.049+aa,seam);'''),('  c+=vec3(.49,.336,.213)*(.37*edge+.35*gleam+.16*light)*hide;', '''  c+=vec3(.49,.336,.213)*(.37*edge+.35*gleam+.16*light)*hide;
  if(detailed){
   c*=1.-.52*gather;
   c=mix(c,vec3(.54,.397,.237)*(.51+.53*light),thread*.84);
   c+=env*edge*.094;
  }'''))
edit('lingering.gdshader',(' float rim=length(q)+.55*(n-.5)+.23*(fine-.5);',''' float rim=length(q)+.55*(n-.5)+.23*(fine-.5);
 float ray=sin(15.*atan(q.y,q.x)+n*5.);
 if(layer<.5 && kind<5.5) rim+=ray*.09*smoothstep(.15,.73,length(q));'''),('  float cracks=smoothstep(.61,.72,fine+.12*n);','''  float cracks=smoothstep(.63,.8,fine+.12*n)*smoothstep(.31,.53,rim);
  ash*=.59+.53*smoothstep(.31,.65,rim)+.18*ray;'''),('  ALPHA=fade*.59;', '  ALPHA=fade*.72;'))
edit('gait.gd',('  if event[3]>0.: continue\n  var gap=unit.p.distance_squared_to(event[1])','''  if event[3]>0.:
   # A visible area strike pushes out from its centre. Prefer a
   # directly matched hit when both arrive during the same frame.
   if closest<.64 or not sight.contains(event[1]): continue
   var radial=unit.p-event[1]
   if radial.length_squared()>event[3]*event[3] or radial.is_zero_approx(): continue
   var kick=radial.normalized().rotated(rotation.y)
   impact_side=-kick.x
   impact_depth=-kick.y
   continue
  var gap=unit.p.distance_squared_to(event[1])'''))
edit('test_motion.gd',(' check_first_person(world,sim)\n check_falls(game,actor)',''' game.lens.last_height=.18
 game.camera(.016)
 check(game.lens.horizon_offset>0. and game.lens.horizon_offset<.12,"Small elevation changes settle below the step limit")
 game.lens.last_height=5.
 game.camera(.016)
 check(is_zero_approx(game.lens.horizon_offset),"Large elevation changes reset camera damping")
 check_first_person(world,sim)
 check_falls(game,actor)'''))
edit('.tmp/real/view.gd',('   if j==3 and key=="orders":','   if j==7 and key=="orders":'),('m.hurt(m.u[0],target,24.)','m.hurt(m.u[0],target,target.cap*.36)'))
