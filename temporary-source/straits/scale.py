from pathlib import Path
import re,ast
def read(f):return Path('.tmp/straits/orig',f).read_text()
def write(f,s):Path(f).write_text(s)
d=[(0,0),(-120,84),(120,-84),(-144,-12),(24,-144),(-162,-156)]
def coords(xs,i):return [v+d[i][j%2] for j,v in enumerate(xs)]
def rewrite(s,name,fn):
 a=s.index('const '+name+'=[')
 a=s.index('[',a)
 b=s.index('\n]',a)+2
 rows=ast.literal_eval(s[a:b])
 return s[:a]+'[\n'+',\n'.join(' '+str(fn(x,i)).replace(' ','') for i,x in enumerate(rows))+'\n]'+s[b:]
s=read('archipelago.gd').replace('Vector2(396,237)','Vector2(570,414)').replace('Vector2(804,486)','LIMIT*2.+Vector2(12,12)').replace('Vector2(-207,156)','Vector2(-327,240)\nconst TOWN=OFFSET+Vector2(-86,0)')
s=rewrite(s,'COASTS',coords)
s=rewrite(s,'SPANS',lambda x,i:x[:2]+coords(x[2:4],x[0])+coords(x[4:],x[1]))
write('archipelago.gd',s)
write('causeways.gd',rewrite(read('causeways.gd'),'TRACKS',lambda x,i:coords(x,([1]*2+[2]*2+[3]*4+[4]*2+[5]*3+[0]*20)[i])))
write('vale.gd',rewrite(read('vale.gd'),'CLUSTERS',lambda x,i:[x[0],coords(x[1],x[0])]))
s=read('landscape.gd').replace('  ground_material.set_shader_parameter("trails",paths)','  ground_material.set_shader_parameter("trails",paths)\n  ground_material.set_shader_parameter("city_offset",Vale.Isles.OFFSET)')
s=s.replace('Vector3(1500,1,1200)','Vector3(Vale.EXTENT.x+720.,1,Vale.EXTENT.y+720.)').replace('Vector3(length,.64,9.)','Vector3(length,.64,Vale.Isles.HALF_DECK*2.)')
s=s.replace('Vector2(293.,-156.)','-Vale.Isles.TOWN').replace('absf(p.y+156.)','absf(p.y+Vale.Isles.TOWN.y)')
s=re.sub(r'Vector2\(absf?\(p.x\)-293\.?,p.z\+(?:signf?\(p.x\)\*156\.|156\.\*signf\(p.x\))\)',r'(Vector2(p.x,p.z)+Vale.Isles.TOWN*signf(p.x))',s)
s=s.replace('func material(path):','''# Sample the actual land polygons so widening the sea leaves forest
# and ground cover density unchanged on even the outermost islands.
func land_point():
 var p=Vector2.ZERO
 for attempt in 16:
  p=Vector2(rangef(-Vale.LIMIT.x,Vale.LIMIT.x),rangef(-Vale.LIMIT.y,Vale.LIMIT.y))
  if Vale.Isles.region(p)>=0: break
 return p

func material(path):''').replace('for i in 156:', 'for i in 119:').replace('Vector2(rangef(-360,360),rangef(-210,210))','land_point()')
s=re.sub(r'Vector3\(rangef\(-370\.,370\.\),([.0-9]+),rangef\(-213\.,213\.\)\)',r'world.pos(land_point(),\1)',s).replace('range(46000)','range(39500)').replace('range(45000)','range(38000)').replace('in 46000:', 'in 39500:').replace('in 45000:', 'in 38000:')
write('landscape.gd',s)
for f in ['low_ground.gdshader','meadow.gdshader']:
 write(f,read(f).replace('vec2(293.,-156.)','(vec2(86.,0.)-city_offset)'))
write('citadel.gdshaderinc',read('citadel.gdshaderinc').replace('vec3 courtyard','uniform vec2 city_offset;\nvec3 courtyard').replace('p-=vec2(207.,-156.)','p+=city_offset'))
write('water.gdshader',read('water.gdshader').replace('vec2(804.,486.)','vec2(textureSize(land,0))'))
s=read('tactical_map.gd').replace('Vector2(-295,-43)','Vector2(-439,-55)').replace('Vector2(38,-203)','Vector2(62,-347)').replace('Vector2(-249,-119)','Vector2(-411,-275)').replace('panel.position+Vector2(15,42)','panel.position+Vector2((panel.size.x-EXTENT.x*scale)*.5,42)')
s=s.replace('+"   ↔   "+Vale.Isles.NAMES[span[1]]','+"   ↔   "+Vale.Isles.NAMES[span[1]]+"   ·   %d m"%roundi(start.distance_to(end)/scale)')
write('tactical_map.gd',s)
write('replication.gd',read('replication.gd').replace('const VERSION=11','# Map geometry is local. Reject peers using the old coastlines.\nconst VERSION=12'))
s=read('render_review.gd')
s=re.sub(r'Vector2\((-[23]\d\d)(\.?),(1\d\d)(\.?)\)',lambda m:f'Vector2({int(m[1])-120}{m[2]},{int(m[3])+84}{m[4]})',s).replace('-237.+4*j,145.-6*j','-357.+4*j,229.-6*j')
write('render_review.gd',s)
write('test_graphics.gd',read('test_graphics.gd').replace('Vector3(396,0,237)','world.pos(m.Vale.LIMIT)'))
write('test_map.gd',read('test_map.gd').replace('-337,-168','-499,-324').replace('-300,-150','-462,-306'))
s=read('test_archipelago.gd').replace('-300,-150','-462,-306').replace('Vector2(91,-171) if t==0 else Vector2(-282,-32)','Vector2(115,-315) if t==0 else Vector2(-426,-44)').replace('for midpoint in [Vector2(291,-82),Vector2(-237,157),Vector2(91,-105),Vector2(-186,28)]:','''for span in A.SPANS:
  if span[1]!=A.MAIN: continue
  var midpoint=Vector2(span[2],span[3]).lerp(Vector2(span[4],span[5]),.5)''')
write('test_archipelago.gd',s)
