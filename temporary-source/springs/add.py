exec(open('.tmp/recruit/base.py').read())
edit('vale',('static func frontier(sim):','''# Matched approaches from the two capitals, off the trails. Add these after
# scattering the existing clusters so the seeded scenery stays in place.
const EXTRA_SPRINGS=[
 Vector2(-225,176),Vector2(258,-104),
 Vector2(-144,42),Vector2(139,-52),
 Vector2(-326,-5),Vector2(65,-291)
]

static func frontier_camp(sim,p,kind,count):
 var site=sim.spawn(sim.SITES[kind],2,p)
 site.rich=true
 for i in count:
  Guardians.setup(sim.spawn("guard",2,p+Vector2.from_angle(i*2.1)*3.5),site,kind,i)

static func frontier(sim):'''),(('   var site=sim.spawn(sim.SITES[kind],2,p)','   for i in (7 if group[0]'),'''   frontier_camp(sim,p,kind,3 if group[0]==Isles.HAVEN else 2)
'''),(' var totals=[0,0,0,0,0,0]',' for p in EXTRA_SPRINGS: frontier_camp(sim,p,sim.SITES.find("water"),2)\n var totals=[0,0,0,0,0,0]'))
edit('tactical_map',('bounds.position.y+207+31*i,238,29','bounds.position.y+137+25*i,238,24'),((' var sites=springs()\n for i in sites.size():','func water_layer(a):'),''' var sites=springs()
 var best=20.*20.
 var nearest=null
 for i in sites.size():
  if spring_row(i).has_point(cursor): return sites[i]
  var distance=project(sites[i].p).distance_squared_to(cursor)
  if distance<best:
   best=distance
   nearest=sites[i]
 return nearest

'''),((' hud.gradient(Rect2(x,y,238,148)',' var sites=springs()\n var active='),''' hud.gradient(Rect2(x,y,238,96),Color("183849"),INK)
 hud.label(x+12,y+23,"WATER SUPPLY",14,WATER,hud.bold)
 hud.label(x+226,y+23,"%d stored"%sim.banks[a.t][3],14,PAPER,hud.bold,false) if false else null
 hud.label(x+145,y+23,"%d stored"%sim.banks[a.t][3],14,PAPER,hud.bold)
 hud.label(x+12,y+49,"Population   %d / %d"%[n,sim.Pop.capacity(sim,a.t)],16,PAPER,hud.bold)
 hud.label(x+12,y+76,"%d staffed   ·   %d held   ·   %d plots"%[town.supplied,town.claims,sim.Pop.plots(town)],14,WATER,hud.bold)
 hud.label(x+4,y+121,"RICH SPRINGS",14,GOLD,hud.bold)
 hud.glyph("villager",x+151,y+116,MUTED,.65)
 hud.label(x+164,y+121,"2 per site",13,MUTED,hud.bold)
'''.replace(' hud.label(x+226,y+23,"%d stored"%sim.banks[a.t][3],14,PAPER,hud.bold,false) if false else null\n','')),('hud.box(x,r.position.y,238,29,','hud.box(x,r.position.y,238,r.size.y,'),('letter,15,tone','letter,14,tone'),('hud.label(x+4,y+536,"Capture   +3 farm plots",15,WATER,hud.bold)\n hud.label(x+4,y+559,"Staff   +45 slots up to 120",15,MUTED)','hud.label(x+4,y+560,"+3 plots   ·   Up to +45 slots",15,WATER,hud.bold)'))
p=Path('tactical_map.gd')
s=p.read_text()
i=s.index('  hud.box(x,r.position.y,238,r.size.y,')
a=s[i:].replace('r.position.y+20','r.position.y+17').replace('r.position.y+19','r.position.y+17').replace('r.position.y+14','r.position.y+12').replace('disc(p,22,Color(tone,.16))','disc(p,16,Color(tone,.16))').replace('disc(p,16,INK)','disc(p,12,INK)').replace('ring(p,16,tone,2.2)','ring(p,12,tone,2.)').replace('p.y+6,letter,17','p.y+5,letter,14')
p.write_text(s[:i]+a)
edit('test_map',('sites.size()==10','sites.size()==16'),(' var row=atlas.spring_row(1).get_center()',''' var linked=true
 for i in sites.size():
  if atlas.spring_at(atlas.spring_row(i).get_center())!=sites[i] or atlas.spring_at(atlas.project(sites[i].p))!=sites[i]: linked=false
 check(linked and atlas.spring_row(sites.size()-1).end.y<atlas.bounds.position.y+550,"All spring pins and rows resolve separately above the footer")
 var row=atlas.spring_row(1).get_center()'''))
