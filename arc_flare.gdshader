shader_type spatial;
render_mode unshaded, fog_disabled, blend_add, depth_draw_never, cull_disabled;
uniform vec3 tint : source_color;
uniform float strength;

void fragment(){
 vec2 p=UV*2.-1.;
 float r=dot(p,p);
 float glow=exp(-5.*r);
 float rays=.10*exp(-abs(p.y+.15*p.x)*48.)+.06*exp(-abs(p.x-.42*p.y)*33.);
 ALBEDO=mix(tint,vec3(1.),exp(-40.*r));
 ALPHA=strength*(glow*.67+rays)*(1.-smoothstep(.7,1.,r));
}
