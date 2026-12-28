shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D shingle : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool fragmented=false;
uniform float radius;
uniform float height;
uniform vec2 passages[16];
uniform int count;
uniform sampler2D cliff_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_nor_gl : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D turf_diff : repeat_enable, filter_linear_mipmap;
#include "res://lifted_ground.gdshaderinc"
varying vec3 local;
varying float chip_height;
varying vec2 terrain_pos;
varying vec3 slope_normal;
varying vec3 hill_normal;
varying vec2 course_offset;

// Simpson integration of the undisturbed radial profile. The inner and
// outer courses are anchored at the crest and the meadow respectively.
float extension(float r){
 float k=4.*height/radius;
 vec4 t=vec4(.25,.5,.75,1.)*r;
 vec4 slope=k*t*(1.-t*t);
 vec4 excess=sqrt(1.+slope*slope)-1.;
 return radius*r*dot(excess,vec4(4.,2.,4.,1.))/12.;
}

#include "res://summit_profile.gdshaderinc"
void vertex() {
 chip_height=VERTEX.y;
 vec2 d=VERTEX.xz;
 VERTEX.y=profile(d)+(fragmented?VERTEX.y:0.);
 float distance_out=length(d);
 course_offset=d/max(.001,distance_out)*extension(min(1.,distance_out/radius));
 local=VERTEX;
 terrain_pos=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
 vec2 step_x=vec2(.1,0.);
 vec2 gradient=5.*vec2(profile(d-step_x)-profile(d+step_x),profile(d-step_x.yx)-profile(d+step_x.yx));
 slope_normal=normalize(vec3(gradient.x,1.,gradient.y));
 hill_normal=slope_normal;
 // The displacement adds the terrain gradient to both tangent axes.
 // Transform normals by its inverse transpose, including upright faces.
 if(fragmented) slope_normal=normalize(NORMAL+vec3(gradient.x,0.,gradient.y)*NORMAL.y);
}
void fragment() {
 float r=length(local.xz)/radius;
 if(r>=1.) discard;
 for(int i=0;i<count;i++){
  if(distance(local.xz,passages[i])<2.3) discard;
 }
 // Use the visible facet for projection. Projecting a vertical lip
 // with the underlying hill's normal smears the top across its sides.
 vec3 hill=normalize(hill_normal);
 bool small_stone=fragmented && COLOR.g>.96 && COLOR.b<.05;
 float proud=fragmented?smoothstep(.015,.132,chip_height):0.;
 if(small_stone) proud=smoothstep(-.008,.026,chip_height);
 vec3 facet=normalize(cross(dFdx(local),dFdy(local)));
 if(dot(facet,hill)<0.) facet=-facet;
 vec3 axis=normalize(mix(hill,facet,fragmented?.95:.32));
 vec3 w=axis*axis;
 w*=w;
 w*=w;
 vec3 p=local*.49;
 p.y+=.17*p.x-.09*p.z;
 vec2 u=vec2(p.z,-p.y);
 vec2 v=vec2(p.x,-p.z);
 vec2 t=vec2(p.x,-p.y);
 vec3 east=texture(cliff_diff,u).rgb;
 vec3 top=texture(cliff_diff,v).rgb;
 vec3 south=texture(cliff_diff,t).rgb;
 // Let dark fissures cut across the join between projections.
 w/=vec3(.13)+vec3(east.g,top.g,south.g);
 w/=dot(w,vec3(1.));
 vec3 rock=east*w.x+top*w.y+south*w.z;
 vec2 x=texture(cliff_nor_gl,u).rg*2.-1.;
 vec2 y=texture(cliff_nor_gl,v).rg*2.-1.;
 vec2 z=texture(cliff_nor_gl,t).rg*2.-1.;
 vec3 relief=w.x*vec3(0.,-x.y,x.x)+w.y*vec3(y.x,0.,-y.y)+w.z*vec3(z.x,-z.y,0.);
 vec3 n=normalize(axis+1.32*(relief-dot(axis,relief)*axis));
 // Loose gravel accumulates on broken ledges. Rotate into the strike
 // of the beds and spread the downward projection along the fall line.
 vec2 bed=mat2(vec2(.86,-.51),vec2(.51,.86))*local.xz;
 float rubble=texture(noise_map,bed*.21+vec2(.53,.71)).r;
 float grit=texture(noise_map,bed*.94).r;
 float strata=texture(noise_map,bed*.062+vec2(.19,.35)).r;
 vec2 drift=bed/max(.001,length(bed));
 vec2 uv=(bed+drift*extension(min(1.,r)))*.43;
 vec3 chips=texture(shingle,uv).rgb;
 float flecks=texture(soil_diff,uv*1.61).g;
 float seam_noise=.66*rubble+.34*strata+.24*(grit-.5);
 float pockets=(1.-smoothstep(.31,.57,seam_noise+.38*proud))*smoothstep(.48,.93,axis.y);
 vec3 stone=mix(rock,vec3(dot(rock,vec3(.24,.65,.11))),.29);
 stone*=.64+.78*smoothstep(.12,.54,stone.g);
 stone*=vec3(1.035,1.058,1.094)*(.74+.45*strata+.21*(grit-.5));
 vec3 gravel=chips*vec3(1.33,1.27,1.24)*(.59+1.02*flecks);
 // Weathered strata read as alternating hard ribs and damp recesses.
 float strata_edge=local.y+.24*local.x-.34*local.z+.23*rubble+.083*grit;
 float crack=1.-smoothstep(.016,.115,abs(fract(strata_edge*.84)-.5));
 float steep=smoothstep(.045,.26,1.-hill.y);
 vec3 face=mix(stone,gravel,pockets)*(1.-steep*(.095+.31*crack));
 // Screen derivatives retain sub-stone highlights without extra vertices.
 float micro=dot(chips,vec3(.28,.6,.12))*.015*pockets+.004*flecks;
 vec3 a=dFdx(local), b=dFdy(local);
 vec3 da=cross(b,axis), db=cross(axis,a);
 float area=dot(da,a);
 vec3 dg=da*dFdx(micro)+db*dFdy(micro);
 n=normalize(n-sign(area)*dg/max(abs(area),.00001));
 float apron=smoothstep(.67,.976,r+.23*(rubble-.5)+.18*(strata-.5));
 float seam=r-.59+.19*(strata-.5)+.081*(rubble-.5)+.025*(grit-.5);
 vec2 offset=course_offset;
 if(seam>0.) offset-=local.xz/max(length(local.xz),.001)*extension(1.);
 float fault=1.-smoothstep(.008,.042,abs(seam));
 if(!fragmented && local.y<.002+.011*rubble+.004*grit) discard;
 vec3 color=lifted_ground(terrain_pos,offset,face,hill,apron,strata,fault,n);
 if(fragmented){
  float edge=smoothstep(.0,.047,chip_height);
  n=normalize(mix(n,axis+relief*.64,edge*.36));
  color=mix(color,stone*(.67+.54*COLOR.r),edge);
  color*=1.-.45*(1.-proud)*smoothstep(.0,.023,chip_height);
  if(small_stone) color=mix(color,stone*(.52+.72*COLOR.r),.53+.47*proud);
 }
 ALBEDO=color;
 NORMAL=mat3(VIEW_MATRIX)*normalize(n);
 ROUGHNESS=.84+.13*pockets;
 SPECULAR=.23;
}
