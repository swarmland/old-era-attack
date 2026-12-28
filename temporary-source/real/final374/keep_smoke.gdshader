shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never,shadows_disabled;
uniform sampler2D noise_map : repeat_enable, filter_linear_mipmap;
uniform float rise;
void fragment(){
 float y=1.-UV.y;
 float x=UV.x-.51-.14*y*y;
 vec2 q=vec2(x,y*.65-.16*TIME);
 float billows=texture(noise_map,q*1.6).r;
 float wisps=texture(noise_map,q*4.3+vec2(.11*TIME,0.)).r;
 float density=.67*billows+.33*wisps;
 float plume=1.-smoothstep(.0,.26+y*.16,abs(x+.13*(billows-.5)));
 float opacity=smoothstep(.16,.71,plume*density)*(1.-smoothstep(.44,.97,y));
 float heat=1.-smoothstep(.05,.46,y+.4*(.52-density)+abs(x)*.34);
 vec3 smoke=mix(vec3(.11,.092,.085),vec3(.42,.39,.35),wisps);
 ALBEDO=mix(smoke,vec3(1.25,.17+.39*heat,.036),heat*heat);
 ALPHA=opacity*smoothstep(.0,.12,y)*rise;
}
