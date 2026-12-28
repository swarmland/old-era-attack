from pathlib import Path
p=Path('source255/champion.gd')
s=Path('../../champion.gd').read_text().replace(' var contact=point\n for corner',''' var contact=point
 # The forward tread moves around the toe joint during push-off.
 # Transform it into ankle-relative space before testing the slope.
 var toe=bones[side+"ToeBase"]
 var ankle=Transform3D(bind[side+"Foot"],Vector3.ZERO)
 var roll=ankle*rig.get_bone_pose(toe)*rig.get_bone_rest(toe).affine_inverse()*ankle.inverse()
 for corner''').replace('  var sample_point=point+orientation*corner','''  var tread=corner.lerp(roll*corner,smoothstep(.083,.19,corner.z))
  var sample_point=point+orientation*tread''')
p.write_text(s)
