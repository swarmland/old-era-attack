shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D carapace : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D scutes : repeat_enable,filter_linear_mipmap;
uniform float breath=0.;
uniform float fury=0.;
uniform float impact=0.;
uniform float inhale;
uniform float blink;
uniform float beat;
uniform float fold;
uniform float settled;
uniform float gape;
uniform vec3 weight_shift;
uniform float pivot;
uniform bool flying=false;
uniform float gait;
uniform vec3 jaw_pivot;
uniform float tail_phase;
uniform vec3 neck_shift;
varying vec3 local;
varying vec3 axis;
void vertex(){
 local=VERTEX;
 if(UV2.y<-.5){
  // Return to the sculpt's original socket coordinates for eye and tooth detail.
  local.x/=.826;
  local.z=1.89+(local.z-1.89)/1.16;
  float muzzle=clamp((local.z-2.83)/1.26,0.,1.);
  local.y=4.19+(local.y-4.19)/.863+.138*muzzle*muzzle-(UV2.y< -1.5 && UV2.y> -2.5?.064*muzzle:0.);
 }
 axis=NORMAL;
 float type=round(COLOR.a*10.);
 if(UV2.y< -2.5){
  float u=clamp((local.z-2.34)/.89,0.,1.);
  float weight=clamp((4.124-.091*u-local.y)/(.38-.119*u),0.,1.);
  float swing=gape*weight;
  vec2 delta=VERTEX.yz-jaw_pivot.yz;
  VERTEX.yz=jaw_pivot.yz+mat2(vec2(cos(swing),sin(swing)),vec2(-sin(swing),cos(swing)))*delta;
 }
 if(type==6. || type==7.){
  float u=dot(vec2(abs(local.x)-.756,local.z-2.886),vec2(.733,-.68));
  float seam=4.458+.15*u;
  VERTEX.y=mix(VERTEX.y,4.19+.863*(seam-4.19),blink*(type==6.?.998:.69));
  VERTEX.xz+=vec2(sign(local.x)*.68,.733)*blink*(type==6.?-.052:.024);
 }
 // Fold the compliant throat back into the palate as the jaw closes.
 if(UV2.y> -2.5 && (type==3. || type==4.) && local.z<2.9 && local.y<4.28){
  float tuck=clamp((3.79-local.y)/.53,0.,1.);
  VERTEX.y+=tuck*(.48-.27*breath);
 }
 if(UV2.y>.5){
  float tail=smoothstep(2.,6.25,-local.z);
  VERTEX.x+=tail*pivot*.82+tail*sin(tail_phase+local.z*.74)*.49;
  VERTEX.z+=tail*smoothstep(1.,5.,-local.x)*sin(tail_phase+local.x*.55)*.81;
  float chest=smoothstep(.7,2.,local.y)*(1.-smoothstep(2.4,3.7,local.y))*smoothstep(-2.,.1,local.z);
  VERTEX+=vec3(local.x*.036,.033,local.z*.025)*chest*inhale;
  float neck=smoothstep(2.17,4.17,local.y)*smoothstep(-.62,.87,local.z);
  // Transfer weight diagonally through the legs during turns.
  float leg=(1.-smoothstep(.25,1.46,local.y))*smoothstep(.91,1.63,abs(local.x));
  leg*=smoothstep(-3.8,-2.92,local.z);
  if(flying){
   VERTEX.x*=1.-.29*leg;
   VERTEX.y+=.78*leg;
   VERTEX.z-=1.13*leg;
  }
  float stride=sin(gait)*sign(local.x*local.z);
  VERTEX.y+=max(0.,stride)*leg*abs(pivot)*.29;
  VERTEX.z+=cos(gait)*pivot*leg*sign(local.z)*.29;
  // Load the forequarters before exhaling. Fade this movement into
  // the independently tracked neck and keep the planted toes still.
  float brace=smoothstep(.33,1.95,local.y)*smoothstep(-2.4,.05,local.z);
  VERTEX+=mix(weight_shift*brace,neck_shift,neck);
  VERTEX.z+=(.16*settled-.146)*sin(neck*PI);
  VERTEX.x*=1.+.076*breath*sin(neck*PI);
 }else if(UV2.y>-.5){
  // Sweep the digits back around each carpus and gather the inner sail.
  float span=smoothstep(1.6,9.1,abs(local.x));
  float reach=abs(local.x)-3.71;
  float trail=max(0.,.12-local.z);
  float weight=smoothstep(1.08,3.71,abs(local.x));
  float arc=fold*weight*(.356+.364*smoothstep(.1,4.,reach));
  float lateral=reach*cos(arc)-trail*sin(arc)*.59;
  VERTEX.x+=sign(local.x)*(lateral-reach);
  VERTEX.z-=max(0.,reach)*sin(arc)*.91;
  VERTEX.y-=fold*weight*(.23+.51*span);
  VERTEX.z-=fold*weight*1.23;
  VERTEX.z+=sin(local.x*8.3+local.y*1.64)*weight*fold*.063;
  // A travelling pressure wave lags behind the wrist. Deform all
  // matching bone and skin vertices together to keep the web closed.
  float slack=span*smoothstep(.47,3.7,trail)*(1.-settled);
  float billow=sin(beat*1.46-trail*1.73-span*3.8);
  VERTEX.y+=slack*(.142*billow-.18);
  VERTEX.z+=slack*(.094*billow+.076*sin(3.3*abs(local.x)+local.y));
  // Let front and back lighting follow the swept membrane.
  NORMAL.xz=mat2(vec2(cos(arc),-sign(local.x)*sin(arc)),vec2(sign(local.x)*sin(arc),cos(arc)))*NORMAL.xz;
  VERTEX.z+=(1.-settled)*span*(.28*sin(beat-1.4*span+.54*local.z)+.11*cos(local.y*1.5+beat));
  VERTEX.y+=(1.-settled)*span*.48*(sin(beat-1.2*span)-sin(beat));
  // Retain span through the middle of the stroke as the wrists lift.
  VERTEX=mix(VERTEX,CUSTOM0.xyz,settled);
  VERTEX.y+=settled*(1.-settled)*weight*2.64;
  NORMAL=mix(NORMAL,CUSTOM1.xyz,settled);
 }
}
void fragment(){
 vec3 c=COLOR.rgb;
 vec3 n=normalize(NORMAL);
 float type=round(COLOR.a*10.);
 vec3 p=local;
 vec3 w=abs(axis);
 vec2 uv=(w.x>w.z?p.zy:p.xy);
 if(w.y>max(w.x,w.z)) uv=p.xz;
 vec2 flow=vec2(p.x+.48*p.z,p.y-.34*p.z);
 float grain=texture(noise_map,flow*.39).r;
 vec3 weights=w*w*w*w;
 weights/=max(.001,dot(weights,vec3(1.)));
 float mottling=texture(noise_map,flow*.147).r;
 float dust=texture(noise_map,uv*4.7).r;
 float h=.0016*dust+.002*grain;
 vec3 glow=vec3(0.);
 float polish=.56;
 float rim=pow(1.-clamp(dot(VIEW,n),0.,1.),2.4);
 c*=.85+.32*grain+.14*(dust-.5);
 if(type==0.){
  float course=(p.y-.865-.11*abs(p.x))/.245+.12*(grain-.5)+.047*sin(p.x*19.);
  float grainline=texture(scutes,p.xy*vec2(.43,.84)).r;
  float bevel=smoothstep(.02,.32,fract(course+.52))*(1.-smoothstep(.65,1.,fract(course+.52)));
  c=mix(vec3(.242,.187,.14),vec3(.461,.353,.221),bevel)*(.49+.4*grain+.23*dust+.36*grainline);
  h+=.003*bevel+.002*dust+.007*grainline;
  polish=.52;
  glow=vec3(.27,.066,.01)*breath*bevel*smoothstep(1.65,3.59,p.y);
 }else if(type==1.){
  vec2 q=vec2(abs(p.x)-3.71,6.27-p.y);
  vec2 stretch=vec2(atan(q.x,q.y+.001),length(q));
  float sinew=texture(noise_map,stretch*vec2(1.6,.14)+grain*.045).r;
  float vein=texture(noise_map,stretch*vec2(.43,.12)+.021*grain).r;
  float channels=1.-smoothstep(.006,.048,abs(vein-.49+.11*(sinew-.5)));
  float fibers=sin(213.*stretch.x+9.*sinew+4.*grain);
  // Smaller vessels branch obliquely along the radial finger tendons.
  float trunk=stretch.x*7.2+.094*sinew+.049*grain+.037*sin(stretch.y*4.+stretch.x*6.);
  float offset=fract(trunk+.084*sin(stretch.y*3.+grain*5.))-.5;
  float branch=fract(stretch.y*1.77+floor(trunk)*.38-abs(offset)*2.3+.18*sinew);
  float blood=1.-smoothstep(.006,.026,abs(offset));
  blood+=.77*(1.-smoothstep(.0,.045,abs(branch-.5)))*(1.-smoothstep(.04,.41,abs(offset)));
  blood=min(1.,blood)*(.42+.23*grain);
  c*=mix(vec3(.84,.76,.68),vec3(.39,.29,.34),blood);
  h+=.002*blood;
  channels*=.29+.58*grain;
  c*=vec3(1.,.89,.83)*(.58+.65*mottling+.036*fibers)*(1.-.21*channels);
  float thin=smoothstep(.11,4.75,stretch.y);
  float tissue=smoothstep(.32,.73,.31*grain+.36*sinew+.33*vein);
  thin*=.66+.44*tissue;
  h+=.005*sinew+.003*channels;
  c*=mix(vec3(.33,.46,.6),vec3(1.,.88,.67),thin)*(.67+.47*sinew);
  float back=clamp(dot(-VIEW,mat3(VIEW_MATRIX)*vec3(-.67,.49,.56)),0.,1.);
  glow=vec3(.94,.267,.061)*thin*(.34+.41*back+.11*fury)*(1.-.38*channels)*(1.-.67*blood)*smoothstep(.06,.41,c.r);
  h+=.002*sinew+.00065*channels;
  polish=.72;
 }else if(type==2.){
  float grainline=sin(dot(p,vec3(16.,19.,21.))+grain*6.);
  c*=vec3(.51,.47,.45)*(.72+.18*grain+.081*grainline);
  h+=.002*grainline;
  polish=.41;
 }else if(type==3.){
  float throat=1.-smoothstep(2.86,3.73,p.z);
  float center=1.-smoothstep(.11,.48,abs(p.x));
  float groove=1.-smoothstep(.002,.024,abs(p.x));
  float tongue=smoothstep(2.78,3.21,p.z)*center;
  float pads=sin(52.*p.z+5.*grain+3.*abs(p.x));
  c*=vec3(.36,.49,.6)*(.66+.4*grain+.09*pads);
  h+=.0017*pads;
  if(UV2.y< -2.5){
   c=mix(vec3(.086,.019,.018),vec3(.46,.112,.082),dust);
   h+=.003*sin(p.z*94.+grain*4.);
  }
  glow=vec3(.94,.104,.024)*(.029+.43*breath)*(.22+.78*center)*throat;
  glow+=vec3(.39,.066,.069)*(.09+.134*breath)*tongue*(1.-.52*groove);
  h-=.009*tongue*groove;
  polish=.28;
 }else if(type==6.){
  vec2 iris=vec2(dot(vec2(abs(p.x)-.756,p.z-2.886),vec2(.733,-.68)),p.y-4.458);
  iris.y-=.15*iris.x;
  vec2 uv_eye=iris/vec2(.116,.082);
  float radius=length(uv_eye);
  float strands=sin(atan(uv_eye.y,uv_eye.x+.00001)*23.+grain*21.+dust*6.+radius*8.);
  float pupil=smoothstep(.10,.17,abs(uv_eye.x)+.17*uv_eye.y*uv_eye.y);
  float amber=pupil*(1.-smoothstep(.63,1.02,radius))*(.65+.18*strands+.29*dust+.14*grain);
  c=mix(vec3(.021,.012,.008),vec3(.95,.47,.076),amber);
  glow=vec3(1.,.34,.021)*amber*(.59+.46*breath);
  glow+=vec3(.18,.19,.24)*smoothstep(.26,.71,uv_eye.y)*(1.-smoothstep(.53,1.,radius));
  glow+=vec3(1.6,1.48,1.23)*(1.-smoothstep(.05,.148,length(uv_eye-vec2(-.23,.26))));
  h=0.;
  polish=.14;
 }else if(type==8.){
  float t=clamp((2.142-p.z)/2.35,0.,1.);
  float rings=sin(t*116.+grain*3.+mottling*4.);
  float striae=sin(abs(p.x)*155.+p.z*80.+dust*4.);
  c=mix(vec3(.134,.115,.102),vec3(.41,.352,.273),smoothstep(.02,1.,t));
  float rimline=pow(.5+.5*rings,2.);
  c+=vec3(.068,.053,.041)*(1.-t);
  c*=.83+.24*grain+.38*rimline+.068*striae;
  glow+=c*rim*.32;
  h+=.0035*rings+.001*striae;
  polish=.5-.17*t;
 }else if(type==9.){
  float root=smoothstep(3.89,4.012,p.y);
  c=mix(vec3(.745,.664,.517),vec3(.363,.194,.118),root)*(.83+.23*dust);
  h*=.3;
  polish=.32;
 }else if(type==4.){
  c*=.33;
  polish=.3;
 }else{
  // Project the relief in bind space so it follows moving joints.
  float density=UV2.y<-.5?1.56:(type==10.?1.29:.91);
  vec3 q=p*density*vec3(.46,.479,.398)+.006*grain;
  q+=.009*sin(p.yzx*4.+p*.8);
  vec3 scale_map=weights.x*texture(scutes,q.zy).rgb
                +weights.y*texture(scutes,q.xz).rgb
                +weights.z*texture(scutes,q.xy).rgb;
  // The larger keeled plates overlap toward the tail. Their contact
  // shadows are independent of the fine skin in the folds.
  vec3 tile=q*vec3(.73,-.83,.79);
  tile.z+=.045*sin(2.8*p.y+.8*p.z);
  tile.y+=.087*sin(p.z*1.77+abs(p.x));
  vec3 plate=weights.x*texture(carapace,tile.zy).rgb
            +weights.y*texture(carapace,vec2(tile.x,-tile.z)).rgb
            +weights.z*texture(carapace,tile.xy).rgb;
  float armor=smoothstep(.19,.53,plate.g);
  float relief=scale_map.r-.46;
  // Small scales in the folds catch a narrow highlight over the dark seam.
  vec3 fine=texture(scutes,flow*.931+.018*grain).rgb;
  float groove=smoothstep(.072,.78,scale_map.b);
  float raised=smoothstep(.5,.76,scale_map.r);
  float crease=1.-smoothstep(.08,.94,abs(p.x)+abs(p.y-3.13)*.49);
  float furrow=sin(42.*p.y+5.*grain-abs(p.x)*6.);
  h+=.0037*groove*(fine.r-.46)+.0023*furrow*crease;
  c*=.58+.37*groove+.18*raised+.124*(fine.g-.5);
  float width=mix(1.28,.73,smoothstep(1.56,3.6,p.y));
  float breast=(1.-smoothstep(.35,1.04,abs(p.x)/width+.3*(grain-.5)))*smoothstep(1.12,1.74,p.z);
  breast*=smoothstep(.5,1.51,p.y)*(1.-smoothstep(3.62,4.16,p.y))*float(type==5.);
  float band=p.y*4.6-1.09*abs(p.x)+.38*grain+.09*dust;
  float rib=smoothstep(.04,.44,fract(band))*(1.-smoothstep(.68,1.,fract(band)));
  c=mix(c,vec3(.42,.24,.12)*(.64+.4*rib),breast);
  c*=vec3(.93,.95,.93)*(.52+.16*scale_map.g+.16*scale_map.b+.34*grain+.31*mottling);
  c*=mix(vec3(.68,.72,.77),vec3(1.07,.96,.84),smoothstep(.21,.74,mottling));
  // Oxblood ridges over charcoal scales, with heat visible in the seams.
  float fired=smoothstep(.28,.76,mottling*.57+grain*.24+scale_map.g*.31);
  c*=mix(vec3(.56,.53,.55),vec3(1.49,.71,.56),fired);
  float hot=(1.-smoothstep(.13,.39,scale_map.r))*smoothstep(.46,.74,mottling);
  glow+=vec3(1.,.147,.023)*hot*(.035+.68*breath+.36*fury);
  c*=.86+.214*scale_map.b;
  float hard=(1.-breast)*smoothstep(.44,1.58,p.y);
  vec3 hide=mix(vec3(.065,.047,.048),vec3(.28,.194,.148),.21+.63*mottling);
  hide*=vec3(.33,.36,.42)+plate*vec3(1.46,1.51,1.63);
  hide*=.49+.71*armor;
  c=mix(c,hide+.16*c,.69*hard);
  h+=(.017*relief*(1.-.57*hard)+.021*hard*armor)/density+.003*mottling+.006*rib*breast;
  // Soft pigment at the carved nostril follows the depression instead
  // of the remesher's triangle edges.
  if(UV2.y<-.5 && p.y>4.225 && p.z>3.43){
   float z=p.z-3.738;
   float r=length(vec2((abs(p.x)-.314+.18*z)/.098,z/.155));
   float opening=(1.-smoothstep(.64,.98,r))*smoothstep(4.225,4.34,p.y);
   c=mix(c,vec3(.021,.013,.009),opening);
   h-=.007*opening;
  }
  // Broken amber edges on the raised lip of each mineralized scale.
  float lip=smoothstep(.53,.83,scale_map.b)*(1.-smoothstep(.84,1.,scale_map.b));
  float oxide=smoothstep(.42,.81,mottling*.54+scale_map.g*.34+grain*.28);
  c*=.63+.3*groove+.134*oxide;
  c+=vec3(.053,.029,.009)*(lip+.12*raised)*oxide*(1.-smoothstep(6.,19.,length(VERTEX)));
  h+=.0027*lip*oxide+.0031*(fine.r-.5);
  float heat=smoothstep(1.76,3.8,p.y)*smoothstep(1.,2.1,p.z);
  float fissure=smoothstep(.57,.77,grain*.71+.41*dust);
  glow+=vec3(1.,.177,.009)*(breath*heat*.32+fury*.041+.008)*fissure*(1.-.76*groove);
  glow+=vec3(1.,.23,.046)*breast*(.024+.24*breath)*(1.-.82*rib);
  polish=clamp(.56-.34*relief+.12*(grain-.53)-.071*raised,.36,.74);
 }
 vec3 dx=dFdx(VERTEX),dy=dFdy(VERTEX);
 vec3 a=cross(dy,n),b=cross(n,dx);
 float det=dot(dx,a);
 vec3 gradient=(a*dFdx(h)+b*dFdy(h))*sign(det)/max(.000001,abs(det));
 // Preserve the silhouette normal when scales shrink below a pixel.
 float footprint=max(length(dx),length(dy));
 float clarity=1.-smoothstep(.016,.095,footprint);
 NORMAL=normalize(n-gradient*(.34+.66*clarity)/(1.+.94*length(gradient)));
 vec3 mx=dFdx(NORMAL),my=dFdy(NORMAL);
 float sparkle=min(.24,.23*(dot(mx,mx)+dot(my,my)));
 polish=min(.92,polish+sparkle);
 // Bronze countershading wraps from the throat onto the belly.
 if(type==5. && UV2.y>.5){
  float underside=1.-smoothstep(1.,1.85,abs(p.x)+.13*grain);
  float bib=smoothstep(.89,1.62,p.z)*(1.-smoothstep(3.4,4.3,p.y));
  underside*=max(bib,1.-smoothstep(.73,1.68,p.y))*smoothstep(-3.,-.95,p.z);
  // Broken, burnished keratin wraps around the neck. A single broad
  // tint keeps the sternum and flank plates in the same value range.
  vec3 horn=vec3(.35,.222,.127)*(.61+.51*grain+.23*mottling);
  c=mix(c,horn,.48*underside);
 }
 float cavity=1.-.51*UV2.x;
 // Pigment pools at the scale roots. Cool skylight separates the
 // silhouette from the warm light that passes through the membrane.
 if(type==5. || type==10. || type==1.){
  vec3 facing=mat3(INV_VIEW_MATRIX)*NORMAL;
  float up=smoothstep(-.36,.83,facing.y);
  float patina=smoothstep(.32,.74,mottling*.67+grain*.33+UV2.x*.12);
  float luma=dot(c,vec3(.35,.53,.12));
  vec3 iron=vec3(.935,.962,1.015)*luma+vec3(.037,.043,.046);
  float copper=smoothstep(.26,.85,patina+.15*up);
  c=mix(iron,c*vec3(.846,.89,.69)+vec3(.056,.038,.021),.11+.22*copper);
  if(type==10. && COLOR.g>COLOR.r*.516){
   c*=vec3(1.096,1.02,.901);
   c+=vec3(.038,.024,.011)*smoothstep(.42,.93,grain+.14*dust);
  }
  if(type==1.) c*=vec3(1.09,.95,.76);
  vec3 sky=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
  float spec=smoothstep(-.22,.51,sky.y);
  glow+=vec3(.127,.142,.166)*spec*pow(1.-polish,1.35)*(.73+1.46*rim)*cavity;
  if(type==10. && COLOR.b>COLOR.r*.83) c*=vec3(.74,.826,.79);
  glow+=vec3(.038,.066,.096)*(.22+.78*up)*(.35+rim)*cavity;
  // Cool highlights across raised scales, ochre in the folded throat.
  float glint=pow(max(0.,dot(sky,normalize(vec3(.39,.83,.22)))),18.);
  glow+=vec3(.21,.203,.195)*glint*(1.-polish)*cavity*(.44+.56*clarity);
  polish=clamp(polish+.08*patina,.31,.78);
 }
 if(type==5. || type==10.){
  float jawline=1.-smoothstep(3.8,4.25,p.y);
  float belly=1.-smoothstep(.36,1.69,p.y+.5*abs(p.x));
  float throat=smoothstep(.9,1.95,p.z)*(1.-smoothstep(3.65,4.26,p.y));
  float pale=UV2.y<-.5?jawline:max(belly,throat*(1.-smoothstep(.49,1.3,abs(p.x))));
  float folds=sin((p.y-.44*p.z)*49.+grain*3.+mottling*3.);
  float heat_band=smoothstep(1.34,3.57,p.y)*throat;
  c+=pale*vec3(.117,.083,.052)*(.51+.68*grain+.14*folds);
  glow+=vec3(.59,.097,.012)*heat_band*breath*pale*(.61-.38*folds);
  c*=vec3(.948,.941,.91)+vec3(.103,.072,.044)*smoothstep(.41,.66,mottling);
  if(UV2.y>.5 && abs(p.x)>1.76){
   float band=p.y+.26*p.z+.028*grain;
   float cuffs=(1.-smoothstep(.56,1.27,p.y))*smoothstep(.19,.41,p.y);
   c*=1.-cuffs*.44*pow(.5+.5*cos(band*65.),3.);
  }
 }
 // Diffuse bounce from the warm stone under the animal.
 glow+=c*vec3(.371,.321,.257)*cavity;
 ALBEDO=c*mix(.48,1.,smoothstep(.06,2.2,p.y))*cavity;
 ROUGHNESS=polish;
 SPECULAR=.36;
 EMISSION=glow+rim*(c*.22+vec3(.052,.065,.078))*cavity+impact*impact*vec3(.29,.095,.032);
}
