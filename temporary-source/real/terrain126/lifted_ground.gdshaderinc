// Sample the underlying terrain at its original world coordinates.
// The moving ground carries its tracks and stretches apart on steep grades.
uniform sampler2D soil_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D pavers_diff : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D trails : repeat_disable,filter_linear;
uniform sampler2D sward : repeat_enable, filter_linear_mipmap_anisotropic;
uniform sampler2D watershed : repeat_disable,filter_linear_mipmap;
uniform vec2 city_offset;
uniform sampler2D pavers_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_nor_gl : repeat_enable,filter_linear_mipmap;
#include "res://grassland.gdshaderinc"

vec3 lifted_ground(vec2 p,vec2 offset,vec3 cliff,vec3 axis,float apron,float debris,float fault,inout vec3 normal){
 vec2 q=abs(p);
 vec2 atlas=p/vec2(textureSize(trails,0))+.5;
 vec4 basin=texture(watershed,atlas);
 float trail_dist=4.*(1.-texture(trails,atlas).r);
 float n=texture(noise_map,p*.045).r;
 float grain=texture(noise_map,p*.34).r;
 float edge=(n-.5)*1.7+(grain-.5)*.57;
 float city=length((p-(vec2(86.,0.)-city_offset)*sign(p.x))*vec2(1.,.87))-9.5;
 float dist=min(max(q.y-2.65,q.x-88.),city)+edge;
 float road=1.-smoothstep(-.95,.12,min(city+edge,dist+1.35+1.7*(n-.5)));
 float trail=abs(q.y-15.*(1.-smoothstep(9.,69.,q.x)));
 float fork=(1.-smoothstep(1.28,1.81,trail+edge*.49))*(1.-smoothstep(65.,69.,q.x));
 fork=max(fork,1.-smoothstep(1.58,2.35,trail_dist+edge*.86));
 vec2 course=p+offset;
 vec2 street=course*.211+(vec2(n,grain)-.5)*.012;
 vec3 stone=texture(pavers_diff,street).rgb*vec3(1.19,1.1,.97);
 vec3 soil=texture(soil_diff,course*.285).rgb*vec3(1.21,1.07,.93);
 vec3 stand=grassland(basin.a,n,grain);
 vec2 warped=p+turf_warp(p,basin.gb,n);
 vec3 tuft=texture(sward,warped/4.8).rgb*vec3(2.32,2.22,2.47);
 vec3 grass=mix(texture(turf_diff,warped*.244).rgb,tuft,.65);
 vec3 dye=mix(vec3(.70,.825,.65),vec3(.55,.719,.683),stand.x);
 grass*=mix(dye,vec3(1.065,.952,.787),stand.y);
 float bare=max(fork,1.-smoothstep(-.62,.57,dist+.77*(grain-.5)));
 // Only level shelves can carry intact paving. Replace stretched courses
 // on the steep apron with gravel before blending into the rock face.
 float separation=smoothstep(.018,.116,length(offset)+.062*(grain-.5));
 float breakup=smoothstep(.017,.108,1.-axis.y+.046*(debris-.5));
 // Leave broken runs of paving at the lower edge. Make the road
 // disappear in patches of rubble instead of at a fixed contour.
 float toe=apron*road*smoothstep(.31,.7,.48*grain+.38*debris+.14*n);
 float loose=max(breakup,separation*(1.-apron))*(1.-.81*toe);
 float intact=road*(1.-loose);
 vec3 gravel=mix(soil*.87,cliff,.26+.47*grain);
 vec3 land=mix(mix(grass,soil,bare),mix(stone,gravel,loose),road);
 // Chunks of intact road survive near the crown. Between them the
 // vertical cuts expose bedrock, with a band of lighter loose soil.
 float grade=1.-axis.y;
 float split=grade+.15*(grain-.5)+.23*(debris-.5);
 // Keep courses of paving on level shelves. Break whole sections
 // away along the strata instead of dissolving the road at the toe.
 float fracture=split+.18*(n-.5);
 float edge_grade=mix(.12,.074,road);
 // Retain islands of sod where root mats hold the shallow shoulders.
 // Vary the edge with the local rock grain so a contour never forms a ring.
 float root=grain*.47+n*.21+debris*.32;
 float shelf=grade+.26*(.51-root);
 float cliff_weight=smoothstep(.094,.27,shelf);
 float exposed=max(cliff_weight,max(fault,smoothstep(edge_grade,edge_grade+.059,fracture)));
 // Quiet shelves retain the old turf. Continuous inclined faces use
 // the three-plane stone projection instead of the flat road sampler.
 float escarpment=smoothstep(.052,.173,grade+.042*(grain-.5));
 float cut=max(escarpment,max(road*breakup*.72,(1.-apron)*exposed))*(1.-.76*toe);
 // Preserve the relief in the mortar at the join. A sheared stone
 // breaks back to gravel before it can stretch into a vertical slab.
 vec2 paving_normal=texture(pavers_nor_gl,street).rg*2.-1.;
 vec2 earth_normal=texture(soil_nor_gl,course*.285).rg*2.-1.;
 // On the lower shoulder some of the road comes up with the soil.
 // Preserve the high faces of pavers on broken runs while the gaps
 // collect dirt. Leave the steepest fractures as bare rock.
 float crest=smoothstep(.18,.45,stone.g+.13*(grain-.5));
 float course_edge=.54*debris+.32*grain+.14*n;
 float survival=smoothstep(.16,.51,course_edge+.28*(crest-.5)+.31*apron-.78*grade);
 float remnants=road*survival*(1.-smoothstep(.26,.43,grade))*(1.-fault);
 vec2 tilt=mix(.71*earth_normal,.85*paving_normal,max(intact*bare,remnants));
 vec3 up=normalize(mix(axis,vec3(0.,1.,0.),apron));
 vec3 tangent=normalize(vec3(up.y,-up.x,0.));
 vec3 ground_normal=normalize(up+tangent*tilt.x+cross(up,tangent)*tilt.y);
 normal=normalize(mix(ground_normal,normal,cut*(1.-remnants)));
 float cloud=texture(noise_map,p*.009+TIME*vec2(.003,.001)).r;
 land*=mix(vec3(.77,.84,.91),vec3(1.,1.,.97),smoothstep(.21,.62,cloud))*(.93+.07*n);
 float moss=smoothstep(.42,.65,root+.11*(cliff.g-.38));
 moss*=1.-smoothstep(.22,.46,grade);
 vec3 lichen=mix(vec3(.24,.225,.122),grass*.84,grain);
 cliff=mix(cliff,lichen,moss*(.84-.41*road));
 float chips=smoothstep(.18,.41,fracture+.19*(grain-.5));
 vec3 torn=mix(soil*vec3(.85,.76,.63),cliff,max(escarpment,max(cliff_weight,chips)));
 vec3 exposed_stone=stone*mix(vec3(.67,.59,.52),vec3(1.),crest);
 vec3 broken=mix(mix(land,torn,cut),exposed_stone,remnants);
 return broken*(1.-.46*fault*fault);
}
