exec(open('.tmp/recruit/base.py').read())
edit('test_population',(' and P.plots(town)==4+3*i',''),(' and P.plots(town)==1,"Expired claims lose irrigation and housing"',' ,"Expired claims reduce population capacity"'),(' m.command(k,P.BUILD,p)\n var builder',' m.banks[t]=[0,45,0,0]\n town.food=0\n m.command(k,P.BUILD,p)\n var builder'),('m.banks[t][1]==55','m.banks[t]==[0,0,0,0]'),('field.crop==20 and other.crop==0 and m.banks[t][3]==52,"Only irrigated plots spend water"','field.crop==20 and other.crop==20 and m.banks[t][3]==0,"Both farms grow with zero water and no springs"'),(' m.Fort.harvest(m,a,springs(m)[0],12)\n',''),('A held rich spring irrigates additional farms','Empty fields replenish without a spring'),('check(not other.wet and other.crop==20,"Earlier farms get irrigation first")','check(m.banks[t][3]==3 and field.crop==20 and other.crop==20,"Harvest never spends stored water")'),('check([a.job,b.job].has(home.id) and (m.u[a.job].k=="water" or m.u[b.job].k=="water"),"Automatic workers cover food and local water")','check([a.job,b.job].has(home.id) and [a.job,b.job].has(-1),"Automatic staffing needs only one farmer")'),((' m=Match.new()\n P.update(m,0)\n for worker in [m.u[10],m.u[13]]:', 'func full_city():'),''' m=Match.new()
 m.banks[0][3]=0
 var spring=springs(m)[0]
 var worker=m.u[10]
 worker.job=spring.id
 worker.manual=true
 P.update(m,0)
 check(worker.job==spring.id and P.farming(m,m.u[13]),"Farming leaves the spring crew in place")

'''),(' check(P.next_farm(m,t)=="Claim a spring","Placement warns before building beyond irrigation")',' m.banks[t]=[0,45,0,0]'),((' check(not field.staffed and field.pause','func _initialize():'),''' check(field.staffed and home.staffed and m.banks[t]==[0,0,0,0],"Both farms staffed with wood as the sole build cost")
 var spring=springs(m)[0]
 m.Fort.harvest(m,workers[0],spring,10)
 m.clock=tow.harvest_at
 P.update(m,t)
 spring.claim_end=m.clock
 var carrier=workers.filter(func(b):return b.job==field.id)[0]
 carrier.p=field.p
 m.Vale.work(m,carrier,.05,4.)
 m.clock=tow.harvest_at
 P.update(m,t)
 check(tow.claims==0 and field.crop==20 and home.crop==20 and carrier.cargo==20,"Losing a spring keeps farms growing and cargo intact")
 carrier.p=carrier.drop
 m.Vale.work(m,carrier,.05,4.)
 check(tow.delivered==20,"Harvest reaches the granary without water")
 carrier.hp=0
 P.update(m,t)
 check(not field.staffed and home.staffed,"Only the lost carrier needs replacement")
 var replacement=m.spawn("villager",t,p)
 P.update(m,t)
 check(field.staffed and replacement.job==field.id,"Automatic replacement after a lost farmer")

'''))
p=Path('README.md')
s=p.read_text().replace('Capturing water lets your population grow and supports irrigation.','Staff captured springs to raise the population cap.').replace('Canals save one water per irrigated plot each cycle and add 25% food on delivery','Granaries add 25% food on delivery').replace('25 with Canals','25 with Granaries').replace('After essential farm and water jobs are covered','After farm jobs are covered').replace('population capacity, irrigation and grain delivery','population capacity and grain delivery')
s=s[:s.index('- **Irrigation.**')]+ '- **Harvest.** Every 12 seconds, each empty field grows one load. Farms use no water and need no spring claims. Uncollected grain stays in the field until pickup.\n'+s[s.index('- **Workers.** If a field'):]
p.write_text(s)
