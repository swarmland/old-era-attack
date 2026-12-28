p='world.gd'
s=open(p).read().replace('  if tree:\n   var tex=', '''  var flags=0
  if k=="dragon" and abs(part)==7:
   # Upload the sculpted rest pose once. Keep the flight coordinates
   # in VERTEX for skin mapping and share the buffers with the brood.
   var folded=PackedVector3Array()
   var resting_normals=PackedVector3Array()
   for tri in faces:
    for corner in [1,3,2]:
     var point=data[4][int(tri[corner])-int(data[3])]
     folded.append(Vector3(point[0],point[1],point[2]))
    var index=folded.size()-3
    var edge=folded[index+2]-folded[index]
    var normal=edge.cross(folded[index+1]-folded[index]).normalized()
    for j in 3: resting_normals.append(normal)
   smooth_edges(faces,resting_normals,.61)
   arrays[Mesh.ARRAY_CUSTOM0]=folded.to_byte_array().to_float32_array()
   arrays[Mesh.ARRAY_CUSTOM1]=resting_normals.to_byte_array().to_float32_array()
   flags=(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)|(Mesh.ARRAY_CUSTOM_RGB_FLOAT<<Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
  if tree:
   var tex=''').replace('mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)\n   mesh.surface_set_material','mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},flags)\n   mesh.surface_set_material').replace('kit.hoard2,pos(sim.Dragon.DEN)','kit.hoard2,pos(sim.Dragon.DEN+Vector2(0,-4.6))')
open(p,'w').write(s)
p='wyrm.gdshader'
s=open(p).read()
i=s.index('  // One wrist')
j=s.index('  // Let front',i)
s=s[:i]+s[j:]
i=s.index('\n }\n}',s.index('  // Let front'))
s=s[:i]+'''
  // Retain span through the middle of the stroke as the wrists lift.
  VERTEX=mix(VERTEX,CUSTOM0.xyz,settled);
  VERTEX.y+=settled*(1.-settled)*weight*2.64;
  NORMAL=mix(NORMAL,CUSTOM1.xyz,settled);''' +s[i:]
open(p,'w').write(s)
