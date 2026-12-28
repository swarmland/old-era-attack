from edit import edit
edit("collapse.gd",("var origin:Transform3D","var origin:Transform3D\nvar size:Vector3\nvar facing:Basis"),
 (" origin=model.transform"," origin=model.transform\n size=origin.basis.get_scale()\n facing=origin.basis.orthonormalized()"),
 (" var height=lerpf(pivot.y,.205,fall)-.18*fold+.03*contact"," var height=lerpf(pivot.y,.205*size.y,fall)+size.y*(.03*contact-.18*fold)"),
 ("height=lerpf(pivot.y,.18,loose)","height=lerpf(pivot.y,.18*size.y,loose)"),
 (" var basis=origin.basis.slerp(Basis.from_euler(Vector3(lean,twist,roll)),smoothstep(0.,.26,t))"," # Spherical interpolation accepts rotations only. Guardians carry their height in this basis.\n var basis=facing.slerp(Basis.from_euler(Vector3(lean,twist,roll)),smoothstep(0.,.26,t)).scaled_local(size)"),
 ("pivot.x+.09*side*fall,height,pivot.z-.16*fold","pivot.x+.09*size.x*side*fall,height,pivot.z-.16*size.z*fold"))
edit("gait.gd",("  collapse=null\n  champion_rig.transform=Transform3D.IDENTITY","  champion_rig.transform=Transform3D(Basis.from_scale(collapse.size),Vector3.ZERO)\n  collapse=null"))
edit("test_champion.gd",("   actor.queue_free()","""   if key in ["treant2","golem2","shooter0","warrior0"]:
    var size=model.scale
    var stable=true
    for frame in 32:
     actor.fall(3,frame/30.)
     stable=stable and model.transform.is_finite() and model.scale.is_equal_approx(size)
    check(stable,key+" retains authored proportions throughout a fall")
    actor.pose(unit,Vector3.ZERO,.016,null)
    check(model.scale.is_equal_approx(size),key+" recovers at the original scale")
   actor.queue_free()"""))
