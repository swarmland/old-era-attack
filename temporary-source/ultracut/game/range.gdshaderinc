// Linear relief and octahedral slope data shared by the visible ridge,
// its lower-detail mesh and the off-screen reflection rays.
uniform sampler2D relief_map : repeat_disable,filter_linear;
vec2 range_uv(vec2 xz){
 return (xz+vec2(22.,68.))/vec2(44.,22.);
}
vec4 range_sample(vec2 xz){
 return textureLod(relief_map,range_uv(xz),0.);
}
vec3 range_normal(vec4 s){
 vec2 h=s.gb*2.-1.;
 return normalize(vec3(h.x,max(.001,1.-abs(h.x)-abs(h.y)),h.y));
}
vec3 alpine_face(vec3 p,vec3 normal,float visibility,vec3 detail,float grit,vec3 eye,float drift,float exposure){
 float shelf=smoothstep(.13,.73,normal.y);
 float sun=max(0.,dot(normal,normalize(vec3(-.67,.49,.56))))*visibility;
 // Interrupted talus, exposed dark rock and wind-deposited snow.
 float elevation=p.y+1.7*shelf+3.1*(grit-.5)-1.45*sun;
 float cold=smoothstep(7.,17.,elevation);
 float ledge=normal.y+.24*(grit-.5)+.08*(detail.g-.8);
 float snow=max(drift,cold*smoothstep(.57-.46*cold,.79-.39*cold,ledge));
 vec3 rock=mix(vec3(.254,.268,.295),vec3(.51,.443,.367),shelf*.65+grit*.29)*detail;
 float moss=shelf*(1.-smoothstep(1.,6.,p.y+grit*2.));
 rock=mix(rock,vec3(.24,.275,.16)*detail,moss*.79);
 vec3 ice=mix(vec3(.58,.68,.825),vec3(.965,.98,1.),smoothstep(.04,.75,sun+.25*normal.y));
 vec3 face=mix(rock,ice*(.885+.105*detail),snow);
 vec3 sky=vec3(.425,.54,.72)*(.76+.37*normal.y);
 vec3 bounce=vec3(.105,.083,.057)*(1.-shelf);
 face*=(sky+bounce)*exposure+vec3(.86,.732,.575)*sun;
 float dist=length(p-eye);
 float haze=1.-exp(-dist*.004);
 float inversion=(1.-smoothstep(2.,24.,p.y))*smoothstep(18.,96.,dist);
 return mix(face,vec3(.626,.72,.84),haze*.61+.11*inversion);
}
vec3 alpine(vec3 p,vec4 s,vec3 detail,float grit,vec3 eye){
 return alpine_face(p,range_normal(s),s.a,detail,grit,eye,0.,1.);
}
