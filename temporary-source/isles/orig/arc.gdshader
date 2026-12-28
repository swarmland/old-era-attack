shader_type spatial;
render_mode unshaded, cull_disabled, fog_disabled;
uniform vec3 rune : source_color;
uniform float pulse;
varying vec3 local;
void vertex(){ local=VERTEX; }
void fragment(){
 vec3 n=normalize(NORMAL);
 float light=.5+.5*dot(n,normalize(vec3(-.56,.8,.22)));
 vec3 sky=reflect(-VIEW,n);
 float edge=pow(1.-abs(dot(n,VIEW)),3.);
 float shine=pow(max(0.,dot(sky,normalize(vec3(-.87,.33,.16)))),9.);
 float grain=fract(sin(dot(floor(local*780.),vec3(15.71,78.12,31.45)))*43758.54);
 float polish=smoothstep(.32,.77,COLOR.r);
 vec3 c=COLOR.rgb*(.46+.57*light)+vec3(.34,.51,.68)*(.065+.24*edge);
 c+=vec3(1.,.84,.61)*shine*(.13+.34*polish);
 c*=.91+.13*grain+.04*sin(local.z*330.+grain);
 if(COLOR.a<.5) c=rune*(.81+.32*light+pulse*.9);
 if(COLOR.r>.92 && COLOR.g<.55) c+=vec3(.36,.089,.005)*(1.+sin(local.y*92.+TIME*2.));
 ALBEDO=c;
}
