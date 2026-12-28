from pathlib import Path
p=Path("landscape.gd");s=p.read_text()
i=s.index(' var apex=p+tilt+Vector3.UP*height');j=s.index('# Scree at',i)
s=s[:i]+''' # Bevel large fragments with an uneven shoulder. Keep the smallest
 # stones inexpensive, preserving the RNG stream used by the riverbanks.
 var apex=p+tilt+Vector3.UP*height*(.84+.11*tint)
 var ledges=PackedVector3Array()
 if width>.43 and not slab:
  for i in 12:
   var d=rim[i]-p
   var edge=.73+.21*sin(angle*1.8+i*1.047)
   var belt=p+tilt*.36+d*edge+Vector3.UP*height*(.37+.1*cos(i*.53+angle))
   ledges.append(belt.lerp(top[i],.14))
 for i in 12:
  var j=(i+1)%12
  var lo=ledges if not ledges.is_empty() else rim
  for vertex in [apex,top[i],top[j],top[i],lo[i],lo[j],top[i],lo[j],top[j]]:
   surf.add_vertex(vertex)
  if not ledges.is_empty():
   for vertex in [lo[i],rim[i],rim[j],lo[i],rim[j],lo[j]]: surf.add_vertex(vertex)

'''+s[j:]
s=s.replace(' surf.set_material(material("riverstone"))\n surf.set_smooth_group(-1)\n # Fractured',''' var basalt=material("riverstone")
 basalt.set_shader_parameter("basalt",true)
 surf.set_material(basalt)
 surf.set_smooth_group(-1)
 # Fractured''')
s=s.replace('  var height=r*(1.1+spur*2.7)*rangef(.65,1.29)','  var height=r*(1.1+spur*2.7)*rangef(.65,1.29)*(.81+.26*sin(x*.68))')
s=s.replace('  if spur>.21 and i%4==0:', '  if spur>.14 and i%3==0:')
s=s.replace('   var root=base+Vector3(0.,height*.55,0.)','   var root=base+Vector3(0.,-.14,r*.72)')
s=s.replace('Vector3.ONE*rangef(.32,.91),x)', 'Vector3.ONE*rangef(.38,.86),x)')
s=s.replace('  stone(surf,p,size,size*rangef(.57,1.4),size*rangef(.25,1.5),angle)','''  # Exposed rubble lies along the strata instead of standing on end.
  stone(surf,p,size,size*rangef(.57,1.4),size*rangef(.24,.82),angle)''')
p.write_text(s)
p=Path("daylight.gdshader");s=p.read_text().replace('if(end<4. || sight.y>.64) return color;','if(end<4. || sight.y>.8) return color;').replace('float density=mist*.0022*(end-4.);','float density=mist*.0022*(end-4.)*(1.-smoothstep(.41,.8,sight.y));');p.write_text(s)
p=Path('riverstone.gdshader')
s=p.read_text().replace('uniform bool tidal=false;','uniform bool tidal=false;\nuniform bool basalt=false;')
s=s.replace(' vec2 uv=(p.xz+vec2(.41,.68)*p.y)*.55;',''' vec3 face=normalize(mat3(INV_VIEW_MATRIX)*NORMAL);
 vec2 uv=(p.xz+vec2(.41,.68)*p.y)*.55;
 // Project scree onto the dominant plane to prevent streaks on cliffs.
 if(basalt && abs(face.y)<.65){
  uv=vec2(abs(face.x)>abs(face.z)?p.z:p.x,-p.y)*.39;
  uv.y+=uv.x*.24;
 }''')
s=s.replace(' if(tidal) rock*=', ''' if(basalt){
  float bed=texture(noise_map,vec2(p.x*.016,p.y*.18+p.x*.058+p.z*.063)).r;
  vec3 basalt_color=mix(vec3(.177,.198,.242),vec3(.353,.306,.278),COLOR.r*.63+patches*.37);
  rock=basalt_color*(.44+1.22*strata)*(.69+.61*bed);
  rock=mix(rock,rock*vec3(.72,.85,.51),moss*max(0.,face.y));
 }
 if(tidal) rock*=''')
p.write_text(s)
