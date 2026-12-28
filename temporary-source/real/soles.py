from pathlib import Path
s=Path('../../test_motion.gd').read_text()
a=s.index(' var on_rock=0',s.index('func check_summit_feet'))
s=s[:a]+''' var body=mount.body
 var arrays=body.mesh.surface_get_arrays(0)
 var points=arrays[Mesh.ARRAY_VERTEX]
 var bones=arrays[Mesh.ARRAY_BONES]
 var weights=arrays[Mesh.ARRAY_WEIGHTS]
 var stride=int(bones.size()/points.size())
 var skin=body.skin
 var samples=[[],[],[],[]]
 var offsets=[]
 print("MESH ",points.size()," bind ",skin.get_bind_count()," stride ",stride," rig ",rig.global_transform," mesh ",body.global_transform)
 for i in 4:
  var anchor=rig.global_transform*rig.get_bone_global_pose(mount.hooves[i]).origin
  var low=INF
  var tip=Vector3.ZERO
  for j in points.size():
   if points[j].y>2.: continue
   var bind=bones[j*stride]
   var bone=rig.find_bone(skin.get_bind_name(bind))
   if bone<0: bone=skin.get_bind_bone(bind)
   if bone!=mount.hooves[i]: continue
   var v=rig.global_transform*rig.get_bone_global_pose(bone)*skin.get_bind_pose(bind)*points[j]
   if v.y<low:
    low=v.y
    tip=v
   samples[i].append(j)
  print("SOLE ",i," anchor ",anchor," tip ",tip," low ",low," count ",samples[i].size())
  offsets.append(low)
 print("FRAGMENTS ",terrain.support_mesh," vertices ",world.arcana.fragments.surface_get_array_len(0))
 var probes=[]
''' +s[a:]
a=s.index(' check(on_rock>60')
s=s[:a]+'''    var gap=INF
    for j in samples[i]:
     var v=Vector3.ZERO
     for influence in stride:
      var index=j*stride+influence
      if weights[index]<.0001: continue
      var bind=bones[index]
      var bone=rig.find_bone(skin.get_bind_name(bind))
      if bone<0: bone=skin.get_bind_bone(bind)
      v+=(rig.global_transform*rig.get_bone_global_pose(bone)*skin.get_bind_pose(bind)*points[j])*weights[index]
     gap=minf(gap,v.y-terrain.support(Vector2(v.x,v.z)))
    probes.append(gap)
 probes.sort()
 print("SOLES min p05 p50 p95 max ",[probes[0],probes[48],probes[480],probes[912],probes[-1]]," over ",probes.filter(func(x):return x>.05).size()," under ",probes.filter(func(x):return x<-.05).size()," anchors ",worst)
''' +s[a:]
Path("soles77.gd").write_text(s)
