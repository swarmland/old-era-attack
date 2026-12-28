shader_type spatial;
render_mode cull_disabled;
uniform float fade_end=38.;
varying vec3 tint;
void vertex(){
 vec3 p=(MODEL_MATRIX*vec4(VERTEX,1.)).xyz;
 float gust=sin(dot(p.xz,vec2(.63,.41))-TIME*1.93);
 float flutter=sin(dot(p.xz,vec2(2.7,-1.26))-TIME*3.74);
 float bend=smoothstep(.01,.48,p.y);
 // Sink distant blades into the turf before their cell is culled.
 float fade=(1.-PROJECTION_MATRIX[3][3])*smoothstep(fade_end*.66,fade_end,distance(p,CAMERA_POSITION_WORLD));
 VERTEX.y=mix(VERTEX.y,-.045,fade);
 VERTEX.xz+=vec2(.138,.071)*(gust+.35*flutter)*bend;
 VERTEX.y-=.022*gust*gust*bend;
 float back=clamp(dot(normalize(CAMERA_POSITION_WORLD-p),vec3(.67,-.49,-.56)),0.,1.);
 tint=COLOR.rgb*(.93+.07*gust)*mix(vec3(.83,.88,.83),vec3(1.17,1.08,.91),bend);
 tint+=vec3(.115,.074,.023)*back*back*bend;
}
void fragment(){
 NORMAL=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 ALBEDO=tint;
 ROUGHNESS=1.;
}
