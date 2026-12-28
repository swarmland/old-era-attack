from pathlib import Path
p=Path('arc.gd')
s=p.read_text().replace('for p in [a,b,c]:','for p in [a,c,b]:')
s=s.replace('func shell(center,profile,dye,roundness=0):','''func smooth_band(a,b,c,d,color):
 var axis=c-a
 var other=d-b
 var left=axis.cross((d-a).cross(axis)).normalized()
 var right=other.cross((c-b).cross(other)).normalized()
 # Match the radial normal at adjacent faces while keeping the end caps flat.
 surf.set_color(color)
 for v in [a,c,b,a,d,c]:
  surf.set_normal(left if v==a or v==d else right)
  surf.add_vertex(v)

func shell(center,profile,dye,roundness=0):''')
a=s.index(' var axis=c-a')
b=s.index(' # Match',a)
s=s[:a]+''' var left=(a-last_left).cross(d-a).normalized()
 var right=(next_right-b).cross(c-b).normalized()
'''+s[b:]
s=s.replace('func smooth_band(a,b,c,d,color):','func smooth_band(a,b,c,d,last_left,next_right,color):').replace('(a-last_left)','(b-last_left)').replace('(next_right-b)','(next_right-a)')
s=s.replace('   if last:\n    triangle','   if last and roundness>=10:\n    smooth_band(last[i],last[j],ring[j],ring[i],last[i-1],last[(j+1)%last.size()],color)\n   elif last:\n    triangle')
s=s.replace('const RUNE=', 'const SPARK="fff1ca"\nconst RUNE=').replace('PRISM:8}', 'PRISM:8,SPARK:9}')
a=s.index(' shell(Vector3.ZERO,[[.38,')
b=s.index(' trim(0,.111',a)
s=s[:a]+''' shell(Vector3.ZERO,[[.41,.069,.013,.052],[.21,.072,.013,.112],[.13,.055,.012,.112]],panel)
 for side in [-1,1]:
  shell(Vector3(side*.052,0,0),[[.41,.005,.004,.064],[.21,.005,.004,.124],[.14,.004,.003,.124]],BRASS)
  trim(side*.081,.079,.135,.004,.004,.325,EDGE,8)
  for i in 5:
   trim(side*.103,.009,.106-i*.045,.003,.016,.009,RUNE)
 # Raised diamond seal, following the slope of the back plate.
 for ring in [[.0,.045,INK],[.002,.04,BRASS],[.004,.032,DARK],[.006,.023,EDGE],[.008,.018,RUNE]]:
  var r=ring[1]
  var y=.109+ring[0]
  shell(Vector3(0,0,.27),[[r*1.32,.001,.003,y-r*.396],[0,r,.005,y],[-r*1.32,.001,.003,y+r*.396]],ring[2])
'''+s[b:]
s=s.replace(' gauntlet()',''' gauntlet()
 # Small shards of light bloom and collapse in the same surface as the prop.
 for i in 9:
  var dir=Vector2.from_angle(i*TAU/9)
  var tip=.079+.052*sin(i*14.3)
  var point=Vector3(0,.019,end-.05)
  surf.set_uv(Vector2(9,end-.05))
  var v=Vector3(dir.x,dir.y,0)
  var tangent=Vector3(-dir.y,dir.x,0)
  var peak=point+v*tip+Vector3.FORWARD*(.085+.018*i)
  triangle(point-tangent*.021,peak,point+tangent*.021,Color(SPARK))
''')
s=s.replace('const SPARK="fff1ca"','const SPARK="fff1ca"').replace('PRISM:8,SPARK:9','PRISM:8')
p.write_text(s)
p=Path('arc.gdshader')
s=p.read_text().replace(' local=VERTEX;',''' if(UV.x>8.5){
  vec3 center=vec3(0.,.019,UV.y);
  VERTEX=mix(center,VERTEX,smoothstep(.06,.91,flare));
 }
 local=VERTEX;''').replace('POSITION.w,.974','POSITION.w,.92').replace('}else if(kind>=7){','''}else if(kind==9){
  c=mix(rune,vec3(1.),.29+.67*flare);
 }else if(kind>=7){''').replace('(.39+.64*light+.19*n.y)','(.59+.53*light+.12*n.y)').replace('*.34);','*.22);').replace('(.46+.68*light+.24*grain)','(.65+.72*light+.21*grain)').replace('vec3(.23,.14,.08)*(.42*edge+.19*glint)','vec3(.31,.22,.16)*(.51*edge+.27*glint+.18*light)').replace('(.77+.27*n.y)','(.94+.21*n.y)')
p.write_text(s)
