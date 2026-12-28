p='world.gd'
s=open(p).read().replace('var kit = {}','''var kit = {}
var preview_race=-1
const REALMS=["king","palace","soldier","archer","cavalry","villager","scout","tower","armory","academy","stable","siege"]
const PALETTES=[
 {},
 {"e5cc9f":"cfddad","c3afa0":"a6b88b","d2c2ac":"c6d7ab","dfcbb2":"dce4bd","ffb733":"94f4ac","bc743a":"418960","30344b":"253e38","46526a":"426a55","8ea5b6":"96c795"},
 {"e5cc9f":"887672","c3afa0":"645661","d2c2ac":"7b6b6c","dfcbb2":"94807a","ffb733":"ff903d","bc743a":"b6542c","fff0c6":"dda366","30344b":"382c39","46526a":"604451","8ea5b6":"ce834d"}]
''')
s=s.replace('  for t in 3:\n   var parts = {}','''  for variant in (6 if k in REALMS else 3):
   var t=variant%2 if k in REALMS else variant
   var race=int(variant/2) if k in REALMS else 0
   var parts = {}''')
s=s.replace('else Color(tri[0])','else Color(PALETTES[race].get(tri[0],tri[0]))').replace('var name_key=k+str(t)+','var name_key=k+str(variant)+')
s=s.replace('  if not models.has(b.id):\n   var model_key = b.k+str(b.t)','''  var variant=b.t
  if b.k in REALMS:
   var race=preview_race if menu and preview_race>=0 else sim.crowns[b.t].race
   variant+=2*race
  var model_key=b.k+str(variant)
  if models.has(b.id) and models[b.id].get_meta("variant")!=variant:
   models[b.id].queue_free()
   models.erase(b.id)
  if not models.has(b.id):''')
s=s.replace('   node.rotation.y=b.face','''   node.set_meta("variant",variant)
   node.rotation.y=b.face''')
s=s.replace('   models[b.id]=node','''   if b.k in REALMS and b.k!="siege":
    if variant>=4: node.scale*=Vector3(1.09,.87,1.09)
    elif variant>=2: node.scale*=Vector3(.95,1.1,.95)
   models[b.id]=node''')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace(' world.render(sim,me,dt)',' world.preview_race=race if me<0 and pick==3 else -1\n world.render(sim,me,dt)')
s=s.replace('  status="Inherited a "+sim.Kingdoms.NAMES[sim.crowns[side].race]+" city"','  race=sim.crowns[side].race')
open(p,'w').write(s)
p='tactical_map.gd'
s=open(p).read().replace(' var shrine=sim.shrine',''' if a.role==3:
  var crown=sim.crowns[a.t]
  var marked=[]
  for i in range(1,4):
   if game.army!=0 and game.army!=i: continue
   var dest=crown.orders[i]
   if dest in marked: continue
   marked.append(dest)
   var pt=project(dest)
   if crown.guard[i]: ring(pt,7*scale,Color("8be8e6b0"),1.5)
   line(pt,pt+Vector2(0,-14*s),PAPER,2)
   poly(pt,[0,-15,10,-11,0,-8],GOLD,s)
   tag(pt,"Guard" if crown.guard[i] else "Advance")
 var shrine=sim.shrine''')
s=s.replace('  tag(p,b.k.capitalize())','  tag(p,sim.Kingdoms.name_of(b.k,sim.crowns[b.t].race) if b.t<2 and b.job!=-2 else b.k.capitalize())')
s=s.replace('  if b.k in sim.BASES:\n   hud.box','''  if a.role==3 and b.t==a.t and game.army>0 and b.job!=-2 and sim.Kingdoms.group(b.k)==game.army:
   ring(p,6*s,GOLD,1.4)
  if b.k in sim.BASES:
   hud.box''')
s=s.replace('Drag to pan   ·   Right-click to move the King','Drag to pan   ·   E march   ·   Shift+E guard')
open(p,'w').write(s)
