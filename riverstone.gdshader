shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D shingle : repeat_enable,filter_linear_mipmap_anisotropic;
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
 bool side=(basalt||tidal) && abs(face.y)<.65;
 if(side){
  uv=vec2(abs(face.x)>abs(face.z)?p.z:p.x,-p.y)*.39;
  uv.y+=uv.x*.24;
 }
 vec3 strata=texture(cliff_diff,uv).rgb;
 vec2 bump=texture(cliff_nor_gl,uv).rg*2.-1.;
 float dry=smoothstep(.003,tidal?.42:.092,p.y+(tidal?.68:0.)+.043*(patches-.5)+.013*(grit-.5));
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
 ALBEDO=rock*(.52+.48*dry+.31*(grit-.5));
 vec3 relief=vec3(bump.x,0.,-bump.y);
 if(side) relief=abs(face.x)>abs(face.z)?vec3(0.,bump.y,bump.x):vec3(bump.x,bump.y,0.);
 NORMAL=normalize(NORMAL+mat3(VIEW_MATRIX)*relief*(.28+.25*dry));
 ROUGHNESS=mix(.18,.84,dry);
}
