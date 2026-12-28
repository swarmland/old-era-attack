exec(open('.tmp/recruit/base.py').read())
edit('tactical_map',('"+45 capacity and +3 plots"','"Capture   +3 farm plots"'),('"per captured spring"','"Staff   +45 slots up to 120"'),('Shift+Q   Clear and gather','Shift+Q   Send one worker'))
edit('hud',('enough= enough','enough=enough'),('if town.food<n else IVORY','if town.food<Production.FOOD else IVORY'))
edit('stronghold',('  if assigned.has(site.id) or assigned.size()>=SITE_LIMIT: continue','  if assigned.has(site.id): continue\n  if assigned.size()>=SITE_LIMIT and (site.k!="water" or not needs_water): continue'),('   assigned[site.id]=1','   assigned[site.id]=1\n   if site.k=="water": needs_water=false'))
edit('investments',('sim.crowns[t].town.food<sim.Pop.census(sim,t)','sim.crowns[t].town.food<sim.Production.FOOD*2'))
edit('production',(' if item.source==RECRUIT: text+="   ·   %d food"%FOOD',' if item.source==RECRUIT: text+="   ·   %d food"%FOOD'))
edit('population',('return {food=60,harvest_at=PERIOD','return {food=60,relief=false,harvest_at=PERIOD'),(' if harvest:\n  town.harvest_at',' if not workers.is_empty(): town.relief=false\n if harvest:\n  town.harvest_at'),('  if workers.is_empty() and town.food<Production.FOOD: town.food=Production.FOOD','  if workers.is_empty() and not town.relief and town.food<Production.FOOD:\n   town.food=Production.FOOD\n   town.relief=true'))
edit('test_population',(' town.supplied=3','') if False else ('func automatic_jobs():','''func special_recruits():
 var m=Match.new()
 var t=0
 var f=m.crowns[t].fort
 var town=m.crowns[t].town
 var n=P.census(m,t)
 f.age=2
 f.naval=true
 m.banks[t]=[500,500,500,500]
 town.food=9
 m.command(3,m.Cmd.TRANSPORT,Vector2.ZERO)
 check(not m.has(t,"transport") and m.banks[t][0]==500,"A ship needs food before launch")
 town.food=30
 m.command(3,m.Cmd.WARSHIP,Vector2.ZERO)
 m.command(3,m.Cmd.TRANSPORT,Vector2.ZERO)
 check(town.food==10 and P.census(m,t)==n+2,"Each launch consumes one slot and ten food")
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(not f.reinforced and town.food==10,"Guards require both food payments together")
 town.food=20
 while P.census(m,t)<14: m.spawn("soldier",t,Vector2.ZERO)
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(not f.reinforced and town.food==20,"Guards require two free slots")
 var b=m.u[m.serial-1]
 b.hp=0
 m.command(3,m.Cmd.REINFORCE,Vector2.ZERO)
 check(f.reinforced and town.food==0 and P.census(m,t)==15,"Guard recruitment fills the last two slots")

func automatic_jobs():'''),(' automatic_jobs()\n full_city()', ' automatic_jobs()\n special_recruits()\n full_city()'))
