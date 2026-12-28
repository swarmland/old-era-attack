from edit import edit
edit("warrior_visual.gd",("var axes=Node3D.new()", "var axes=Node3D.new()\nvar wake=StandardMaterial3D.new()"),(" for side in [-1,1]: axe(side)",''' for side in [-1,1]: axe(side)
 sweep_trail()

# One static strip for both arcs. The fade follows angular speed without
# emitting particles or rebuilding geometry while the ability is active.
func sweep_trail():
 var mesh=ImmediateMesh.new()
 mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
 for side in [-1,1]:
  for j in 18:
   for uv in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
    var u=(j+uv.x)/18.
    var radius=lerpf(2.53+.44*u,3.25,uv.y)
    var point=Vector3(radius*side,0.,0.).rotated(Vector3.UP,-.12-1.62*u)
    mesh.surface_set_color(Color(1.,.51+.33*uv.y,.13+.32*uv.y,(1.-u)*(1.-u)*(.12+.73*uv.y)))
    mesh.surface_add_vertex(point+Vector3.UP*(1.48+.12*sin(PI*u)*side))
 mesh.surface_end()
 wake.vertex_color_use_as_albedo=true
 wake.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 wake.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 wake.blend_mode=BaseMaterial3D.BLEND_MODE_ADD
 wake.cull_mode=BaseMaterial3D.CULL_DISABLED
 shape(axes,mesh,Vector3.ZERO,wake)'''),('  var spin=TAU*','  wake.albedo_color=Color(1.,.8,.51,extend*(.11+.77*t/W.DANCE))\n  var spin=TAU*'),(' var steel=material(Color("cf8442"))',''' var steel=material(Color("ad7242"))
 steel.metallic=.67
 steel.roughness=.26
 steel.emission_energy_multiplier=.29'''))
