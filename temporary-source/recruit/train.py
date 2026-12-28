exec(open('.tmp/recruit/base.py').read())
edit('production',('enum { RESIDENT, CONVERSION, BUILDING }','enum { RECRUIT, BUILDING }\nconst FOOD=10'),('source=RESIDENT','source=RECRUIT'),('source=CONVERSION','source=RECRUIT'),((' if item.source==RESIDENT',' if not unlocked'),''),(' if item.source==CONVERSION: parts.append("villager")\n',''),((' return ""\n\n# Preserve spawn-order',' if index<0 or index>=CATALOG.size() or not p.is_finite()'),''' return recruitment_error(sim,t) if item.source==RECRUIT else ""

static func recruitment_error(sim,t,count=1):
 var cap=sim.Pop.capacity(sim,t)
 if sim.Pop.census(sim,t)+count>cap:
  return "Population full" if cap==sim.Pop.LIMIT else "Need more water supply   ·   L"
 var missing=FOOD*count-sim.crowns[t].town.food
 return "Deliver %d more food"%missing if missing>0 else ""

static func price(sim,index):
 var item=CATALOG[index]
 var text="%d %s"%[item.cost,sim.Vale.RESOURCES[resource(item)].to_lower()]
 if item.stone: text+="   ·   %d stone"%item.stone
 if item.source==RECRUIT: text+="   ·   %d food"%FOOD
 return text

# Charge only after prerequisites, population and muster space are verified.
static func order(sim,king,index:int,p:Vector2,origin=null) -> bool:
'''),((' var replaced_unit=null',' if error!="":'),''),('radius(sim,index),replaced_unit.id if replaced_unit else -1','radius(sim,index),-1'),((' if use_idle:',' sim.banks[t][resource(item)]'), ' town.food-=FOOD\n'))
edit('rts',('  if first.k=="villager" and P.CATALOG[index].source==P.CONVERSION: return P.order(sim,king,index,p,null,first)\n',''))
edit('rts_controls',('if RTS.centre(b,g.side) or (b.k=="villager" and P.CATALOG[index].source==P.CONVERSION):','if RTS.centre(b,g.side):'))
edit('garrison',('func govern(sim,king,workers):','func govern(sim,king):'),(('  if troops.is_empty() and workers>1','   var id=sim.serial'),'  if troops.is_empty() and sim.has(king.t,"armory"):\n'))
edit('bots',('sim.Garrison.govern(sim,king,workers)','sim.Garrison.govern(sim,king)'))
edit('stronghold',((' if sim.crowns[t].town.idle<2',' sim.banks[t][0]-=60'),''' var error=sim.Production.recruitment_error(sim,t,2)
 if error!="": return sim.note(king,error)
 sim.crowns[t].town.food-=2*sim.Production.FOOD
'''))
edit('navy',(' if action!=Cmd.SHIPBUILDING and ships.size()>=LIMIT: return "Fleet limit reached"',''' if action!=Cmd.SHIPBUILDING:
  if ships.size()>=LIMIT: return "Fleet limit reached"
  var error=sim.Production.recruitment_error(sim,t)
  if error!="": return error'''),(' var dock=harbor(sim.Fort.point(t,49.', ' sim.crowns[t].town.food-=sim.Production.FOOD\n var dock=harbor(sim.Fort.point(t,49.'))
edit('fleet_hud',('  if i<3: text=', '  if i in [1,2]: text="%d food   ·   "%sim.Production.FOOD+text\n  if i<3: text='))
edit('test_rts',('m.Garrison.govern(m,king,0)','m.Garrison.govern(m,king)'))
