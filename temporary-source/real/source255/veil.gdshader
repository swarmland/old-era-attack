shader_type spatial;
render_mode unshaded, fog_disabled, depth_draw_never;
uniform sampler2D visibility_map : repeat_disable, filter_linear;
void fragment(){
 // Soften only the displayed mask. The simulation still owns line of sight.
 vec2 d=1.45/vec2(textureSize(visibility_map,0));
 float shade=texture(visibility_map,UV).a*4.;
 shade+=texture(visibility_map,UV+d).a+texture(visibility_map,UV-d).a;
 shade+=texture(visibility_map,UV+vec2(d.x,-d.y)).a+texture(visibility_map,UV+vec2(-d.x,d.y)).a;
 float haze=smoothstep(13.,89.,length(VERTEX))*(1.-PROJECTION_MATRIX[3][3]);
 // The distant ground fades toward the same airlight as the skyline.
 // Preserve the full visibility mask and overhead colour at every zoom.
 float distance_m=length(VERTEX);
 vec3 mist=mix(vec3(.69,.74,.8),vec3(.66,.715,.746),smoothstep(80.,144.,distance_m));
 ALBEDO=mix(vec3(.105,.155,.225),mist,haze);
 ALPHA=shade*.104;
}
