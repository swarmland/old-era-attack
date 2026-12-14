shader_type spatial;
render_mode cull_disabled,unshaded;
varying vec3 tint;
void vertex(){
 float seed=INSTANCE_CUSTOM.x;
 float age=fract(TIME*(.092+.043*seed)+INSTANCE_CUSTOM.y);
 float phase=seed*113.+TIME*2.;
 float spin=phase*1.6;
 VERTEX.xy=mat2(vec2(cos(spin),sin(spin)),vec2(-sin(spin),cos(spin)))*VERTEX.xy;
 VERTEX.yz=mat2(vec2(cos(phase),sin(phase)),vec2(-sin(phase),cos(phase)))*VERTEX.yz;
 VERTEX*=smoothstep(.0,.11,age)*(1.-smoothstep(.81,1.,age));
 VERTEX+=vec3(age*4.+.54*sin(phase),4.7*(1.-age)+.14*sin(phase),.74*cos(phase*.65));
 tint=mix(vec3(.59,.27,.08),vec3(.87,.61,.24),seed);
}
void fragment(){ALBEDO=tint;}
