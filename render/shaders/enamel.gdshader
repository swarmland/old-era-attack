shader_type spatial;
render_mode cull_disabled, diffuse_burley;
#include "res://render/shaders/sky_light.gdshaderinc"
#include "res://render/shaders/water_light.gdshaderinc"
uniform sampler2D riverbed : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D blocks_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D blocks_nor_gl : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2D planks_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D planks_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D court : repeat_disable,filter_linear_mipmap;
uniform sampler2D wardrobe : repeat_disable,filter_linear_mipmap;
uniform sampler2D veterans : repeat_disable,filter_linear_mipmap;
uniform sampler2D portraits : repeat_disable,filter_linear_mipmap;
uniform vec3 stride_drape = vec3(0.);
varying vec3 local_pos;
varying vec3 axis;
void vertex(){
 // Vary the spring rim by location. Compress the exposed upper
 // surfaces, preserving the submerged base and the level water mesh.
 if(COLOR.a>.057 && COLOR.a<.071){
  float phase=dot(MODEL_MATRIX[3].xz,vec2(.27,.53));
  float wear=sin(VERTEX.x*2.6+.84*VERTEX.z+phase)*cos(VERTEX.z*1.76-phase);
  VERTEX.y-=max(0.,VERTEX.y-.042)*(.13+.32*wear);
 }
 // Erode exposed merlons in world space. Equal corners on the cap
 // and its support move together, leaving the lower courses level.
 if(COLOR.a>.407 && COLOR.a<.421 && VERTEX.y>4.33){
  vec2 edge=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
  float chip=sin(dot(edge,vec2(2.71,3.27)))*cos(dot(edge,vec2(-1.68,1.14)));
  VERTEX.y-=(VERTEX.y-4.33)*(.086+.128*chip);
 }
 local_pos=VERTEX;
 // Compress the lid geometry and its texture together around the eye line.
 if(UV2.y < -4.5 && UV2.y > -8.5){
  vec2 delta=vec2(abs(VERTEX.x)-.0381,VERTEX.y-1.6589);
  float cycle=mod(TIME+MODEL_MATRIX[3].x*.18,4.67);
  float blink=1.-smoothstep(.012,.108,abs(cycle-.54));
  float lid=(1.-smoothstep(.011,.026,abs(delta.y)))*(1.-smoothstep(.017,.033,abs(delta.x)))*smoothstep(.104,.121,VERTEX.z);
  VERTEX.y-=delta.y*blink*.91*lid;
  local_pos.y+=.019*blink*lid;
 }
 axis=NORMAL;
 if(UV2.y>.5){
  float gust=TIME*2.34+dot((MODEL_MATRIX*vec4(VERTEX,1.)).xz,vec2(.87,1.53));
  VERTEX.xz+=vec2(.084,.035)*VERTEX.y*VERTEX.y*(sin(gust)+.36*cos(1.75*gust));
 }
 if(UV.x< -1.5){
  float u=-UV.x-2.;
  float phase=TIME*3.6-7.5*u+MODEL_MATRIX[3].x*.51;
  VERTEX.z+=u*(.17*sin(phase)+.058*sin(phase*1.89+UV.y));
  VERTEX.y+=u*.062*sin(phase+.47);
 }else if(UV.y>0.){
  // Robe pleats follow the leg underneath, with the belt pinned in place.
  float side=smoothstep(-.156,.156,VERTEX.x)*2.-1.;
  vec2 step_dir=stride_drape.xy*side;
  float knee=max(0.,stride_drape.z*side);
  float front=smoothstep(-.03,.13,VERTEX.z);
  vec2 extension=vec2(.25,.305)*step_dir;
  extension.y+=front*(.133*knee+.144*length(stride_drape.xy));
  VERTEX.xz+=extension*UV.y;
  VERTEX.y+=UV.y*(.062*knee+.047*length(step_dir));
 }
 if(UV.x>.5){
  float hem=max(0.,1.41-VERTEX.y);
  float wind=TIME*3.4+MODEL_MATRIX[3].x*.7+VERTEX.x*3.;
  VERTEX.z-=hem*(.088+.064*sin(wind)+.021*sin(2.3*wind));
  VERTEX.x+=hem*.046*sin(TIME*2.52+MODEL_MATRIX[3].x*.49);
 }
}
// Resolve a small height field against the actual surface, without requiring UV tangents.
vec3 relief(vec3 pos, vec3 n, float h){
 vec3 x=dFdx(pos), y=dFdy(pos);
 vec3 a=cross(y,n), b=cross(n,x);
 float det=dot(x,a);
 vec3 g=(a*dFdx(h)+b*dFdy(h))*sign(det)/max(.0000004,abs(det));
 return normalize(n-g/(1.+1.4*length(g)));
}
void fragment(){
 vec3 p=local_pos;
 vec3 base=COLOR.rgb;
 float kind=round(COLOR.a*5.);
 float pool_pixel=length(fwidth(p.xz));
 vec2 pool_normal=vec2(0.);
 bool pool=COLOR.a>.075 && COLOR.a<.125;
 // Packed alpha is quantized to bytes. Water must never round into the brass range.
 if(pool) kind=0.;
 bool bridge=COLOR.a>.425 && COLOR.a<.47;
 bool stone=kind==2. || kind==0.;
 bool roof=COLOR.a>.635 && COLOR.a<.69;
 bool wood=kind==3. && !roof;
 float metal=float(kind==1. || (kind==4. && COLOR.a>.79 && COLOR.a<.821));
 vec3 world_n=mat3(INV_VIEW_MATRIX)*NORMAL;
 vec2 uv=p.xy+vec2(.61,-.73)*p.z;
 bool infill=COLOR.a>.37 && COLOR.a<.39;
 if(infill && abs(axis.x)>abs(axis.z)) uv=p.zy;
 if(wood) uv=vec2(p.z*.09+p.y*.13,p.x+p.y*.83+sin(p.z*4.)*.018);
 float grain=texture(noise_map,uv*(stone?.42:1.35)).r;
 float pores=texture(noise_map,uv*4.7).r;
 float rough=grain*.72+pores*.28-.5;
 float height=(stone?.032:(wood?.009:.0018))*rough;
 base=mix(base,vec3(dot(base,vec3(.25,.62,.13))),.22);
 base*=.84+rough*(stone?.79:(wood?.76:.37));
 if(kind==1.) base=mix(base,vec3(.57,.388,.165),.43);
 if(kind==5. && COLOR.a>.985){
  // Velvet nap and woven threads soften at distance to avoid moire.
  vec2 weave=uv*205.;
  float mask=1.-smoothstep(.43,2.45,length(fwidth(weave)));
  float yarn=cos(weave.x)*sin(weave.y);
  base*=.92+.081*yarn*mask+.22*rough;
  height+=.00051*mask*yarn;
  float dirt=1.-smoothstep(.09,.54,p.y+.18*rough);
  base=mix(base,vec3(.21,.147,.088)*(.72+pores),dirt*.46);
  vec2 twill=(uv+vec2(uv.y,-uv.x))*66.;
  float fold=sin(twill.x+.7*sin(twill.y*.51));
  height+=.00091*fold*mask;
  base*=1.+.064*fold*mask;
 }
 if(UV.x>.5){
  vec2 stitch=(p.xy+vec2(p.y,-p.x))*110.;
  float thread=sin(stitch.x)*sin(stitch.y);
  base*=1.12+.09*thread+.27*rough;
  // Diamond and sunburst worked into the folds, not floating geometry.
  vec2 center=vec2(p.x,(p.y-1.025)*.81)*1.48;
  float radius=length(center);
  float angle=atan(center.y,center.x);
  float gem=abs(center.x)+abs(center.y);
  float ray=abs(sin(8.*angle));
  float edge=min(abs(gem-.123),abs(gem-.099));
  float pattern=min(edge,abs(radius-.148));
  pattern=min(pattern,abs(radius-.18+.022*ray));
  float gilding=1.-smoothstep(.002,.005+fwidth(radius)*.45,pattern);
  gilding=max(gilding,1.-smoothstep(.032,.038,gem));
  base=mix(base,vec3(.68,.49,.24)*(1.+rough*.5),gilding);
  metal=max(metal,.6*gilding);
  height+=.001*gilding;
 }
 // Dominant-axis projection follows the model as it turns. Preserve the
 // orientation of the stone courses around both sides of a corner.
 vec3 n=abs(axis);
 vec2 map_uv=n.y>max(n.x,n.z)?p.xz:(n.x>n.z?p.zy:p.xy);
 map_uv*=vec2(1.,-1.);
 vec2 bump=vec2(0.);
 if(kind==2.){
  map_uv*=.31;
  vec2 ground=(MODEL_MATRIX*vec4(p,1.)).xz;
  bool paving=bridge && n.y>.8 && p.y<.11;
  bool curtain=COLOR.a>.407 && COLOR.a<.421;
  if(curtain && n.y>.78) map_uv=ground*.38;
  if(paving) map_uv=ground*.52;
  vec3 rock=texture(cliff_diff,map_uv).rgb;
  bump=texture(cliff_nor_gl,map_uv).rg*2.-1.;
  // Rain streaks, darkened mortar and algae collect at footing level.
  float stain=texture(noise_map,vec2((ground.x+ground.y)*.67,p.y*.067)).r;
  float lichen=1.-smoothstep(.05,1.25,p.y+.92*(grain-.48)+.48*(stain-.5));
  if(paving){
   // Each quarried block has a physical bevel. Use uncut rock here
   // so the joint pattern comes from geometry alone.
   rock=mix(rock,vec3(dot(rock,vec3(.27,.64,.09))),.39);
  }
  else if(n.y<.78 && !(UV.x>.24 && UV.x<.26)){
   // A continuous course at returns, with finer grain from the slate.
   vec2 joint=vec2(n.x>n.z?p.z:p.x,-p.y)/4.8;
   joint.x+=fract(dot(MODEL_MATRIX[3].xz,vec2(.158,.376)));
   vec3 cut=texture(blocks_diff,joint).rgb;
   // Linear XY normals and depth baked from the very same stone faces.
   // Fade the mortar at distance to avoid sparkling along thin joints.
   vec3 bed=texture(blocks_nor_gl,joint).rgb;
   float crest=smoothstep(.018,.32,bed.b);
   float close_view=1.-smoothstep(.008,.038,length(fwidth(joint)));
   float cavity=(1.-crest)*close_view;
   float salt=smoothstep(.54,.76,stain*.56+grain*.44);
   rock=mix(cut*(1.24+.32*rock),rock,.105);
   rock*=mix(vec3(1.),vec3(.86,.91,.79),salt);
   rock*=1.-.28*cavity;
   bump=(bed.rg*2.-1.)*(.58+.31*close_view);
   height+=.018*(bed.b-.5)*close_view;
   rough+=.11*cavity-.13*bed.b;
   lichen=max(lichen,.41*(1.-crest)*smoothstep(.35,.74,stain));
   rough+=.17*(1.-crest)-.26*lichen;
   // Traces of lime wash survive above the splash zone, especially
   // under the eaves. Leave exposed stone where rain has cut through.
   if(infill){
    float wash=smoothstep(.22,.54,.35*grain+.35*stain+.3*pores+.23*(p.y-1.));
    float plaster=wash*(.78+.22*crest);
    rock=mix(rock,vec3(.50,.524,.538)*(.83+.205*grain+.14*pores),plaster);
    bump*=1.-.84*plaster;
    height*=1.-.68*plaster;
    height-=.005*(bed.b-.5)*close_view*plaster;
   }
  }
  // Break the identical outlines of consecutive sunlit battlements.
  float runoff=texture(noise_map,ground*.11+vec2(.22,.31)).r;
  float crust=smoothstep(.49,.73,runoff*.61+grain*.39);
  if(!bridge){
   // Water follows the same exposed stone across adjoining wall sections.
   float damp=texture(noise_map,ground*.018+vec2(.58,.27)).r;
   float drip=smoothstep(.48,.74,.38*stain+.41*damp+.21*runoff);
   float moss=drip*smoothstep(.27,.71,grain+.34*(pores-.5));
   base*=mix(vec3(.78,.765,.726),vec3(1.12,1.08,1.),smoothstep(.26,.72,damp));
   base*=mix(vec3(1.),vec3(.46,.57,.38),moss);
   base*=1.-.25*drip*(1.-n.y);
   if(curtain){
    // Keep walked and sunlit tops clear. Streaks survive on sheltered
    // returns, especially below the string course and at the footing.
    float catchment=1.-smoothstep(.27,1.68,p.y);
    catchment+=.83*(1.-smoothstep(.24,1.46,abs(p.y-3.16)));
    catchment+=.26*(1.-smoothstep(.09,.83,abs(p.y-1.55)));
    float bloom=smoothstep(.39,.68,.4*damp+.49*stain+.11*pores)*catchment;
    bloom+=.38*smoothstep(.48,.76,stain*.59+damp*.41)*(1.-n.y);
    base*=mix(vec3(.92,.98,1.03),vec3(.44,.56,.37),min(1.,bloom));
    if(n.y>.78){
     float patina=smoothstep(.41,.67,.76*damp+.24*runoff);
     base=mix(vec3(.44,.422,.381),base,.39+.26*bloom);
     base*=mix(vec3(1.),vec3(.65,.72,.58),patina);
     bump*=.38;
     height*=.08;
    }
   }
   rough+=.14*moss-.11*drip;
  }
  base*=mix(vec3(1.04,1.,.95),vec3(.63,.69,.615),crust*.76);
  base*=.31+1.43*rock;
  if(bridge){
   // Damp, sheltered stone darkens next to parapets. The tracks vary
   // continuously along all spans, even where the masonry starts over.
   float rain=texture(noise_map,ground*.046).r;
   float fleck=texture(noise_map,ground*.52).r;
   float edge=smoothstep(1.42,2.63,abs(p.z)+.64*(rain-.5));
   lichen*=edge*smoothstep(.32,.61,.68*rain+.32*fleck);
   if(paving){
    float rut=abs(abs(p.z)-.78+.14*(rain-.5)+.05*(fleck-.5));
    float track=1.-smoothstep(.041,.218,rut);
    float polished=track*smoothstep(.21,.62,rain);
    float worn=smoothstep(.037,.049,p.y);
    base=mix(vec3(.54,.518,.454),base,.73)*(.88+.38*rock);
    base*=mix(.51,1.17,worn);
    base*=(.93+.32*(rain-.5)+.22*(fleck-.5))*(1.-edge*.34-polished*.23);
    // Dirt carried onto the first courses by passing feet and carts.
    float apron=smoothstep(3.18,4.62,abs(ground.x)+.6*(fleck-.5)+.35*(grain-.5));
    apron*=1.-smoothstep(4.62,5.16,abs(ground.x));
    apron*=1.-smoothstep(2.5,3.4,abs(ground.y));
    base*=mix(vec3(.87,.89,.92),vec3(.59,.56,.49),apron*(.65+.35*fleck));
    rough-=.57*polished;
    bump*=.69-.34*polished;
    height-=.023*polished;
   }
  }
  base*=mix(vec3(.68,.719,.55),vec3(1.),1.-lichen);
  if(!paving) base*=.81+.33*stain+.14*(grain-.5);
  height*=.39;
 }else if(pool){
  // Each spring mesh rotates independently. Reflections use a
  // world-aligned offset from the pool centre, as in daylight.
  vec2 q=(mat3(MODEL_MATRIX)*p).xz;
  float spring=step(.107,COLOR.a);
  float drift=texture(noise_map,q*.127+vec2(.021,.029)*TIME).r;
  float ripple=texture(noise_map,q.yx*.21+vec2(-.028,.021)*TIME).r;
  float radius=length(q);
  float shoal=smoothstep(.49,1.58,radius+.34*(drift-.5))*spring;
  pool_normal=spring_slope(noise_map,q,MODEL_MATRIX[3].xz,TIME,pool_pixel);
  vec2 flow=vec2(drift,ripple)-.5;
  float depth=mix(.89,.085,shoal)*(.77+.44*drift);
  vec3 incident=mat3(INV_VIEW_MATRIX)*(-VIEW);
  vec2 below=q+bed_offset(incident,pool_normal,depth);
  vec3 bed=texture(riverbed,below*.41).rgb;
  float caustic=1.-smoothstep(.005,.075,abs(drift+ripple-.98));
  height=dot(flow,vec2(.014,.009))+.03*pool_normal.y;
  vec3 clear=exp(-depth*vec3(3.4,2.24,1.81));
  base=mix(vec3(.073,.205,.191),bed*vec3(1.08,1.29,1.24),clear);
  base+=vec3(.044,.147,.125)*(caustic*(.32+.7*shoal)+.84*pool_normal.y+.36*drift);
  base*=1.-.44*smoothstep(1.29,1.68,radius)*spring;
 }else if(kind==0.){
  map_uv*=.41;
  vec3 mineral=texture(cliff_diff,map_uv).rgb;
  float fault=texture(noise_map,vec2(p.x+p.z,p.y*3.4+p.x*.51)*.27).r;
  base*=(.18+1.98*mineral)*(.67+.56*fault);
  bump=texture(cliff_nor_gl,map_uv).rg*2.-1.;
  height*=.35;
  float weather=smoothstep(.39,.64,grain*.71+pores*.29-.11*p.y);
  base=mix(base,vec3(.27,.292,.155),weather*.38);
 }
 if(COLOR.a>.015 && COLOR.a<.045){
  base=vec3(.32,.205,.128)*(.69+1.25*rough+.26*grain);
  height=.038*rough;
 }
 if(roof){
  // Project the rows down the pitch and offset alternate courses.
  // The dormers run perpendicular to the ridge of the main hall.
  float along=n.x>=n.z?p.z:p.x;
  float down=n.x>=n.z?abs(p.x):abs(p.z);
  vec2 sl=vec2(along*3.94,(down*n.y-p.y*max(n.x,n.z))*3.55);
  // Water runs down the pitch. Vary wear by building and by course.
  vec2 origin=MODEL_MATRIX[3].xz;
  float runoff=texture(noise_map,sl*vec2(.18,.042)+origin*.241).r;
  float weather=texture(noise_map,sl*.063+origin*.157).r;
  sl.y+=.13*(grain-.5)+.046*(pores-.5)+.11*(weather-.5);
  vec2 pixel=fwidth(sl);
  float row=fract(41.23*fract((floor(sl.y)+origin.x)*.713));
  sl.x+=.5*mod(floor(sl.y),2.)+.32*(row-.5)+.064*(runoff-.5);
  vec2 tile=floor(sl)+floor(MODEL_MATRIX[3].xz*7.);
  vec2 st=fract(sl);
  float variance=fract(52.982*fract(dot(tile,vec2(.06711056,.00583715))));
  float lod=1.-smoothstep(.26,1.04,max(pixel.x,pixel.y));
  float chip=smoothstep(.68,.83,pores+.22*(variance-.5));
  float lip=st.y+.084*abs(st.x-.5)+.093*(variance-.5)-.11*chip;
  float bevel=smoothstep(.01,.093,min(st.x,1.-st.x));
  float joint=smoothstep(.012,.14,lip)*bevel;
  float shine=smoothstep(.82,.97,lip)*bevel;
  float patina=smoothstep(.36,.76,grain+.23*(pores-.5));
  base=mix(base,base*vec3(.82,1.04,1.08),patina*.58);
  base*=1.13+.26*(grain-.5)+lod*(.39*(variance-.5)-.54*(1.-joint)+.19*shine);
  float damp=smoothstep(.42,.72,weather+.37*(runoff-.5)+.17*(variance-.5));
  float moss=smoothstep(.56,.77,.49*grain+.51*pores+.28*damp-.12*lip);
  float value=dot(base,vec3(.26,.65,.09));
  base*=1.-.27*damp-.21*lod*(1.-smoothstep(.04,.33,lip));
  base=mix(base,vec3(.81,.87,.54)*value,moss*.73);
  height+=lod*(.018*st.y+.012*joint-.006*chip+.007*moss);
  rough-=.19*shine*lod;
 }
 if(wood){
  // Scaffold UVs follow the length of each hewn beam. Sample a single
  // plank across the beam and different stretches along its length.
  bool beam=UV.y<-.99 && UV.x> -1.;
  bool cut_end=beam && UV.x>0.;
  if(cut_end) map_uv=UV*.27;
  else if(beam) map_uv=vec2(.46+.079*UV.x,-UV.y*.32);
  else map_uv=map_uv.yx*.44;
  vec3 timber=texture(planks_diff,map_uv).rgb;
  if(beam){
   float damp=1.-smoothstep(.03,.86,p.y+.31*(grain-.5));
   base=base*(.38+2.19*timber)*mix(vec3(1.),vec3(.63,.66,.53),damp);
   base=mix(base,vec3(.57,.47,.342),smoothstep(.61,.78,grain)*.29);
   if(cut_end){
    vec2 disc=(UV-vec2(.24,-2.))/.19;
    float r=length(disc+vec2(.23,-.18))+.22*(pores-.5);
    float rings=sin(r*27.)*(1.-smoothstep(.036,.13,fwidth(r)));
    base*=vec3(1.04,.95,.85)*(.88+.14*rings);
    height+=.00086*rings;
   }
  }else base*=.53+1.75*timber;
  bump=texture(planks_nor_gl,map_uv).rg*2.-1.;
 }
 // Cotangent frame from screen derivatives gives the relief the right
 // orientation even on opposite faces and nonuniformly scaled scenery.
 vec3 du=cross(dFdy(VERTEX),NORMAL);
 vec3 dv=cross(NORMAL,dFdx(VERTEX));
 vec3 t=du*dFdx(map_uv.x)+dv*dFdy(map_uv.x);
 vec3 b=du*dFdx(map_uv.y)+dv*dFdy(map_uv.y);
 float inv=inversesqrt(max(1.e-12,max(dot(t,t),dot(b,b))));
 NORMAL=normalize(relief(VERTEX,NORMAL,height)+(t*bump.x-b*bump.y)*inv*.79);
 // Oxide in recesses and fine, uneven burnishing on exposed trim.
 if(metal>.5 && COLOR.a<.82){
  float wear=texture(noise_map,uv*vec2(9.,1.2)).r;
  float tarnish=smoothstep(.49,.75,pores*.43+wear*.57+UV2.x*.38);
  base*=mix(vec3(1.1,1.07,1.),vec3(.56,.635,.58),tarnish);
  rough+=.46*tarnish+.26*(wear-.5);
 }
 // Project in bind space so cloth and metal follow the articulated joints.
 // Mirror within each tile and bound the mip footprint at quadrant borders.
 float swatch=-round(UV2.y);
 if(swatch>0. && swatch<5.){
  vec2 plane=n.y>max(n.x,n.z)?p.xz:(n.x>n.z?p.zy:p.xy);
  float scale=swatch==1.?5.2:(swatch==2.?2.05:3.5);
  vec2 coord=plane*scale;
  vec2 tile=vec2(mod(swatch-1.,2.),floor((swatch-1.)*.5));
  vec2 atlas=(tile+.046+.908*abs(fract(coord*.5)*2.-1.))*.5;
  float lod=clamp(log2(max(.001,length(fwidth(coord))*435.)),0.,5.);
  vec3 fabric=textureLod(wardrobe,atlas,lod).rgb;
  if(swatch==1.) base=fabric*.96;
  if(swatch==2.){
   float gild=smoothstep(.01,.41,fabric.r-fabric.b);
   base=mix(base*(.54+fabric.g*1.29),fabric*.96,gild*.84);
   metal=gild*.46;
  }
  if(swatch==3.) base=mix(base,fabric,.77);
  if(swatch==4.) base*=.31+fabric.g*1.48;
  rough+=.4*(fabric.g-.4);
 }
 // Mirror inside each swatch. Narrow the UV footprint before the
 // coarsest mip levels would bleed colors across the atlas.
 if(swatch>=10.){
  float id=swatch-10.;
  vec2 tile=vec2(mod(id,4.),floor(id*.25));
  float freq=id>=12.?3.9:1.93;
  vec2 coord=vec2(p.x+.53*p.z,-p.y)*freq+vec2(.35,.09);
  if(UV.x>.5) coord=vec2(.5+p.x*1.34,.5+(1.018-p.y)*1.29);
  vec2 sample_uv=.5-abs(fract(.5*coord)*2.-1.);
  float mip=clamp(log2(max(.001,length(fwidth(coord))*265.)),0.,4.);
  vec3 silk=textureLod(court,(tile+.5+.88*sample_uv)*.25,mip).rgb;
  float thread=smoothstep(.09,.35,silk.r-silk.b);
  metal=id>=12. && id!=14.?.81:.39*thread;
  base=silk*(1.09+.21*rough);
  if(UV.x>.5){
   float dyed=(1.-thread)*smoothstep(.19,.34,abs(p.x));
   base=mix(base,COLOR.rgb*(.6+silk.g),dyed*.88);
  }
  rough+=.25*(silk.g-.43);
  NORMAL=relief(VERTEX,NORMAL,silk.g*.0012);
 }
 if(pool && COLOR.a>.107){
  NORMAL=mat3(VIEW_MATRIX)*normalize(vec3(pool_normal.x,1.,pool_normal.y));
 }
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float lamp=step(.99,COLOR.r)*step(.88,COLOR.g)*step(.46,COLOR.b)*step(COLOR.b,.56);
 ALBEDO=base*(bridge?1.:mix(.69,1.,smoothstep(0.,.78,p.y)));
 // Broaden highlights when several surface normals fall in one pixel.
 vec3 mx=dFdx(NORMAL),my=dFdy(NORMAL);
 float variance=min(.16,.17*(dot(mx,mx)+dot(my,my)));
 ROUGHNESS=clamp(mix(.84,.36,metal)+rough*.31+metal*variance,.23,1.);
 SPECULAR=.16+metal*.45;
 METALLIC=.53*metal;
 vec3 r=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,NORMAL);
 vec3 light=mix(vec3(.17,.13,.09),vec3(.86,.93,1.),smoothstep(-.12,.28,r.y+rough*.18));
 if(metal>.05 || pool){
  vec3 sky=sky_light(r,3.+rough*1.8);
  light=mix(vec3(.19,.143,.095)+.17*grain,sky,smoothstep(.009,.28,r.y+.103*rough));
 }
 EMISSION=base*metal*light*(.36+.29*rim)+vec3(.86,.91,1.)*rim*.013+lamp*vec3(.5,.28,.092);
 if(COLOR.a>.057 && COLOR.a<.071){
  // The spring sits 4 cm above the meadow. Capillary staining
  // extends further up porous faces than the glossy wet film.
  float level=p.y-.04+.052*(grain-.5)+.025*(pores-.5);
  float stain=1.-smoothstep(.048,.175,level);
  float film=1.-smoothstep(.013,.071,level);
  // Damp rock supports mottled olive growth just above the tide
  // mark. A thin meniscus picks up the sky along submerged faces.
  float colony=smoothstep(.37,.69,grain*.53+pores*.29+rough*.18);
  float moss=colony*smoothstep(.02,.13,level)*(1.-smoothstep(.16,.39,level));
  ALBEDO=mix(ALBEDO,vec3(.22,.272,.103)*(.52+grain),.81*moss);
  ALBEDO*=mix(vec3(1.),vec3(.45,.53,.54),stain);
  EMISSION+=vec3(.28,.39,.4)*(1.-smoothstep(.002,.023,abs(level)))*(.16+.31*pores);
  ROUGHNESS=mix(ROUGHNESS,.21,film);
  SPECULAR+=.31*film;
  EMISSION+=light*film*(.021+.39*rim);
 }
 if(swatch>=10.){
  // Preserve embroidery and etched detail on the unlit side of a unit.
  EMISSION+=base*(.13+.12*rim);
 }
 if(pool){
  ROUGHNESS=.23;
  SPECULAR=.52;
  float reflected=inland_reflection(dot(NORMAL,VIEW));
  ALBEDO*=1.-reflected;
  EMISSION=light*reflected+base*.49+water_glint(r,pool_pixel);
 }
 // Stone receives sky fill from above and earth bounce below.
 if(kind==2.){
  vec3 skylight=mix(vec3(.086,.067,.042),vec3(.104,.137,.176),smoothstep(-.85,.79,world_n.y));
  EMISSION+=ALBEDO*skylight*smoothstep(-.3,.92,p.y);
 }
 // Skylight catches raised folds and polished edges even inside a shadow.
 if(kind==5. || metal>.05){
  vec3 facing=mat3(INV_VIEW_MATRIX)*NORMAL;
  float skyward=smoothstep(-.65,.75,facing.y);
  vec3 sheen=mix(vec3(.51,.68,.94),vec3(1.,.82,.53),smoothstep(.08,.94,dot(facing,vec3(-.67,.49,.56))));
  EMISSION+=base*(.08+.19*skyward)+sheen*(.068+.22*skyward)*rim;
 }
 if(bridge){
  // Four fixed lanterns spill onto the flagstones without dynamic lights.
  vec3 delta=abs(p)-vec3(2.09,1.89,2.67);
  float spill=max(0.,1.-dot(delta,delta)*.084);
  EMISSION+=(base+vec3(.11,.077,.033))*vec3(.074,.043,.018)*spill*spill;
 }
 if(COLOR.a>.71 && COLOR.a<.75){
  // Faceted spell crystals retain their school color in shadow.
  ROUGHNESS=.19;
  METALLIC=.12;
  float pulse=.5+.5*sin(2.73*TIME+19.*p.y);
  EMISSION=COLOR.rgb*(.68+.59*rim+.32*pulse+.16*grain);
 }
 if(COLOR.a>.955 && COLOR.a<.985){
  // Warm light on thin skin. Keep fabric weave off the cheeks.
  float warmth=smoothstep(.32,.69,texture(noise_map,p.xy*4.).r);
  ALBEDO=COLOR.rgb*mix(vec3(.89,.78,.76),vec3(.98,.94,.91),warmth);
  if(swatch>=5. && swatch<=8.){
   float race=swatch-5.;
   vec2 tile=vec2(mod(race,2.),floor(race*.5));
   vec2 uv=vec2(.5+p.x*5.34,(1.6589-p.y)*4.98+.278);
   if(race==2.) uv+=vec2(.022,-.026);
   if(race==3.) uv.x+=.017;
   if(race==0.) uv.x+=.013;
   float mask=smoothstep(.083,.131,p.z)*(1.-smoothstep(.36,.452,abs(uv.x-.5)));
   mask*=smoothstep(.005,.095,uv.y)*(1.-smoothstep(.89,.987,uv.y));
   vec3 face=texture(portraits,.5*(tile+clamp(uv,vec2(.02),vec2(.98)))).rgb;
   if(COLOR.a<.966){
    vec2 veteran_uv=vec2(.5+p.x*5.91,(1.6589-p.y)*5.64+.227);
    if(race==1.) veteran_uv.y+=.022;
    face=texture(veterans,.5*(tile+clamp(veteran_uv,vec2(.02),vec2(.98)))).rgb;
   }
   ALBEDO=mix(ALBEDO,face,mask);
  }
  float bounce=1.-smoothstep(-.8,.18,(mat3(INV_VIEW_MATRIX)*NORMAL).y);
  EMISSION=ALBEDO*(vec3(.28,.204,.171)+bounce*vec3(.37,.25,.21))+vec3(.083,.026,.016)*rim;
  ROUGHNESS=.64;

 }
 if(COLOR.a>.755 && COLOR.a<.789){
  ALBEDO=COLOR.rgb*.82;
  ROUGHNESS=.27;
  SPECULAR=.54;
  EMISSION=COLOR.rgb*(.09+.38*step(.89,COLOR.r));
 }
 if(COLOR.a>.825 && COLOR.a<.86){
  float strand=texture(noise_map,vec2(23.*(p.x+.44*p.z)+.22*grain,p.y*1.29)).r;
  float fiber=sin(412.*(p.x+.44*p.z)+grain*14.+strand*6.);
  float glimmer=sin(p.x*1273.+p.z*722.+strand*8.+fiber);
  ALBEDO=COLOR.rgb*(.43+.81*strand+.105*fiber+.082*glimmer);
  NORMAL=relief(VERTEX,NORMAL,.00046*(fiber+.4*glimmer));
  METALLIC=0.;
  SPECULAR=.25;
  ROUGHNESS=.71;
  EMISSION=ALBEDO*.115+vec3(.14,.123,.11)*rim;
 }
 if(UV2.y>.5){
  float tip=smoothstep(.0,.88,p.y);
  ALBEDO=base*mix(vec3(.39,.41,.24),vec3(1.05,.94,.78),tip);
  EMISSION=base*tip*.18;
 }
 // Veins of molten ore break through the Titan's fractured basalt.
 if(COLOR.a>.035 && COLOR.a<.055){
  vec3 q=p*2.92+rough*.31;
  float seam=abs(sin(q.x+q.z*1.37+sin(2.8*q.y))+.52*cos(q.y*3.1-q.z));
  float width=clamp(fwidth(seam),.012,.32);
  float pulse=.83+.17*sin(TIME*1.65+p.y*3.);
  float vein=(1.-smoothstep(.012,.042+width,seam))*smoothstep(.32,.58,grain);
  ALBEDO*=.53+.5*pores;
  EMISSION+=vec3(1.68,.326,.032)*pulse*(vein+.19*exp(-seam*9.));
 }
 if(UV.x< -1.5){
  vec2 insignia=vec2((-UV.x-2.-.393)*1.95,UV.y-.5);
  float diamond=abs(insignia.x)+abs(insignia.y);
  float border=abs(diamond-.264);
  float aa=clamp(fwidth(diamond)*.5,.001,.085);
  float gold=1.-smoothstep(.027,.032+aa,border);
  gold=max(gold,1.-smoothstep(.112,.12+aa,diamond));
  float fold=.92+.17*cos((-UV.x-2.)*8.+.55*UV.y-TIME*3.6);
  float weather=smoothstep(.38,.76,grain+.17*pores);
  vec3 dye=mix(COLOR.rgb,vec3(.79,.494,.162),gold);
  ALBEDO=mix(dye,vec3(.44,.355,.24),.21*weather)*fold*(.72+.27*pores);
  // Backlit cloth transmits the warm skylight along the thinner folds.
  float transmit=smoothstep(.73,1.13,fold)*(.28+.38*max(0.,dot(VIEW,normalize(NORMAL))));
  EMISSION=ALBEDO*(.19+transmit);
  ROUGHNESS=.77;
  METALLIC=0.;
 }
 float cavity=smoothstep(.07,1.,UV2.x);
 ALBEDO*=1.-.47*cavity;
 EMISSION*=1.-.38*cavity;
 // Leaded diamond panes. Fade the lattice before subpixel bars shimmer.
 if(COLOR.a>.915 && COLOR.a<.93){
  vec2 pane=vec2(n.x>n.z?p.z:p.x,p.y)*vec2(4.9,3.24);
  vec2 lattice=vec2(pane.x+pane.y,pane.x-pane.y);
  vec2 aa=fwidth(lattice);
  vec2 seam=abs(fract(lattice)-.5);
  float lead=1.-smoothstep(.017,.058+.33*max(aa.x,aa.y),min(seam.x,seam.y));
  lead*=1.-smoothstep(.22,.76,max(aa.x,aa.y));
  float glow=.73+.21*grain+.06*sin(1.82*TIME+p.x*5.+p.z);
  ALBEDO=mix(vec3(.215,.118,.048),vec3(.069,.061,.055),lead);
  // A recessed interior behind imperfect, reflective glass.
  float reflection=.15+.62*rim;
  vec3 glazing=sky_light(r,2.3)*smoothstep(-.24,.16,r.y);
  float warmth=.14+.32*smoothstep(.38,.69,grain+.13*pores);
  EMISSION=mix(vec3(1.,.531,.183)*glow*warmth,glazing,reflection)*(1.-.94*lead);
  ROUGHNESS=.21+.48*lead;
 }
 if(COLOR.a>.93 && COLOR.a<.96){
  float pane=.9+.1*sin(TIME*2.4+dot(MODEL_MATRIX[3].xz,vec2(.87,.35)))+.21*rough;
  // Amber glass in daylight picks up the sky at grazing angles.
  vec3 reflected=sky_light(r,2.4)*(.29+.41*rim);
  ALBEDO=vec3(.36,.294,.179)*(.84+.32*grain);
  EMISSION=mix(vec3(.226,.125,.045)*pane,reflected,.62);
  ROUGHNESS=.18;
 }
 if(COLOR.a>.86 && COLOR.a<.915) EMISSION+=vec3(.87,.45,.08);

}
