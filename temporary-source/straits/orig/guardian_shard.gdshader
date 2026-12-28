shader_type spatial;
render_mode unshaded;
uniform vec3 hue : source_color;
varying vec3 local;
void vertex(){
 local=VERTEX;
}
void fragment(){
 vec3 face=normalize(cross(dFdx(VERTEX),dFdy(VERTEX)));
 face*=sign(dot(face,VIEW));
 vec3 ray=mat3(INV_VIEW_MATRIX)*reflect(-VIEW,face);
 float light=smoothstep(-.71,.92,ray.y);
 float glint=pow(max(0.,dot(ray,normalize(vec3(-.67,.485,.56)))),9.);
 float rim=pow(1.-clamp(dot(VIEW,face),0.,1.),3.);
 float core=1.-smoothstep(.002,.029,abs(local.y+.04*sin(TIME*2.)));
 ALBEDO=hue*(.48+.65*light+.52*core)+vec3(.78,.92,1.)*(.29*rim+.49*glint);
}
