p='world.gd'
s=open(p).read().replace('var champion','''const MAGES=["wizard","archon","geomancer","stormbinder"]
var spell_preview={}
var champion''').replace('2 if k in FIGHTERS else','2 if k in FIGHTERS or k in MAGES else').replace('   if k in FIGHTERS: race=FIGHTERS.find(k)','   if k in FIGHTERS: race=FIGHTERS.find(k)\n   if k in MAGES: race=MAGES.find(k)')
s=s.replace('  for slot in [1,5]:','''  if not spell_preview.is_empty():
   var preview=spell_preview
   if preview.walls:
    for section in preview.walls:
     field(index,section.p,sim.STATS.wall[5],Color("52ffbd") if section.free else Color("ff5148"),.5,true)
     index+=1
   else:
    field(index,preview.q,.68,Color("85dcff"),.35,true)
    index+=1
    if preview.site and sim.u[me].lineage!=sim.Wizard.Race.DWARF:
     field(index,preview.site.p,2.,Color("79ff8b"),.3,true)
     index+=1
  for slot in [1,5]:''')
s=s.replace('  if b.k=="warrior":\n   model_key=FIGHTERS[b.lineage]+str(b.t)','''  if b.k=="treant" and b.get("school",-1)==sim.Wizard.Race.DWARF: model_key="golem"+str(b.t)
  if b.k in ["warrior","wizard"]:
   model_key=(MAGES if b.k=="wizard" else FIGHTERS)[b.lineage]+str(b.t)''')
s=s.replace('   if b.k=="warrior": node.scale*=fighter_size(b.lineage)','''   if b.k in ["warrior","wizard"]: node.scale*=fighter_size(b.lineage)
   if b.k=="treant" and b.has("school"): node.scale*=[.84,1.,1.,.62][b.school]''')
s=s.replace('func showcase(race,team,time):','func showcase(race,team,time,mage=false):').replace(' if featured!=race*2+team:\n  featured=race*2+team',' var model=(MAGES if mage else FIGHTERS)[race]+str(team)\n if featured!=model:\n  featured=model').replace('var featured=-1','var featured=""').replace('  var key=FIGHTERS[race]+str(team)','  var key=model').replace(' champion.scale=Vector3.ONE*[.75,.68,.82,.68][race]*',' var profile=[.63,.59,.72,.61] if mage else [.75,.68,.82,.68]\n champion.scale=Vector3.ONE*profile[race]*')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace(' world.showcase(warrior_race if me<0 and pick==0 else -1,side,elapsed)',''' var featured=wizard_race if pick==2 else warrior_race
 world.showcase(featured if me<0 and pick in [0,2] else -1,side,elapsed,pick==2)
 world.spell_preview={}
 if me>=0 and me%4==2 and not hud.atlas.expanded and sim.u[me].hp>0 and sim.winner<0:
  var caster=sim.u[me]
  var q=sim.Wizard.aim(sim,caster,aim_point())
  var walls=sim.Wizard.layout(sim,caster,q) if Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) else []
  world.spell_preview={q=q,walls=walls,site=sim.Wizard.summon_site(sim,caster,q)}''')
open(p,'w').write(s)
p='hud.gd'
s=open(p).read().replace('WASD move  ·  Mouse aim  ·  Hold LMB cast  ·  Look down to mend yourself','WASD move  ·  LMB attack  ·  Shift + Q self-heal  ·  Hold RMB to preview R')
s=s.replace('  elif i>=11: game.race=i-11\n  elif i in [9,10]: game.alt=i==10','  elif i>=11 and game.pick==2: game.wizard_race=i-11\n  elif i>=11: game.race=i-11').replace('   game.alt=false\n','')
s=s.replace('const W=','const Z=preload("res://wizard.gd")\nconst W=')
s=s.replace('func warrior_picker():\n var race=game.warrior_race','''func hero_picker():
 var mage=game.pick==2
 var race=game.wizard_race if mage else game.warrior_race
 var hero=Z if mage else W''')
i=s.index('func hero_picker')
j=s.index('func race_picker')
section=s[i:j].replace('"03    CHOOSE YOUR WARRIOR"', '"03    CHOOSE YOUR WIZARD" if mage else "03    CHOOSE YOUR WARRIOR"').replace('"Personal choice   /   No mana cost"', '"Personal choice   /   20 mana per spell" if mage else "Personal choice   /   No mana cost"')
for key in ['TITLES','SKILLS','TIMES','DETAILS']: section=section.replace('W.'+key,'hero.'+key)
section=section.replace(' for i in 3: diamond(x+36',''' if mage:
  diamond(x+40,y+267,7,col)
  label(x+61,y+273,"Basic hits restore 4 mana",16,col,bold)
  label(x+328,y+273,"Shift + Q   Self-heal      /      Hold RMB   Preview wall",16,IVORY)
  return
 for i in 3: diamond(x+36''')
s=s[:i]+section+s[j:]
i=s.index(' if game.pick==0:\n  warrior_picker()')
s=s[:i]+''' if game.pick in [0,2]: hero_picker()
 else: race_picker()

'''+s[s.index('func bar(',i):]
s=s.replace('func warrior_display(a,sim):','''func wizard_display(a,sim):
 var preview=game.world.spell_preview
 if preview.is_empty(): return
 var race=a.lineage
 var col=W.COLORS[race]
 var y=371 if a.points>0 else 282
 frame(18,y,259,158)
 crest(Vector2(49,y+34),race,.95)
 label(80,y+32,Z.TITLES[race],22,col,title)
 label(80,y+53,"%d / 100 mana"%a.mana,16,IVORY,bold)
 for i in 5: bar(34+i*46,y+66,42,7,(a.mana-i*20)/20.,Color("77c9ff"))
 var site=preview.site
 var hint="Open ground" if race==Z.Race.DWARF else "Tree in reach"
 if not site: hint="Ground blocked" if race==Z.Race.DWARF else "Aim closer to a tree"
 label(34,y+98,"F   "+hint,15,Color("80f5c6") if site else FAINT,bold)
 var allies=0
 var walls=0
 for b in sim.u.values():
  if b.hp<=0 or b.get("summoner",-1)!=a.id: continue
  if b.k=="wall": walls+=1
  else: allies+=1
 label(34,y+123,"Summons   %d      Walls   %d"%[allies,walls],15,IVORY)
 label(34,y+145,"Mana restored" if a.refund_until>sim.clock else "Basic hits restore 4 mana",14,col if a.refund_until>sim.clock else FAINT)
 if preview.walls:
  var count=0
  for section in preview.walls:
   if section.free: count+=1
  var mid=size.x*.5
  box(mid-167,size.y*.5+52,334,34,INK)
  label(mid,size.y*.5+75,"R   %s     /     %d of %d sections clear"%[Z.SKILLS[race][3],count,preview.walls.size()],16,Color("80f5c6") if count else TEAMS[1],bold,true)

func warrior_display(a,sim):''')
s=s.replace(' if r==1: shooter_display(a,sim)',' if r==1: shooter_display(a,sim)\n if r==2: wizard_display(a,sim)').replace('  if r==0: duration=', '  if r==2: duration=Z.TIMES[a.lineage][j]\n  if r==0: duration=').replace('  var skill=(sim.ALTERNATE if a.alt and r==2 else sim.SKILLS)[r][j]','  var skill=Z.SKILLS[a.lineage][j] if r==2 else sim.SKILLS[r][j]')
open(p,'w').write(s)
