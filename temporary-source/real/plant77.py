from pathlib import Path
s=Path('before77.gd').read_text()
s=s.replace('var rise=0.','''var rise=0.
# Six low points around each visible hoof in the horse mesh rest frame.
# The rear shoes are offset laterally and all four toes project forward.
const SOLES=[
 [Vector3(.073,-.096,.019),Vector3(.038,-.094,.112),Vector3(-.038,-.095,.109),
  Vector3(-.077,-.093,.009),Vector3(-.048,-.091,-.037),Vector3(.053,-.092,-.032)],
 [Vector3(.096,-.119,.045),Vector3(.098,-.111,.062),Vector3(-.020,-.116,.123),
  Vector3(-.057,-.115,.042),Vector3(-.026,-.113,-.018),Vector3(.061,-.115,-.027)],
 [Vector3(.068,-.097,.033),Vector3(.022,-.089,.114),Vector3(-.048,-.095,.096),
  Vector3(-.076,-.090,.051),Vector3(-.054,-.087,-.042),Vector3(.051,-.092,-.034)],
 [Vector3(.050,-.120,.071),Vector3(.004,-.115,.133),Vector3(-.051,-.121,.124),
  Vector3(-.094,-.120,.061),Vector3(-.057,-.112,-.037),Vector3(.016,-.110,-.028)]
]
var sole_frames=[]
''')
s=s.replace(' rear_pivot.y=0.',''' for foot in hooves:
  sole_frames.append((local*rig.get_bone_global_rest(foot)).basis.inverse())
 rear_pivot.y=0.''')
a=s.index('   var lift=clampf')
b=s.index('   # Align',a)
move=s[a:b]
s=s[:a]+s[b:]
a=s.index('    var p=Vector2(point.x')
b=s.index('    var turn=',a)
s=s[:a]+'''    var shoe=hooves.find(foot)
    var frame=rig.global_basis*rig.get_bone_global_pose(foot).basis*sole_frames[shoe]
    var contact=PackedVector3Array()
    for corner in SOLES[shoe]:
     var sample_point=point+frame*corner
     sample_point.y=terrain.support(Vector2(sample_point.x,sample_point.z))
     contact.append(sample_point)
    var normal=Vector3.ZERO
    for j in 6:
     normal+=(contact[(j+1)%6]-contact[0]).cross(contact[j]-contact[0])
    if normal.y<0.: normal=-normal
    if normal.length_squared()<.0000001: normal=Vector3.UP
''' +s[b:]
s=s.replace('    var frame=rig.global_basis*rig.get_bone_global_pose(rig.get_bone_parent(foot)).basis','''    # Lift the leg to the highest support under the tilted shoe. Keep
    # swing clearance and bound the change as the toe crosses an edge.
    var required=-INF
    for j in 6:
     var projected=point+flex*(frame*SOLES[shoe][j])
     required=maxf(required,contact[j].y-projected.y)
    gap+=clampf(required-gap,0.,.048*actor.scale.y)*load_weight
    frame=rig.global_basis*rig.get_bone_global_pose(rig.get_bone_parent(foot)).basis''')
s=s.replace('    rig.set_bone_pose_rotation(foot,orientation.normalized())','    rig.set_bone_pose_rotation(foot,orientation.normalized())\n'+move.rstrip())
Path('../../steed.gd').write_text(s)
