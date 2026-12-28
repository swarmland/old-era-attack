from pathlib import Path
s=Path('.tmp/wyrm2/iron.shader').read_text()
s=s.replace('float h=.0021*dust+.005*grain;', 'float h=.0016*dust+.002*grain;').replace('3.71,6.68','3.71,6.27')
s=s.replace('  float arc=fold*weight*(.58+.25*smoothstep(.1,4.,reach));','  float arc=fold*weight*(.356+.364*smoothstep(.1,4.,reach));')
s=s.replace('  VERTEX.y-=fold*weight*(.34+.72*span);','''  VERTEX.y-=fold*weight*(.23+.51*span);
  VERTEX.z-=fold*weight*1.23;''')
s=s.replace('  float u=dot(', '  float u=dot(').replace(' 6.68-', ' 6.27-')
s=s.replace('vec2(.135,.099)','vec2(.116,.082)').replace('vec3(.94,.18,.048)*thin*(.21+.48*back+.11*fury)','vec3(.97,.255,.073)*thin*(.35+.55*back+.11*fury)')
s=s.replace('  c*=.53;', '  c*=.33;')
s=s.replace('  c*=.79+.24*grain+.064*rings+.038*striae;', '''  float rimline=pow(.5+.5*rings,4.);
  c+=vec3(.068,.053,.041)*(1.-t);
  c*=.83+.24*grain+.162*rimline+.068*striae;
  glow+=c*rim*.32;''')
s=s.replace('  vec3 q=p*vec3(.31,.36,.31)+.012*grain;','''  vec3 q=p*vec3(.46,.479,.398)+.006*grain;''').replace('.014*sin(p.yzx*4.+p*.8)', '.009*sin(p.yzx*4.+p*.8)')
s=s.replace('  float relief=scale_map.r-.46;', '''  float relief=scale_map.r-.46;
  // Small scales in the folds catch a narrow highlight over the dark seam.
  vec3 fine=texture(scutes,flow*.931+.018*grain).rgb;
  float groove=smoothstep(.072,.78,scale_map.b);
  float raised=smoothstep(.5,.76,scale_map.r);
  float crease=1.-smoothstep(.08,.94,abs(p.x)+abs(p.y-3.13)*.49);
  float furrow=sin(42.*p.y+5.*grain-abs(p.x)*6.);
  h+=.0037*groove*(fine.r-.46)+.0023*furrow*crease;
  c*=.58+.37*groove+.18*raised+.124*(fine.g-.5);''')
s=s.replace('  c*=.84+.21*scale_map.b;', '  c*=.86+.214*scale_map.b;').replace('.012*relief+.006*mottling','.017*relief+.003*mottling')
s=s.replace('  polish=.47-.36*relief+.19*(grain-.53);','  polish=clamp(.526-.46*relief+.16*(grain-.53)-.096*raised,.28,.73);')
s=s.replace('  float luma=dot(c,vec3(.29,.57,.14));','  float luma=dot(c,vec3(.35,.53,.12));')
s=s.replace('vec3(.81,.925,1.02)*luma+vec3(.023,.035,.042)','vec3(.827,.896,.902)*luma+vec3(.037,.043,.046)').replace('vec3(.88,.83,.67)+vec3(.04,.031,.018),.18+.48*copper','vec3(.846,.89,.69)+vec3(.056,.038,.021),.14+.32*copper')
s=s.replace('  if(type==1.) c*=vec3(1.,.86,.73);','''  if(type==1.) c*=vec3(1.09,.95,.76);
  vec3 sky=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
  float spec=smoothstep(-.22,.51,sky.y);
  glow+=vec3(.066,.083,.101)*spec*pow(1.-polish,1.58)*(.63+1.81*rim)*cavity;''')
s=s.replace('(.29+.57','(.29+.57').replace('NORMAL=normalize(n-gradient/(1.+1.76*length(gradient)))','NORMAL=normalize(n-gradient/(1.+1.33*length(gradient)))')
s=s.replace('  glow+=vec3(1.,.177,.009)*(breath*heat*.29+fury*.064+.019)*fissure;','''  glow+=vec3(1.,.177,.009)*(breath*heat*.32+fury*.041+.008)*fissure*(1.-.76*groove);''')
Path('wyrm.gdshader').write_text(s)
s=Path('.tmp/wyrm2/iron.rig').read_text().replace('.42*scan,.109*inhale-.27-.29*surge+.46*draw_back,.37+', '.6*scan,.14*inhale-.02-.49*surge+.46*draw_back,.57+').replace('.093+.046*sin(t*1.68)+.145*surge','.145+.054*sin(t*1.68)+.081*surge').replace('side*(.23*flex-.074*flap)','side*(.105*flex-.055*flap)').replace('.76-.27*alert-.42*surge','.805-.27*alert-.42*surge')
Path('veyra.gd').write_text(s)
