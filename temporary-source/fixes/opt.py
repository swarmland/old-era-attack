from pathlib import Path
p=Path('match.gd')
s=p.read_text().replace('var body_index={}', '''var body_index={}
# Consecutive bodies usually belong to the same camp. Skip distant runs
# without reordering contact resolution or losing a push into the next run.
const RUN_SIZE=10
var runs:Array[Rect2]=[]''').replace(' positions.append(b.p)',''' if index%RUN_SIZE==0: runs.append(Rect2(b.p,Vector2.ZERO))
 else: runs[-1]=runs[-1].expand(b.p)
 positions.append(b.p)''').replace(' positions.clear()',' runs.clear()\n positions.clear()').replace('''  for i in positions.size():
   var radius:float=own_radius+radii[i]
   if q.distance_squared_to(positions[i])<radius*radius:
    q=resolve_contact(a,bodies[i],q,dir,step,radius)''','''  var pad=own_radius+max_radius+.001
  for run in runs.size():
   if not runs[run].grow(pad).has_point(q): continue
   var start=run*RUN_SIZE
   for i in range(start,mini(start+RUN_SIZE,positions.size())):
    var radius:float=own_radius+radii[i]
    if q.distance_squared_to(positions[i])<radius*radius:
     q=resolve_contact(a,bodies[i],q,dir,step,radius)''').replace('  if body_index.has(a.id): positions[body_index[a.id]]=a.p','''  if body_index.has(a.id):
   var i:int=body_index[a.id]
   if positions[i]!=a.p:
    positions[i]=a.p
    runs[i/RUN_SIZE]=runs[i/RUN_SIZE].expand(a.p)''')
p.write_text(s)
