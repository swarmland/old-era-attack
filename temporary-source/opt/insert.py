from pathlib import Path
s=Path('.tmp/opt/original.gd').read_text()
a=s.index('# Consecutive bodies')
b=s.index('var max_radius',a)
s=s[:a]+'''# A moving point reads just one bucket. Pad each body by the largest
# ordinary walker. Larger movers use the exact full scan below.
const CELL=5.
const WALKER=.95
var contacts={}
var enemy_indices:Array[Array]=[[],[],[]]
var sectors={}
const SECTOR=32.

func register_contact(i:int,p:Vector2,r:float,move=false):
 var reach=Vector2.ONE*(r+WALKER+.001)
 var low=Vector2i(((p-reach)/CELL).floor())
 var high=Vector2i(((p+reach)/CELL).floor())
 for y in range(low.y,high.y+1):
  for x in range(low.x,high.x+1):
   var key=Vector2i(x,y)
   var bucket=contacts.get(key)
   if bucket==null:
    contacts[key]=[i]
   elif move: bucket.insert(bucket.bsearch(i),i)
   else: bucket.append(i)

func relocate(i:int,p:Vector2):
 var old=positions[i]
 var reach=Vector2.ONE*(radii[i]+WALKER+.001)
 var low=Vector2i(((old-reach)/CELL).floor())
 var high=Vector2i(((old+reach)/CELL).floor())
 if low!=Vector2i(((p-reach)/CELL).floor()) or high!=Vector2i(((p+reach)/CELL).floor()):
  for y in range(low.y,high.y+1):
   for x in range(low.x,high.x+1):
    contacts[Vector2i(x,y)].erase(i)
  register_contact(i,p,radii[i],true)
 var prev=Vector2i((old/SECTOR).floor())
 var next=Vector2i((p/SECTOR).floor())
 if prev!=next and bodies[i].k not in SITES:
  sectors[prev].erase(i)
  if not sectors.has(next): sectors[next]=[]
  sectors[next].append(i)
 positions[i]=p

'''+s[b:]
s=s.replace(' if index%RUN_SIZE==0: runs.append(Rect2(b.p,Vector2.ZERO))\n else: runs[-1]=runs[-1].expand(b.p)',' register_contact(index,b.p,b.r)').replace(' if b.k in SITES: return\n for team in 3:', ''' if b.k in SITES: return
 var key=Vector2i((b.p/SECTOR).floor())
 if not sectors.has(key): sectors[key]=[]
 sectors[key].append(index)
 for team in 3:''')
s=s.replace(' for i:int in enemy_indices[team]:\n  if origin.distance_squared_to(positions[i])<=limit: result.append(bodies[i])',''' if reach>SECTOR or enemy_indices[team].size()<60:
  for i:int in enemy_indices[team]:
   if origin.distance_squared_to(positions[i])<=limit: result.append(bodies[i])
  return result
 var low=Vector2i(((origin-Vector2.ONE*reach)/SECTOR).floor())
 var high=Vector2i(((origin+Vector2.ONE*reach)/SECTOR).floor())
 var hits=[]
 for y in range(low.y,high.y+1):
  for x in range(low.x,high.x+1):
   var bucket=sectors.get(Vector2i(x,y))
   if not bucket: continue
   for i:int in bucket:
    if origin.distance_squared_to(positions[i])<=limit and bodies[i].t!=team: hits.append(i)
 hits.sort()
 for i in hits: result.append(bodies[i])''').replace(' runs.clear()',' contacts.clear()\n sectors.clear()')
a=s.index(' if indexing:\n  var pad=own_radius')
b=s.index(' else:\n  for b in u.values():',a)
s=s[:a]+''' if indexing and own_radius<=WALKER:
  var cell=Vector2i((q/CELL).floor())
  var nearby=contacts.get(cell)
  var j=0
  while nearby and j<nearby.size():
   var i:int=nearby[j]
   j+=1
   var radius:float=own_radius+radii[i]
   if q.distance_squared_to(positions[i])>=radius*radius: continue
   q=resolve_contact(a,bodies[i],q,dir,step,radius)
   var next=Vector2i((q/CELL).floor())
   if cell!=next:
    # A push can enter a new bucket. Resume strictly after this body.
    cell=next
    nearby=contacts.get(cell)
    if nearby: j=nearby.bsearch(i,false)
'''+s[b:]
s=s.replace('    positions[i]=a.p\n    runs[i/RUN_SIZE]=runs[i/RUN_SIZE].expand(a.p)','    relocate(i,a.p)')
Path('match.gd').write_text(s)
