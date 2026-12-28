from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("arcana_art",('var flares={}\n',''),(' var half=', ' var midpoint='),('ray*half','ray*midpoint'),('bottom=half','bottom=midpoint'),('high=half','high=midpoint'))
change('world',
('var forest_art=', 'var arcana=preload("res://arcana_art.gd").new()\nvar forest_art='),
(' return Vector3(p.x,h,p.y)',' return Vector3(p.x,h+arcana.height(p),p.y)'),
(' draw_fields(sim,me)\n var menu', ' arcana.terrain(self,sim,units,sight_team)\n arcana.magic(self,sim,sight_team)\n draw_fields(sim,me)\n var menu'),
('     if sim.Wizard.Forest.elf(caster) and spell.action<=3:', '''     if spell.has("charge"):
      radius=sim.Arcana.drain_radius(spell)
      field(index,preview.aim,sim.Arcana.ORB_RADIUS,Color.AQUAMARINE,.4,true)
      index+=1
     elif sim.Arcana.human(caster) and spell.slot==3 and spell.action==3: radius=sim.Arcana.RANGE
     elif sim.Wizard.Forest.elf(caster) and spell.action<=3:'''),
('     field(index,spell.q,radius,sim.Wizard.SHIFT_COLOR[spell.slot],sim.Wizard.progress(spell,sim.clock),true)','''     var tint=Color("ff625a") if spell.has("charge") else sim.Wizard.SHIFT_COLOR[spell.slot]
     field(index,spell.q,radius,tint,sim.Wizard.progress(spell,sim.clock),true)'''),
('   elif preview.get("raising",false):','''   elif preview.get("arcana",false):
    var reach=sim.Arcana.RANGE if preview.raising else (sim.Arcana.ORB_RADIUS if sim.Arcana.orb_ready(sim.u[me],sim.clock) else 2.5)
    field(index,preview.q,reach,Color("e7bf79") if preview.raising else Color("89caff"),.5,true)
    index+=1
   elif preview.get("raising",false):'''),
('  if b.k=="tree":\n   var far=', '''  if b.k in sim.SITES: n.position.y=arcana.height(b.p)
  if b.k=="tree":
   var far='''),
('  var goal = pos(b.p)','  var goal = pos(b.p)\n  if b.k in ["siege","warship","transport","whelp"]: goal.y=0.'),
(' var v = origin+ray*(origin.y/maxf(.001,-ray.y))\n return Vector2(v.x,v.z)',' return arcana.ground(origin,ray)'))
change("game",
(' var base = world.pos(a.p)',' var base = Vector3(a.p.x,sim.Arcana.elevation(sim.crowns,a.p),a.p.y)'),
('   world.spell_preview={q=spell.q,walls=sections,site={},casting=true}', '   world.spell_preview={q=spell.q,walls=sections,site={},casting=true,aim=sim.Wizard.aim(sim,caster,aim_point())}'))
change('hud',
(' if preview.is_empty(): return\n if Z.Forest.elf(a)',''' if Z.Arcana.human(a) and not focused(): game.world.arcana.dashboard(self,a,sim)
 if preview.is_empty() or preview.get("arcana",false): return
 if Z.Forest.elf(a)'''),
('  if b.k=="shooter": p.y+=','  if b.k=="siege": p.y-=game.world.arcana.height(b.p)\n  if b.k=="shooter": p.y+='))
change("hud_art",
(' var remaining=a.cd[j]', ''' var remaining=a.cd[j]
 if a.role==Roster.WIZARD and h.Z.Arcana.human(a) and not shifted:
  if (j==0 and (a.spell.has("charge") or h.Z.Arcana.orb_ready(a,h.game.sim.clock))) or (j==3 and h.game.sim.crowns[a.t].has("summit")):
   empowered=true
   ready=true
   remaining=0.'''),
(' var timing="%.2fs cast',' if h.Z.Arcana.human(mage): times=h.Z.Arcana.CAST\n var timing="%.2fs cast'),
(' if h.Z.Forest.elf(mage):\n  help=', ' if h.Z.Arcana.human(mage): help=h.Z.Arcana.HELP[j]\n elif h.Z.Forest.elf(mage):\n  help='))
change("tutorial",
(' if spell.action!=slot(Roster.WIZARD) or',' if spell.slot!=slot(Roster.WIZARD) or'),
('  if sim.Wizard.Forest.elf(a):','''  if sim.Arcana.human(a):
   if i==0: return ["Shift Q","Practice self-healing","Q on terrain drains both teams. Press Q again to send the orb to allies."]
   if i==3: return ["R","Raise a mountain","Hold right click to preview the peak. Press R again to collapse it."]
  if sim.Wizard.Forest.elf(a):'''))
