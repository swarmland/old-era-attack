from pathlib import Path
p=Path("architecture.gd")
s=p.read_text().replace('var base=Vector3(x,.072+.129*i,-.38+.083*sin(i+j))','var base=Vector3(x,.072+.129*i,-.87+.067*sin(i+j))').replace('   timber(Vector3(side*2.,y-.12,-2.18),Vector3(side*2.,y-.12,2.18),.106,.109)','''   # A clear loading bay between the two working platforms. Join the
   # end frames above head height instead of crossing the builder's arms.
   var x_edge=side*2.
   if level==0:
    for end in [-1.,1.]:
     var jamb=Vector3(x_edge,0.,end*1.51)
     timber(jamb,jamb+Vector3.UP*2.17,.102,.112)
     timber(jamb+Vector3.UP*(y-.12),Vector3(x_edge,y-.12,end*2.18),.106,.109)
     timber(jamb+Vector3.UP*.77,Vector3(x_edge,1.29,end*2.),.089,.09)
     box("a99385",x_edge,0.,jamb.z,.24,.117,.22)
    timber(Vector3(x_edge,2.09,-2.08),Vector3(x_edge,2.09,2.08),.12,.113)
   else:
    timber(Vector3(x_edge,y-.12,-2.18),Vector3(x_edge,y-.12,2.18),.106,.109)''')
p.write_text(s)
p=Path('test_graphics.gd')
s=p.read_text().replace(' var low=node.material_override.get_shader_parameter("course")',''' var verts=frame.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
 var clear_bay=true
 for i in range(0,verts.size(),3):
  var start=Vector3(-2.5,1.32,.77)
  if Geometry3D.segment_intersects_triangle(start,start+Vector3.RIGHT,verts[i],verts[i+1],verts[i+2])!=null:
   clear_bay=false
   break
 check(clear_bay,"The lower scaffold tie clears the armory work bay")
 var low=node.material_override.get_shader_parameter("course")''')
p.write_text(s)
p=Path("carpentry.gdshader")
s=p.read_text().replace('  p.xz+=outwards*(.04+.26*age)+vec2(.26,.09)*age;', '''  // Carry suspended sawdust out from the wall on a light crosswind.
  p.xz+=outwards*(.09+.42*age)+vec2(.49,.19)*age;
  p+=INV_VIEW_MATRIX[2].xyz*.084;''').replace('age*(.16+.31*seed)','age*(.34+.48*seed)').replace('q*(.119+.42*age)','q*(.17+.59*age)').replace('t*(.45+seed)','t*(.72+1.56*seed)').replace('axis*q.x*.037','axis*q.x*.048').replace('axis.x)*q.y*.009','axis.x)*q.y*.014').replace('opacity*=.63','opacity*=.71')
p.write_text(s)
