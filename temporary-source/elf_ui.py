from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change("world",
('var spell_preview={}','var spell_preview={}\nvar forest_art=preload("res://forest_art.gd").new()'),
(' var role=-1 if menu else sim.u[me].role',' forest_art.weather(self,sim,sight_team,menu)\n var role=-1 if menu else sim.u[me].role'),
('   elif b.k in ["dragon","whelp"]:\n    node=Veyra.new()', '''   elif b.k=="vine":
    node=forest_art.vines(self,b)
   elif b.k in ["dragon","whelp"]:
    node=Veyra.new()'''),
('     if spell.action==sim.Cmd.PRIMARY: radius=sim.Wizard.HEAL_RADIUS[caster.lineage]+spell.rad','''     if sim.Wizard.Forest.elf(caster) and spell.action<=3:
      radius=[sim.Wizard.Forest.RAIN+spell.rad,0.,sim.Wizard.Forest.REST,sim.Wizard.Forest.RAISE][spell.slot]
     elif spell.action==sim.Cmd.PRIMARY: radius=sim.Wizard.HEAL_RADIUS[caster.lineage]+spell.rad'''),
('   elif preview.walls:', '''   elif preview.get("raising",false):
    field(index,preview.q,sim.Wizard.Forest.RAISE,Color("b6ff83"),.65,true)
    index+=1
   elif preview.walls:'''))
change("hud_icons",('const PATHS={','const PATHS={\n "tree":[[0,-11,-7,-3,-4,-3,-10,6,10,6,4,-3,7,-3,0,-11],[0,6,0,11]],'))
change("hud",
(' if preview.is_empty() or a.spell: return',''' if preview.is_empty(): return
 if Z.Forest.elf(a) and not preview.get("shift",false):
  game.world.forest_art.preview(self,sim,a)
  return
 if a.spell: return'''),
('   detail="Mana   ·   Each spell costs %d. Basic hits restore 4."%Z.COST','   detail="Mana   ·   20 per spell. Basic hits restore 4."\n   if Z.Forest.elf(a): detail+=" Meditation is free."'),
('  var ready=a.cd[j]<=0 and (r!=2 or a.mana>=Z.COST)','''  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT)
  var ready=a.cd[j]<=0 and (r!=2 or a.mana>=(Z.COST if shifted else Z.cost(a,j)))'''),
('  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT)\n  art.action','  art.action'))
change("hud_art",
(' var timing="%.2fs cast   ·   "%(h.Z.SHIFT_SECONDS[j] if shifted else h.Z.CAST_SECONDS[j])',''' var mage=h.game.sim.u[h.game.me]
 var times=h.Z.Forest.CAST if h.Z.Forest.elf(mage) else h.Z.CAST_SECONDS
 var timing="%.2fs cast   ·   "%(h.Z.SHIFT_SECONDS[j] if shifted else times[j])'''),
(' if j==0: help+=" Double healing on other heroes."',''' if h.Z.Forest.elf(mage):
  help=["Heal 48 HP/s, doubled on other heroes. Channel within a 7 m area.",
   "Hold E to outline the patch. Tap for a circle. Roots slow 40% and deal 20/s until the heart falls. Trees yield wood.",
   "Sit within 6 m of trees or water. Restore 170 HP and 18 mana per second. Allies heal 32/s. Damage interrupts.",
   "Turn every unguarded tree within 10 m into a 30s fighter. Hold right click to preview."][j]
 elif j==0: help+=" Double healing on other heroes."'''),
('[help,h.Z.COST,other]','[help,h.Z.cost(mage,j),other]'),
(' h.label(left+61,top+24,caption,17,h.IVORY,h.bold)',' h.label(left+61,top+24,caption,13 if caption.length()>14 else 17,h.IVORY,h.bold)'))
change("gait",(' return (footfall and air<=0.) or landed',''' if unit.k=="wizard" and unit.get("spell",{}).has("pulses") and unit.spell.slot==2:
  torso.position.y=.33+breath
  torso.rotation=Vector3(.08,0,0)
  for i in 2:
   var side=2*i-1
   legs[i].position.y=.32
   legs[i].rotation=Vector3(-1.98,-side*.7,0)
   if not knees.is_empty(): knees[i].rotation.x=2.42
   if not arms.is_empty(): arms[i].rotation=Vector3(-.68,side*.34,side*.2)
 return (footfall and air<=0.) or landed'''))
change("tutorial",('  return ["Space","Finish casting","Watch the cast bar. Space cancels without spending mana."]','''  return ["Space","Finish casting","Space cancels. Channels spend mana on the first pulse."]'''),
('  if i==0: return ["Shift Q"','''  if sim.Wizard.Forest.elf(a):
   if i==1: return ["E","Draw roots on open ground","Hold E to outline a patch, then release. Stay for 5s while the trees grow."]
   if i==3: return ["R","Awaken your new trees","Hold right click to preview the forest, then aim R at the grove."]
  if i==0: return ["Shift Q"'''))
change("test_tutorial",('   if role==0: key(KEY_E,false)','''   if role==0 or role==2: key(KEY_E,false)'''),
('for j in 12: g._process(.1)\n await refresh()\n check(g.tutorial.step==g.Tutorial.SECOND','for j in (56 if lineage==1 else 12): g._process(.1)\n await refresh()\n check(g.tutorial.step==g.Tutorial.SECOND'),
('if role==2:\n  for j in 12: g._process(.1)','if role==2:\n  for j in (45 if lineage==1 else 12): g._process(.1)'),
('  2: g.issue(g.Cmd.ULTIMATE,a.p+Vector2(10 if a.t==0 else -10,0))','''  2:
   var target=a.p+Vector2(10 if a.t==0 else -10,0)
   for plant in g.sim.u.values():
    if plant.has("sapling"): target=plant.p
   g.issue(g.Cmd.ULTIMATE,target)'''))
change("forest",("s.outline[i*s.outline.size()/24]","s.outline[((i*7)%24)*s.outline.size()/24]"))
change("match",('func sight_radius(b):','func sight_radius(b):\n if b.k=="vine": return 4'))
change("test_wizard",('  check_kit(race)','  if race!=Roster.Race.ELF: check_kit(race)'),('const Cmd=', 'const Roster=preload("res://roster.gd")\nconst Cmd='))
