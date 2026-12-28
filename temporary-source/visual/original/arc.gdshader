shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;

uniform vec3 rune : source_color;
uniform float pulse;
uniform float flare;
uniform float charge;
uniform bool detailed = true;
varying vec3 local;

void vertex(){
 if(UV.x>8.5){
  vec3 center=vec3(0.,.019,UV.y);
  VERTEX=mix(center,VERTEX,smoothstep(.06,.91,flare));
 }
 local=VERTEX;
 // Compress only depth toward the near plane. Keep perspective and
 // self-occlusion intact when scenery intersects the held model.
 POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 POSITION.z=mix(POSITION.z,POSITION.w,.92);
}

float noise3(vec3 p){
 p=fract(p*.1031);
 p+=dot(p,p.yzx+33.33);
 return fract((p.x+p.y)*p.z);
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

void fragment(){
 int kind=int(UV.x+.5);
 vec3 n=normalize(NORMAL);
 vec3 sky=reflect(-VIEW,n);
 vec3 world_ray=mat3(INV_VIEW_MATRIX)*sky;
 float edge=pow(1.-abs(dot(n,VIEW)),3.);
 float light=clamp(dot(n,normalize(vec3(-.55,.82,.18))),0.,1.);
 float hemi=smoothstep(-.42,.65,world_ray.y);
 vec3 env=mix(vec3(.16,.082,.045),vec3(.32,.51,.74),hemi);
 float line=exp(-abs(world_ray.y-.12)*11.);
 float streak=exp(-abs(sky.x+.47*sky.y+.17)*8.);
 float grain=detailed?(noise3(floor(local*680.))-.5)*(1.-smoothstep(.001,.006,length(fwidth(local)))):0.;
 float brush=sin(local.z*486.+grain*1.7+local.y*11.);
 float glint=pow(max(0.,dot(sky,normalize(vec3(-.51,.78,.35)))),14.);
 bool gold=kind==1 || kind==2;
 vec3 tint=gold?vec3(1.,.74,.36):vec3(.75,.91,1.);
 vec3 c=COLOR.rgb*(.47+.42*light+.11*n.y);
 c*=1.+.08*grain+.021*brush;
 c+=tint*(env*(.09+.33*edge)+(.08*line+.12*streak+.44*glint)*(gold?1.6:.78));
 if(gold){
  float patina=.5+.24*sin(local.z*87.+local.y*33.)+.13*sin(local.y*126.+local.x*76.);
  c*=.76+.29*patina+.23*grain;
  c+=tint*(.14*edge+.19*line+.18*glint);
 }else if(kind==3){
  // Fine gilt diamond tracery under the enamel.
  vec2 tile=abs(fract(vec2(local.z*14.,(local.x+local.y)*16.))-.5);
  float engraving=1.-smoothstep(.012,.043,abs(tile.x+tile.y-.47));
  c=mix(c,vec3(.84,.56,.21),engraving*.22);
  c+=vec3(.15,.36,.5)*edge+.12*glint;
 }else if(kind==4){
  c=mix(rune,vec3(1.),.11+.18*pulse)*(.82+.16*light+.21*pulse);
  if(local.y<.04 && local.z<.13 && local.z>-.15 && abs(local.x)>.097){
   c*=.22+.78*step((.114-local.z)/.225,max(charge,pulse));
  }
 }else if(kind==5){
  c=COLOR.rgb*(.65+.72*light+.21*grain)+vec3(.31,.22,.16)*(.51*edge+.27*glint+.18*light);
 }else if(kind==6){
  c=glass((local.xy-vec2(0.,.181))/.069,sky);
 }else if(kind==9){
  c=mix(rune,vec3(1.),.16+.69*flare);
 }else if(kind>=7){
  c=crystal(local,n,edge,kind==8);
 }
 c+=flare*rune*(.13+.27*light)*smoothstep(.0,.73,-local.z);
 // Soft contact shadows under the inlays and around the cuff.
 if(kind<=3 || kind==5){
  float seam=min(abs(local.z-.16),abs(local.z+.19));
  c*=1.-.24*exp(-74.*seam);
  c*=.84+.16*smoothstep(-.17,.1,local.y);
 }
 ALBEDO=c;
}
