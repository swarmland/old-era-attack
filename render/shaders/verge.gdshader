shader_type spatial;
render_mode cull_disabled, diffuse_burley;

varying vec3 tint;
void vertex(){
 vec3 root=MODEL_MATRIX[3].xyz;
 vec2 q=root.xz+VERTEX.xz;
 float gust=sin(dot(q,vec2(.62,.41))-TIME*1.93)+.42*sin(dot(q,vec2(1.54,-.61))-TIME*2.47);
 float bend=max(0.,VERTEX.y);
 VERTEX.xz+=vec2(.143,.087)*gust*bend*bend;
 float fade=1.-smoothstep(57.,73.,distance(root,CAMERA_POSITION_WORLD));
 VERTEX.y=VERTEX.y*fade-.019;
 tint=COLOR.rgb*(.91+.14*sin(root.z*.37+root.x*.87))*(.54+.46*smoothstep(.0,.28,bend));
}
void fragment(){
 vec3 up=mat3(VIEW_MATRIX)*vec3(0.,1.,0.);
 NORMAL=normalize(NORMAL*sign(dot(NORMAL,up)+.0001)+up*.67);
 float sun=max(0.,dot(-VIEW,mat3(VIEW_MATRIX)*vec3(-.67,.49,.56)));
 ALBEDO=tint;
 EMISSION=tint*(.11+.49*sun*sun);
 ROUGHNESS=.86;
}
