shader_type spatial;
render_mode cull_disabled, diffuse_burley;
varying float height;
void vertex(){
 height=VERTEX.y;
}
void fragment(){
 vec3 base=COLOR.rgb;
 float rim=pow(1.-clamp(dot(NORMAL,VIEW),0.,1.),3.);
 float metal=smoothstep(.37,.66,base.r)*smoothstep(.28,.59,base.g)*(1.-smoothstep(.25,.61,base.b));
 float lamp=step(.99,base.r)*step(.88,base.g)*step(.46,base.b)*step(base.b,.56);
 ALBEDO=base*mix(.8,1.,smoothstep(0.,.84,height));
 ROUGHNESS=mix(.85,.38,metal);
 SPECULAR=.28+metal*.22;
 EMISSION=vec3(.91,.81,.6)*rim*(.056+.085*metal)+lamp*vec3(.3,.16,.045);
}
