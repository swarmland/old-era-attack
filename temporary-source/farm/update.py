from pathlib import Path
def sub(file,a,b):
 p=Path(file+'.gd')
 s=p.read_text()
 assert a in s,(file,a)
 p.write_text(s.replace(a,b))
sub('population','static func load_food(f,grain=HARVEST):','''static func pause_reason(index,supply,slots):
 if index<min(supply,slots): return ""
 return "Claim a spring" if index>=slots else "Gather water"

static func farm_count(sim,t):
 var count=0
 for b in sim.u.values():
  if b.t==t and b.hp>0 and (b.k=="farm" or b.get("blueprint","")=="farm"): count+=1
 return count

static func next_farm(sim,t):
 return pause_reason(farm_count(sim,t),watered(sim,t,census(sim,t)),plots(sim.crowns[t].town))

static func load_food(f,grain=HARVEST):''')
sub('population',' if index<min(supply,slots):',' if index<supply:')
sub('population',''' var farms=0
 for b in sim.u.values():
  if b.t==t and b.hp>0 and (b.k=="farm" or b.get("blueprint","")=="farm"): farms+=1''',' var farms=farm_count(sim,t)')
sub('population','  field.wet=i<supply\n  field.pause="" if field.wet else ("Claim a spring" if i>=slots else "Gather water")','  field.pause=pause_reason(i,supply,slots)\n  field.wet=field.pause==""')
sub('population','  if water and pool.size()>(0 if covered.size()>0 else 1):','  var needs_farmer=covered.is_empty() and fields.any(func(field):return field.wet or field.crop>0)\n  if water and pool.size()>int(needs_farmer):')
sub('rts_hud',' "Farm":"Place a farm. Select villagers and right-click the field to harvest.",',' "Farm":"Place a farm. One villager automatically harvests and delivers each load.",')
sub('rts_hud',' if index==P.FARM and valid:\n  var drop=', ''' var farm_hint=""
 if index==P.FARM and valid:
  farm_hint=sim.Pop.next_farm(sim,a.t)
  if farm_hint!="": tint=h.GOLD
  var drop=''')
sub('rts_hud',' if valid and plan.moves.size(): msg+=',''' if valid and index==P.FARM:
  msg="Starts paused   ·   "+farm_hint if farm_hint!="" else "Auto farm   ·   %d food per delivery"%sim.Pop.load_food(sim.crowns[a.t].fort)
 if valid and plan.moves.size(): msg+=''')
sub('rts_hud','static func bank(h,a,totals):','''static func farm_help(sim,t):
 var food=sim.Pop.load_food(sim.crowns[t].fort)
 return "One farmer delivers %d food per load. Farms resume automatically when watered."%food

static func farm_label(h,b,q):
 var message=b.pause if b.crop==0 else ""
 if message=="" and not b.staffed: message="Need farmer"
 if message=="": return
 h.box(q.x-61,q.y-23,122,22,h.INK)
 h.label(q.x,q.y-7,message,13,h.GOLD,h.bold,true)

static func bank(h,a,totals):''')
sub('field_hud','"Next meal in %ds costs %d food. Farmers must deliver grain to the castle."%[ceili(maxf(0.,crown.town.meal-sim.clock)),n]', 'Command.farm_help(sim,a.t)+"\\nNext meal in %ds costs %d food."%[ceili(maxf(0.,crown.town.meal-sim.clock)),n]')
sub('hud','var plots=mini(sim.Pop.plots(town),floori(maxi(0,sim.banks[a.t][3]-ceili(n/10.))/float(sim.Pop.irrigation(sim.crowns[a.t].fort))))','var plots=sim.Pop.watered(sim,a.t,n)')
sub('hud','  status="Assign a farmer"','  status="Need farmer" if farmers<mini(farms,plots) else "Awaiting harvest"')
sub('hud','  elif plots==0: status="Gather water"','  elif plots==0: status="Gather water"\n  elif farmers*sim.Pop.load_food(sim.crowns[a.t].fort)<n and farmers>=plots: status=sim.Pop.pause_reason(farmers,plots,sim.Pop.plots(town))')
sub('hud','cap==15+45*town.claims','cap==sim.Pop.access(town)')
sub('hud','hint+" Assign a farmer with Q to deliver grain."','hint+"\\n"+Field.Command.farm_help(sim,a.t)')
sub('hud','''   var text="%d grain"%b.crop if b.crop else ("Growing" if b.wet else "Dry field")
   box(q.x-50,q.y-23,100,22,INK)
   label(q.x,q.y-7,text,14,GOLD if b.crop else IVORY,bold,true)''','   Field.Command.farm_label(self,b,q)')
sub('hud','    label(mid,bottom-221,"Q   Assign farmer   ·   %d water per 20 grain   ·   Deliver to castle"%sim.Pop.irrigation(sim.crowns[a.t].fort),15,GOLD,bold,true)','''    var task=farm.pause if not farm.crop and farm.pause!="" else ("Auto delivery" if farm.staffed else "Q   Assign one farmer")
    label(mid,bottom-221,"%s   ·   %d food per load"%[task,sim.Pop.load_food(sim.crowns[a.t].fort)],15,GOLD,bold,true)''')
sub('hud','Place a farm and assign a villager.','Place a farm. One villager handles deliveries.')
sub('tutorial','Aim at the marked farm and assign a worker","Space finds the farm. Workers deliver food to the castle.','Check the marked farm with Q","One farmer delivers automatically. Q fills an empty job.')
sub('production','Grows grain for the castle','One farmer automatically delivers food to the castle')
sub('king_hud','Click a deposit to assign all workers or a farm to assign one.','Click a deposit to assign all workers. Each farm uses one farmer.')
