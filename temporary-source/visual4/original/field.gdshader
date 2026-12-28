shader_type spatial;
render_mode cull_disabled;
varying vec3 tint;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float gust=sin(dot(p.xz,vec2(.63,.41))-TIME*1.93);
 float flutter=sin(dot(p.xz,vec2(2.7,-1.26))-TIME*3.74);
 float bend=smoothstep(.01,.48,p.y);
 VERTEX.xz+=vec2(.138,.071)*(gust+.35*flutter)*bend;
 VERTEX.y-=.022*gust*gust*bend;
 tint=COLOR.rgb*(.93+.07*gust);
}
void fragment(){
 NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 ALBEDO=tint;
 ROUGHNESS=1.;
}
