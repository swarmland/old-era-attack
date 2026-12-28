shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float elapsed;
varying float age;
varying float seed;
void vertex(){
 seed=INSTANCE_CUSTOM.r;
 age=clamp((elapsed-INSTANCE_CUSTOM.g)/1.91,0.,1.);
 vec3 center=MODEL_MATRIX[3].xyz;
 center.y+=age*(.74+.82*seed);
 vec3 view=(VIEW_MATRIX*vec4(center,1.)).xyz;
 view.xy+=VERTEX.xy*(.54+sqrt(age)*2.9)*(.75+.53*seed);
 POSITION=PROJECTION_MATRIX*vec4(view,1.);
}
void fragment(){
 vec2 q=UV-.5;
 vec2 p=q*.55+vec2(seed,seed*.619+age*.15);
 float density=texture(noise_map,p).r*.74+texture(noise_map,p*3.4).r*.26;
 float volume=1.-smoothstep(.04,.43,length(q)+.36*(density-.5));
 ALBEDO=mix(vec3(.235,.194,.17),vec3(.76,.668,.549),density);
 ALPHA=volume*smoothstep(.0,.21,age)*(1.-smoothstep(.32,1.,age))*.42;
}
