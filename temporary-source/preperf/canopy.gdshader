shader_type spatial;
render_mode cull_disabled;
varying float crown;
void vertex(){
 vec3 root=MODEL_MATRIX[3].xyz;
 crown=smoothstep(1.7,5.4,VERTEX.y);
 float wind=TIME*1.35+root.x*.42+root.z*.17;
 VERTEX.x+=crown*(sin(wind)*.099+sin(2.3*wind+VERTEX.z)*.04);
 VERTEX.z+=crown*cos(wind*1.3+VERTEX.x)*.06;
}
void fragment(){
 vec3 c=COLOR.rgb;
 float leaf=step(.26,c.g);
 ALBEDO=mix(c,c*vec3(.79,.87,.82)+vec3(.014,.034,.057),leaf)*(.82+.18*crown);
 ROUGHNESS=1.;
 SPECULAR=.08;
 EMISSION=vec3(.046,.035,.016)*crown*max(0.,1.-dot(NORMAL,VIEW));
}
