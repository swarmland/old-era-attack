from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("arsenal",("const PRICE=[0,0,0,0,0,","const PRICE=[0,60,0,30,0,"),(' a.owned=31',' a.owned=0\n a.smoke_at=0.'),('  if PRICE[i]>0:', '  if PRICE[i]==0: a.owned|=1<<i\n  else:'),(' if a.cd[slot]>0: return false',' if cooldown(a,i,sim.clock)>0: return false'),(' a.cd[slot]=[6.,9.,14.][slot]',' if i==6: a.smoke_at=sim.clock+14.\n else: a.cd[slot]=[6.,9.][slot]'),('static func toss(sim', '''static func cooldown(a,i,clock):
 return maxf(0.,a.smoke_at-clock) if i==6 else a.cd[i-2]

static func toss(sim'''),(' var height=1.62+a.lift-.53*a.duck-1.03*a.get("crawl",0.)',' var height=eye(a)'),('static func landing(sim', '''static func eye(a):
 return 1.62+a.lift-.53*a.duck-1.03*a.get("crawl",0.)

static func landing(sim'''),(' var length=delta.length()',' var length=delta.length()\n var axis=delta.normalized()'),('dot(delta/length)','dot(axis)'),('a.p+delta/length*along','a.p+axis*along'))
change("shooter",(' a.previous=1',' a.previous=4 if a.weapon==0 else 0'),(' return 1.62+a.lift-.53*a.duck-1.03*a.crawl',' return Gear.eye(a)'),('   if Gear.stock(a,i)>0:', '   if Gear.owned(a,i) and Gear.stock(a,i)>0:'),('  for i in [0,2,1]:','  for i in [4,0,2,1]:'),('   if Gear.stock(a,i)<=CAPACITY[i]: Gear.purchase','   if Gear.owned(a,i) and Gear.stock(a,i)<=CAPACITY[i]: Gear.purchase'))
change("shooter_hud",('elif bomb and a.cd[A.BOMBS.find(index)]>0: state="%.1fs"%a.cd[A.BOMBS.find(index)]','elif bomb and A.cooldown(a,index,sim.clock)>0: state="%.1fs"%A.cooldown(a,index,sim.clock)'),(' h.label(35,y+71',' h.label(35,y+71'))
change('supply_art',('''   node.material_override.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
   node.material_override.cull_mode=BaseMaterial3D.CULL_DISABLED''','''   node.mesh=QuadMesh.new()
   var fog=ShaderMaterial.new()
   fog.shader=preload("res://veil_smoke.gdshader")
   fog.set_shader_parameter("phase",float(index)*3.7)
   node.material_override=fog'''),('    cloud.scale=Vector3(1.,.84,1.)*s.r*(1.12 if i else 1.65)*(.3+.7*fade)','    cloud.scale=Vector3.ONE*s.r*(1.65 if i else 2.15)*(.4+.6*fade)'),('    cloud.material_override.albedo_color=Color(.48,.56,.61,fade*.82)','    cloud.material_override.set_shader_parameter("opacity",fade)'))
change("dragon",('  var reach=RADIUS if r.fight','  if sim.Gear.concealed(b,b.p.distance_to(g.p)) or sim.Gear.obscured(sim.strikes,g.p,b.p): continue\n  var reach=RADIUS if r.fight'))
change('test_shooter',(' m.command(1,Cmd.EQUIP+1,a.p)',' m.command(1,Cmd.BUY_GUN+1,a.p)\n m.command(1,Cmd.EQUIP+1,a.p)'))
change('test_comms',(' rival.issue(rival.Cmd.EQUIP+1,Vector2.ZERO)',' rival.issue(rival.Cmd.BUY_GUN+1,Vector2.ZERO)\n rival.issue(rival.Cmd.EQUIP+1,Vector2.ZERO)'),(' hero.p=Vector2(-46,0)',''' rival.issue(rival.Cmd.PRONE,Vector2.ZERO)
 for i in 90:
  await process_frame
  if rival.sim.u[1].crawl>.9: break
 check(helper.prone and rival.sim.u[1].crawl>.9,"Dedicated host confirms prone pose")
 rival.issue(rival.Cmd.PRONE,Vector2.ZERO)
 hero.p=Vector2(-46,0)'''))
