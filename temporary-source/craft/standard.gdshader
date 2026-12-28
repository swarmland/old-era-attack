shader_type spatial;
render_mode cull_disabled;
uniform vec3 dye : source_color;
varying float fold;
void vertex(){
 float t=max(UV.y,0.);
 float phase=TIME*2.+dot(VERTEX.xz,vec2(.63,.37))-t*4.;
 fold=sin(UV.x*15.+t*sin(phase));
 VERTEX+=NORMAL*(.052*fold*min(1.,t*5.)+.13*t*(1.+sin(phase)));
 VERTEX.y+=t*t*.07*cos(phase*1.4);
}
void fragment(){
 vec2 q=abs(UV-vec2(.5,.4));
 float rim=min(.5-q.x,1.7*(1.-UV.y));
 float jewel=q.x+1.69*q.y;
 float hem=min(abs(rim-.055),abs(jewel-.301));
 float trim=1.-smoothstep(.017,.017+max(.005,fwidth(hem)),hem);
 trim=max(trim,1.-smoothstep(.106,.135,jewel));
 if(UV.y<0.){trim=1.;}
 ALBEDO=mix(dye,vec3(.97,.68,.26),trim)*(.83+.17*fold);
 ROUGHNESS=.86-.49*trim;
}
