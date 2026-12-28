shader_type spatial;
render_mode cull_disabled, diffuse_burley;
uniform sampler2D bark_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D bark_nor_gl : repeat_enable,filter_linear_mipmap;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D spray : repeat_disable,filter_linear_mipmap_anisotropic;
uniform bool simple_mask=false;

uniform float hero_depth=0.;
varying vec3 point;
varying vec3 local_axis;
varying vec3 wood_point;
varying vec3 wood_up;
varying float height;
varying flat float foliage;
void vertex(){
 // With MSAA the pixel centre can lie outside a covered triangle.
 // Classify at the vertex so extrapolated negative UVs at a transparent
 // leaf edge cannot enter the opaque bark path.
 foliage=step(0.,UV.x);
 point=VERTEX;
 local_axis=NORMAL;
 wood_point=point;
 wood_up=vec3(0.,1.,0.);
 if(UV.x< -1.5 && UV2.y>.5){
  vec2 slope=UV+vec2(3.,1.);
  wood_up=vec3(slope.x,sqrt(max(0.,1.-dot(slope,slope))),slope.y);
  // Shortest rotation from straight grain to the limb axis.
  vec2 xz=slope/(1.+wood_up.y);
  vec3 side=vec3(1.-xz.x*slope.x,-slope.x,-xz.x*slope.y);
  mat3 frame=transpose(mat3(side,wood_up,cross(side,wood_up)));
  wood_point=frame*point;
  local_axis=frame*NORMAL;
 }
 height=smoothstep(1.6,6.3,VERTEX.y);
 vec3 root=MODEL_MATRIX[3].xyz;
 // Swell the trunk at the soil line. Restrict to the central shaft,
 // so fallen limbs, seasonal litter and cards keep their anchors.
 float trunk=(1.-smoothstep(.39,.88,length(point.xz)))*(1.-smoothstep(.02,1.33,point.y));
 float spur=.5+.5*sin(atan(point.z,point.x+.00001)*5.+root.x*.42);
 VERTEX.xz*=1.+trunk*(.12+.34*spur*spur);
 // Bend the whole bough, including its twigs, by a different amount
 // around each trunk. Keep the lower roots and stem anchored.
 float flexible=height*(1.-step(.5,UV2.x));
 float fork=sin(root.x*2.37+root.z*1.12);
 // Bend neighbouring twigs together. A short wavelength folds the
 // outer cards back over themselves when the trunk radius is large.
 float reach=sin(point.x*.81+point.z*.57+point.y*.63+fork*3.);
 VERTEX.xz+=flexible*(point.xz*(.11*reach+.08*fork)+vec2(.33*fork,-.19*reach));
 // Shoots sharing a trunk share its habit. Narrower crowns grow
 // taller, with uneven shoulders instead of a row of level tips.
 float habit=sin(root.z*.63-root.x*1.17);
 VERTEX.xz*=1.-.085*habit*flexible;
 VERTEX.y+=flexible*(.28*reach+.47*habit+.18*fork);
 if(UV2.y>.5){
  // Crown asymmetry is shared by wood and leaves, including the LOD
  // mesh. A longer low limb pulls the branches above it down with it.
  float spread=sin(root.x*.83+root.z*1.37);
  vec2 side=vec2(cos(3.14*fork),sin(3.14*fork));
  float reach_side=dot(side,point.xz);
  // Lean the shaft and the whole crown together from a fixed root.
  float growth=smoothstep(.15,4.7,point.y);
  VERTEX.xz+=side*(.39*spread*growth);
  // Bow the middle of long boughs while keeping tips above eye level.
  float radius=length(point.xz);
  float bow=smoothstep(.4,1.54,radius)*(1.-smoothstep(1.54,2.9,radius));
  VERTEX.y+=growth*(.24*bow+.29*smoothstep(1.45,2.8,radius));
  float mantle=smoothstep(1.9,4.2,point.y);
  VERTEX.xz+=mantle*(side*(.17*reach_side+.31*habit)+point.xz*(.055+.119*spread));
  VERTEX.y+=mantle*(.113*reach_side-.23*spread-.039*dot(point.xz,point.xz));
 }
 float gust=.6+.55*sin(TIME*.79+root.x*.23-root.z*.17);
 float wind=TIME*1.35+root.x*.42+root.z*.17;
 float flutter=max(UV.y,0.)*.029*gust*sin(wind*3.6+VERTEX.z*4.2+VERTEX.y*2.1);
 VERTEX.x+=flexible*gust*(sin(wind)*.099+sin(2.3*wind+VERTEX.z)*.04)+flutter;
 VERTEX.z+=flexible*cos(wind*1.3+VERTEX.x)*.06;
}
void fragment(){
 vec3 blade=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 // Cut a narrow window through foreground branches without hiding the enemy.
 // VERTEX is in view space. The camera follows the hero at chest height.
 if(hero_depth>0. && -VERTEX.z<hero_depth-.24){
  // Open the same sight line through leaves and their supporting twigs.
  // Clip the nearest branches completely to avoid a stippled silhouette.
  if(-VERTEX.z<hero_depth*.59 && height>.14) discard;
  vec2 at=VERTEX.xy*hero_depth/max(-VERTEX.z,.01);
  at.y-=clamp(at.y,-.55,1.54);
  float visibility=smoothstep(.68,1.31,length(at));
  float grain=fract(52.982*fract(dot(floor(FRAGCOORD.xy),vec2(.06711,.00584))));
  if(grain>mix(.13,1.,visibility)) discard;
 }
 vec3 c=COLOR.rgb;
 if(foliage>.5){
  vec4 leaf=texture(spray,UV,-.48);
  float cover=simple_mask?leaf.r:leaf.a;
  // Open gaps between the individual sprays near the viewer.
  float near_cut=1.-smoothstep(14.,37.,-VERTEX.z);
  // Keep the small openings in the crown when the spray is minified.
  float cutoff=mix(.5,UV2.y>.5?.68:.59,near_cut);
  if(cover<(simple_mask?.41:cutoff)) discard;
  float value=simple_mask?leaf.g/cover:clamp(leaf.g/max(.65,cover),.17,.94);
  float stem=simple_mask?0.:smoothstep(.04,.115,leaf.r-leaf.g);
  vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
  // Keep both sides lit by skylight while retaining the bend of the leaf.
  // Distinct sprays catch the light even when their cards share a normal.
  vec3 spray_axis=mat3(VIEW_MATRIX)*vec3(leaf.r-leaf.b,value-.41,leaf.g-leaf.b);
  // Keep the crown volume in the normal field while letting individual
  // leaf planes catch the light. Both faces receive diffuse skylight.
  vec3 lit_side=blade*sign(dot(blade,up)+.0001);
  // Use a common crown normal for neighbouring leaves, then bend it
  // toward individual sprays. Avoid dark planar undersides at eye level.
  vec3 radial=mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*normalize(vec3(point.x,point.y-3.4,point.z)+vec3(.0001));
  NORMAL=normalize(.42*NORMAL+.51*up+.54*spray_axis+.39*radial+lit_side*(.19+.09*near_cut));
  float openness=smoothstep(.27,2.58,length(point.xz)*.97+height*1.12);
  float grove=sin(MODEL_MATRIX[3].x*.71+MODEL_MATRIX[3].z*.29);
  c*=mix(vec3(.86,.94,1.02),vec3(1.15,1.04,.78),.5+.5*grove);
  vec3 pigment=mix(c,vec3(dot(c,vec3(.28,.62,.1))),.21)*(.46+.83*value)*(.52+.55*openness);
  pigment=mix(pigment,vec3(.21,.156,.092)*(.69+value),stem);
  float veins=texture(noise_map,point.xz*.94+point.y*.29).r;
  pigment*=mix(vec3(.73,.79,.82),vec3(1.23,1.12,.76),smoothstep(.22,.85,UV.y*.56+.44*veins));
  ALBEDO=pigment*(.69+.42*veins)*mix(vec3(.72,.81,.86),vec3(1.06,.99,.9),openness);
  float glow=max(0.,dot(mat3(INV_VIEW_MATRIX)*(-VIEW),normalize(vec3(-.6,.59,.54))));
  // Thin outer leaves transmit warm light toward the observer. Use
  // the local blade normal to keep adjacent sprays from lighting as a slab.
  vec3 sun=normalize(vec3(-.67,.485,.562));
  float light=abs(dot(mat3(INV_VIEW_MATRIX)*blade,sun));
  float edge=smoothstep(.32,.87,veins+.24*(value-.5));
  float thin=(1.-stem)*edge*openness*light;
  float sunward=smoothstep(-.64,.9,dot(mat3(INV_VIEW_MATRIX)*radial,sun));
  float scatter=(.14+.24*value+.52*pow(glow,4.))*(.25+.75*openness);
  float crown=smoothstep(.27,.76,.43*height+.26*sunward+.31*veins);
  pigment*=mix(vec3(.66,.81,.91),vec3(1.29,1.17,.82),crown);
  ALBEDO*=mix(vec3(.62,.76,.94),vec3(1.18,1.1,.88),crown);
  // Filtered light reaches the margins of each spray even on the
  // underside, where neighbouring leaves block direct sunlight.
  float outer=smoothstep(.54,.98,UV.y+.33*(value-.5));
  scatter+=outer*openness*(.17+.14*veins);
  scatter+=thin*(.47+.72*glow)+.29*crown*outer*sunward;
  // Diffuse sky fill cools dense areas, while the sunlit tips keep
  // more of their local colour. Use the branch noise already sampled.
  float shade=(1.-crown)*(.43+.57*(1.-veins));
  // Diffuse light from the field reaches the underside of the outer
  // twigs. Keep a cooler, occluded core around the branch junctions.
  float rim=openness*smoothstep(.18,.79,value+.28*(veins-.5));
  scatter+=rim*(.38-.26*crown)*(1.-stem);
  ALBEDO=mix(ALBEDO,vec3(dot(ALBEDO,vec3(.25,.65,.1))),.26+.17*shade);
  // Inside the canopy the sun is obscured but diffuse sky and ground
  // light still reach the leaves. Retain the mask's vein contrast.
  float underside=1.-smoothstep(-.52,.44,dot(normalize(radial),up));
  vec3 fill=vec3(.056,.081,.079)*(.68+.65*value);
  EMISSION=pigment*vec3(.84,.96,.74)*scatter*(1.-.41*shade)+fill*max(shade,.88*underside);
  if(UV2.y>.5){
   // The scan contains individual blade folds. Vary light across
   // each leaflet rather than giving the entire fan one highlight.
   float ridge=smoothstep(.29,.72,value);
   float soft=smoothstep(.16,.86,.59*veins+.41*value);
   float sky=openness*(.32+.68*sunward);
   float cover_light=.35+.47*soft+.27*ridge;
   ALBEDO*=mix(vec3(.69,.81,.85),vec3(1.05,1.07,1.01),sky)*cover_light;
   EMISSION*=.67+.26*soft+.14*sky;
   EMISSION+=mix(vec3(.066,.089,.087),pigment*.54,openness)*(.53+.74*ridge)*(1.-stem);
   NORMAL=normalize(NORMAL+lit_side*(ridge-.5)*.62);
  }
 }else if(COLOR.a>.86 && COLOR.a<.94){ ALBEDO=c; EMISSION=c*.82;
 }else if(max(c.b,c.r)>c.g*1.65 || c.b>c.r*1.36){ ALBEDO=c;
 }else{
  // Blend the two bark projections in local space, including on rotated trees.
  vec2 weights=pow(abs(local_axis.xz),vec2(4.));
  float along=weights.x/max(.001,weights.x+weights.y);
  // Furrows turn outwards where the scaffold branches leave the trunk.
  // Rotate both planar projections about the fork, including the bump.
  vec2 arm=wood_point.xz;
  float rise=wood_point.y-1.9;
  float lateral=smoothstep(.26,1.27,length(arm))*smoothstep(.03,.92,rise);
  vec2 tilt=UV.x< -1.5?vec2(0.):clamp(arm*1.32,vec2(-1.34),vec2(1.34))*lateral;
  vec2 cs=cos(tilt),sn=sin(tilt);
  vec2 across=(cs*arm-sn*rise)*.67;
  vec2 axial=-(sn*arm+cs*rise)*.53;
  vec3 wood=mix(texture(bark_diff,vec2(across.x,axial.x)).rgb,texture(bark_diff,vec2(across.y,axial.y)).rgb,along);
  vec2 bump=mix(texture(bark_nor_gl,vec2(across.x,axial.x)).rg,texture(bark_nor_gl,vec2(across.y,axial.y)).rg,along)*2.-1.;
  vec3 grain=UV.x< -1.5?wood_up:normalize(vec3(sn.x,mix(cs.x,cs.y,along),sn.y));
  vec3 up=normalize(mat3(VIEW_MATRIX)*mat3(MODEL_MATRIX)*grain);
  NORMAL=normalize(NORMAL+.91*(bump.x*cross(up,NORMAL)+bump.y*up));
  float moss=texture(noise_map,point.xz*.91+point.y*.42).r;
  float base=1.-smoothstep(.06,.96,point.y+.87*(moss-.5));
  float damp=1.-smoothstep(.0,.46,point.y+.31*(moss-.5));
  float lichens=smoothstep(.49,.64,moss)*(.36+.64*base);
  wood*=mix(.62,1.12,smoothstep(.12,.46,wood.g));
  if(UV2.y>.5){
   // Darken the sheltered limb junctions. Follow hollows in the bark
   // so moisture on the lower trunk has an irregular upper edge.
   float stain=1.-smoothstep(.2,1.19,point.y+.87*(moss-.5)+.6*(wood.g-.31));
   float limb=smoothstep(1.9,3.65,point.y);
   wood*=mix(vec3(1.),vec3(.53,.64,.41),stain);
   wood*=1.-limb*(.19+.17*smoothstep(.3,1.6,length(point.xz)));
  }
  ALBEDO=mix(wood*.87+c*.08,wood*vec3(.57,.79,.34),lichens)*(1.-base*.24-damp*.27);
 }
 ROUGHNESS=.95;
 SPECULAR=.09;
}
