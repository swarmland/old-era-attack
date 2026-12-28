shader_type spatial;
render_mode cull_disabled;
varying vec3 tint;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 VERTEX.x+=sin(p.x*1.3+p.z+TIME*1.7)*VERTEX.y*.19;
 NORMAL=vec3(0.,1.,0.);
 tint=COLOR.rgb;
}
void fragment(){
 NORMAL=normalize((VIEW_MATRIX*vec4(0.,1.,0.,0.)).xyz); ALBEDO=tint;
 ROUGHNESS=1.;
}
