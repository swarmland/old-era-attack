shader_type spatial;
render_mode unshaded, blend_add, depth_draw_never, cull_disabled;
varying float flicker;
void vertex(){
 vec3 center=(VIEW_MATRIX*MODEL_MATRIX)[3].xyz;
 float phase=TIME*4.+MODEL_MATRIX[3].x*3.+MODEL_MATRIX[3].z;
 flicker=.94+.06*sin(phase)+.04*cos(phase*2.42);
 center.z+=.26;
 POSITION=PROJECTION_MATRIX*vec4(center+VERTEX*flicker,1.);
}
void fragment(){
 float r=length(UV-.5)*2.;
 ALBEDO=vec3(1.,.55,.17);
 ALPHA=.073*flicker*(.32*exp(-5.8*r*r)+.37*exp(-29.*r*r))*(1.-smoothstep(.7,1.,r));
}
