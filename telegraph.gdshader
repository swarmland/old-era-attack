shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
uniform vec4 tint : source_color;
uniform float progress=0.;
uniform bool shrine=false;
void fragment(){
 vec2 p=UV*2.-1.;
 float r=length(p);
 float a=atan(p.y,p.x);
 float edge=1.-smoothstep(.012,.025,abs(r-.97));
 float inner=1.-smoothstep(.006,.014,abs(r-.86));
 float fill=1.-smoothstep(progress*.95,progress*.95+.04,r);
 float tick=pow(abs(sin(a*12.)),28.)*smoothstep(.81,.92,r);
 float rune=1.-smoothstep(.012,.029,abs(abs(p.x)+abs(p.y)-.42));
 float stripes=step(.75,fract((p.x+p.y)*7.-TIME*1.8));
 float cut=1.-smoothstep(.98,1.,r);
 ALBEDO=mix(tint.rgb,vec3(1.),edge*.36);
 ALPHA=cut*(shrine ? .12+edge*.8+inner*.52+tick+rune*.8+fill*.23 : .17+edge*.8+stripes*.14+fill*.31+inner*.43);
}
