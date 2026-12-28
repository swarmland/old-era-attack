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
 // Snow catches on shelves and recedes from exposed, sunlit faces.
 float ledge=normal.y+.19*grit+.09*(detail.g-.65);
 float snow=smoothstep(42.,61.,p.y+cliff*16.+grit*7.-sun*5.)*smoothstep(.29,.62,ledge);
 vec3 rock=mix(vec3(.32,.338,.38),vec3(.55,.464,.36),cliff*.65+grit*.23);
 rock*=detail;
 vec3 moss=vec3(.215,.258,.167)*detail;
 rock=mix(rock,moss,cliff*(1.-smoothstep(3.,16.,p.y+grit*5.)));
 vec3 ice=mix(vec3(.46,.59,.75),vec3(.86,.885,.935),smoothstep(.08,.82,sun+.2*normal.y));
 vec3 face=mix(rock,ice*(.81+.13*detail),snow);
 face*=vec3(.48,.60,.77)*(.76+.29*normal.y)+vec3(.69,.61,.505)*sun;
 float haze=1.-exp(-length(p-eye)*.0042);
 float inversion=(1.-smoothstep(3.,39.,p.y))*smoothstep(28.,103.,length(p-eye));
 return mix(face,vec3(.626,.72,.84),haze*.79+.23*inversion);
}
