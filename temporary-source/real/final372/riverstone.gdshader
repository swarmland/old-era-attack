shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D shingle : repeat_enable,filter_linear_mipmap_anisotropic;
uniform bool roadside=false;
uniform bool tidal=false;
uniform bool basalt=false;
varying vec3 p;
void vertex(){p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;}
void fragment(){
 float patches=texture(noise_map,p.xz*.17).r;
 float grit=texture(noise_map,p.xz*1.43).r;
 vec3 face=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 vec2 uv=(p.xz+vec2(.41,.68)*p.y)*.55;
 // Project scree onto the dominant plane to prevent streaks on cliffs.
 bool side=!roadside && abs(face.y)<.65;
 if(side){
  uv=vec2(abs(face.x)>abs(face.z)?p.z:p.x,-p.y)*.39;
  uv.y+=uv.x*.24;
 }
 vec3 strata=texture(cliff_diff,uv).rgb;
 vec2 bump=texture(cliff_nor_gl,uv).rg*2.-1.;
 float dry=smoothstep(.003,tidal?.42:.092,p.y+(tidal?.68:0.)+.043*(patches-.5)+.013*(grit-.5));
 // The shallows lap over the low crowns of the stepping stones. Carry
 // the damp band up the stone, tapering out on the dry approaches.
 if(!tidal && !basalt && !roadside){
  float channel=abs(p.x-1.45*sin(p.z*.24));
  float immersed=(1.-smoothstep(2.12,2.89,channel))*step(-32.,p.z)*step(p.z,60.);
  float line=p.y+.047*(patches-.5)+.036*(grit-.5);
  // The ford slabs are only 8–16 cm high. Keep the upper faces
  // clear of the wet band, with the lowest stones still submerged.
  dry=mix(dry,smoothstep(.036,.097,line+.029*(strata.r-.5)),immersed);
 }
 vec3 rock=mix(vec3(.28,.316,.332),vec3(.656,.587,.485),COLOR.r*.67+patches*.33);
 rock*=.41+1.43*strata;
 float moss=smoothstep(.51,.74,patches*.66+grit*.34);
 rock=mix(rock,rock*vec3(.61,.79,.37),moss*.76);
 if(basalt){
  float bed=texture(noise_map,vec2(p.x*.016,p.y*.18+p.x*.058+p.z*.063)).r;
  vec3 basalt_color=mix(vec3(.177,.198,.242),vec3(.353,.306,.278),COLOR.r*.63+patches*.37);
  rock=basalt_color*(.44+1.22*strata)*(.69+.61*bed);
  rock=mix(rock,rock*vec3(.72,.85,.51),moss*max(0.,face.y));
 }
 if(tidal){
  // Bare shelf vertices have zero green. The stones carry a grey tint.
  float beach=1.-step(.01,COLOR.g);
  float damp=p.y+.75+.17*(patches-.5)+.048*(grit-.5);
  dry=smoothstep(.085,.63,damp);
  vec3 pebbles=texture(shingle,p.xz/3.8).rgb;
  float bed=texture(noise_map,vec2((p.x+p.z)*.045,p.y*1.28+p.x*.067-p.z*.09)).r;
  rock*=vec3(.78,.83,.88)*(.66+.56*bed);
  rock=mix(rock,pebbles*(.67+strata*.56),beach*smoothstep(.42,.81,face.y));
  float algae=(1.-smoothstep(.02,.17,abs(damp-.18)))*smoothstep(.28,.67,patches);
  rock*=mix(vec3(.81,.87,.90),vec3(1.),dry)*mix(vec3(1.),vec3(.55,.71,.37),algae);
  if(side) bump.y*=.52;
 }
 // Gravel above the roadside is dry even a centimetre above ground.
 // Keep only a thin contact band where the stone sinks into the dirt.
 if(roadside){
  dry=.78+.22*smoothstep(.0,.017,p.y);
  vec3 dust=mix(vec3(.33,.299,.248),vec3(.66,.595,.48),COLOR.r);
  rock=mix(rock,dust,.57)*(.67+.33*smoothstep(.001,.014,p.y));
  EMISSION=dust*.081;
 }
 ALBEDO=rock*(.52+.48*dry+.31*(grit-.5));
 vec3 relief=vec3(bump.x,0.,-bump.y);
 if(side) relief=abs(face.x)>abs(face.z)?vec3(0.,bump.y,bump.x):vec3(bump.x,bump.y,0.);
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*relief*(.28+.25*dry));
 ROUGHNESS=mix(.18,.84,dry);
 if(!tidal && !basalt && !roadside){
  // A broken wet edge catches the sky below the dry shoulder.
  float slick=1.-dry;
  float channel=abs(p.x-1.45*sin(p.z*.24));
  float wash=(1.-smoothstep(1.97,2.64,channel))*smoothstep(.21,.65,grit+.21*(patches-.5));
  float film=wash*(1.-smoothstep(.013,.17,p.y+.074*(strata.g-.5)));
  vec3 wet_normal=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*face,.58*film));
  // A single low-poly facet should not saturate all the way
  // to its corners, particularly on the lip of the ford.
  float sheen=pow(1.-clamp(abs(dot(wet_normal,VIEW)),0.,1.),3.);
  SPECULAR=.18+.13*film;
  NORMAL=wet_normal;
  ROUGHNESS=mix(ROUGHNESS,.29,film);
  // Dark saturated stone immediately above the moving meniscus.
  float soak=slick*(1.-smoothstep(2.13,2.64,channel));
  ALBEDO*=(1.-film*.19)*(1.-.33*soak);
  float rim_light=1.-smoothstep(.003,.023,abs(p.y-.012+.018*(grit-.5)));
  ALBEDO*=mix(vec3(1.),vec3(.68,.81,.85),slick);
  float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),4.);
  EMISSION=vec3(.36,.48,.56)*slick*(.014+.18*rim)+vec3(.62,.77,.89)*film*(.034+.24*sheen);
  EMISSION+=vec3(.36,.48,.55)*rim_light*soak*(.08+.34*sheen);
 }
}
