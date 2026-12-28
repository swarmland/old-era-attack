from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("champion",('const PREFIX=', 'const HOUSEHOLD=["lionguard","dawnwatch","sunforge"]\nconst PREFIX='),('in CASTERS+UNARMED+', 'in CASTERS+UNARMED+HOUSEHOLD+'),(' var scene=load_actor(world,style)',''' if role in HOUSEHOLD: role="soldier"
 var scene=load_actor(world,style)'''),('  if role=="warrior"', '  if role=="warrior"') if False else ('  elif role=="soldier": size*=.8','''  elif style in HOUSEHOLD:
   size*=1.08 if style=="sunforge" else .98
   if i==1:
    grip+=Vector3(.08,0,.1)
    angle.y=.25
  elif role=="soldier": size*=.8'''),(' var source=target.get_active_material(0)',''' var surfaces=target.mesh.get_surface_count()
 for i in surfaces:
  var source=target.mesh.surface_get_material(i)
  var key=source.get_instance_id()*2+team
  if not world.champion_materials.has(key):
   world.champion_materials[key]=finish(world,team,source)
  var material=world.champion_materials[key]
  if surfaces==1: target.material_override=material
  else: target.set_surface_override_material(i,material)

func finish(world,team,source):'''),(' target.material_override=material\n' if False else ' target.material_override=material\n'+'ZZ','') if False else ('  material.set_shader_parameter(slot,valley.get_shader_parameter(slot))\n target.material_override=material','  material.set_shader_parameter(slot,valley.get_shader_parameter(slot))\n return material'))
change('world',('var champion_scenes={}', 'var champion_scenes={}\nvar champion_materials={}'),('  if models.has(b.id) and models[b.id].get_meta("variant")!=variant:', '''  var household=b.has("royal") and requested>0
  var visual_variant=variant+6 if household else variant
  if models.has(b.id) and models[b.id].get_meta("variant")!=visual_variant:'''),('    node.assemble(self,model_key,b.id)','''    var costume=Gait.Champion.HOUSEHOLD[variant/2]+str(b.t) if household else model_key
    node.assemble(self,costume,b.id)'''),('node.set_meta("variant",variant)','node.set_meta("variant",visual_variant)'))
change('gait',('  champion_rig=null\n torso=', '''  champion_rig=null
  if key.left(-1) in Champion.HOUSEHOLD: key="soldier"+key.right(1)
 torso='''))
change('render_cast',(' "guardians":["warden2"', ' "household":["lionguard0","dawnwatch1","sunforge0"],\n "guardians":["warden2"'),('or group=="guardians":','or group in ["guardians","household"]:'),('   if group=="guardians": unit.scale', '   if group=="household": unit.scale=[Vector3.ONE,Vector3(.95,1.1,.95),Vector3(1.09,.87,1.09)][i]\n   if group=="guardians": unit.scale'))
