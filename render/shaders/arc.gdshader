shader_type spatial;
render_mode ambient_light_disabled, cull_disabled, fog_disabled, specular_disabled;

#include "res://render/shaders/sky_light.gdshaderinc"
#include "res://render/shaders/arc_finish.gdshaderinc"
uniform sampler2D tooling : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D scroll : repeat_enable,filter_linear_mipmap_anisotropic;
uniform int lineage;
uniform vec3 rune : source_color;
uniform float pulse;
uniform float flare;
uniform float charge;
uniform float refill=1.;
uniform vec3 glove_offset;
uniform bool detailed = true;
uniform bool sidearm=false;
varying vec3 local;

void vertex(){
 if(abs(UV.x-9.)<.25){
  vec3 center=vec3(0.,.019,UV.y);
  VERTEX=mix(center,VERTEX,smoothstep(.06,.91,flare));
 }
 local=VERTEX;
 VERTEX+=UV2.x*glove_offset;
 // Compress only depth toward the near plane. Keep perspective and
 // self-occlusion intact when scenery intersects the held model.
 POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 POSITION.z=mix(POSITION.z,POSITION.w,.92);
}

vec3 glass(vec2 p,vec3 sky){
 float r=length(p);
 vec2 ray=p+sky.xy*.19;
 float reflection=smoothstep(-.12,.14,ray.y+.32*ray.x+.26*r*r);
 vec3 c=mix(vec3(.026,.032,.085),vec3(.08,.43,.63),reflection);
 c=mix(c,vec3(.28,.11,.39),smoothstep(.52,1.,r));
 c+=vec3(.19,.85,1.)*pow(max(0.,1.-abs(r-.83)),25.)*.56;
 c+=vec3(.37,.82,1.)*pow(max(0.,1.-length((ray-vec2(-.29,.47))*vec2(.6,1.))),5.);
 c+=vec3(.32,.08,.014)*exp(-6.*length(p+vec2(-.25,.4)));
 return c*(1.-.86*smoothstep(.84,1.,r));
}

vec3 crystal(vec3 p,vec3 n,float edge,bool ice){
 float swirl=sin(29.*p.y+2.4*sin(p.x*29.+TIME*1.4)+p.z*19.-TIME*2.);
 float fire=sin(p.x*52.+p.y*18.+swirl*2.8+TIME*1.5);
 float seams=pow(1.-abs(fire),5.);
 float core=1.-smoothstep(.025,.153,length(p.xy));
 vec3 deep=ice?vec3(.016,.06,.34):vec3(.31,.012,.015);
 vec3 mid=ice?vec3(.03,.84,1.):vec3(1.,.24,.013);
 vec3 hot=ice?vec3(.83,1.,1.):vec3(1.,.87,.41);
 vec3 c=mix(deep,mid,.42+.25*swirl+.23*fire);
 c=mix(c,hot,clamp(.6*core+seams*.7+edge*.52,0.,1.));
 return c*(.94+.21*n.y)+hot*.18*edge;
}

// Surface gradients from object-space height. No tangent buffer or
// moving screen-space noise when the player turns or changes stance.
vec3 relief(vec3 pos,vec3 n,float height){
 vec3 x=dFdx(pos),y=dFdy(pos);
 vec3 a=cross(y,n),b=cross(n,x);
 float det=dot(x,a);
 vec3 delta=(a*dFdx(height)+b*dFdy(height))*sign(det)/max(1.e-10,abs(det));
 return normalize(n-delta/(1.+2.8*length(delta)));
}

