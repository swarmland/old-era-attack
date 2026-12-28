exec(open('.tmp/recruit/base.py').read())
edit('hud',(' var farms=totals.farms',' var plots=sim.Pop.watered(sim,a.t)\n var farms=totals.farms'),('warn if farms>plots','GOLD if farms>plots'),('At the next meal','At the next harvest'),('production_tile(sim,a,j,race,bank,totals.built)','production_tile(sim,a,j,race,bank,totals)'),('func production_tile(sim,a,j,race,bank,built):','func production_tile(sim,a,j,race,bank,totals):\n var built=totals.built'),((' var enough=Production.affordable(bank,j)',' var color=Roster.COLORS[race]'),''' var enough=Production.affordable(bank,j)
 if item.source==Production.RECRUIT:
  enough= enough and sim.crowns[a.t].town.food>=Production.FOOD and totals.population<sim.Pop.capacity(sim,a.t)
'''))
edit('field_hud',('h.production_tile(sim,a,j,crown.race,bank,totals.built)','h.production_tile(sim,a,j,crown.race,bank,totals)'))
edit('test',('Convert worker','Recruit soldier'))
edit('test_rts',(' m.crowns[t].town.idle=2',' m.crowns[t].town.supplied=1'),('m.crowns[t].town.idle==1,"Sealed exit preserves cost and resident"','m.crowns[t].town.food==50,"Sealed exit preserves gold and food"'))
edit('test_king_ui',((' check(h.city.growth(sim,0,15).contains("Starvation")',' fort.ready=true\n sim.banks[0]=[1000,500,300,100]'),''' check(h.city.growth(sim,0,6).contains("10 more food"),"Food shortage explains direct recruitment")
 town.food=50
 check(h.city.growth(sim,0,15).contains("spring"),"City explains spring staffing")
 town.supplied=1
 check(h.city.growth(sim,0,15).contains("45 open slots"),"City reports available slots")
'''),('convert','selected_worker'),('selected_worker.hp==0','selected_worker.hp>0 and town.food==40'),('City selected_workers a selected worker once','Siege purchase preserves the selected worker'))
edit('test_production',(' var idle=m.crowns[t].town.idle',' var food=m.crowns[t].town.food'),((' check(m.Pop.census(m,t)==people','func formations():'),''' var trained=int(index<6)
 check(m.Pop.census(m,t)==people+trained and m.crowns[t].town.food==food-10*trained,name+" direct recruitment")
 if trained:
  var poor=Match.new()
  for k in ["armory","stable","academy"]: poor.spawn(k,t,Vector2.ZERO)
  poor.crowns[t].fort.ready=true
  poor.crowns[t].town.food=9
  var snapshot=state(poor)
  check(not poor.command(id,action,p) and state(poor)==snapshot,name+" insufficient food costs nothing")

'''),('m.crowns[t].town.idle=15','m.crowns[t].town.food=100\n  m.crowns[t].town.supplied=1'),(' conversions()\n',''))
edit('test_population',(('func growth():','func delivery(t):'),'''func supply():
 var m=Match.new()
 var town=m.crowns[0].town
 m.humans[3]=true
 check(P.census(m,0)==6 and P.capacity(m,0)==15,"Only deployed residents count at the start")
 var sites=springs(m)
 m.banks[0][3]=1000
 for i in 3:
  var site=sites[i]
  var first=m.spawn("villager",0,site.p)
  var second=m.spawn("villager",0,site.p+Vector2.LEFT*10)
  for worker in [first,second]:
   worker.job=site.id
   worker.manual=true
  m.Fort.harvest(m,first,site,12)
  P.update(m,0)
  check(P.capacity(m,0)==[15,60,105][i] and town.staffing[site.id]==1,"Distant workers do not count until arrival")
  second.p=site.p
  P.update(m,0)
  check(P.capacity(m,0)==[60,105,120][i] and P.plots(town)==4+3*i,"Pair of villagers supplies spring %d"%(i+1))
 var site=sites[0]
 while P.census(m,0)<120: m.spawn("soldier",0,Vector2.ZERO)
 check(not m.command(3,20,Vector2.ZERO) and town.food==60,"No purchases beyond 120")
 m.Fort.harvest(m,{t=1},site,12)
 P.update(m,0)
 check(P.capacity(m,0)==105 and P.census(m,0)==120 and not m.command(3,20,Vector2.ZERO),"Claim loss pauses recruitment and preserves troops")
 m.clock=m.Fort.LEASE+1.
 P.update(m,0)
 check(P.capacity(m,0)==15 and P.plots(town)==1,"Expired claims lose irrigation and housing")

'''),('m.banks[t][3]==51,"Water pays for drinking and one irrigated plot"','m.banks[t][3]==52,"Only irrigated plots spend water"'),('town.meal','town.harvest_at'),('tow.meal','tow.harvest_at'),('Drinking takes priority over irrigation','Earlier farms get irrigation first'),('water-1,"Uncollected','water,"Uncollected'),(('func famine():','func automatic_jobs():'),'''func recruitment():
 var m=Match.new()
 var town=m.crowns[0].town
 var n=P.census(m,0)
 var worker=m.u[10]
 worker.cargo=20
 m.spawn("armory",0,m.Fort.point(0,82,-18))
 check(m.command(3,21,Vector2.ZERO) and P.census(m,0)==n+1 and town.food==50,"Recruit soldier from castle food")
 check(worker.hp>0 and worker.cargo==20 and m.u[13].hp>0,"No villager is converted")
 town.food=0
 for i in 10:
  m.clock=town.harvest_at
  P.update(m,0)
 check(P.census(m,0)==n+1 and town.food==0,"Empty granary stops purchases without famine")
 check(not m.command(3,20,Vector2.ZERO),"Grain in transit cannot be spent")
 worker.hp=0
 m.u[13].hp=0
 m.clock=town.harvest_at
 P.update(m,0)
 check(m.command(3,20,Vector2.ZERO) and town.food==0,"Recovery reserve restarts the last farmer")

'''),(' town.idle=P.LIMIT-6',' town.supplied=3'),('  town.idle-=1',''),(' town.food=600',' while P.census(m,0)<120: m.spawn("soldier",0,Vector2.ZERO)\n town.food=600'),('  if b.k=="water" and b.rich: m.Fort.harvest(m,{t=0},b,12)','''  if b.k=="water" and b.rich:
   m.Fort.harvest(m,{t=0},b,12)
   for i in 2:
    var worker=m.spawn("villager",0,b.p)
    worker.manual=true
    worker.job=b.id'''),('town.delivered>=7*120 and town.losses==0','town.delivered>=7*120 and town.food==600+town.delivered'),('Staffed farms sustain 120 people for seven meals','Staffed farms store every delivery without automatic spending'),(' growth()',' supply()'),(' famine()\n',''))
