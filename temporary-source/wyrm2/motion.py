from pathlib import Path
s=Path('.tmp/wyrm2/copper.shader').read_text().replace('uniform float fold;', '''uniform float fold;
uniform float gape;
uniform float pivot;
uniform float gait;
uniform vec3 jaw_pivot;''').replace('UV2.y< -1.5?.075*muzzle:0.','UV2.y< -1.5 && UV2.y> -2.5?.064*muzzle:0.')
s=s.replace(' if(type==6. || type==7.){',''' if(UV2.y< -2.5){
  float u=clamp((local.z-2.34)/.89,0.,1.);
  float weight=clamp((4.124-.091*u-local.y)/(.38-.119*u),0.,1.);
  float swing=gape*weight;
  vec2 delta=VERTEX.yz-jaw_pivot.yz;
  VERTEX.yz=jaw_pivot.yz+mat2(vec2(cos(swing),sin(swing)),vec2(-sin(swing),cos(swing)))*delta;
 }
 if(type==6. || type==7.){''').replace('if((type==3. || type==4.) &&','if(UV2.y> -2.5 && (type==3. || type==4.) &&')
s=s.replace('  VERTEX+=neck_shift*neck;', '''  // Transfer weight diagonally through the legs during turns.
  float leg=(1.-smoothstep(.25,1.46,local.y))*smoothstep(.91,1.63,abs(local.x));
  leg*=smoothstep(-3.8,-2.92,local.z);
  float stride=sin(gait)*sign(local.x*local.z);
  VERTEX.y+=max(0.,stride)*leg*abs(pivot)*.29;
  VERTEX.z+=cos(gait)*pivot*leg*sign(local.z)*.29;
  VERTEX+=neck_shift*neck;''').replace('VERTEX.x+=tail*sin','VERTEX.x+=tail*pivot*.82+tail*sin')
s=s.replace('  c*=vec3(.52,.55,.61)*(.66+.4*grain);','''  float pads=sin(52.*p.z+5.*grain+3.*abs(p.x));
  c*=vec3(.41,.52,.61)*(.66+.4*grain+.09*pads);
  h+=.0017*pads;
  if(UV2.y< -2.5){
   c=mix(vec3(.086,.019,.018),vec3(.46,.112,.082),dust);
   h+=.003*sin(p.z*94.+grain*4.);
  }''').replace('(.19+.41*breath)*tongue','(.12+.22*breath)*tongue')
s=s.replace('  float heat=smoothstep', '''  // Soft pigment at the carved nostril follows the depression instead
  // of the remesher's triangle edges.
  if(UV2.y<-.5 && p.y>4.225 && p.z>3.43){
   float z=p.z-3.738;
   float r=length(vec2((abs(p.x)-.314+.18*z)/.098,z/.155));
   float opening=(1.-smoothstep(.64,.98,r))*smoothstep(4.225,4.34,p.y);
   c=mix(c,vec3(.021,.013,.009),opening);
   h-=.007*opening;
  }
  float heat=smoothstep''')
s=s.replace('float breast=(1.-smoothstep(.39,1.12','float breast=(1.-smoothstep(.35,1.04')
s=s.replace('vec3(.97,.255,.073)*thin*(.35+.55*back+.11*fury)','vec3(.99,.312,.109)*thin*(.41+.53*back+.11*fury)')
s=s.replace('  float blood=1.', '  float blood=1.')
s=s.replace('  float offset=fract(trunk)-.5;', '  float offset=fract(trunk+.084*sin(stretch.y*3.+grain*5.))-.5;')
s=s.replace('  glow+=vec3(1.6,1.48,1.23)', '''  glow+=vec3(.18,.19,.24)*smoothstep(.26,.71,uv_eye.y)*(1.-smoothstep(.53,1.,radius));
  glow+=vec3(1.6,1.48,1.23)''')
Path('wyrm.gdshader').write_text(s)
s=Path('.tmp/wyrm2/copper.rig').read_text().replace('"7b3231":.3,','"7b3231":.3, "772938":.3,').replace(' skin=world.scales.duplicate()', ' skin=world.scales.duplicate()\n skin.set_shader_parameter("jaw_pivot",HINGE)')
s=s.replace(' var inhale=',''' # The gaze leads the chest through a turn. Use the displayed heading
 # for the lag, so network snapshots do not require another pose channel.
 var lead=0. if small else clampf(angle_difference(rotation.y,b.face),-.66,.66)
 skin.set_shader_parameter("pivot",lead/.66)
 skin.set_shader_parameter("gait",t*9.8)
 var inhale=''').replace('Vector3(.6*scan,','Vector3(.6*scan+.83*lead,').replace('.29*scan,.073*sin(t*1.3)-.053*scan','.29*scan+.67*lead,.073*sin(t*1.3)-.053*scan-.16*lead')
s=s.replace(' for i in 2:\n  var flap=', ''' skin.set_shader_parameter("gape",jaw.rotation.x)
 for i in 2:
  var flap=''')
Path('veyra.gd').write_text(s)
