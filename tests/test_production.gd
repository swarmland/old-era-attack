extends SceneTree
const Match=preload("res://sim/match.gd")
const Production=preload("res://sim/production.gd")
const Cmd=preload("res://sim/commands.gd")
const Roster=preload("res://sim/roster.gd")
# Independent fixtures for the existing city economy and shortcut order.
const KINDS=["villager","soldier","archer","scout","cavalry","siege","armory","stable","academy","tower","farm"]
const PRICES=[20,30,35,25,60,80,65,70,100,55,45]
var failures=0

func check(ok:bool,label:String):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func state(m):
 return hash([m.banks,m.u,m.crowns,m.serial,m.muster_index,m.effects])

func purchase(t,index):
 var m=Match.new()
 var id=Roster.king(t)
 var name=Roster.TEAMS[t]+" "+KINDS[index]
 var action=Cmd.production(index)
 var p=m.Fort.point(0,82,-18)*(1-2*t)
 for building in ["armory","stable","academy"]: m.spawn(building,t,Vector2.ZERO)
 m.crowns[t].fort.ready=true
 var currency=0 if index<6 else 1
 var stone=20 if index in [5,8,9] else 0
 m.banks[t]=[0,0,stone,55]
 m.banks[t][currency]=PRICES[index]-1
 var before=state(m)
 m.command(id,action,p)
 check(state(m)==before and not Production.affordable(m.banks[t],index),name+" rejects insufficient funds")
 m.banks[t][currency]+=1
 if stone:
  m.banks[t][2]-=1
  before=state(m)
  m.command(id,action,p)
  check(state(m)==before and m.notices[id][0]=="Need more stone",name+" checks secondary cost")
  m.banks[t][2]+=1
 var serial=m.serial
 var food=m.crowns[t].town.food
 var people=m.Pop.census(m,t)
 check(Production.affordable(m.banks[t],index) and not Production.hint(m,t,index).is_empty(),name+" preview")
 m.command(id,action,p)
 var created=m.u[serial]
 if index>=Production.ARMORY: check(created.k=="foundation" and created.progress==0.,name+" requires labor")
 check(m.serial==serial+1 and created.get("blueprint",created.k)==KINDS[index] and m.banks[t]==[0,0,0,55],name+" exact price")
 var trained=int(index<6)
 check(m.Pop.census(m,t)==people+trained and m.crowns[t].town.food==food-10*trained,name+" direct recruitment")
 if trained:
  var poor=Match.new()
  for k in ["armory","stable","academy"]: poor.spawn(k,t,Vector2.ZERO)
  poor.crowns[t].fort.ready=true
  poor.crowns[t].town.food=9
  var snapshot=state(poor)
  check(not poor.command(id,action,p) and state(poor)==snapshot,name+" insufficient food costs nothing")

func formations():
 var m=Match.new()
 var used=[]
 for t in 2:
  m.crowns[t].town.food=100
  var supply_site=m.u.values().filter(func(b):return b.k=="water" and b.rich)[t]
  for j in 2:
   var carrier=m.spawn("villager",t,supply_site.p)
   carrier.manual=true
   carrier.job=supply_site.id
   m.Fort.harvest(m,carrier,supply_site,1)
  m.banks[t]=[1000,1000,1000,1000]
 var mirrored=true
 for i in 10:
  m.command(3,Cmd.production(Production.VILLAGER),Vector2.ZERO)
  var west=m.u[m.serial-1].home
  # Interleave a neutral spawn and a building on just one side.
  m.spawn("tree",2,Vector2(0,i))
  if i==1: m.command(7,Cmd.production(Production.ARMORY),m.Fort.point(1,82,18))
  m.command(7,Cmd.production(Production.VILLAGER),Vector2.ZERO)
  var east=m.u[m.serial-1].home
  if west!=-east or absf(west.y-m.Fort.point(0,0).y)>4. or west.x!=m.Fort.point(0,m.Fort.MUSTER).x: mirrored=false
  used.append(west.y)
 check(mirrored,"Training positions mirror despite unrelated spawns and buildings")
 check(used[0]==used[9] and used.slice(0,9).all(func(z): return used.slice(0,9).count(z)==1),"Nine distinct muster positions cycle")
 check(m.muster_index==[1,1],"Each city advances only for its own training orders")

func _initialize():
 formations()
 for t in 2:
  for index in KINDS.size(): purchase(t,index)
 quit(failures)
