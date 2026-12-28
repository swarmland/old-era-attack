exec(open('.tmp/recruit/base.py').read())
edit('population',('const IRRIGATION=3\n',''),(('static func irrigation','static func farm_count'),''),(('static func next_farm','static func load_food'),''),('Cmd.Invest.CANALS','Cmd.Invest.GRANARIES'),((' if field.get("pause"',' sim.RTS.assign(sim,king,chosen'),''),(('# Each productive field','static func staff'),'# Keep one carrier per field and respect explicit work orders.\n'),((' var water=null',' var queued='),''),(' or (not field.wet and field.crop==0)',''),(('  if site and site.hp>0:\n   if site.k=="farm":',' for field in fields:\n  field.staffed'),'''  if site and site.hp>0 and site.k=="farm":
   if is_same(covered.get(site.id),a): continue
   a.job=-1
   a.manual=false
  if not a.manual and a.cargo==0: free.append(a)
'''),(' var bank=sim.banks[t]\n',''),((' var supply_count=watered',' staff(sim,t,fields,workers)\n'),'''  for field in fields:
   if field.crop==0: field.crop=HARVEST
'''),(' var town=sim.crowns[t].town\n var farms=farm_count(sim,t)\n if farms>=plots(town) or farms*load_food',' var farms=farm_count(sim,t)\n if farms*load_food'))
edit('match',('crop=0,wet=false,staffed=false,pause=""','crop=0,staffed=false'),('   if bank[3]<Pop.IRRIGATION: bank[3]+=1\n',''))
edit('stronghold',('if not job or (job.k!="farm" and (job.k!="water" or job.rich or sim.banks[t][3]>=110)):','if not job or job.k!="farm":'))
edit('vale',('  var d=worker.p.distance_to(b.p)','  if b.k=="water" and not b.rich: continue\n  var d=worker.p.distance_to(b.p)'))
edit('team_view',('"crop","wet"','"crop"'))
edit('world',('else (.52 if b.wet else .14)','else .52'))
edit('investments',('TOOLS, CANALS','TOOLS, GRANARIES'),('title="Canals",icon="site3",effect="−1 water, +25% food"','title="Granaries",icon="farm",effect="+25% delivered food"'),('bank[3]<90 or sim.crowns','sim.crowns'))
edit('investment_panel',('  h.glyph("check" if owned else item.icon,mid-72,top+15,color,.74)','  if i==I.GRANARIES and not owned: h.wheat(Vector2(mid-72,top+15),color,.74)\n  else: h.glyph("check" if owned else item.icon,mid-72,top+15,color,.74)'))
edit('rts_hud',('One farmer delivers %d food per load. Farms resume automatically when watered.','One farmer delivers %d food per load to the castle.'),((' var message=b.pause',' h.box(q.x-61'), ' if b.staffed: return\n'),('h.label(q.x,q.y-7,message,','h.label(q.x,q.y-7,"Need farmer",'),(' var farm_hint=""\n',''),(('  farm_hint=sim.Pop.next_farm','  var drop=cam.unproject_position'),''),('msg="Starts paused   ·   "+farm_hint if farm_hint!="" else "Auto farm','msg="Auto farm'))
edit('hud',(' var plots=sim.Pop.watered(sim,a.t)\n',''),('GOLD if farms>plots else IVORY','IVORY'),(('   var hint="%d wood. At the next harvest','   explain(r,"Build a farm'),'   var hint="%d wood   ·   Harvest every %ds"%[price,int(sim.Pop.PERIOD)]\n'),('farm.pause if not farm.crop and farm.pause!="" else ("Auto delivery" if farm.staffed else "Q   Assign one farmer")','"Auto delivery" if farm.staffed else "Q   Assign one farmer"'))
edit('tactical_map',((' var plots=sim.Pop.plots(town)',' hud.label(x+4,y+121'),''' hud.label(x+12,y+76,"%d staffed   ·   %d held"%[town.supplied,town.claims],14,WATER,hud.bold)
'''),('+3 plots   ·   Up to +45 slots','Up to +45 population per pair'))
edit('test_king_army',('upgrades.CANALS','upgrades.GRANARIES'))
edit('test_investments',('m.Pop.irrigation(f)==3-t','m.Pop.load_food(f)==[20,25][t]'),('Canals improve','Granaries improve'))
