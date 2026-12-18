shader_type spatial;
render_mode cull_disabled, unshaded;
uniform sampler2D pine : repeat_disable,filter_linear_mipmap;
varying float light;
void vertex(){
 light=.8+.19*sin(MODEL_MATRIX[3].z*7.12);
}
void fragment(){
 vec2 leaf=texture(pine,UV).rg;
 if(leaf.r<.47) discard;
 float lit=leaf.g/leaf.r;
 ALBEDO=mix(vec3(.084,.127,.12),vec3(.368,.409,.283),lit*light)*(.65+.37*UV.y);
}
