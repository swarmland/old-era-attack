from pathlib import Path
s=Path('.tmp/roost/wing.shader').read_text().replace('(.62*settled','(.27*settled').replace('vec3(.39,.312,.238)','vec3(.49,.447,.367)').replace('1.-.61*UV2.x','1.-.51*UV2.x').replace('vec3(.827,.896,.902)','vec3(.935,.962,1.015)').replace('.14+.32*copper','.07+.21*copper').replace('vec3(.066,.083,.101)*spec*pow(1.-polish,1.58)*(.63+1.81*rim)','vec3(.17,.193,.226)*spec*pow(1.-polish,1.35)*(.73+1.46*rim)').replace('float density=UV2.y<-.5?2.24:1.36','float density=UV2.y<-.5?1.94:1.04').replace('h+=.017*relief/density','h+=.033*relief/density').replace('1.+1.33*length(gradient)','1.+.79*length(gradient)').replace('vec3(.28,.181,.09)','vec3(.43,.287,.15)').replace('  polish=clamp(polish+.08*patina,.31,.78);','''  // Cool highlights across raised scales, ochre in the folded throat.
  float glint=pow(max(0.,dot(sky,normalize(vec3(.39,.83,.22)))),18.);
  glow+=vec3(.245,.235,.21)*glint*(1.-polish)*cavity;
  polish=clamp(polish+.08*patina,.31,.78);''').replace(' // Diffuse bounce',''' if(type==5. || type==10.){
  float jawline=1.-smoothstep(3.8,4.25,p.y);
  float belly=1.-smoothstep(.36,1.69,p.y+.5*abs(p.x));
  float throat=smoothstep(.9,1.95,p.z)*(1.-smoothstep(3.65,4.26,p.y));
  float pale=UV2.y<-.5?jawline:max(belly,throat*(1.-smoothstep(.34,1.18,abs(p.x))));
  c+=pale*vec3(.156,.112,.064)*(.41+.66*grain);
 }
 // Diffuse bounce''')
Path('wyrm.gdshader').write_text(s)
