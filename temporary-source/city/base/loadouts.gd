extends RefCounted

const Roster=preload("res://.tmp/city/base/roster.gd")
const Warrior=preload("res://.tmp/city/base/warrior.gd")
const Shooter=preload("res://.tmp/city/base/shooter.gd")
const Wizard=preload("res://.tmp/city/base/wizard.gd")
const Kingdoms=preload("res://.tmp/city/base/kingdoms.gd")
const HEROES=[Warrior,Shooter,Wizard]
const TITLES=[Warrior.TITLES,Shooter.TITLES,Wizard.TITLES,["High King","Grove King","Forge King"]]
const SHOOTER_SKILLS=["Grenade","Flash","Scope"]
const SHOOTER_TIMES=[6,9,.3]
const KING_SKILLS=["Gather","March","Return"]
const KING_TIMES=[1,1,1,20]

static func count(role:int) -> int:
 return TITLES[role].size()

static func lineage(sim,a) -> int:
 return sim.crowns[a.t].race if a.role==Roster.KING else a.lineage

# A locked seat is still playable. Its first human's choice survives a handoff.
static func take_seat(sim,id:int,choice:int) -> bool:
 if not Roster.valid(id) or sim.humans.has(id): return false
 var a=sim.u[id]
 if choice<0 or choice>=count(a.role): return false
 if a.role==Roster.KING:
  sim.claim_crown(a.t,choice)
 else:
  HEROES[a.role].claim(a,choice)
 sim.Bots.handoff(sim,id,true)
 var actual=lineage(sim,a)
 if actual!=choice:
  if a.role==Roster.KING: sim.note(a,"Inherited city   ·   "+Roster.RACES[actual])
  else: sim.note(a,"Inherited "+TITLES[a.role][actual]+" "+Roster.ROLES[a.role].capitalize())
 return true

static func skill(role:int,race:int,index:int) -> String:
 match role:
  Roster.KING: return Kingdoms.POWERS[race] if index==3 else KING_SKILLS[index]
  Roster.SHOOTER: return Shooter.POWERS[race] if index==3 else SHOOTER_SKILLS[index]
  _: return HEROES[role].SKILLS[race][index]

static func cooldown(role:int,race:int,index:int) -> float:
 match role:
  Roster.KING: return KING_TIMES[index]
  Roster.SHOOTER: return Shooter.COOLDOWNS[race] if index==3 else SHOOTER_TIMES[index]
  _: return HEROES[role].TIMES[race][index]

static func description(role:int,race:int,index:int) -> String:
 match role:
  Roster.KING:
   if index==3: return Kingdoms.DECREE[race]
   return ["Assign all workers. Shift + Q sends one.","Send a group. Shift + E guards the location.","Recall the army and King."][index]
  Roster.SHOOTER:
   if index==3: return Shooter.ACTIVE_TEXT[race]
   return ["Throw a delayed area attack.","Blind enemies for three seconds.","Toggle scope. Right click also works."][index]
  _: return HEROES[role].DETAILS[race][index]
