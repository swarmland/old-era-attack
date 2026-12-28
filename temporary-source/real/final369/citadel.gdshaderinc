// Ground inlays follow the mirrored curtain walls in landscape.gd.
uniform vec2 city_offset;
vec3 courtyard(vec2 p,vec3 land,vec3 stone,out float paving,out vec3 inlay){
 inlay=vec3(0.);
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
 float wear=.49+.63*stone.g;
 vec3 slate=stone*vec3(.52,.61,.72);
 vec3 brass=vec3(.79,.585,.287)*wear;
 vec3 enamel=(p.x<0.?vec3(.085,.213,.294):vec3(.38,.119,.084))*wear;
 vec3 yard=mix(stone*vec3(.93,.94,.96),slate,1.-smoothstep(1.91,2.,edge));
 yard=mix(yard,slate,1.-smoothstep(.08,.08+aa,abs(edge-2.32)));
 vec2 v=abs(q-vec2(81.,0.));
 float r=length(v);
 float band=max(v.y,abs(q.x-81.)-5.6);
 // Stagger the approach in half-bond rows of the same glazed stone.
 float fine=1.-smoothstep(.018,.042,aa);
 if(band<1.8 && r>2.79){
  vec2 bond=(q-vec2(81.,0.))*vec2(4.,6.);
  bond.x+=.5*mod(floor(bond.y),2.);
  vec2 cell=fract(bond)-.5;
  float seed=fract(52.982*fract(dot(floor(bond),vec2(.06711,.00584))));
  float stripe=1.-smoothstep(.044,.044+aa,min(abs(band-1.2),abs(band-1.42)));
  float diamond=abs(abs(fract(q.x)-.5)+v.y-.29);
  stripe=max(stripe,.65*(1.-smoothstep(.034,.034+aa,diamond)));
  float rim=smoothstep(.34,.5,max(abs(cell.x),abs(cell.y)))*fine;
  float cover=(1.-smoothstep(1.53,1.53+aa,band))*smoothstep(.08,.32,stone.g+.19*seed);
  vec3 course=mix(enamel,brass,stripe)*(1.+.39*(seed-.5)*fine-.38*rim);
  yard=mix(yard,course,cover);
  vec2 bevel=abs(cell.x)>abs(cell.y)?vec2(sign(cell.x)*sign(p.x),0.):vec2(0.,sign(cell.y));
  inlay=vec3(bevel*rim*.34,cover);
 }
 // Set the compass in concentric rows. Integer divisions close the
 // last joint at the polar seam. Fade subpixel bevels in command view.
 if(r<3.1){
  vec2 radial=(q-vec2(81.,0.))/max(.001,r);
  float row=floor(r*6.);
  float count=6.*row+3.;
  float phi=atan(radial.y,radial.x+.00001)/6.2831853;
  float sector=fract(phi+.5*mod(row,2.)/count)*count;
  vec2 cell=fract(vec2(r*6.,sector))-.5;
  float seed=fract(52.982*fract(dot(vec2(row,floor(sector)),vec2(.06711,.00584))));
  // Sample the pattern once per tessera, leaving the old setts visible
  // through chips instead of projecting an intact emblem onto their gaps.
  vec2 tangent=vec2(-radial.y,radial.x);
  vec2 center=abs((q-vec2(81.,0.))-fine*(cell.x*radial+cell.y*tangent)/6.);
  vec2 oct=vec2(max(center.x,center.y),min(center.x,center.y));
  vec2 ray=vec2(max(oct.x,dot(oct,vec2(.7071))),min(oct.y,(oct.x-oct.y)*.7071));
  float star=1.-smoothstep(2.32,2.32+3.*aa,ray.x+3.3*ray.y);
  float ring=r-cell.x*fine/6.;
  float rings=min(abs(ring-2.59)-.091,min(abs(ring-2.26)-.055,abs(ring-.59)-.072));
  vec3 mosaic=mix(enamel,slate,smoothstep(2.32,2.36,ring));
  mosaic=mix(mosaic,brass,max(star*(.68+.32*step(oct.y,oct.x*.414)),1.-smoothstep(0.,aa,rings)));
  float grout=max(abs(cell.x),abs(cell.y));
  float rim=smoothstep(.32,.49,grout)*fine*smoothstep(.04,.17,r);
  float intact=smoothstep(.11,.31,stone.g+.16*seed);
  float chip=smoothstep(.83,.97,seed)*smoothstep(.26,.47,cell.x+.56*cell.y);
  intact*=1.-fine*chip;
  float cover=(1.-smoothstep(2.81,2.84+aa,r))*intact;
  mosaic*=1.+.46*(seed-.5)*fine-.38*rim;
  yard=mix(yard,mosaic,cover);
  vec2 bevel=abs(cell.x)>abs(cell.y)?radial*sign(cell.x):tangent*sign(cell.y);
  inlay=mix(inlay,vec3(bevel*vec2(sign(p.x),1.)*rim*.34,1.),cover);
 }
 // Uneven wear along the wall and gate interrupts the paving grid.
 vec2 wash=vec2(sin(p.x*.86+p.y*.39),sin(p.y*1.32-p.x*.21));
 float damp=smoothstep(.12,.89,.5+.19*(wash.x+wash.y)-.63*fleck);
 float moss=smoothstep(.39,.72,damp-.1*edge-1.3*fleck);
 yard=mix(yard,yard*vec3(.48,.62,.44),moss*.67);
 yard*=1.-.24*damp*(1.-smoothstep(.3,5.1,wall));
 land=mix(land,yard,smoothstep(.2,.78,edge));
 // Short contact shade under each pier, with clear passage at the gate.
 float along=abs(mod(q.x+1.,6.)-3.);
 float pier=1.-smoothstep(.07,.33,abs(abs(along-1.71)-.61));
 float shade=1.-smoothstep(.93,1.63,wall-.19*pier);
 return land*(1.-.49*shade)*mix(.51,1.,smoothstep(.74,2.42,wall));
}
