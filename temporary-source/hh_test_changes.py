from pathlib import Path
p=Path("test_champion.gd")
s=p.read_text().replace('func run():','''func shading(target,key):
 for i in target.mesh.get_surface_count():
  var colors=target.mesh.surface_get_arrays(i)[Mesh.ARRAY_COLOR]
  var dark=false
  var bright=false
  if colors:
   for color in colors:
    if color.r<.8: dark=true
    if color.r>.93: bright=true
    if dark and bright: break
  check(dark and bright,key+" has baked visibility on surface "+str(i))

func run():''').replace('   var unit={k=key.left(-1)', '''   shading(model.mesh,key)
   if model.steed: shading(model.steed.body,"horse")
   if model.style in model.HOUSEHOLD:
    check(model.mesh.mesh.get_surface_count()==2 and model.equipment.size()==2,key+" fitted armor and shield")
    var helmet=model.mesh.get_surface_override_material(1)
    check(helmet.get_shader_parameter("ember")==key.ends_with("1"),key+" headpiece carries the same faction")
   if key=="warrior0": check(model.mesh.material_override==actors[0].body.material_override,"Same team shares the finish")
   var unit={k=key.left(-1)''')
p.write_text(s)
p=Path("test_graphics.gd")
s=p.read_text().replace('  var fx=world.impacts', '''  for t in 2:
   var watch=m.crowns[t].fort.watch
   var guard=world.models[watch[0]].champion_rig
   var expected="soldier" if level==0 else guard.HOUSEHOLD[m.crowns[t].race]
   check(guard.style==expected and world.models[watch[1]].body.mesh==guard.mesh.mesh,"Shared royal guard mesh for team %d tier %d"%[t,level])
  var fx=world.impacts''',1)
p.write_text(s)
p=Path('render_cast.gd')
s=p.read_text().replace(' var path="res://.tmp/cast/', ' if "potato" in args: world.quality(0)\n var path="res://.tmp/cast/').replace('    unit.assemble(world,keys[i],0)','''    var key=keys[i]
    if group=="household" and world.requested==0: key="soldier"+key.right(1)
    unit.assemble(world,key,0)''')
p.write_text(s)
