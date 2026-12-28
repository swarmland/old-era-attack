// Ground inlays follow the mirrored curtain walls in landscape.gd.
uniform vec2 city_offset;
vec3 courtyard(vec2 p,vec3 land,vec3 stone,out float paving){
 paving=0.;
 p+=city_offset*sign(p.x);
 vec2 q=vec2(abs(p.x),p.y);
 vec2 room=vec2(12.,9.)-abs(q-vec2(86.,0.));
 float edge=min(room.x,room.y);
 float aa=clamp(length(fwidth(p))*.42,.018,.19);
 if(edge < -15.) return land;
 // Worn paths from the gatehouse to the two flanking tower foundations.
 vec2 base=vec2(q.x-65.,abs(q.y)-9.);
 float tower=length(base);
 float lane=max(abs(base.x),base.y);
 float parade=max(abs(q.y)-1.,abs(q.x-69.)-5.);
 float path=min(min(lane,parade),tower-1.55);
 float verge=min(path,-edge-1.);
 // Broken margins and grass joints give way to paired wheel tracks on the apron.
 float fleck=stone.g-.46;
 float damage=smoothstep(.45,1.85,verge)*fleck;
 paving=1.-smoothstep(.66,1.76,verge+damage*2.6);
 float rut=min(max(abs(abs(base.x)-.68),base.y+1.),max(abs(abs(q.y)-.92),abs(q.x-69.)-4.));
 float worn=1.-smoothstep(.025,.24+aa,abs(rut+fleck*.25));
 vec3 cobble=stone*vec3(.88,.827,.73)*(1.-.21*worn);
 float seam=abs(verge-.93+damage*.26);
 cobble*=1.-.26*(1.-smoothstep(.034,.11+aa,seam));
 cobble=mix(cobble,stone*vec3(.47,.56,.42),smoothstep(.67,1.57,verge+fleck)*.53);
 // Radial footing courses, with slate joints under each watchtower.
 if(tower<2.3){
  float arc=atan(base.y,base.x)*3.8197186;
  float joint=abs(fract(arc+.5)-.5)*.46;
  float border=abs(tower-1.81);
  float grout=min(joint,abs(border-.245));
  float bevel=smoothstep(.008,.046+aa,grout);
  vec3 footing=stone*vec3(.97,.92,.84)*(.54+.56*bevel);
  cobble=mix(cobble,footing,1.-smoothstep(.24,.29+aa,border));
 }
 land=mix(land,cobble,paving);
 land*=.52+.48*smoothstep(1.19,2.36,tower);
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
 // Uneven wear along the wall and gate interrupts the paving grid.
 vec2 wash=vec2(sin(p.x*.86+p.y*.39),sin(p.y*1.32-p.x*.21));
 float damp=smoothstep(.12,.89,.5+.19*(wash.x+wash.y)-.63*fleck);
 float moss=smoothstep(.39,.72,damp-.1*edge-1.3*fleck);
 yard=mix(yard,yard*vec3(.48,.62,.44),moss*.67);
 yard*=1.-.24*damp*(1.-smoothstep(.3,5.1,wall));
 land=mix(land,yard,smoothstep(.2,.78,edge));
 return land*mix(.48,1.,smoothstep(.61,2.12,wall));
}
