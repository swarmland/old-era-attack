shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
#include "res://render/shaders/fragment_motion.gdshaderinc"
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying flat float age;
varying flat float seed;
varying flat float kind;
varying flat float layer;
varying flat float strength;
// Fire and frost share the style numbers of the initial spell. The two
// smoke styles reuse the drifting cards with continuous, staggered ages.
void vertex(){
 kind=INSTANCE_CUSTOM.z;
 seed=INSTANCE_CUSTOM.y;
 layer=UV2.x;
 strength=INSTANCE_CUSTOM.w;
 vec2 q=UV*2.-1.;
 vec3 p=MODEL_MATRIX[3].xyz;
 float size=length(MODEL_MATRIX[0].xyz);
 age=INSTANCE_CUSTOM.x;
 // Smoke and airborne embers clear before the underlying soil recovers.
 if(kind==1.) age=min(1.,INSTANCE_CUSTOM.w*.25);
 float phase=6.283*seed+2.4*layer;
 if(layer>=37.){
  // VERTEX.xz is the final local centre and y is the half width.
  // The card grows underneath the chip just before it touches down.
  vec2 timing=UV2-vec2(37.,0.);
  float t=fragment_time(strength,timing);
  age=smoothstep(.86,1.,t);
  float width=VERTEX.y*size*fragment_size(INSTANCE_CUSTOM.x,timing.y,seed,0.);
  vec2 axis=normalize(VERTEX.xz);
  vec2 footprint=axis*q.x*1.58+vec2(-axis.y,axis.x)*q.y*2.04;
  float a=TAU*seed;
  mat2 rot=mat2(vec2(cos(a),sin(a)),vec2(-sin(a),cos(a)));
  p.xz+=rot*(size*VERTEX.xz+width*footprint*age*float(kind==1.));
  p.y-=.035;
 }else if(kind>5.5){
  age=fract(TIME*.31+seed+.2*layer);
  float swell=smoothstep(0.,1.,age);
  vec2 wind=vec2(.83,.55);
  p.xz+=wind*(age*.41+swell*1.56)+vec2(-wind.y,wind.x)*(.29*age*sin(phase+TIME*1.8));
  p.y+=age*3.45;
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*size*(.29+.82*age),0.);
 }else if(layer<.5){
  p.xz+=q*size*(.71+.29*smoothstep(0.,.18,age));
 }else if(kind==1. && layer>=5. && layer<8.){
  // Reuse three chips for smouldering vents on the broken rim.
  // Rise in world space so the wind carries ash across the command view.
  age=clamp((strength-.31-.19*(layer-5.))/5.6,0.,1.);
  vec3 wind=vec3(.83,0.,.55);
  vec3 drift=wind*(.68+.58*fract(seed+layer*.47));
  // A hotter vent sends a taller stream up through the smoke.
  // Stagger the lift and carry each stream clear of the cooling rim.
  float lift=1.58+.88*fract(seed+layer*.382);
  // A vertical wisp foreshortens from above. Let the upper half
  // shear downwind so its tail clears the charred ground.
  float overhead=PROJECTION_MATRIX[3][3];
  vec3 axis=vec3(0.,lift,0.)+drift*(1.36+1.45*overhead*UV.y);
  vec3 side=cross(axis,INV_VIEW_MATRIX[2].xyz);
  if(dot(side,side)<.001) side=INV_VIEW_MATRIX[0].xyz;
  p.xz+=size*vec2(cos(phase),sin(phase))*.54;
  p+=axis*UV.y*(.72+.53*age);
  p+=normalize(side)*q.x*(.255+(.67+.52*overhead)*UV.y);
 }else if(layer>=5.){
  // A short flight followed by a cooling fragment on the ground.
  float scatter=fract(layer*.75488+seed);
  float delay=.032*fract(layer*.382+seed);
  float t=clamp((age-delay)/(.067+.093*scatter),0.,1.);
  vec2 axis=vec2(cos(phase),sin(phase));
  float drag=smoothstep(.74,1.,t);
  p.xz+=size*axis*((.27+.75*scatter)*t*(2.-t)+.08*drag);
  p.y+=.018+size*(.48+scatter)*t*(1.-t);
  float width=min(size,3.)*(.009+.014*fract(layer*.4142))*smoothstep(.0,.11,t);
  vec2 spin=vec2(cos(phase+7.*t),sin(phase+7.*t));
  vec2 chip=spin*q.x+vec2(-spin.y,spin.x)*q.y*.66;
  // Scuff the ground along the final trajectory. The mark lies in
  // the ground plane once the fragment stops tumbling.
  vec3 moving=mat3(INV_VIEW_MATRIX)*vec3(chip*width,0.);
  vec2 scrape=axis*q.x*(1.6+2.8*scatter)+vec2(-axis.y,axis.x)*q.y*.51;
  p+=mix(moving,vec3(scrape.x,0.,scrape.y)*width,drag);
 }else{
  // Smoke peels away from scattered hot fragments in staggered puffs.
  // Keep the flight of solid fragments independent of smoke lifetime.
  if(kind==1.) age=clamp((strength-.47*(layer-1.))/5.3,0.,1.);
  float drift=fract(layer*.38+seed);
  p.xz+=size*vec2(cos(phase),sin(phase))*(.21+.42*drift);
  // Hot gases rise quickly then slow and spread downwind. Carry the
  // column above mounted units before it disperses.
  float rise=kind==1.?age*(8.4-3.4*age):age*3.58;
  p.y+=rise+age*drift;
  p.xz+=age*vec2(1.65,1.06);
  if(kind==1.){
   p.xz+=vec2(2.94,1.78)*age+vec2(.17,-.25)*sin(age*8.+phase);
  }
  if(kind==1. && layer>3.5){
   // Keep the last wisp rooted in the cooling soil. Let its upper
   // edge bend in the wind while the base stays over the cut.
   age=clamp((strength-.85)/7.4,0.,1.);
   float height=.5+.5*q.y;
   p=MODEL_MATRIX[3].xyz;
   p.xz+=size*vec2(cos(phase),sin(phase))*.22;
   p.xz+=height*(vec2(.61,.37)*height+vec2(.1,-.14)*sin(phase+age*13.+q.y*3.));
   p.y+=.46+.28*age;
   p+=mat3(INV_VIEW_MATRIX)*vec3(q*vec2(.43+.63*height,1.+age),0.);
  }else{
   float width=min(size,2.1)*(.31+.76*age);
   if(kind==1.){
    // Shear the upper edge downwind as the puff leaves the blast.
    float lean=smoothstep(.03,.45,age);
    p.xz+=vec2(.54,.31)*q.y*lean;
    width*=1.+.4*lean;
   }
   p+=mat3(INV_VIEW_MATRIX)*vec3(q*width,0.);
  }
 }
 POSITION=PROJECTION_MATRIX*VIEW_MATRIX*vec4(p,1.);
}
void fragment(){
 vec2 q=UV*2.-1.;
 vec2 uv=UV+seed+layer*.27;
 float n=texture(noise_map,uv*.27-vec2(.04,.12)*age).r;
 float fine=texture(noise_map,uv*.91+age*.034).r;
 float rim=length(q)+.55*(n-.5)+.23*(fine-.5);
 float ray=sin(15.*atan(q.y,q.x)+n*5.);
 if(layer<.5 && kind<5.5) rim+=ray*.09*smoothstep(.15,.73,length(q));
 float fade=(1.-smoothstep(.17,1.,rim))*smoothstep(0.,.1,age)*(1.-smoothstep(.48,1.,age));
 if(layer>=37.){
  ALBEDO=vec3(.038,.027,.02);
  ALPHA=.36*age*(1.-smoothstep(.02,.91,dot(q,q)));
 }else if(kind>5.5){
  vec3 soot=kind>6.5?vec3(.17,.142,.133):vec3(.69,.69,.67);
  ALBEDO=soot*(.66+.55*n+.18*q.y);
  ALPHA=fade*strength*(.24+.6*fine);
 }else if(kind==1. && layer>=5. && layer<8.){
  float eddy=texture(noise_map,uv*.18-vec2(.12,.31)*age).r;
  float curl=.24*sin(q.y*4.6+seed*TAU-17.*age)+.63*(eddy-.5);
  float strand=1.-smoothstep(.025,.42+.35*UV.y,abs(q.x-curl));
  float opacity=smoothstep(.0,.12,age)*(1.-smoothstep(.49,1.,age));
  ALBEDO=mix(vec3(.12,.098,.086),vec3(.72,.68,.62),smoothstep(.21,.68,n+.19*q.y));
  float above=PROJECTION_MATRIX[3][3];
  ALBEDO+=vec3(.19,.18,.16)*above*smoothstep(.22,.64,eddy);
  ALPHA=opacity*strand*(.34+.66*eddy+.29*above)*(1.-smoothstep(.09,.97,UV.y))*smoothstep(0.,.12,UV.y);
 }else if(layer>=5.){
  float fade_out=1.-smoothstep(.58,.95,age);
  float hot=1.-smoothstep(.18,.91,age);
  vec3 color=kind>3.5?vec3(.5,.73,1.):vec3(1.,.22,.017);
  vec3 base=kind==2.?vec3(.53,.81,.96):vec3(.081,.053,.038);
  float heat=hot*(.81+.19*sin(TIME*11.+layer))*step(.25,fract(layer*.785));
  float landed=smoothstep(.12,.2,age);
  heat*=1.-landed*smoothstep(-.89,.03,-q.x);
  ALBEDO=base*(.78+.53*step(.0,q.y))+(kind==2.?vec3(.38):color*1.64)*heat;
  ALPHA=fade_out*(1.-smoothstep(.63,.93,rim))*mix(1.,.25+.64*fine,landed);
 }else if(layer<.5){
  float charred=1.-smoothstep(.63,1.,rim);
  vec3 ash=mix(vec3(.08,.057,.04),vec3(.28,.14,.069),n);
  float cracks=smoothstep(.63,.8,fine+.12*n)*smoothstep(.31,.53,rim);
  ash*=.59+.53*smoothstep(.31,.65,rim)+.18*ray;
  float heat=1.-smoothstep(.09,.78,age);
  vec3 ember=kind>3.5?vec3(.47,.59,1.):vec3(.94,.21,.028);
  float burn=1.-smoothstep(.24,.47,abs(n-.49)+.12*rim);
  ALBEDO=kind>1.5 && kind<2.5?mix(vec3(.42,.64,.75),vec3(.92,.99,1.),fine):ash*(1.-.46*burn)+ember*cracks*heat;
  ALPHA=.17*charred*smoothstep(0.,.075,age)*(1.-smoothstep(.4,1.,age));
 }else{
  ALBEDO=kind>1.5 && kind<2.5?vec3(.78,.91,1.):mix(vec3(.163,.14,.127),vec3(.689,.642,.56),n);
  float soot=kind==1.?1.-smoothstep(.34,.91,age):1.-smoothstep(.21,.64,age);
  if(kind==1.){
   float billow=texture(noise_map,uv*.115-vec2(age*.16,age*.24)).r;
   float density=1.-smoothstep(.03,.88,length(q)+.56*(billow-.5)+.17*(n-.5));
   float light=smoothstep(.22,.79,.66*billow+.34*fine+.27*q.y-.16*q.x);
   vec3 smoke=mix(vec3(.078,.068,.06),vec3(.845,.815,.75),light);
   ALBEDO=smoke+vec3(.48,.124,.009)*max(0.,1.-age*6.)*(1.-q.y);
   // Thin the column as it spreads. Preserve the source wisp
   // without obscuring the lip and cooling earth beneath it.
   soot*=1.-mix(.38,.19,PROJECTION_MATRIX[3][3])*smoothstep(.08,.39,age);
   if(layer>3.5){
    // Lift the fine ash over the source in a narrow curling stream.
    // The coarser smoke above has already drifted clear of the cut.
    float curl=.23*sin(5.6*q.y-12.*age+seed*6.283)+.4*(billow-.5);
    float core=1.-smoothstep(.03,.56+.23*q.y,abs(q.x-curl));
    density*=.37+.9*core;
    ALBEDO=mix(ALBEDO,vec3(.74,.71,.66),.49*core);
    soot=mix(.69,.86,PROJECTION_MATRIX[3][3])*(1.-smoothstep(.46,1.,age));
   }
   // Keep the heat visible through the column when looking down it.
   soot*=1.-.21*smoothstep(8.,19.,CAMERA_POSITION_WORLD.y)*smoothstep(.05,.2,age);
   ALPHA=density*(1.-smoothstep(.79,1.,length(q)))*soot*smoothstep(.0,.064,age)*(.49+.45*fine);
  }else ALPHA=fade*soot*(.36+.81*fine);
 }
}
