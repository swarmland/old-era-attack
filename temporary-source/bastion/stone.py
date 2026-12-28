from pathlib import Path
p=Path('citadel.gdshaderinc')
s=p.read_text().replace('vec3 courtyard(vec2 p,vec3 land,vec3 stone){','vec3 courtyard(vec2 p,vec3 land,vec3 stone,out float paving){\n paving=0.;')
i=s.index(' float tower=')
j=s.index(' float wall=',i)
s=s[:i]+''' vec2 base=vec2(q.x-65.,abs(q.y)-9.);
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
'''+s[j:]
p.write_text(s)
for name in ['meadow','low_ground']:
 p=Path(name+'.gdshader')
 s=p.read_text().replace(' land=courtyard(p,land,stone);',' float yard_cover;\n land=courtyard(p,land,stone,yard_cover);')
 s=s.replace(' slope=mix(slope,dirt_n*.33,basin);',' slope=mix(slope,rock_n*vec2(-.67,.67),yard_cover);\n slope=mix(slope,dirt_n*.33,basin);')
 p.write_text(s)
p=Path('world.gd')
s=p.read_text().replace(' if k=="wall": return 0.',' if k=="wall": return 0.\n if k=="tower" and key in ["fff0c6","46526a"]: return .4')
s=s.replace('  if k=="tower" and minf(points[int(tri[1])].y,minf(points[int(tri[2])].y,points[int(tri[3])].y))>=3.299: continue','''  if k=="tower":
   var lip=preload("res://garrison.gd").DECK-.101
   if points[int(tri[1])].y>=lip and points[int(tri[2])].y>=lip and points[int(tri[3])].y>=lip: continue''')
p.write_text(s)
p=Path('parapet.gd')
s=p.read_text().replace(' deck(detailed)',' deck(detailed)',1).replace(' var segments=4 if detailed else 2',''' # Battered stone plinth with a narrower drip course at the foot of the shaft.
 sweep(0.,TAU,24 if detailed else 12,[Vector2(1.12,-DECK),Vector2(1.342,-DECK),Vector2(1.342,.13-DECK),
  Vector2(1.29,.17-DECK),Vector2(1.282,.296-DECK),Vector2(1.226,.35-DECK),Vector2(1.12,.35-DECK)],STONE.darkened(.21))
 var segments=4 if detailed else 2''')
p.write_text(s)
