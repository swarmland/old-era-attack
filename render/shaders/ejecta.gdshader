shader_type spatial;
render_mode cull_disabled;
#include "res://render/shaders/fragment_motion.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
uniform sampler2D soil_diff : repeat_enable,filter_linear_mipmap_anisotropic;
uniform sampler2DArray ground_normals : repeat_enable,filter_linear_mipmap;
uniform sampler2D turf_diff : repeat_enable,filter_linear_mipmap;
uniform sampler2D cliff_diff : repeat_enable,filter_linear_mipmap;
uniform vec2 city_offset;
varying float stone;
varying vec3 ground;
varying float hot;
varying float salt;
varying float layer;
varying vec3 soil;
// Linear interpolation between the actual two radial bands of the cut.
float cavity(float r){
 return CUT_DEPTH-(CUT_DEPTH-.105)*clamp(r/.21,0.,1.)-.105*clamp((r-.21)/.18,0.,1.);
}
// Rotate a clump and its shading around the tangent to its flight.
// Its UV stores one shared landing point for all faces.
vec3 tumble(vec3 v,vec2 dir,vec2 spin){
 float along=dot(dir,v.xz);
 v.xz+=dir*((spin.x-1.)*along-spin.y*v.y);
 v.y=spin.y*along+spin.x*v.y;
 return v;
}
void vertex(){
 float age=INSTANCE_CUSTOM.x;
 float angle=TAU*INSTANCE_CUSTOM.y;
 mat2 rot=mat2(vec2(cos(angle),sin(angle)),vec2(-sin(angle),cos(angle)));
 float seconds=INSTANCE_CUSTOM.w;
 salt=UV2.y;
 layer=UV2.x;
 soil=VERTEX;
 float scale=length(MODEL_MATRIX[0].xyz);
 // Sample where the fragment was torn out, not where it lands.
 // The whole clump must keep the same substrate throughout its flight.
 vec2 origin_xz=MODEL_MATRIX[3].xz;
 vec2 source=origin_xz+(rot*UV)*scale*(layer<2.?.41:.89);
 float court=length((source-(vec2(86.,0.)-city_offset)*sign(source.x))*vec2(1.,.87))-9.5;
 float track=max(abs(source.y)-1.13,abs(source.x)-87.);
 stone=1.-smoothstep(-.49,.31,min(track,court));
 float form=smoothstep(.24,.46,seconds)*(1.-smoothstep(.39,.67,age));
 if(layer>5.5){
  float r=length(soil.xz);
  float depth=cavity(r)*form;
  VERTEX.y=(-.042+.001*form*smoothstep(.34,.39,r))/scale-depth;
  NORMAL=normalize(vec3(-soil.x*1.89*form,1.,-soil.z*1.89*form));
  hot=1.-smoothstep(.68,5.65,seconds);
  if(INSTANCE_CUSTOM.z<.5) VERTEX=vec3(0.);
 }else if(layer>=2.){
  float lift=smoothstep(.0,.28,seconds)*(1.-smoothstep(.5,1.,age));
  // Break up the lip with low saddles where the turf tore away.
  // Displace entire radial rows together. Shared points use the same
  // direction and seed, including the join around the back of the cut.
  vec2 dir=rot*normalize(soil.xz);
  float fracture=sin(6.7*dir.x+3.8*dir.y+angle)+.52*sin(13.1*dir.y-8.3*dir.x);
  float pile=smoothstep(-.43,.86,fracture-.47*dir.x);
  // Raise broken shelves, with gaps between piles. The innermost
  // and outermost rows stay buried even on the highest shoulders.
  float shelf=smoothstep(-.83,.62,fracture+.31*sin(21.*dir.y+angle));
  // The blast blows out one shoulder and deposits most soil
  // on the opposite one. Vary the runout along the torn surface.
  float rake=dot(dir,vec2(.79,.61));
  float lee=smoothstep(-.75,.42,rake+.29*fracture);
  float rake_cut=smoothstep(-.5,.81,sin(17.*dir.x+23.*dir.y+angle));
  // Split large shelves along narrow radial faults. All rows use
  // the same azimuth, so a break carries across the bank.
  float split=sin(39.*dir.x-27.*dir.y+angle)+.62*sin(52.*dir.y+11.*dir.x);
  float groove=smoothstep(-1.40,-.74,split);
  float ridge=VERTEX.y*mix(.28,1.14,shelf)*(.66+.4*lee)*(.59+.41*rake_cut);
  ridge*=mix(.58+.31*groove,1.,stone);
  ridge-=.064*(1.-groove);
  float offset=mix(-.054,-.012,pile)-.013*(1.-lee);
  VERTEX.y=mix(-.059,ridge+offset,lift);
  float runoff=smoothstep(.37,.84,length(soil.xz));
  // Compress the innermost rows toward the lip instead of
  // letting the buried undersides poke through the recessed wall.
  float radius=length(soil.xz)+.051*fracture+.025*dir.y+runoff*(.058*lee+.031*fracture);
  float gap=radius-.385;
  VERTEX.xz=dir*(.385+.5*(gap+sqrt(gap*gap+.0016)));
  hot=(1.-smoothstep(.28,4.92,seconds))*step(.51,salt)*(.71+.29*rake_cut);
 }else{
  float flight=.32+.55*layer;
  float t=fragment_time(seconds,UV2);
  vec2 origin=UV*t*(1.+.33*salt*(1.-t));
  // Larger sod fragments turn over alongside the fines. Give every
  // vertex of the clump the same scale, including during flight.
  float chunk_scale=fragment_size(age,salt,INSTANCE_CUSTOM.y,stone);
  // A paver breaks along bedding planes, leaving a broad flat face.
  // Individual pieces shear sideways by different amounts.
  vec3 piece=VERTEX-vec3(UV.x,0.,UV.y);
  piece.y*=mix(.51+.34*salt,.73,stone);
  piece.x+=piece.y*(salt-.5)*stone;
  if(t<1.){
   vec2 dir=normalize(UV);
   float turn=(t-1.)*(3.2+8.3*salt);
   vec2 spin=vec2(cos(turn),sin(turn));
   piece=tumble(piece,dir,spin);
   NORMAL=tumble(NORMAL,dir,spin);
  }
  VERTEX.xz=rot*(origin+piece.xz*chunk_scale);
  // Express gravity and the impact emitter height in metres. Changing
  // the spell radius must not change the acceleration or landing plane.
  float rise=4.905*flight*flight*t*(1.-t);
  VERTEX.y=(rise-.042)/scale+piece.y*chunk_scale;
  VERTEX.y-=.16*(1.-smoothstep(.0,.09,t));
  if(length(UV)<.39){
   VERTEX.y-=cavity(length(VERTEX.xz))*form*t;
   if(INSTANCE_CUSTOM.z<.5) VERTEX=vec3(0.);
  }
  hot=(1.-smoothstep(.32,4.61,seconds))*step(.59,layer);
 }
 if(layer<5.5) NORMAL.xz=rot*NORMAL.xz;
 if(COLOR.a>.001){
  float heading=(COLOR.b-.5)*TAU;
  vec2 axis=vec2(cos(heading),sin(heading));
  vec2 delta=VERTEX.xz*scale-(COLOR.rg-.5)*10.;
  float gap=length(delta-axis*clamp(dot(delta,axis),-.84,.84));
  float pressure=COLOR.a*(1.-smoothstep(.46,1.04,gap));
  // Loose material fills the gap below the resting flank.
  float rested=layer>=2.?1.:smoothstep(.42,.89,seconds);
  float seat=layer>5.5?-.043/scale:min(VERTEX.y,-.039/scale);
  VERTEX.y=mix(VERTEX.y,seat,pressure*rested);
 }
 ground=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
}
void fragment(){
 // Sample in metres, including across the seam between the bank and
 // bowl. Tilt the sampling plane slightly to keep striations on cuts.
 vec2 uv=ground.xz*.51+ground.y*vec2(.19,-.26);
 vec3 earth=texture(soil_diff,uv).rgb;
 vec2 grit=texture(ground_normals,vec3(uv,0.)).rg*2.-1.;
 float grain=dot(earth,vec3(.31,.57,.12));
 float vein=texture(noise_map,uv*.37).r;
 float fleck=texture(noise_map,uv*1.59).r;
 // Fine pale particles collect on the windward side of the bowl.
 float drift=clamp(.53+soil.x-.7*soil.z,0.,1.);
 float dust=smoothstep(.34,.78,.34*vein+.36*fleck+.64*grain+.18*(drift-.5));
 vec3 coal=mix(vec3(.074,.061,.052),vec3(.34,.317,.29),dust);
 vec3 ash=coal*(.47+1.22*grain+.23*(fleck-.5));
 vec3 dirt=earth*vec3(.91,.735,.57)*(.66+.53*vein);
 // Clusters of coals glow through breaks in a cooler crust. Broad
 // variations remain readable after the finest pores mip out.
 float broken=abs(vein-.49+.13*(fleck-.5)+.15*grit.x);
 float seam=1.-smoothstep(.012,.067,broken);
 float exposed=smoothstep(.46,.68,fleck-.12*grit.y);
 float ember=exposed*(seam+.16*smoothstep(.56,.71,vein));
 float pulse=.87+.13*sin(TIME*5.+37.*vein+13.*fleck);
 float bed=smoothstep(.42,.6,vein)*smoothstep(.36,.59,fleck);
 // Adjacent pieces retain heat below their ash crust while the tips cool.
 float heat=hot*hot;
 float cluster=smoothstep(.29,.67,vein+.12*(grain-.5));
 float local_heat=hot*mix(cluster,1.,heat);
 float coal_bed=smoothstep(.38,.67,vein+.12*(grain-.5))*smoothstep(.21,.59,fleck);

 vec3 glow=local_heat*pulse*(ember*vec3(3.65,1.29+1.13*heat,.12+.12*heat)+bed*vec3(.57,.17*heat,.007));
 // At a distance one pixel covers both bright embers and dark soil.
 // Preserve the hot arc as fine cracks fall below pixel resolution.
 float distant=smoothstep(8.,19.,CAMERA_POSITION_WORLD.y);
 if(layer>5.5){
  float r=length(soil.xz);
  // Broken inward-facing soil catches light above the darker floor.
  // Blend the sloping wall into the torn verge near the cut.
  float wall=smoothstep(.126,.346,r+.11*(fleck-.5));
  float inside=.27+.24*drift;
  vec3 cut=mix(dirt,vec3(.228,.19,.152),.34+.29*stone);
  ALBEDO=mix(ash*inside,cut*(.55+.36*drift),wall);
  AO=.47+.53*wall;
  // The hottest seams retreat into pockets as the crust cools.
  float pocket=smoothstep(.24,.61,vein+.26*(grain-.5));
  float local=mix(.17,1.22,pocket)*(1.-.48*smoothstep(.17,.38,r));
  EMISSION=glow*mix(local,1.34,distant);
 }else if(layer>=2.){
  float top=smoothstep(-.009,.12,soil.y+.078*(fleck-.5));
  // Cooler dirt on the outward face, blackened broken earth inside.
  float outer=smoothstep(.42,.71,length(soil.xz));
  top*=.28+.72*outer;
  float torn=top*(layer<2.5?.23:.88);
  // Resolve the actual face after the vertex displacement. The source
  // normals predate the fracture and the compression under a mount.
  vec3 face=normalize(cross(dFdx(ground),dFdy(ground)));
  if(face.y<0.) face=-face;
  NORMAL=normalize(mix(NORMAL,mat3(VIEW_MATRIX)*face,.83));
  // Fresh fractures expose lighter soil on the top edge.
  float crust=smoothstep(.014,.093,soil.y)*(.12+.68*dust);
  // At command scale individual clumps merge into their shadows.
  // Let the exposed fracture faces catch light across several pixels.
  float shoulder=top*smoothstep(.23,.56,.52*vein+.48*grain);
  crust+=.24*distant*shoulder;
  // Exposed clods retain dark organic soil in cracks between ash.
  float split=smoothstep(.23,.57,grain+.19*(fleck-.5));
  ALBEDO=mix(ash,dirt,torn)*(.57+.48*top)*(.78+.31*split)+vec3(.125,.099,.077)*crust;
  ALBEDO+=vec3(.27,.245,.214)*shoulder*(.33+.29*distant);
  // Heat reaches the sunken inner face, not the entire outer crust.
  vec2 inward=normalize(MODEL_MATRIX[3].xz-ground.xz);
  float facing=smoothstep(-.09,.34,dot(inward,face.xz));
  EMISSION=glow*mix(max(facing,1.-outer),1.,distant)*(1.-.88*top);
  EMISSION+=vec3(1.26,.42,.035)*local_heat*coal_bed*(1.-.83*top);
 }else{
  ALBEDO=mix(dirt,ash,salt*.46)*(.71+.64*salt)*smoothstep(-.031,.018,soil.y);
  // A few scattered coals survive beyond the collapsed bank.
  EMISSION=(glow+vec3(1.67,.32,.009)*local_heat*coal_bed)*(.48+.42*(1.-smoothstep(.27,.81,length(soil.xz))));
 }
 // Freshly exposed soil and stone catch light above the burnt roots.
 // Keep the fractured interior dark below the rim.
 if(layer<5.5){
  float top=smoothstep(-.009,.061,soil.y);
  float height_mask=smoothstep(.0,.094,ground.y);
  float dusting=smoothstep(.21,.64,grain+.32*fleck);
  vec3 cut=earth*vec3(1.22,.928,.676)+vec3(.16,.12,.08)*dusting;
  float block=stone*(layer<2.?1.:smoothstep(.46,.83,salt));
  if(block>.01){
   vec3 rock=textureLod(cliff_diff,uv*1.3,distant*3.).rgb;
   vec3 face_color=rock*vec3(.96,.93,.87)+vec3(.22,.216,.201)*top;
   cut=mix(cut,face_color,block);
  }
  float charred=1.-smoothstep(.34,.93,length(ground.xz-MODEL_MATRIX[3].xz)/length(MODEL_MATRIX[0].xyz));
  float lit=top*(.09+.57*height_mask)*(.46+.54*dusting);
  cut*=mix(vec3(.55,.573,.61),vec3(.25,.25,.271),charred);
  float root=1.-smoothstep(.011,.092,ground.y);
  cut*=1.-.49*root;
  ALBEDO*=1.-.35*root;
  ALBEDO*=1.-.27*charred;
  ALBEDO=mix(ALBEDO,cut,lit*(layer<2.?.95:.76));
  // Torn turf clings to upward surfaces away from the fire.
  // Break up the silhouette of the pale mineral layer on soft ground.
  if(stone<.99){
   vec3 sod=textureLod(turf_diff,uv*1.7,distant*3.).rgb;
   float roots=top*(1.-charred)*smoothstep(.24,.67,vein+.33*grit.y);
   vec3 soil_color=mix(dirt*.57,sod*vec3(.67,.56,.39),roots);
   float organic=(1.-stone)*(.45+.32*top);
   ALBEDO=mix(ALBEDO,soil_color*(1.-.63*charred)*(1.-.45*root),organic);
   EMISSION*=mix(.56+.44*cluster,1.,stone);
  }
  // Heat stays in the shaded fractures, not on whole top faces.
  EMISSION*=(1.-.55*block*top)*mix(.52,1.,smoothstep(.36,.71,fleck));
 }
 // The heat of an overturned clod shows along the underside of its
 // fracture. Feather the edge over a pixel as the command camera rises.
 if(layer<2.){
  float crown=smoothstep(.004,.047,soil.y);
  float fracture=smoothstep(.22,.79,salt);
  float edge=1.-smoothstep(.003,.023+.018*distant,abs(soil.y-.016));
  ALBEDO+=vec3(.32,.254,.183)*crown*fracture*(.42+1.08*distant);
  // Thinner fragments cool first. At ground level leave a handful
  // of exposed coals instead of a uniformly glowing debris field.
  float retained=mix(smoothstep(.23,.68,hot+.34*(salt-.5)),1.,distant);
  EMISSION+=vec3(2.23,.56,.026)*hot*pulse*edge*(.22+.78*fracture)*retained;
 }else if(layer<5.5){
  float run=length(soil.xz);
  float seam_height=run+.09*(vein-.5)+.07*(fleck-.5);
  float ledge=1.-smoothstep(.014,.059+.029*distant,abs(seam_height-.495));
  float pockets=smoothstep(.25,.64,vein+.16*(fleck-.5));
  EMISSION+=vec3(1.62,.353,.019)*ledge*hot*pockets*pulse;
 }
 vec3 relief=mat3(VIEW_MATRIX)*vec3(grit.x,0.,-grit.y);
 NORMAL=normalize(NORMAL+.88*(relief-dot(relief,NORMAL)*NORMAL));
 ROUGHNESS=.96;
}
