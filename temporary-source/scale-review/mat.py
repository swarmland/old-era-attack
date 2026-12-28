from pathlib import Path
base=Path('.tmp/scale-review')
s=(base/'world.gd').read_text().replace('  if key in ["ffaf19","ff5121","c43420"]: return .3','''  if key in ["ff5121","c43420","7b3231"]: return .3
  if key=="ffaf19": return .6
  if key=="572225": return .7
  if key=="ac7648": return .8
  if key=="f1d5a1": return .9''').replace('environment.append(Vector2(shadow,float(k=="wheat")))','environment.append(Vector2(shadow,float(k=="wheat" or (k=="dragon" and part==0))))')
Path('world.gd').write_text(s)
s=(base/'veyra.gd').read_text().replace('func pose(sim,b):','''# Fast close, slower release. Keep a second, shorter blink out of phase.
static func eyelids(t:float) -> float:
 var phase=fposmod(t,5.7)
 var closing=phase if phase<3. else (phase-3.73)*1.28
 return smoothstep(0.,.079,closing)*(1.-smoothstep(.109,.265,closing))

func pose(sim,b):''').replace(' var beat=t*(8. if small else 1.61)+b.id',' var beat=t*(8. if small else 1.61)+b.id+.19*sin(t*.81)').replace(' var inhale=sin(t*2.18)',''' var inhale=sin(t*2.18+.26*sin(t*.93))
 skin.set_shader_parameter("inhale",inhale)
 skin.set_shader_parameter("blink",eyelids(t-sim.Dragon.WAKE-.84+b.id*.11*float(small)))
 skin.set_shader_parameter("beat",beat)
 skin.set_shader_parameter("tail_phase",t*1.47)
 skin.set_shader_parameter("neck_shift",Vector3(.084*sin(t*1.43),.064*inhale-.19*surge,.074*inhale+.21*surge))''').replace(' skin.set_shader_parameter("neck_shift",Vector3(.084*sin(t*1.43),.064*inhale-.19*surge,.074*inhale+.21*surge))\n','').replace(' skull.rotation=',' skin.set_shader_parameter("neck_shift",skull.position-NECK)\n skull.rotation=').replace('jaw.rotation.x=.118+.035*inhale+.36*surge','jaw.rotation.x=.087+.024*inhale+.328*surge').replace('  wings[i].rotation=','  wings[i].position.y=2.48+.036*inhale\n  wings[i].rotation=')
Path('veyra.gd').write_text(s)
s=(base/'wyrm.gdshader').read_text().replace('varying vec3 local;', '''uniform float inhale;
uniform float blink;
uniform float beat;
uniform float tail_phase;
uniform vec3 neck_shift;
varying vec3 local;''')
s=s[:s.index(' float tail=')]+''' float type=round(COLOR.a*10.);
 if(type==6. || type==7.){
  float u=dot(vec2(abs(local.x)-.756,local.z-2.886),vec2(.733,-.68));
  float seam=4.458+.15*u;
  VERTEX.y=mix(local.y,seam,blink*(type==6.?.998:.69));
  VERTEX.xz+=vec2(sign(local.x)*.68,.733)*blink*(type==6.?-.052:.024);
 }
 if(UV2.y>.5){
  float tail=smoothstep(2.2,5.95,-local.z);
  VERTEX.x+=tail*sin(tail_phase+local.z*.87)*.47;
  float chest=smoothstep(.7,2.,local.y)*(1.-smoothstep(2.4,3.7,local.y))*smoothstep(-2.,.1,local.z);
  VERTEX+=vec3(local.x*.036,.033,local.z*.025)*chest*inhale;
  VERTEX+=neck_shift*smoothstep(2.66,4.12,local.y)*smoothstep(-.45,1.3,local.z);
 }else{
  float span=smoothstep(1.8,8.4,abs(local.x));
  VERTEX.z+=span*(.28*sin(beat-1.4*span+.54*local.z)+.11*cos(local.y*1.5+beat));
  VERTEX.y+=span*.48*(sin(beat-1.2*span)-sin(beat));
 }
}
'''+s[s.index('void fragment()'):]
s=s.replace('  float fibers=sin(213.*stretch.x+9.*sinew+4.*grain);','''  float fibers=sin(213.*stretch.x+9.*sinew+4.*grain);
  // Smaller vessels branch obliquely along the radial finger tendons.
  float trunk=stretch.x*5.8+.07*sinew+.023*grain;
  float offset=fract(trunk)-.5;
  float branch=fract(stretch.y*1.77+floor(trunk)*.38-abs(offset)*2.3+.18*sinew);
  float blood=1.-smoothstep(.006,.026,abs(offset));
  blood+=.77*(1.-smoothstep(.0,.045,abs(branch-.5)))*(1.-smoothstep(.04,.41,abs(offset)));
  c*=mix(vec3(.84,.76,.68),vec3(.39,.29,.34),blood);
  h+=.004*blood;''').replace('float thin=smoothstep(.11,2.9,stretch.y);','float thin=smoothstep(.11,4.75,stretch.y);').replace('(.073+.32*back+.2*fury)','(.11+.38*back+.13*fury)').replace('smoothstep(.29,.64,c.r)','smoothstep(.12,.5,c.r)')
