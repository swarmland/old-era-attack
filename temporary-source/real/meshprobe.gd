extends SceneTree
func _initialize():
 var m=TriangleMesh.new()
 m.create_from_faces(PackedVector3Array([Vector3.ZERO,Vector3.RIGHT,Vector3.BACK]))
 print(m.intersect_segment(Vector3(.1,1.,.1),Vector3(.1,-1.,.1)))
 print(m.intersect_segment(Vector3(.1,-1.,.1),Vector3(.1,1.,.1)))
 print(m.intersect_segment(Vector3(.9,1.,.9),Vector3(.9,-1.,.9)))
 quit()
