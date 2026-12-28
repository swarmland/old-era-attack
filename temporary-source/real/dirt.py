exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
edit('impacts.gd',('var scars=[]','''var prints=[]
var prints_mesh:MultiMesh
const PRINT_LIMIT=[0,0,28,52]
var scars=[]'''),(' ground_marks=batch(world,wisps,SCARS.back())',''' ground_marks=batch(world,wisps,SCARS.back())
 prints_mesh=batch(world,cards(2,preload("res://footprints.gdshader"),noise),PRINT_LIMIT.back())'''),('func splash(at,tier):','''func footfall(at,yaw,mounted,tier):
 if tier<2: return
 if prints.size()>=PRINT_LIMIT[tier]: prints.pop_front()
 var pose=Transform3D(Basis(Vector3.UP,yaw),at+Vector3.UP*.037)
 emit(prints,pose,Color.WHITE,int(mounted),2.36)

func splash(at,tier):'''),('  scars.clear()','  scars.clear()\n  prints.clear()'),(' animate(scars,',' animate(prints,prints_mesh,PRINT_LIMIT[tier],dt)\n animate(scars,'),('radius*.84,.8,3.6','radius*1.07,.8,4.2'))
edit('world.gd',('     if sim.Vale.submerged(b.p): impacts.splash(n.position,detail)','''     if sim.Vale.submerged(b.p): impacts.splash(n.position,detail)
     elif detail>=2:
      var heel=n.position+cam.basis.x*(.105 if sin(n.phase)>0. else -.105)
      impacts.footfall(heel,cam.rotation.y,false,detail)'''),('    if sim.Vale.submerged(b.p): impacts.splash(n.contact_point(),detail)','''    if sim.Vale.submerged(b.p): impacts.splash(n.contact_point(),detail)
    elif detail>=2:
     var heel=n.contact_point()
     if mounted: heel=n.position+n.basis.z*.58+n.basis.x*(.19 if sin(n.phase)>0. else -.19)
     heel.y=arcana.height(Vector2(heel.x,heel.z))
     impacts.footfall(heel,n.rotation.y,mounted,detail)'''))
edit('lingering.gdshader',('  p.y+=age*(.62+drift);','  p.y+=age*(1.03+drift);'),('float cracks=smoothstep(.64,.8,fine+.12*n);','float cracks=smoothstep(.61,.72,fine+.12*n);'),('smoothstep(.0,.46,age)','smoothstep(.09,.78,age)'),('ALPHA=.83*charred','ALPHA=.93*charred'),('  ALBEDO=kind<1.5?vec3(.26,.21,.17):vec3(.78,.91,1.);\n  ALPHA=fade*.31;','''  ALBEDO=kind>1.5 && kind<2.5?vec3(.78,.91,1.):mix(vec3(.095,.075,.07),vec3(.49,.42,.36),n);
  ALPHA=fade*.59;'''))
edit('test_graphics.gd',('"troop_contact","foundation_skirt"','"troop_contact","foundation_skirt","footprints"'),(' fx.scorch(world,p,3.,fx.Style.STORM)',''' for i in 65: fx.footfall(Vector3.ZERO,0.,true,3)
 fx.render(world,[],.016,false,3)
 check(fx.prints_mesh.visible_instance_count==fx.PRINT_LIMIT[3],"Hoofprints share a bounded draw even in a crowd")
 fx.render(world,[],2.5,false,3)
 check(fx.prints.is_empty(),"Footprints disperse after each stride")
 fx.scorch(world,p,3.,fx.Style.STORM)'''))
