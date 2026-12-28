// Ground inlays follow the mirrored curtain walls in landscape.gd.
uniform vec2 city_offset;
vec3 courtyard(vec2 p,vec3 land,vec3 stone){
 p+=city_offset*sign(p.x);
 vec2 q=vec2(abs(p.x),p.y);
 vec2 room=vec2(12.,9.)-abs(q-vec2(86.,0.));
 float edge=min(room.x,room.y);
 float aa=clamp(length(fwidth(p))*.42,.018,.19);
 if(edge < -15.) return land;
 // Worn paths from the gatehouse to the two flanking tower foundations.
 float tower=length(vec2(q.x-65.,abs(q.y)-9.));
 float lane=max(abs(q.x-65.),abs(q.y)-9.);
 float parade=max(abs(q.y)-1.,abs(q.x-69.)-5.);
 float path=min(min(lane,parade),tower-1.55)+.87*(stone.g-.5);
 float verge=min(path,-edge-1.);
 land=mix(land,stone*vec3(.81,.765,.68),1.-smoothstep(.52,1.73,verge));
 land*=.71+.29*smoothstep(1.25,2.69,tower);
 if(edge < -2.) return land;
 float wall=max(abs(edge),min(3.-abs(p.y),84.-q.x));
 float wear=.54+.74*stone.g;
 vec3 slate=stone*vec3(.52,.61,.72);
 vec3 brass=vec3(.87,.626,.278)*wear;
 vec3 enamel=(p.x<0.?vec3(.06,.24,.38):vec3(.48,.093,.071))*wear;
 vec3 yard=mix(stone*vec3(.93,.94,.96),slate,1.-smoothstep(1.91,2.,edge));
 yard=mix(yard,slate,1.-smoothstep(.08,.08+aa,abs(edge-2.32)));
 vec2 v=abs(q-vec2(81.,0.));
 float r=length(v);
 float band=max(v.y,abs(q.x-81.)-5.6);
 float stripe=1.-smoothstep(.042,.042+aa,min(abs(band-1.2),abs(band-1.42)));
 float tile=abs(abs(fract(q.x)-.5)+v.y-.29);
 stripe=max(stripe,.65*(1.-smoothstep(.034,.034+aa,tile)));
 yard=mix(yard,mix(enamel,brass,stripe),1.-smoothstep(1.53,1.53+aa,band));
 // Fold each octant into one point of the compass.
 vec2 oct=vec2(max(v.x,v.y),min(v.x,v.y));
 vec2 ray=vec2(max(oct.x,dot(oct,vec2(.7071))),min(oct.y,(oct.x-oct.y)*.7071));
 float star=1.-smoothstep(2.32,2.32+3.*aa,ray.x+3.3*ray.y);
 float rings=min(abs(r-2.63)-.092,min(abs(r-2.39)-.032,abs(r-.62)-.069));
 vec3 mosaic=mix(enamel,slate,smoothstep(2.32,2.36,r));
 mosaic=mix(mosaic,brass,max(star*(.7+.3*step(oct.y,oct.x*.414)),1.-smoothstep(0.,aa,rings)));
 yard=mix(yard,mosaic,1.-smoothstep(2.86,2.86+aa,r));
 land=mix(land,yard,smoothstep(.2,.78,edge));
 return land*mix(.48,1.,smoothstep(.61,2.12,wall));
}