void fragment(){
 int kind=int(UV.x+.5);
 bool gold=kind==1 || kind==2;
 bool leather=kind==5;
 bool enamel=kind==3;
 vec3 n=normalize(NORMAL);
 vec3 face=abs(transpose(mat3(VIEW_MATRIX*MODEL_MATRIX))*n);
 vec2 coord=face.z>max(face.x,face.y)?local.xy:vec2(local.z,face.y>face.x?local.x:local.y);
 vec4 texture_set=vec4(.5,.5,0.,.5);
 vec3 inlay=vec3(0.,.48,0.);
 if(detailed){
  texture_set=texture(tooling,coord*(leather?5.6:2.87));
  if(enamel || gold || (kind==0 && local.y<-.18 && local.x<0.)){
   vec2 st=vec2((local.z-.275)*3.96+.5,local.x*7.4+.5);
   if(face.x>face.y) st=vec2(local.z*5.1,local.y*7.25+.5);
   if(gold) st=vec2((local.x+local.y)*12.,local.z*44.);
   if(kind==0) st=vec2(local.x*6.2,local.z*13.+.51);
   inlay=texture(scroll,st).rgb;
  }
  float height=.00017*(texture_set.g-.5)-.00042*texture_set.b;
  height+=leather?.00061*(texture_set.a-.5):.00056*(inlay.g-.48);
  n=relief(VERTEX,n,height);
 }
 float patina=texture_set.r;
 float grain=texture_set.g-.5;
 float scuff=texture_set.b;
 float hide=texture_set.a;
 float openness=smoothstep(.02,1.,COLOR.a);
 vec3 sky=reflect(-VIEW,n);
 vec3 world_ray=mat3(INV_VIEW_MATRIX)*sky;
 vec3 world_n=mat3(INV_VIEW_MATRIX)*n;
 vec3 sun=normalize(vec3(-.67,.485,.562));
 float edge=pow(1.-clamp(abs(dot(n,VIEW)),0.,1.),3.);
 float light=max(0.,dot(world_n,sun));
 float hemi=smoothstep(-.25,.38,world_ray.y);
 vec3 env=mix(vec3(.215,.153,.097),vec3(.5,.66,.82),hemi);
 float gloss=clamp(.45+.43*patina+.16*grain-.16*scuff,.2,.88);
 if(detailed && !leather){
  vec3 valley=sky_light(world_ray,5.7-gloss*4.3);
  env=mix(vec3(.17,.127,.091),valley,hemi);
 }
 float glint=pow(max(0.,dot(world_ray,sun)),mix(18.,115.,gloss));
 float line=exp(-abs(world_ray.y-.14)*11.);
 float softbox=pow(max(0.,dot(sky,normalize(vec3(-.39,.8,.27)))),11.);
 float gleam=.76*glint+.19*softbox+.115*line;
 vec3 dye=lacquer(COLOR.rgb,kind,lineage);
 float gild=gold?1.:inlay.r;
 vec3 tint=mix(vec3(.71,.81,.94),vec3(1.,.714,.345),gild);
 vec3 metal=mix(dye,vec3(.79,.518,.216),inlay.r*.88);
 float sweep=1.-smoothstep(.0,.14,abs(local.z-mix(.52,-.74,refill)));
 float wear=clamp(.55+patina*.78+grain*.24,.39,1.25);
 vec3 c=metal*(.48+.46*light+.19*world_n.y)*wear;
 c+=tint*(env*(.11+.16*gloss+.34*edge)+gleam)*(gold?1.18:(enamel?.52:.78));
 c=mix(c,vec3(.125,.068,.031),(inlay.b-inlay.r)*.63);
 c+=tint*scuff*(.31+.21*light);
 if(gold){
  c*=mix(vec3(.48,.53,.51),vec3(1.06,.99,.93),smoothstep(.06,.72,patina));
  c+=tint*(.1*edge+.13*line);
 }else if(kind==4){
  c=mix(rune,vec3(1.),.11+.18*pulse)*(.82+.16*light+.21*pulse);
  if(local.y<.04 && local.z<.13 && local.z>-.15 && abs(local.x)>.097){
   c*=.22+.78*step((.114-local.z)/.225,max(max(charge,pulse),refill<1.?refill:0.));
  }
 }else if(leather){
  // Burnished ridges and dark creases in the glove catch the sky
  // as the wrist turns, with a flat fallback for compact materials.
  float crease=detailed?smoothstep(.24,.76,texture_set.a):.5;
  // A rolled cuff, saddle stitching and compressed folds follow the
  // glove in object space. Fade fine thread at grazing angles.
  vec2 leather_uv=vec2(local.z+.43*local.x,local.y+.21*local.x);
  float fold=leather_uv.y+.003*sin(leather_uv.x*97.)+.0014*grain;
  if(sidearm){
   // A single seam follows the thumb, with finer stitches where
   // the glove is close enough for individual threads to resolve.
   fold=.037+local.x+.016*sin(local.z*24.)+.29*local.y;
   leather_uv.x=local.z-.54*local.y;
   dye*=vec3(.84,.88,.92);
  }
  float seam=abs(fract(fold*9.6+.14)-.5);
  float aa=min(.22,fwidth(fold)*9.6);
  if(sidearm) seam=abs(fold*9.6);
  float thread=1.-smoothstep(.007,.018+aa,abs(seam-.042));
  thread*=smoothstep(-.23,.27,sin(leather_uv.x*646.))*(1.-smoothstep(.009,.04,aa));
  float gather=1.-smoothstep(.009,.049+aa,seam);
  c=dye*(.43+.42*hide+.7*light+.085*grain+.15*crease)*wear;
  c+=vec3(.14,.125,.104)*pow(1.-clamp(abs(dot(n,VIEW)),0.,1.),3.)*(.4+.6*crease);
  c+=vec3(.49,.336,.213)*(.37*edge+.35*gleam+.16*light)*hide;
  if(detailed){
   if(sidearm){
    float crease_wave=leather_uv.x*347.+1.3*grain+2.4*sin(local.x*71.+local.y*38.);
    float crease_shadow=smoothstep(.45,.97,sin(crease_wave))*(1.-smoothstep(.42,2.6,fwidth(crease_wave)));
    c*=1.-.21*crease_shadow;
   }
   c*=1.-(sidearm?.29:.52)*gather;
   c=mix(c,vec3(.54,.397,.237)*(.51+.53*light),thread*.84);
   c+=env*edge*.094;
  }
 }else if(kind==6){
  vec2 p=(local.xy-vec2(0.,.181))/.069;
  vec3 tilted=normalize(n+vec3(p*.36,0.));
  vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,tilted);
  vec3 lens=glass(p,sky);
  if(detailed) lens=lens*.46+sky_light(ray,1.2)*vec3(.21,.44,.53)*smoothstep(-.32,.08,ray.y);
  float catchlight=length((p-vec2(-.42,.55))*vec2(.61,1.));
  lens+=vec3(.69,.89,1.)*exp(-catchlight*catchlight*78.);
  c=lens*(1.-.77*smoothstep(.68,1.,length(p)));
 }else if(kind==9){
  c=mix(rune,vec3(1.),.16+.69*flare);
 }else if(kind==11){
  // Follow the curve of the walnut stock. Attenuate fine grain as the
  // grain lines converge toward the tip of the held model.
  float along=local.z;
  float cross_grain=local.y+.29*local.x+.011*sin(23.*along+local.y*25.);
  float knot=sin(cross_grain*125.+along*11.+patina*4.);
  float fibre=720.*cross_grain+2.3*knot+3.7*patina+2.4*grain;
  float stripe=(sin(fibre)+.5*sin(1.72*fibre+1.6*knot))*(1.-smoothstep(.48,3.,fwidth(fibre)));
  vec3 timber=mix(vec3(.11,.052,.029),vec3(.48,.267,.144),
   clamp(.14+.49*patina+.33*grain+.088*stripe+.061*knot,0.,1.));
  c=timber*(.61+.63*light+.22*world_n.y);
  c+=env*(.08+.24*edge)+.25*gleam;
 }else if(kind==12 || kind==13){
  vec3 alloy=kind==12?vec3(.39,.39,.41):vec3(.87,.77,.61);
  float rubbed=smoothstep(.36,.74,patina+.22*grain+.31*scuff);
  float mirror=.16+.53*rubbed+.32*edge;
  c=alloy*(.29+.31*light+.21*world_n.y)*wear;
  c+=alloy*(env*mirror+gleam*(.57+.61*rubbed));
  c+=vec3(.53,.474,.38)*scuff;
  if(detailed && kind==12){
   float rim_line=abs(abs(local.x)-.025);
   float rubbed_edge=1.-smoothstep(.0005,.0024+fwidth(local.x),rim_line);
   c+=vec3(.26,.221,.165)*rubbed_edge*smoothstep(.06,.075,local.y)*(.44+.56*rubbed);
   c*=.8+.31*patina+.19*grain;
  }
 }else if(kind==14){
  float facing=clamp(abs(dot(n,VIEW)),0.,1.);
  float depth=1.-smoothstep(.15,.93,facing);
  c=mix(vec3(.019,.084,.08),rune*.46,depth+.21*pulse);
  c+=env*(.08+.27*edge)+gleam*.79;
  c+=vec3(.93,.99,1.)*pow(max(0.,dot(sky,normalize(vec3(-.44,.79,.28)))),44.);
 }else if(kind>=7){
  vec3 core=crystal(local,n,edge,kind==8);
  if(detailed && kind!=10){
   vec2 uv=local.xy*1.93+local.z*vec2(.72,.35);
   vec2 swirl=texture(tooling,uv+vec2(.019,-.035)*TIME).rg;
   float vein=texture(tooling,uv+swirl*.091+vec2(.012,.062)*TIME).r;
   float hot=smoothstep(.42,.76,vein);
   vec3 color=kind==7?vec3(1.,.21,.018):vec3(.051,.61,1.);
   core=mix(core*.29,color,.27+.56*hot);
   core+=vec3(1.,.92,.68)*(1.-smoothstep(.0,.039,abs(vein-.67)))*.53;
   core+=color*.51*exp(-12.*length(local.xy));
  }
  if(kind==10){
   float smoke=sin(29.*local.y+patina*5.+TIME*.91+1.4*sin(local.x*52.+TIME));
   core=mix(vec3(.043,.074,.116),vec3(.55,.72,.73),.44+.31*smoke+.13*grain);
  }
  c=core*(.7+.21*world_n.y)+env*(.105+.39*edge)+gleam*.53;
 }
 if(kind<=3 || leather || kind>=11){
  c*=.47+.53*openness;
  c*=.85+.15*smoothstep(-.17,.1,local.y);
 }
 if(refill<1. && detailed){
  float trail=kind==4?1.:.061+.68*inlay.r;
  c+=rune*trail*sweep;
 }
 // Light from the front glances across the lacquer and the fingertips.
 float radiance=smoothstep(.23,.83,-local.z+.33);
 c+=flare*rune*(.13+.41*light)*radiance;
 if(detailed && (kind==0 || gold || enamel)){
  float halo=exp(-44.*length(local-vec3(0.,.11,.27)));
  c+=rune*halo*(.11+.49*pulse);
 }
 if(sidearm){
  // Short-lived reflected light across the front and upper facets.
  float spill=exp(-6.4*max(0.,local.z+.39));
  c+=flare*rune*spill*(.38+.46*openness+.24*edge);
 }
 // The pistol and hand receive the scene sun, shadows and nearby
 // spell light. Keep the baked fill and preserve self-lit effects.
 float direct=(sidearm && detailed && kind!=9 && kind!=14)?1.:0.;
 NORMAL=n;
 ALBEDO=c*direct*.94;
 EMISSION=c*(1.-direct*.31);
}
