from pathlib import Path
for name in ['match','commands','bots','population','hud','test_protocol']:
 p=Path(name+'.gd')
 s=Path('.tmp/city',p.name).read_text()
 def cut(a,b,replace=''):
  global s
  start=s.index(a)
  s=s[:start]+replace+s[s.index(b,start):]
 def sub(a,b):
  global s
  assert a in s,a
  s=s.replace(a,b)
 if name not in ['bots','test_protocol']:
  head,body=s.split('\n',1)
  s=head+'\nconst Production=preload("res://production.gd")\n'+body
 if name=='commands':
  sub('const FARM_INDEX=10','const FARM_INDEX=Production.FARM')
 if name=='match':
  cut('func placement_error','func give_order')
  cut('const ORDERS =','const STATS =')
  cut('func order(a,i,p):','func gather')
  sub('return order(a,index,p)','return Production.order(self,a,index,p)')
  sub('order(king,6,','Production.order(self,king,Production.ARMORY,')
  sub('money[1]>=100 and money[2]>=20','Production.affordable(money,Production.CATALOG[Production.ACADEMY])')
  sub('order(king,8,','Production.order(self,king,Production.ACADEMY,')
  sub('money[1]>=70 and race==0','race==Roster.Race.HUMAN and Production.affordable(money,Production.CATALOG[Production.STABLE])')
  sub('order(king,7,','Production.order(self,king,Production.STABLE,')
  cut(' if workers<6+farms',' if not has(t,"armory") or workers',''' if workers<6+farms and Production.affordable(money,Production.CATALOG[Production.VILLAGER]):
  if Production.order(self,king,Production.VILLAGER,Vector2.ZERO): workers+=1
''')
  cut(' var preferred=[1,2,5]', '# Buy with earned',''' var preferred=[Production.SOLDIER,Production.ARCHER,Production.SIEGE][race]
 var troop=-1
 if f.ready and has(t,"academy") and Production.affordable(money,Production.CATALOG[Production.SIEGE]) and (race==Roster.Race.DWARF or wave%3==0):
  troop=Production.SIEGE
 elif race==Roster.Race.HUMAN and wave%3==0 and has(t,"stable") and has(t,"academy") and Production.affordable(money,Production.CATALOG[Production.CAVALRY]):
  troop=Production.CAVALRY
 elif race!=Roster.Race.DWARF and Production.affordable(money,Production.CATALOG[preferred]):
  troop=preferred
 elif Production.affordable(money,Production.CATALOG[Production.ARCHER]):
  troop=Production.ARCHER if wave%2 else Production.SOLDIER
 if troop>=0: Production.order(self,king,troop,Vector2.ZERO)

''')
 if name=='bots':
  sub('  var job=sim.u.get(worker.job)\n  if worker.cargo>0 or (job and job.k=="farm"):','  if sim.Pop.farming(sim,worker):')
 if name=='population':
  sub('const FIELD=Cmd.FARM_INDEX','const FIELD=Production.FARM')
  sub('static func resident(b,t):','''static func farming(sim,worker) -> bool:
 var job=sim.u.get(worker.job)
 return worker.cargo>0 or (job and job.k=="farm")

static func resident(b,t):''')
  sub('sim.COST[FIELD]','Production.CATALOG[FIELD].cost')
  sub('sim.placement_error(t,FIELD,p)=="": return sim.order(sim.u[Roster.king(t)],FIELD,p)','Production.placement_error(sim,t,FIELD,p)=="": return Production.order(sim,sim.u[Roster.king(t)],FIELD,p)')
 if name=='test_protocol':
  sub('Match.ORDERS.size()','Match.Production.CATALOG.size()')
  sub('Match.ORDERS[i]','Match.Production.CATALOG[i].kind')
 if name=='hud':
  sub('func command_panel(a,sim):','''func production_row(index:int) -> Rect2:
 var gap=28 if Production.CATALOG[index].source==Production.BUILDING else 0
 return Rect2(28,223+index*29+gap,237,28)

func command_panel(a,sim):''')
  cut(' for j in 10:\n  if not Rect2(28,223',' if Rect2(size.x/2.+337',''' for j in Production.FARM:
  if production_row(j).has_point(point):
   msg=Production.hint(sim,a.t,j)
   break
''')
  sub('str(sim.COST[sim.Pop.FIELD])','str(Production.CATALOG[Production.FARM].cost)')
  sub('  for j in 10:\n   if Rect2(28,223+j*29+(28 if j>=6 else 0),237,28).has_point(p):\n    if j<6:', '''  for j in Production.FARM:
   if production_row(j).has_point(p):
    if Production.CATALOG[j].source!=Production.BUILDING:''')
  sub('  for j in 10:\n   var y=226+j*29+(28 if j>=6 else 0)\n   if j in [0,6]:','''  for j in Production.FARM:
   var row=production_row(j)
   var y=row.position.y+3
   if j in [Production.VILLAGER,Production.ARMORY]:''')
  sub('Rect2(28,y-3,237,28).has_point(get_local_mouse_position())','row.has_point(get_local_mouse_position())')
  cut('   var cost=sim.COST[j]','  var guard_text=', '''   var item=Production.CATALOG[j]
   var index=Production.resource(item)
   var enough=Production.affordable(bank,item) and Production.unlocked(sim.crowns[a.t].fort,j)
   var unit_color=Roster.COLORS[race] if item.kind==K.SPECIALTY[race] else IVORY
   label(68,y+17,K.name_of(item.kind,race),16,unit_color if enough else FAINT)
   label(167,y+17,str(item.cost),15,atlas.RESOURCE_COLORS[index] if bank[index]>=item.cost else TEAMS[1],bold)
   atlas.resource(Vector2(207,y+11),index,.93)
   if item.stone:
    label(220,y+17,str(item.stone),15,FAINT if bank[Production.STONE]>=item.stone else TEAMS[1],bold)
    atlas.resource(Vector2(250,y+11),Production.STONE,.88)
''')
  sub('var radius=sim.STATS[sim.ORDERS[Cmd.production_index(game.placement)]][5]*bottom/game.zoom','var index=Cmd.production_index(game.placement)\n  var radius=Production.radius(sim,index)*bottom/game.zoom')
  sub('sim.placement_error(a.t,Cmd.production_index(game.placement),where)','Production.placement_error(sim,a.t,index,where)')
 p.write_text(s)