s=s[:s.index(' }else if(type==3.)')]+''' }else if(type==3.){
  float throat=1.-smoothstep(2.59,3.36,p.z);
  c*=vec3(.52,.55,.61)*(.66+.4*grain);
  glow=vec3(1.,.135,.014)*(.025+breath*1.5)*throat*throat;
  polish=.28;
 }else if(type==6.){
  vec2 iris=vec2(dot(vec2(abs(p.x)-.756,p.z-2.886),vec2(.733,-.68)),p.y-4.458);
  iris.y-=.15*iris.x;
  vec2 uv_eye=iris/vec2(.135,.099);
  float radius=length(uv_eye);
  float strands=sin(atan(iris.y,iris.x+.00001)*33.+grain*11.+dust*3.);
  float pupil=smoothstep(.10,.17,abs(uv_eye.x)+.17*uv_eye.y*uv_eye.y);
  float amber=pupil*(1.-smoothstep(.63,1.02,radius))*(.76+.21*strands+.24*dust);
  c=mix(vec3(.021,.012,.008),vec3(.95,.47,.076),amber);
  glow=vec3(1.,.34,.021)*amber*(.59+.46*breath);
  glow+=vec3(1.6,1.48,1.23)*(1.-smoothstep(.05,.148,length(uv_eye-vec2(-.23,.26))));
  h=0.;
  polish=.14;
 }else if(type==8.){
  float t=clamp((2.142-p.z)/2.18,0.,1.);
  float rings=sin(t*116.+grain*3.+mottling*4.);
  float striae=sin(abs(p.x)*155.+p.z*80.+dust*4.);
  c=mix(vec3(.21,.117,.105),vec3(.89,.734,.481),smoothstep(.02,1.,t));
  c*=.79+.24*grain+.064*rings+.038*striae;
  h+=.0035*rings+.001*striae;
  polish=.5-.17*t;
 }else if(type==9.){
  float root=smoothstep(3.89,4.012,p.y);
  c=mix(vec3(.95,.86,.66),vec3(.48,.22,.109),root)*(.83+.23*dust);
  h*=.3;
  polish=.32;
'''+s[s.index(' }else if(type==4.)'):]
s=s.replace('  vec3 q=p*vec3(.31,.36,.31)+.018*grain;', '''  vec3 q=p*vec3(.31,.36,.31)+.012*grain;
  q+=.014*sin(p.yzx*4.+p*.8);''').replace('  c=mix(c,vec3(.68,.36,.18)*(.64+.4*fold),breast);','  c=mix(c,vec3(.42,.24,.12)*(.64+.4*fold),breast);').replace('  h+=.014*relief+.006*mottling+.014*fold*breast;', '''  c*=mix(vec3(.68,.72,.77),vec3(1.07,.96,.84),smoothstep(.21,.74,mottling));
  c*=.71+.31*scale_map.b;
  h+=.024*relief+.006*mottling+.006*fold*breast;''').replace('  glow+=vec3(1.,.177,.009)*(breath*heat*.38+fury*.24+.037)*fissure;', '  glow+=vec3(1.,.177,.009)*(breath*heat*.29+fury*.064+.019)*fissure;').replace('(.16+.92*breath)','(.024+.24*breath)').replace(' ALBEDO=c*mix(.48,1.,smoothstep(.06,2.2,p.y));',''' float cavity=1.-.77*UV2.x;
 ALBEDO=c*mix(.48,1.,smoothstep(.06,2.2,p.y))*cavity;''').replace(' EMISSION=glow+rim*(c*.31+vec3(.082,.092,.106))',' EMISSION=glow+rim*(c*.22+vec3(.052,.065,.078))*cavity')
Path('wyrm.gdshader').write_text(s)
