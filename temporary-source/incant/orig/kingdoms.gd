extends RefCounted
const Roster=preload("res://roster.gd")
const Fort=preload("res://stronghold.gd")

const NAMES=[Roster.RACES[0],Roster.RACES[1],Roster.RACES[2]]
const COLORS=Roster.COLORS
const SPECIALISTS=["Vanguard","Ranger","Breaker"]
const SPECIALTY=["soldier","archer","siege"]
const ECONOMY=["Gold miners carry 9 gold instead of 6.","Woodcutters carry 9 wood instead of 6.","Quarries yield 9 stone instead of 6."]
const ARMY=["Vanguard infantry move 25% faster and hit 35% harder.","Rangers move 15% faster and fire from 2 m farther away.","Breakers and towers deal 30% more damage."]
const GROUPS=["All","Line","Ranged","Riders"]

static func create(t):
 var goal=Fort.point(1-t,88.)
 return {town=preload("res://population.gd").create(),fort=Fort.create(),race=t,locked=false,orders=[goal,goal,goal,goal],guard=[false,false,false,false]}

static func group(k):
 match k:
  "soldier","treant": return 1
  "archer","siege": return 2
  "scout","cavalry": return 3
 return 0

static func yield_for(race,site):
 return 9 if race==site else 6

static func specialist(a,race):
 return a.job!=-2 and a.k==SPECIALTY[race]

static func stats(a,race,base):
 if not specialist(a,race) and not (race==Roster.Race.DWARF and a.k=="tower"): return base
 var result=base.duplicate()
 match race:
  Roster.Race.HUMAN:
   result[1]*=1.25
   result[3]*=1.35
  Roster.Race.ELF:
   result[1]*=1.15
   result[2]+=2
  Roster.Race.DWARF:
   result[3]*=1.30
 return result

static func name_of(k,race):
 if k==SPECIALTY[race]: return SPECIALISTS[race]
 return "University" if k=="academy" else k.capitalize()

static func set_order(crown,index,point,defend):
 for j in 4:
  if index==0 or index==j:
   crown.orders[j]=point
   crown.guard[j]=defend
