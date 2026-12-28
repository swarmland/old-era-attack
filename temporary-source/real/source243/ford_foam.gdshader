shader_type spatial;
render_mode cull_disabled,depth_draw_never;
uniform sampler2D noise_map : repeat_enable,filter_linear_mipmap;
varying vec2 point;
void vertex(){
 point=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
}
void fragment(){
 float bank=abs(point.x-1.45*sin(point.y*.24));
 float course=1.-smoothstep(1.91,2.34,bank);
 // Water runs towards negative Z. Short-lived froth collects at the
 // upstream lip and stretches into longer broken wakes downstream.
 float lee=smoothstep(-.08,.92,-UV.y);
 vec2 flow=point*vec2(1.13,.56)+vec2(0.,TIME*.59);
 float surge=texture(noise_map,flow*.41).r;
 float bead=texture(noise_map,flow*1.91+vec2(.13*surge,.18*TIME)).r;
 float reach=.21+.47*lee+.22*surge;
 float line=1.-smoothstep(.08,reach,UV.x+.36*(bead-.5));
 float bubbles=smoothstep(.35,.78,.48*surge+.52*bead+.095*abs(UV.y));
 ALBEDO=mix(vec3(.42,.59,.55),vec3(.92,.98,.935),bubbles);
 EMISSION=vec3(.089,.116,.132)*bubbles;
 // Turbulence is strongest on exposed faces in the main flow.
 float speed=smoothstep(.28,.63,texture(noise_map,vec2((point.x-1.45*sin(point.y*.24))*.16,point.y*.046+TIME*.035)).r);
 ALPHA=course*line*bubbles*(.14+.56*speed)*(.61+.39*abs(UV.y));
 ROUGHNESS=.61;
}
