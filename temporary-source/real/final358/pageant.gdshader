shader_type spatial;
render_mode unshaded, cull_disabled, blend_add, shadows_disabled, depth_draw_never;
uniform float elapsed;
uniform vec3 tint;
varying vec3 hue;
varying float power;

// Four blooms in the sky behind the keep. Each ribbon joins consecutive
// samples of the same arc. Drag shortens the trails as the sparks cool.
vec3 arc(vec3 velocity,float t){
 return velocity*(1.-exp(-1.8*t))*.556-vec3(0.,1.47*t*t,0.);
}
void vertex(){
 float wave=UV2.x;
 float seed=UV2.y;
 float t=max(0.,elapsed-.14-.66*wave);
 float life=.91+.82*seed;
 float span=min(t,.041+.075*seed);
 float clock=min(t,life);
 vec3 here=VERTEX+arc(COLOR.rgb*20.-10.,clock-span*UV.y);
 vec3 along=normalize((MODELVIEW_MATRIX*vec4((COLOR.rgb*20.-10.)*exp(-1.8*clock)-vec3(0.,2.94*clock,0.),0.)).xyz);
 vec3 view=(MODELVIEW_MATRIX*vec4(here,1.)).xyz;
 view.xy+=vec2(-along.y,along.x)*(.034+.043*seed)*(2.*UV.x-1.);
 POSITION=PROJECTION_MATRIX*vec4(view,1.);
 power=smoothstep(.0,.07,t)*(1.-smoothstep(.25*life,life,t));
 hue=mix(vec3(1.,.48,.067),tint,step(.54,seed)*.82)+vec3(.34,.21,.12)*power;
}
void fragment(){
 float streak=(1.-abs(2.*UV.x-1.))*(1.-UV.y);
 ALBEDO=hue;
 ALPHA=min(1.,power*streak*1.62);
}
