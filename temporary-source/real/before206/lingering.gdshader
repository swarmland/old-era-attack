shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;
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
 if(kind>5.5){
  age=fract(TIME*.31+seed+.2*layer);
  float swell=smoothstep(0.,1.,age);
  vec2 wind=vec2(.83,.55);
  p.xz+=wind*(age*.41+swell*1.56)+vec2(-wind.y,wind.x)*(.29*age*sin(phase+TIME*1.8));
  p.y+=age*3.45;
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*size*(.29+.82*age),0.);
 }else if(layer<.5){
  p.xz+=q*size*(.71+.29*smoothstep(0.,.18,age));
 }else if(layer>=5.){
  // A short flight followed by a cooling fragment on the ground.
  float scatter=fract(layer*.75488+seed);
  float delay=.032*fract(layer*.382+seed);
  float t=clamp((age-delay)/(.067+.093*scatter),0.,1.);
  vec2 axis=vec2(cos(phase),sin(phase));
  float drag=smoothstep(.74,1.,t);
  float reach=.27+.75*scatter;
  // Small firebrands clear the raised bank before skidding to rest.
  // Keep the debris irregular instead of tracing a uniform blast ring.
  if(kind==1.) reach+=.54*scatter*scatter;
  p.xz+=size*axis*(reach*t*(2.-t)+.08*drag);
  p.y+=.018+size*(.48+scatter)*t*(1.-t);
  float width=min(size,3.)*(.009+.014*fract(layer*.4142))*smoothstep(.0,.11,t);
  if(kind==1.){
   float distance_to_eye=length(p-INV_VIEW_MATRIX[3].xyz);
   width*=1.24+.94*smoothstep(8.,31.,distance_to_eye);
  }
  vec2 spin=vec2(cos(phase+7.*t),sin(phase+7.*t));
  vec2 chip=spin*q.x+vec2(-spin.y,spin.x)*q.y*.66;
  // Scuff the ground along the final trajectory. The mark lies in
  // the ground plane once the fragment stops tumbling.
  if(kind==1.){
   // Irregular fragments tumble sideways as they skid.
   float tumble=fract(layer*.4382+seed);
   axis=normalize(axis+vec2(-axis.y,axis.x)*(.81*tumble-.42));
  }
  vec3 moving=mat3(INV_VIEW_MATRIX)*vec3(chip*width,0.);
  vec2 scrape=axis*q.x*(1.6+2.8*scatter)+vec2(-axis.y,axis.x)*q.y*.51;
  if(kind==1.) scrape*=.49+.33*fract(layer*.291+seed);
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
   p.xz+=vec2(2.18,1.34)*age+vec2(.17,-.25)*sin(age*8.+phase);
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
  }else p+=mat3(INV_VIEW_MATRIX)*vec3(q*min(size,2.1)*(.31+.76*age),0.);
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
 if(kind>5.5){
  vec3 soot=kind>6.5?vec3(.17,.142,.133):vec3(.69,.69,.67);
  ALBEDO=soot*(.66+.55*n+.18*q.y);
  ALPHA=fade*strength*(.24+.6*fine);
 }else if(layer>=5.){
  float fade_out=1.-smoothstep(.58,.95,age);
  float hot=1.-smoothstep(.18,.91,age);
  vec3 color=kind>3.5?vec3(.5,.73,1.):vec3(1.,.22,.017);
  vec3 base=kind==2.?vec3(.53,.81,.96):vec3(.081,.053,.038);
  float heat=hot*(.81+.19*sin(TIME*11.+layer))*step(.25,fract(layer*.785));
  float landed=smoothstep(.12,.2,age);
  heat*=1.-landed*smoothstep(-.89,.03,-q.x);
  if(kind==1.){
   // A pale crushed edge, a dark drag trail and a hotter leading chip.
   float leading=smoothstep(.08,.67,q.x);
   float ash=smoothstep(.12,.69,q.y+.37*(fine-.5));
   base+=vec3(.46,.42,.37)*ash*landed;
   float live=smoothstep(.28,.51,fract(layer*.785));
   heat=live*(1.-smoothstep(.26,.96,age))*(.88+.12*sin(TIME*8.+layer));
   heat*=mix(1.,.09+1.31*leading*smoothstep(.24,.57,fine+.19*n),landed);
   color=vec3(1.24,.29,.026);
  }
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
  if(kind==1.){
   // Windblown ash on the outside of the cut catches skylight even
   // when the ground beneath it is in shadow.
   float crest=smoothstep(.48,.77,rim)*smoothstep(.37,.68,n+.23*ray);
   ALBEDO+=vec3(.49,.46,.41)*crest;
   ALBEDO+=ember*cracks*heat*1.35;
   charred*=1.86;
  }
  ALPHA=.17*charred*smoothstep(0.,.075,age)*(1.-smoothstep(.4,1.,age));
 }else{
  ALBEDO=kind>1.5 && kind<2.5?vec3(.78,.91,1.):mix(vec3(.163,.14,.127),vec3(.689,.642,.56),n);
  float soot=kind==1.?1.-smoothstep(.34,.91,age):1.-smoothstep(.21,.64,age);
  if(kind==1.){
   float billow=texture(noise_map,uv*.115-vec2(age*.16,age*.24)).r;
   float density=1.-smoothstep(.03,.88,length(q)+.56*(billow-.5)+.17*(n-.5));
   float light=smoothstep(.22,.79,.66*billow+.34*fine+.27*q.y-.16*q.x);
   vec3 smoke=mix(vec3(.124,.112,.104),vec3(.779,.758,.705),light);
   ALBEDO=smoke+vec3(.48,.124,.009)*max(0.,1.-age*6.)*(1.-q.y);
   // Thin the column as it spreads. Preserve the source wisp
   // without obscuring the lip and cooling earth beneath it.
   soot*=1.-.76*smoothstep(.08,.37,age);
   if(layer>3.5) soot=.32*(1.-smoothstep(.61,1.,age));
   ALPHA=density*(1.-smoothstep(.79,1.,length(q)))*soot*smoothstep(.0,.064,age)*(.49+.45*fine);
  }else ALPHA=fade*soot*(.36+.81*fine);
 }
}
