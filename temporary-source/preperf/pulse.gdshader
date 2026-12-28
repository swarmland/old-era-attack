shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform float age=0.;
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 float a=atan(p.y,p.x);
 float z=age*age;
 float wave=1.-smoothstep(.0,.07,abs(r-(1.-pow(1.-age,3.))*.93));
 float border=1.-smoothstep(.0,.014,abs(r-.96));
 float spokes=pow(abs(cos(a*12.+age*1.8)),16.);
 float detail=spokes*(1.-smoothstep(.0,.135,abs(r-.8)));
 ALBEDO=mix(tint.rgb,vec3(1.),wave*.57);
 ALPHA=clamp((wave*.89+border*.79+detail*.94+.55*(1.-r))*(1.-z),0.,1.);
}
