from pathlib import Path
s=Path('../../champion.gd').read_text().replace('  lower=minf(lower,gap)','''  if actor.pace>0. and actor.pace<.8:
   print("FOOT ",actor.position," ",side," ankle ",point," relative ",point.y-actor.position.y," weight ",weight," gap ",gap," low ",clearance," pace ",actor.pace)
  lower=minf(lower,gap)''').replace('  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis\n  var local=parent.inverse()*foot[2]','''  if actor.pace>0. and actor.pace<.8:
   print("DELTA ",actor.position," ",side," ",frame.basis*(rig.get_bone_global_pose(bones[side+"Foot"]).origin-foot[1]))
  var parent=rig.get_bone_global_pose(bones[side+"Leg"]).basis
  var local=parent.inverse()*foot[2]''')
Path('source255/champion.gd').write_text(s)
