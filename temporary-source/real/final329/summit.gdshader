shader_type spatial;
render_mode cull_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform sampler2D shingle : repeat_enable, filter_linear_mipmap_anisotropic;
uniform bool fragmented=false;
uniform bool has_ledges=false;
uniform sampler2D ledge : repeat_disable, filter_linear_mipmap;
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
varying vec3 hill_normal;
varying vec2 course_offset;

// Simpson integration of the undisturbed radial profile. The inner and
// outer courses are anchored at the crest and the meadow respectively.
float extension(float r){
 float k=height/(.82*radius);
 vec4 t=vec4(.25,.5,.75,1.)*r;
 vec4 slope=k*clamp(min(t/.30,(1.-t)/.06),0.,1.);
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
 hill_normal=normalize(vec3(gradient.x,1.,gradient.y));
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
 // Unroll the uphill component of the top projection. Use the same
 // course on exposed fragments so strata continue through the ledges.
 vec3 p=local*.89;
 p.y+=.17*p.x-.09*p.z;
 vec2 u=vec2(p.z,-p.y);
 vec2 v=(p.xz+.89*course_offset)*vec2(1.,-1.);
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
 vec2 drift=mat2(vec2(.86,-.51),vec2(.51,.86))*course_offset;
 vec2 uv=(bed+drift)*.55;
 vec3 chips=texture(shingle,uv).rgb;
 float flecks=texture(soil_diff,uv*1.61).g;
 float seam_noise=.66*rubble+.34*strata+.24*(grit-.5);
 float pockets=(1.-smoothstep(.31,.57,seam_noise+.38*proud))*smoothstep(.48,.93,axis.y);
 vec3 stone=mix(rock,vec3(dot(rock,vec3(.24,.65,.11))),.41);
 stone*=.74+.26*smoothstep(.13,.52,stone.g);
 stone*=vec3(.921,.976,1.024)*(.74+.45*strata+.21*(grit-.5));
 vec3 gravel=chips*vec3(1.33,1.27,1.24)*(.59+1.02*flecks);
 // Weathered strata read as alternating hard ribs and damp recesses.
 float strata_edge=local.y+.24*local.x-.34*local.z+.23*rubble+.083*grit;
 float crack=1.-smoothstep(.016,.115,abs(fract(strata_edge*.84)-.5));
 float steep=smoothstep(.045,.26,1.-hill.y);
 vec3 face=mix(stone,gravel,pockets)*(1.-steep*(.095+.31*crack));
 // Screen derivatives retain sub-stone highlights without extra vertices.
 float scree=mix(.006,.016,pockets);
 float micro=dot(chips,vec3(.28,.6,.12))*scree+.007*flecks;
 vec3 a=dFdx(local), b=dFdy(local);
 vec3 da=cross(b,axis), db=cross(axis,a);
 float area=dot(da,a);
 vec3 dg=da*dFdx(micro)+db*dFdy(micro);
 n=normalize(n-sign(area)*dg/max(abs(area),.00001));
 float apron=smoothstep(.67,.976,r+.23*(rubble-.5)+.18*(strata-.5));
 // Let intact turf and road courses reach the scalloped edge
 // wherever the raised surface is still close to meadow level.
 float fringe=local.y+.42*(rubble-.5)+.29*(strata-.5)+.15*(grit-.5);
 float toe=1.-smoothstep(.09,.74,fringe);
 apron=max(apron,toe);
 float seam=r-.59+.19*(strata-.5)+.081*(rubble-.5)+.025*(grit-.5);
 vec2 offset=course_offset;
 if(seam>0.) offset-=local.xz/max(length(local.xz),.001)*extension(1.);
 // Only torn sections expose a fissure. A continuous dark contour
 // around the summit reads as a boundary from the command camera.
 float torn=smoothstep(.42,.69,.58*strata+.42*rubble+.27*(grit-.5));
 float fault=(.46+.54*torn)*(1.-smoothstep(.006,.04,abs(seam)));
 if(!fragmented && local.y<.002+.011*rubble+.004*grit) discard;
 float paving;
 vec3 color=lifted_ground(terrain_pos,offset,face,normalize(mix(hill,vec3(0.,1.,0.),toe)),apron,strata,fault,paving,n);
 // Wind strips the crest down to angular gravel. Retain soil between
 // the stones and vary the transition along the strike of the beds.
 float crown=(1.-smoothstep(.12,.51,r+.26*(rubble-.5)))*smoothstep(.23,.58,grit+.36*(strata-.5));
 vec3 shale=chips*vec3(1.23,1.18,1.09)*(.63+.88*flecks);
 color=mix(color,shale,.52*crown*(1.-paving));
 // Exposed sediment runs through the entire uplift. Vary fracture
 // depth along each bed and collect loose chips on its lower lip.
 // Preserve relief on a bank viewed at a grazing angle. The long
 // dimension of a projected pixel can dwarf its actual footprint.
 float footprint=sqrt(length(cross(a,b)));
 float close_detail=1.-smoothstep(.013,.043,footprint);
 float bedding=local.y-.16*bed.x+.11*bed.y+.24*rubble+.12*strata+.048*grit;
 float course=fract(bedding*1.71);
 float crease=min(course,1.-course);
 float exposure=smoothstep(.039,.18,1.-hill.y)*smoothstep(.24,.64,rubble*.51+strata*.49);
 float joint=1.-smoothstep(.008,.095+.13*grit,crease);
 float dust=smoothstep(.4,.72,.47*grit+.29*rubble+.24*flecks+.18*(1.-course));
 float open_rock=(1.-paving)*(1.-.85*apron)*close_detail;
 vec3 scree_bed=gravel*vec3(1.18,1.08,.94);
 color=mix(color,scree_bed,open_rock*max(.58*exposure,.82*crown)*dust);
 color*=1.-.26*joint*exposure*open_rock;
 // Stones collect on a broken bed with darker earth at the lip.
 // Derive relief from the same samples so highlights stay on the chips.
 float talus=smoothstep(.32,.61,.52*rubble+.28*grit+.2*strata);
 float exposed_bed=smoothstep(.04,.17,1.-hill.y)*(1.-apron);
 float mantle=(1.-paving)*(1.-proud)*close_detail*exposed_bed;
 mantle*=1.-smoothstep(.4,.59,.58*rubble+.42*strata);
 float deposit_edge=smoothstep(.27,.68,.73*talus+.24*(1.-course)+.24*(flecks-.5));
 vec3 scree_tone=gravel*vec3(.97,.92,.87)*(.69+.71*flecks);
 color=mix(color,scree_tone,deposit_edge*mantle*.54);
 float grain_height=(chips.g*.015+flecks*.005)*deposit_edge-.023*joint*exposure;
 vec3 grain_gradient=da*dFdx(grain_height)+db*dFdy(grain_height);
 n=normalize(n-sign(area)*grain_gradient*mantle/max(abs(area),.00001));
 // Keep the turf visible between clustered exposures. At command
 // scale broad contrasts compete with the mounted silhouettes.
 float deposit=smoothstep(.34,.64,.61*strata+.39*rubble+.18*(grit-.5));

 float clarity=close_detail*(.31+.69*deposit);
 if(fragmented){
  float edge=.81*smoothstep(.0,.118,chip_height)*(1.-.69*paving);
  n=normalize(mix(n,axis+relief*.64,edge*.36));
  color=mix(color,stone*(.72+.38*COLOR.r),edge);
  color*=1.-.16*(1.-proud)*smoothstep(.0,.039,chip_height);
  // Bed faces and their fractured rims are tagged separately in
  // Landscape.outcrop. Let the cut catch dirt and the top bleach.
  if(COLOR.g<.02 && COLOR.b>.25){
   float cap=smoothstep(.49,.8,COLOR.b);
   float exposed=smoothstep(-.01,.088,chip_height);
   vec3 strata_color=stone*mix(vec3(.57,.53,.49),vec3(.93,.91,.86),cap);
   strata_color*=.69+.61*COLOR.r+.33*(grit-.5);
   // Soil fills the margins of a fracture and interrupts the outline
   // of the top face. Keep the grain running through both materials.
   float worn=smoothstep(.31,.72,.55*grit+.45*flecks);
   color=mix(color,strata_color,exposed*(.22+.54*worn)*(1.-.47*paving));
   n=normalize(mix(n,hill,.21*(1.-worn)));
  }
  // A broken ledge has a cool shaded seam, pale fresh fracture and
  // weathered top. Keep their contrast at the distance of a full unit.
  float lip=smoothstep(-.018,.068,chip_height);
  float side_face=1.-smoothstep(.35,.93,dot(axis,hill));
  float layers=1.-smoothstep(.01,.16,abs(fract(bedding*6.8)-.5));
  vec3 broken=stone*(.72+.74*COLOR.r)*(.83+.34*lip);
  broken*=1.-side_face*(.27+.45*layers);
  color=mix(color,broken,(.49+.51*deposit)*open_rock*(.36+.41*side_face));
  color*=1.-.44*clarity*(1.-lip);
  if(small_stone){
   vec3 chip=mix(rock,gravel,.35)*(.39+1.23*COLOR.r);
   chip*=.42+.73*smoothstep(-.008,.034,chip_height);
   color=mix(color,chip,.88*close_detail);
  }
 }
 // Fine fragments in the hollows interrupt the broad slab projection.
 // Preserve the moss and trail transitions on the gentler approach.
 float fracture_mask=smoothstep(.24,.63,.51*grit+.36*rubble+.13*strata);
 float lee=smoothstep(.32,.79,.55*strata+.45*flecks);
 float rock_band=(1.-paving)*(1.-apron)*smoothstep(.036,.144,1.-hill.y);
 float eroded=rock_band*(1.-proud)*(.16+.36*lee)*fracture_mask;
 color=mix(color,gravel*vec3(.87,.83,.74),eroded);
 float occluded=(1.-fracture_mask)*rock_band;
 color*=1.-.12*occluded*(1.-proud);
 // One shared lookup for both draws. Scrub breaks up the joints
 // while the unwarped red channel stays registered to actual stones.
 vec3 bed_map=texture(ledge,local.xz/(2.*radius)+.5).rgb;
 float sky=(fragmented || has_ledges)?bed_map.r:1.;
 float stone_cover=max(rock_band,proud)*(1.-.86*paving);
 float fissure=1.-smoothstep(.09,.51,bed_map.g+.48*(grit-.5)+.33*(flecks-.5));
 float split=stone_cover*smoothstep(.24,.61,.54*rubble+.31*grit+.15*strata);
 // Restrict fine breaks to exposed areas. Intact shelves should
 // not turn into a second network of evenly sized paving stones.
 split*=max(.83*proud,smoothstep(.44,.72,.56*strata+.44*flecks));
 float plate=(bed_map.b-.5)*.23;
 float cut_depth=(.068*plate-.027*fissure)*split;
 vec3 chisel=da*dFdx(cut_depth)+db*dFdy(cut_depth);
 n=normalize(n-sign(area)*chisel/max(abs(area),.00001));
 color*=1.+(plate-.42*fissure)*split;
 color*=mix(vec3(.87,.8,.72),vec3(1.),sky)*(.37+.63*sky);
 ALBEDO=color;
 NORMAL=mat3(VIEW_MATRIX)*normalize(n);
 ROUGHNESS=.84+.13*pockets;
 SPECULAR=.23;
}
