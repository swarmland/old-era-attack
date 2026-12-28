extends SceneTree
const Match=preload("res://match.gd")
const C=preload("res://commands.gd")
const I=C.Invest
var errors=0

func check(ok,msg):
 if ok: print("PASS ",msg)
 else:
  errors+=1
  push_error(msg)

func _init():
 for t in 2: exercise(t)
 field_armor()
 quit(int(errors>0))

func exercise(t):
 var m=Match.new()
 var id=m.Roster.king(t)
 var f=m.crowns[t].fort
 var p=m.u[id].p
 var site=m.u.values().filter(func(b):return b.get("rich",false))[0]
 var payout=m.Vale.payout(m,site,t)
 m.banks[t]=[5000,3000,2000,200]
 var bank=m.banks[t]
 var first=I.action(m,f,t)
 check(not m.command(id,first,p),"University required")
 m.spawn("academy",t,p)
 check(not m.command(id,first,p),"Research required")
 f.study=m.Fort.RESEARCH
 check(not m.command(id,first+2,p),"Tiers cannot be skipped")
 check(not C.allowed(1,first) and not m.command(id-1,first,p) and bank[0]==5000,"Non-Kings cannot invest")
 f.held=3
 var quote=I.action(m,f,t)
 f.held=2
 check(not m.command(id,quote,p) and f.picks.is_empty(),"Reject stale or forged discounts")
 bank[0]=0
 check(not m.command(id,first,p) and bank[1]==3000 and bank[2]==2000,"Insufficient funds never partially debit")
 bank[0]=5000
 check(m.command(id,first,p) and f.age==1 and bank[0]==[4680,4760][t],"Apply a better price on purchase")
 check(bank[1]==[2760,3000][t] and bank[2]==[2000,1880][t],"Charge the right material")
 check(not m.command(id,first^1,p) and not m.command(id,first,p) and f.picks.size()==1,"No switching or duplicate purchase")
 check(m.Vale.payout(m,site,t)==payout+[2,0][t] and m.Pop.irrigation(f)==3-t,"Craft bonuses are exclusive")
 var farmer=m.spawn("villager",t,p)
 farmer.cargo=20
 var town=m.crowns[t].town
 var food=town.food
 m.Pop.work(m,farmer,null,.05,1.)
 check(town.food==food+[20,25][t] and farmer.cargo==0,"Canals improve only delivered grain")
 var old=m.spawn("soldier",t,p)
 check(m.command(id,first+2,p) and f.age==2,"Steel requires payment")
 var soldier=m.spawn("soldier",t,p)
 check(is_equal_approx(soldier.hp,old.hp*[1.2,1.][t]) and I.attack(f,soldier)==[1.,1.15][t],"Steel health or damage")
 f.held=0
 check(m.command(id,first+4,p) and f.picks.size()==3,"Mastery available at full price after losing sites")
 var siege=m.spawn("siege",t,p)
 check(I.attack(f,siege)==[1.25,1.][t] and I.attack(f,m.u[f.gate])==[1.,1.25][t],"Mastery separates offense from defense")
 siege.job=-2
 check(I.attack(f,siege)==1.,"Automatic engines excluded")
 var other=1-t
 var king=m.u[m.Roster.king(other)]
 var fort=m.crowns[other].fort
 fort.study=m.Fort.RESEARCH
 m.spawn("academy",other,king.p)
 m.banks[other]=[5000,3000,2000,100]
 m.humans[king.id]=true
 I.govern(m,king)
 check(fort.picks.is_empty(),"No automated spending for a human")
 m.humans.erase(king.id)
 for i in 3: I.govern(m,king)
 check(fort.picks.size()==3 and m.banks[other][0]<5000,"Bots fund all tiers from their own bank")

func field_armor():
 var m=Match.new()
 var p=Vector2.ZERO
 var hero=m.u[m.Roster.WIZARD]
 hero.p=p
 var other=m.spawn("soldier",0,p)
 var crown=m.crowns[1].fort
 var rider=m.spawn("cavalry",1,p)
 var engine=m.spawn("siege",1,p)
 var royal=m.spawn("siege",1,p)
 royal.job=-2
 var foot=m.spawn("soldier",1,p)
 check(m.army_pressure(foot,hero)==3.,"Early troop damage stays unchanged")
 m.reward(hero,0,1900)
 check(is_equal_approx(m.army_pressure(foot,hero),7./3.),"Regular troops lose bonus damage gradually after level 15")
 m.reward(hero,0,1000)
 crown.picks=[I.TOOLS,I.PLATE,I.WATCH]
 check(m.army_pressure(engine,hero)==1. and not m.heavy_armor(rider),"Defensive Mastery does not grant field armor")
 crown.picks[2]=I.ENGINES
 for b in [rider,engine,royal,foot]:
  var trained=b in [rider,engine]
  var before=b.hp
  m.hurt(hero,b,40.)
  check(is_equal_approx(before-b.hp,18. if trained else 40.),"Armor applies only to trained cavalry and siege")
  before=b.hp
  m.hurt(other,b,40.)
  check(is_equal_approx(before-b.hp,40.),"Siege works preserves troop counterplay")
  before=hero.hp
  m.hurt(b,hero,10.)
  check(is_equal_approx(before-hero.hp,10. if b==foot else 30.),"Heavy troops and royal engines retain full pressure")
