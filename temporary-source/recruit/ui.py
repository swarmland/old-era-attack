exec(open('.tmp/recruit/base.py').read())
edit('city_report',((' var town=sim.crowns[t].town','static func next_age'),''' var cap=sim.Pop.capacity(sim,t)
 if n>=sim.Pop.LIMIT: return "Maximum population reached"
 if n>=cap: return "Staff a rich spring with two villagers"
 var missing=P.FOOD-sim.crowns[t].town.food
 if missing>0: return "Deliver %d more food to recruit"%missing
 return "%d open slots   ·   %d food per recruit"%[cap-n,P.FOOD]

'''),('"%d gold   +   %d stone   +   1 villager"%[item.cost,item.stone]','P.price(sim,P.SIEGE)'),('  var choice=P.CATALOG[step.index]\n  var price="%d %s + %d stone"%[choice.cost,sim.Vale.RESOURCES[P.resource(choice)].to_lower(),choice.stone]','  var price=P.price(sim,step.index)'),((' var meal=ceili',' h.explain(Rect2(x+10,y+316'),''' h.label(x+14,y+335,"Population   %d / %d"%[n,cap],16,h.GOLD,h.bold)
 h.label(x+222,y+335,"%d castle food"%town.food,14,SEA,h.bold)
 h.label(x+14,y+357,"Springs   %d staffed   ·   %d held"%[town.supplied,town.claims],14,h.IVORY,h.bold)
 h.label(x+14,y+379,"Send two villagers to each captured spring.",13,h.IVORY)
 h.bar(x+14,y+390,372,5,float(n)/cap,SEA)
 h.label(x+14,y+416,growth(sim,a.t,n),14,h.GOLD if n>=cap or town.food<P.FOOD else SEA,h.bold)
 h.label(x+14,y+435,"Y   Farm      L   Water map      1   Recruit villager",12,h.FAINT)
 var help="Two workers at a spring raise the cap. One, two and three staffed springs support 60, 105 and 120 people."
'''),('"Growth   ·   automatic"','"Population and recruitment"'))
edit('hud',('population=sim.crowns[a.t].town.idle','population=0'),((' var plots=sim.Pop.watered',' for i in 2:\n  var r=village_action'),''' var farms=totals.farms
 var cargo=totals.cargo
 var farmers=totals.farmers
 var aqua=Color("75deea")
 var tint=GOLD if n>=cap else aqua
 var panel=village_bounds()
 frame(x,panel.position.y,panel.size.x,panel.size.y)
 gradient(Rect2(x+2,265,334,49),Color(tint,.15),Color(tint,0.),true)
 glyph("villager",x+29,289,tint,.84)
 label(x+57,296,"%d / %d"%[n,cap],19,IVORY,bold)
 label(x+241,295,"%d staffed springs"%town.supplied,14,tint,bold,true)
 explain(Rect2(x,263,338,51),"Population",city.growth(sim,a.t,n))
 box(x+13,313,312,1,LINE)
 wheat(Vector2(x+25,334),GOLD,.8)
 label(x+45,339,str(town.food),16,IVORY,bold)
 label(x+220,339,"%d food per recruit"%Production.FOOD,14,IVORY,bold,true)
 explain(Rect2(x,314,338,42),"Castle food","%d grain in transit   ·   %d farmers"%[cargo,farmers])
'''),('str(sim.crowns[a.t].town.idle)','str(totals.free_workers)'),('Idle residents available to train','Idle villagers'),('Add two defenders to the courtyard for 60 gold and 80 stone."','Add two defenders for 60 gold, 80 stone and %d food."%(2*Production.FOOD)'),(' var enough=Production.affordable(bank,j)',' var enough=Production.affordable(bank,j) and (item.source==Production.BUILDING or (sim.crowns[a.t].town.food>=Production.FOOD and sim.Pop.census(sim,a.t)<sim.Pop.capacity(sim,a.t)))'),((' var price="%d %s"%[item.cost',' var reason=Production.prerequisite_error'),' var price=Production.price(sim,j)\n'),('  hint="Converts a villager. Requires an armory, University and assault readiness. Press F2 for the live checklist."\n elif reason!="":','  hint="Requires an armory, University and assault readiness. Press F2 for the live checklist."\n if reason!="":'),('"%d springs held. Claim springs and gather water to support more residents and farms."','"%d springs held. Assign two villagers per spring to raise the population cap."'),('"%d food delivered    ·    %d births    ·    %d famine deaths"%[town.delivered,town.births,town.losses]' if False else '%d food delivered    ·    %d births    ·    %d famine deaths"%[town.delivered,town.births,town.losses]','%d food delivered    ·    %d staffed springs"%[town.delivered,town.supplied]'))
edit('field_hud',('if food>=n else','if food>=sim.Production.FOOD else'),((' h.explain(h.village_action(0)',' var court=h.court()'),''' h.explain(h.village_action(0),"Build farm   ·   Y",Command.farm_help(sim,a.t)+"\\nEach recruit costs %d food."%sim.Production.FOOD)
 h.explain(h.village_action(1),"Water   ·   L",h.city.growth(sim,a.t,n)+"\\nTwo villagers per spring raise the cap. F2 for details.")
'''),('Two courtyard defenders for 60 gold and 80 stone."','Two defenders for 60 gold, 80 stone and %d food."%(2*sim.Production.FOOD)'))
edit('tactical_map',('"3 water per resident"','"2 villagers per spring"'),('   status="%ds"%ceili(b.claim_end-sim.clock)','   status="%d/2"%mini(2,town.staffing.get(b.id,0)) if b.owner==a.t else "%ds"%ceili(b.claim_end-sim.clock)'))
edit('tutorial',('You need a free resident and 20 gold.','You need 10 food, 20 gold and a free slot.'))
edit('tutorial_hud',('Water limits population and irrigates farms. Close the map to inspect your controls.','Two villagers per captured spring raise the cap. Close the map to continue.'))
