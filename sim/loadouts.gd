extends RefCounted

const Roster=preload("res://sim/roster.gd")
const Warrior=preload("res://sim/warrior.gd")
const Shooter=preload("res://sim/shooter.gd")
const Wizard=preload("res://sim/wizard.gd")
const HEROES=[Warrior,Shooter,Wizard]
const TITLES=[Warrior.TITLES,Shooter.TITLES,Wizard.TITLES,["High King","Grove King","Forge King"]]
const SHOOTER_SKILLS=["Grenade","Flash","Scope"]
const SHOOTER_TIMES=[6,9,.3]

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
  if a.role==Roster.WIZARD and not a.claimed and a.lineage!=choice:
   # Cancelling Destruction can bank an orb. Discard it only on a school change.
   Wizard.cancel(sim,a)
   for key in ["orb","orb_end","arcane_end"]: a.erase(key)
  HEROES[a.role].claim(a,choice)
 sim.Bots.handoff(sim,id,true)
 var actual=lineage(sim,a)
 if actual!=choice:
  if a.role==Roster.KING: sim.note(a,"Inherited city   ·   "+Roster.RACES[actual])
  else: sim.note(a,"Inherited "+TITLES[a.role][actual]+" "+Roster.ROLES[a.role].capitalize())
 return true

static func skill(role:int,race:int,index:int) -> String:
 match role:
  Roster.KING: return ""
  Roster.SHOOTER: return Shooter.POWERS[race] if index==3 else SHOOTER_SKILLS[index]
  _: return HEROES[role].SKILLS[race][index]

static func cooldown(role:int,race:int,index:int) -> float:
 match role:
  Roster.KING: return 0.
  Roster.SHOOTER: return Shooter.COOLDOWNS[race] if index==3 else SHOOTER_TIMES[index]
  _: return HEROES[role].TIMES[race][index]

static func summary(role:int,race:int,index:int) -> String:
 if role==Roster.WARRIOR:
  return (Warrior.SHORT_FRONT if race in [0,3] else Warrior.SHORT_SHADE)[index]
 return description(role,race,index)

static func description(role:int,race:int,index:int) -> String:
 match role:
  Roster.KING: return ""
  Roster.SHOOTER:
   if index==3: return Shooter.ACTIVE_TEXT[race]
   return ["Throw a delayed area attack.","Blind enemies for three seconds.","Right click toggles focus or rifle zoom."][index]
  _: return HEROES[role].DETAILS[race][index]