change("match",
(' var start = Vector3(a.p.x,Shooter.eye(a),a.p.y)',' var start = Vector3(a.p.x,Shooter.eye(a)+Arcana.elevation(crowns,a.p),a.p.y)'),
('  var floor_y=0.','  var floor_y=0. if b.k in ["siege","warship","transport","whelp"] else Arcana.elevation(crowns,b.p)'),
('   floor_y=b.lift','   floor_y+=b.lift'),
('  a.aim=Vector3(dir.x,height-Shooter.eye(a),dir.y).normalized()','''  if enemy.k not in ["siege","warship","transport","whelp"]: height+=Arcana.elevation(crowns,enemy.p)
  a.aim=Vector3(dir.x,height-Shooter.eye(a)-Arcana.elevation(crowns,a.p),dir.y).normalized()'''))
change("warrior",('shooter.aim.y*t-1.45','shooter.aim.y*t-sim.Arcana.elevation(sim.crowns,a.p)-1.45'))
change("playtest/controller",(' if index<0 or index>3 or a.cd[index]>0: return false',''' if a.id==2 and m.Arcana.human(a) and slot in [0,2,3]:
  if slot==0 and m.Arcana.orb_ready(a,m.clock): issue(m,2,0,a.p)
  elif a.cd[slot]<=0 and (slot!=0 or gap>6.): issue(m,2,slot,enemy.p)
  return not a.spell.is_empty()
 if index<0 or index>3 or a.cd[index]>0: return false'''))
change("test_wizard",
('if race!=Roster.Race.ELF: check_kit','if race in [2,3]: check_kit'),
(' m=arena(0)\n a=m.u[2]\n var tree',' m=arena(3)\n a=m.u[2]\n var tree'),
(' m=arena(0)\n a=m.u[2]\n var q=Vector2(12,0)\n m.spawn("tree",2,q)',' m=arena(2)\n a=m.u[2]\n var q=Vector2(12,0)\n m.spawn("tree",2,q)'),
('not plan[1].free and m.u[m.serial-1].p==plan[2].p and m.u[m.serial-2].p==plan[0].p','not plan[2].free and m.u[m.serial-1].p==plan[4].p and m.u[m.serial-4].p==plan[0].p'))
change('test',
('victim.cap-95,"Nova','victim.cap-110,"Fireball'),
(' m.command(2,0,m.u[0].p)\n m.clock=m.u[2].spell.ends',' m.u[2].lineage=2\n m.command(2,0,m.u[0].p)\n m.clock=m.u[2].spell.ends'),
(' m.command(2,3,m.u[2].p)',' m.u[2].lineage=2\n m.command(2,3,m.u[2].p)'),
(' m.u[2].p=Vector2(-36,4)',' m.u[2].lineage=3\n m.u[2].p=Vector2(-36,4)'),
('check(m.u[2].hp==185,"Heal")','check(m.u[2].hp==150,"Surge heal")'))
change("test_balance",(' var tree=m.spawn("tree",2,caster.p',' caster.lineage=3\n var tree=m.spawn("tree",2,caster.p'))
change('test_guardians',(' var wizard=m.u[2]',' var wizard=m.u[2]\n wizard.lineage=3'))
change("test_map",('g.world.spell_preview.walls.size()==3 and g.world.wall_ghosts[0].visible,"Right button previews wall sections"','g.world.spell_preview.raising and g.world.spell_preview.arcana,"Right button previews mountain"'),('g.world.spell_preview.is_empty() and not g.world.wall_ghosts[0].visible,"Expanded map hides wall preview"','g.world.spell_preview.is_empty(),"Expanded map hides mountain preview"'))
change('test_tutorial',('  for j in (45 if lineage==1 else 12): g._process(.1)\n await refresh()\n check(g.tutorial.step==g.Tutorial.BACKUP','  for j in (22 if lineage==0 else 12): g._process(.1)\n await refresh()\n check(g.tutorial.step==g.Tutorial.BACKUP'))
