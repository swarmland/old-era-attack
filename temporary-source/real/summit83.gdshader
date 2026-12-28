shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform bool fragmented=false;
uniform float radius;
uniform float height;
uniform vec2 passages[16];
uniform int count;
uniform sampler2D cliff_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D cliff_nor_gl : repeat_enable, filter_linear_mipmap;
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
 // Project in metres on three planes to keep strata in scale at the lip.
 vec3 axis=normalize(slope_normal);
 vec3 w=pow(abs(axis),vec3(7.));
 w/=dot(w,vec3(1.));
 // Smaller bedding planes keep foreground blocks at the scale of the
 // adjacent paving. Tilt the seams through all three projections.
 vec3 p=local*.255;
 p.y+=.19*p.x-.115*p.z;
 vec3 rock=texture(cliff_diff,p.zy).rgb*w.x+texture(cliff_diff,p.xz).rgb*w.y+texture(cliff_diff,p.xy).rgb*w.z;
 vec2 x=texture(cliff_nor_gl,p.zy).rg*2.-1.;
 vec2 y=texture(cliff_nor_gl,p.xz).rg*2.-1.;
 vec2 z=texture(cliff_nor_gl,p.xy).rg*2.-1.;
 vec3 relief=w.x*vec3(0.,-x.y,x.x)+w.y*vec3(y.x,0.,-y.y)+w.z*vec3(z.x,-z.y,0.);
 // A second, shorter grain breaks up broad slabs without repeating
 // the large fissures or dragging them down the side of the hill.
 vec2 flake_uv=vec2(local.x+local.z*.42,local.z-local.x*.42)*.86;
 flake_uv.y+=local.y*.31;
 vec2 flake=texture(cliff_nor_gl,flake_uv).rg*2.-1.;
 vec3 grain_axis=normalize(vec3(axis.y,-axis.x,0.)+vec3(.0001));
 vec3 grain_normal=grain_axis*flake.x+cross(axis,grain_axis)*flake.y;
 vec3 n=normalize(axis+.92*relief+.28*grain_normal);
 float cap=smoothstep(.71,.97,local.y/height);
 // Shattered seams break across projection axes. The worn apron
 // blends into the meadow before reaching the gameplay perimeter.
 float rubble=texture(noise_map,local.xz*.19+vec2(.53,.71)).r;
 float grit=texture(noise_map,local.xz*.78).r;
 float strata=texture(noise_map,local.xz*.054+vec2(.19,.35)).r;
 float joint=smoothstep(.12,.56,abs(strata-.48)+.32*rock.g);
 // Bedrock bands follow the uplift, with darker recesses below each shelf.
 float fissures=local.y+local.z*.41-local.x*.13+.35*strata+.13*rubble+.052*grit;
 float bed=sin(7.3*fissures);
 float cleft=1.-smoothstep(.018,.092,abs(fract(fissures*1.16)-.5));
 float crag=smoothstep(.045,.205,1.-axis.y);
 rock*=1.-.48*cleft*crag;
 n=normalize(n+vec3(.04,.24,.13)*crag*bed);
 rock*=.77+.31*smoothstep(-.97,.25,bed)+.17*smoothstep(.79,1.,bed);
 rock*=mix(vec3(.78,.72,.68),vec3(1.19,1.14,1.03),joint);
 rock*=mix(vec3(.74,.75,.76),vec3(1.13,1.1,1.),rubble);
 float exposed=cap*smoothstep(.15,.83,rubble+.32*(grit-.5));
 vec3 shale=mix(rock,vec3(.49,.468,.425),.47)*(.77+.47*grit);
 vec3 granite=mix(rock,vec3(dot(rock,vec3(.27,.64,.09))),.62)*vec3(1.02,1.055,1.13);
 vec3 face=mix(granite,shale,exposed);
 if(fragmented){
  // Banked soil climbs the sheltered faces of each fragment. Continue
  // the ground texture across the toe, with moss on damp ledges.
  vec3 sediment=texture(soil_diff,terrain_pos*.285).rgb*vec3(.79,.65,.53);
  float buried=1.-smoothstep(.0,.126,chip_height+.088*(grit-.52));
  float growth=smoothstep(.37,.68,.56*rubble+.44*strata+.28*(grit-.5));
  vec3 moss=texture(turf_diff,terrain_pos*.244).rgb*vec3(.49,.61,.35);
  vec3 skin=mix(granite*(.62+.46*COLOR.r),moss,growth*(.29+.43*buried));
  if(abs(COLOR.g-COLOR.b)>.05){
   float shelf=smoothstep(.39,.79,COLOR.b);
   // Weather the chipped edges and let the underlying grain cross
   // continuously from the shoulder onto the exposed stone.
   float edge=smoothstep(.026,.12,chip_height+.11*(grit-.5)+.14*(rubble-.5));
   vec3 bedrock=granite*mix(vec3(.73,.67,.58),vec3(.99,.985,.96),shelf);
   bedrock*=.81+.31*grit+.16*bed;
   bedrock=mix(sediment*.84,bedrock,.32+.68*edge);
   bedrock*=.72+.49*COLOR.r;
   skin=mix(bedrock,moss,growth*(.25+.39*(1.-edge)));
   buried=1.-smoothstep(-.014,.068,chip_height+.041*(grit-.5));
  }
  ALBEDO=mix(skin,sediment,buried*.96);
 }else{
  float apron=smoothstep(.74,.979,r+.23*(rubble-.5)+.18*(strata-.5));
  // A jagged shear exposes rock between the two displaced courses.
  float seam=r-.59+.19*(strata-.5)+.081*(rubble-.5)+.025*(grit-.5);
  vec2 offset=course_offset;
  if(seam>0.) offset-=local.xz/max(length(local.xz),.001)*extension(1.);
  float fault=1.-smoothstep(.008,.042,abs(seam));
  ALBEDO=lifted_ground(terrain_pos,offset,face,axis,apron,strata,fault,n);
  // Leave part of the original verge exposed through the last few
  // centimetres of broken soil, instead of a circular material seam.
  if(local.y<.057*rubble+.034*grit) discard;
 }
 // At the embedded edge, shade the soil with the hill normal so the
 // sides of the fragments do not draw a dark outline across the road.
 if(fragmented) n=mix(hill_normal,n,smoothstep(.0,.105,chip_height));
 NORMAL=mat3(VIEW_MATRIX)*normalize(mix(n,axis,.31*exposed));
 float fissure=1.-smoothstep(.002,.022,abs(r-.932+.053*(rubble-.5)+.021*(grit-.5)));
 EMISSION=vec3(.78,.41,.18)*fissure*smoothstep(.34,.71,rubble)*.42;
 ROUGHNESS=.89-.13*exposed;
}
