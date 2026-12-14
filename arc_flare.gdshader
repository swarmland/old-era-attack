shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled;
uniform vec3 tint : source_color;
uniform float strength;
uniform float phase;
uniform float seed_angle;

void vertex(){
 // Keep the small burst in the same depth range as the hand mesh.
 POSITION=PROJECTION_MATRIX*MODELVIEW_MATRIX*vec4(VERTEX,1.);
 POSITION.z=mix(POSITION.z,POSITION.w,.92);
}

void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 float a=atan(p.y,p.x+.00001)+seed_angle;
 float light=exp(-9.*r*r);
 float streak=exp(-abs(p.y+.14*p.x)*54.)*.23;
 float spokes=pow(max(0.,cos(7.*a+.8*sin(3.*a))),12.);
 // Scatter a ring of short-lived motes with a range of speeds. The
 // pulse is driven by game time, independent of presentation frame rate.
 float sector=floor(a*1.90986);
 float speed=.42+.53*fract(sin(sector*71.+seed_angle)*173.54);
 float spark=pow(max(0.,sin(12.*a)),24.)*exp(-abs(r-.11-phase*speed)*32.);
 float veil=(.41+.16*sin(a*5.+r*23.))*exp(-abs(r-.52*phase)*15.);
 ALBEDO=mix(tint,vec3(1.),exp(-34.*r*r)+.34*spark);
 ALPHA=(strength*(.85*light+streak+.59*spokes*exp(-3.6*r))+
  (1.-phase)*(.89*spark+.23*veil))*(1.-smoothstep(.66,1.,r));
}
