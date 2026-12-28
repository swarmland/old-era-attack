from edit import edit
edit("gait.gd",("var work=0.","var work=0.\nvar building=false"),('  var building=unit.get','  building=unit.get'))
edit("regalia.gd",(' if role in ["wizard","archon","geomancer","stormbinder","tidecaller"]:',''' if role=="villager":
  # A carpenter's mallet. One shared surface, drawn only while building.
  lathe(Vector3.ZERO,[Vector2(-.16,.001),Vector2(-.15,.029),Vector2(.31,.026)],leather)
  for end in [-1,1]:
   var mid=Vector3.UP*.29
   for i in 10:
    var a=Vector3.UP.rotated(Vector3.BACK,TAU*i/10.)*.086
    var b=a.rotated(Vector3.BACK,TAU/10.)
    var far=mid+Vector3.BACK*.13*end
    band(mid+a,mid+b,far+b,far+a,Vector2(7.,0.))
    for p in [far,far+a,far+b]: vertex(p,Vector2(7.,0.))
    var band_start=mid+Vector3.BACK*.081*end
    var band_end=mid+Vector3.BACK*.099*end
    band(band_start+a*1.04,band_start+b*1.04,band_end+b*1.04,band_end+a*1.04,iron)
 elif role in ["wizard","archon","geomancer","stormbinder","tidecaller"]:'''))
edit("champion.gd",('  if role in UNARMED: continue','  if role in ["treant","golem"]: continue'),('''    blend_joint(side+"Arm",Vector3(-.46-.69*wind+.24*drive,-s*.11,-s*.28),actor.work)
    blend_joint(side+"ForeArm",Vector3(-.34-.81*wind,s*.14,-s*.25),actor.work)
    blend_joint(side+"Arm",Vector3(-.54+.11*s*swing,s*.08,-s*.24),actor.burden)
    blend_joint(side+"ForeArm",Vector3(-1.57,s*.12,-s*.14),actor.burden)''','''    var effort=actor.work
    if actor.building and side=="Left": effort*=.32
    blend_joint(side+"Arm",Vector3(-.62-.81*wind+.17*drive,-s*.11,-s*.28),effort)
    blend_joint(side+"ForeArm",Vector3(-.34-.81*wind,s*.14,-s*.25),effort)
    if actor.burden>0.:
     var shoulder=rig.get_bone_global_pose(bones[side+"Arm"]).origin
     var palm=rig.get_bone_global_pose(bones[side+"Hand"]).origin
     var strap=shoulder+Vector3(-s*.112,-.29+.054*s*swing,.15)
     reach(side,palm.lerp(strap,actor.burden))'''),(' for prop in equipment: prop.visible=seat<.42',''' for prop in equipment: prop.visible=seat<.42
 if role=="villager":
  equipment[0].visible=actor.building and actor.work>.22
  if not equipment[0].visible: return'''),('  if role=="king": angle=Vector3(.63','  if role=="villager": angle=Vector3(.71-1.08*wind+1.12*drive,-.08,.12)\n  if role=="king": angle=Vector3(.63'))
edit("test_motion.gd",(' check(strokes>=2,"Construction repeats while the builder is on site")',' check(strokes>=2 and worker.champion_rig.equipment[0].visible,"Builder works with a mallet while on site")'),(' check(worker.work==0. and worker.burden==1.,',' check(worker.work==0. and worker.burden==1. and not worker.champion_rig.equipment[0].visible,'))
edit(".tmp/movement/study.gd",('     state.job=7','     if t<2.5: state.directive={verb=preload("res://rts.gd").BUILD}\n     else: state.erase("directive")'),('Vector3(-2.,.29,4.6)','Vector3(-2.,.29,5.96)'))
