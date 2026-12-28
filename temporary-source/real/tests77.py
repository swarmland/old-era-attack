from pathlib import Path
p=Path('test_motion.gd')
s=p.read_text()
i=s.index('func check_summit_feet(')
s=s[:i]+'''# Measure the actual skinned surface instead of assuming that the foot
# pivot marks the bottom of the shoe. Cache the weighted bind positions
# once for the placement sweep, independently of the solver's samples.
func shoe_vertices(mount):
 var mesh=mount.body.mesh.surface_get_arrays(0)
 var points=mesh[Mesh.ARRAY_VERTEX]
 var bones=mesh[Mesh.ARRAY_BONES]
 var weights=mesh[Mesh.ARRAY_WEIGHTS]
 var stride=int(bones.size()/points.size())
 var skin=mount.body.skin
 var joints=PackedInt32Array()
 for bind in skin.get_bind_count():
  var bone=mount.rig.find_bone(skin.get_bind_name(bind))
  joints.append(bone if bone>=0 else skin.get_bind_bone(bind))
 var shoes=[[],[],[],[]]
 for i in points.size():
  var slot=mount.hooves.find(joints[bones[i*stride]])
  if slot<0: continue
  var influences=[]
  for j in stride:
   var index=i*stride+j
   if weights[index]<.0001: continue
   var bind=bones[index]
   influences.append([joints[bind],skin.get_bind_pose(bind)*points[i],weights[index]])
  shoes[slot].append(influences)
 return shoes

func sole_gap(rig,vertices,terrain):
 var result=INF
 for vertex in vertices:
  var point=Vector3.ZERO
  for influence in vertex:
   point+=(rig.global_transform*rig.get_bone_global_pose(influence[0])*influence[1])*influence[2]
  result=minf(result,point.y-terrain.support(Vector2(point.x,point.z)))
 return result

'''+s[i:]
s=s.replace(' var on_rock=0',''' var shoes=shoe_vertices(mount)
 var gaps=[]
 var on_rock=0''').replace(' check(on_rock>60','''    gaps.append(sole_gap(rig,shoes[i],terrain))
 gaps.sort()
 var buried=gaps.filter(func(gap): return gap<-.05).size()
 print("Hoof sole range ",gaps.front()," to ",gaps.back(),", buried beyond 5 cm ",buried," / ",gaps.size())
 check(gaps.size()==960 and gaps.back()<.05,"No stationary shoe floats over 5 cm above the summit")
 check(buried<48 and gaps[480]>-.02,"At least 95 percent of soles avoid deep penetration and the median sinks under 2 cm")
 check(on_rock>60''')
p.write_text(s)
