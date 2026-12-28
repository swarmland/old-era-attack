// Linear data shared by the tessellated slopes and reflected rays.
uniform sampler2D relief_map : repeat_disable,filter_linear;
vec4 range_sample(vec2 xz){
 return textureLod(relief_map,xz/vec2(460.8,384.)+.5,0.);
}
vec3 range_normal(vec4 s){
 vec2 h=s.gb*2.-1.;
 return normalize(vec3(h.x,sqrt(max(.001,1.-dot(h,h))),h.y));
}
vec3 alpine(vec3 p,vec4 s,vec3 detail,float grit,vec3 eye){
 vec3 normal=range_normal(s);
 float cliff=smoothstep(.17,.76,normal.y);
 float sun=max(0.,dot(normal,normalize(vec3(-.67,.49,.56))))*s.a;
 float snow=smoothstep(35.,45.,p.y+cliff*17.+grit*6.-sun*3.)*smoothstep(.14,.41,normal.y+.17*grit);
 vec3 rock=mix(vec3(.32,.338,.38),vec3(.55,.464,.36),cliff*.65+grit*.23);
 rock*=detail;
 vec3 moss=vec3(.215,.258,.167)*detail;
 rock=mix(rock,moss,cliff*(1.-smoothstep(3.,16.,p.y+grit*5.)));
 vec3 face=mix(rock,vec3(.93,.964,1.)*(.9+.1*detail),snow);
 face*=vec3(.48,.60,.77)*(.76+.29*normal.y)+vec3(.86,.73,.58)*sun;
 float haze=1.-exp(-length(p-eye)*.0042);
 float inversion=(1.-smoothstep(3.,39.,p.y))*smoothstep(28.,103.,length(p-eye));
 return mix(face,vec3(.718,.795,.89),haze*.79+.23*inversion);
}
