shader_type spatial;
render_mode unshaded, depth_draw_never, cull_back;
uniform vec4 tint : source_color;
varying float height;
void vertex() {
 height = VERTEX.y;
}
void fragment() {
 float edge = pow(1.0 - abs(dot(normalize(NORMAL), VIEW)), 2.0);
 float band = smoothstep(.92, 1., fract(height * 1.65 - TIME * .67));
 ALBEDO = mix(tint.rgb, vec3(1.), edge * .39 + band * .21);
 ALPHA = .22 + .44 * edge + .29 * band;
}
