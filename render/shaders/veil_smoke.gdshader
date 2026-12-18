shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform float opacity;
uniform float phase;
float hash_cell(vec2 coord) {
 vec3 a = fract(coord.xyx * vec3(.1031,.1030,.0973));
 a += dot(a, a.yzx + 33.33);
 return fract((a.x + a.y)*a.z);
}
float grain(vec2 p) {
 vec2 f = fract(p);
 vec2 q = floor(p);
 f = f*f*(3.0-2.0*f);
 float a=mix(hash_cell(q),hash_cell(q+vec2(1.,0.)),f.x);
 float b=mix(hash_cell(q+vec2(0.,1.)),hash_cell(q+1.),f.x);
 return mix(a,b,f.y);
}
void vertex() {
 vec3 center = (VIEW_MATRIX*MODEL_MATRIX[3]).xyz;
 POSITION = PROJECTION_MATRIX*vec4(center+VERTEX*length(MODEL_MATRIX[0].xyz),1.0);
}
void fragment() {
 vec2 uv = mat2(vec2(.8,.6),vec2(-.6,.8))*UV*5.0 + vec2(phase, TIME*.31);
 float n = .54*grain(uv) + .31*grain(uv*2.31-TIME*.36) + .15*grain(uv*5.37);
 float density=1.0-smoothstep(.16,.49,length(UV-.5)+.24*(n-.5));
 ALBEDO=mix(vec3(.05,.075,.096),vec3(.49,.56,.60),n+.18*(.5-UV.y));
 ALPHA=opacity*density*(.68+.28*n);
}
