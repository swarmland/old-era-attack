extends SceneTree

const Match=preload("res://sim/match.gd")
const Roster=preload("res://sim/roster.gd")
const Loadouts=preload("res://sim/loadouts.gd")
var failures=0

func check(ok:bool,label:String):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func check_slots():
 var sim=Match.new()
 check(Roster.SIZE==8 and Roster.king(0)==3 and Roster.king(1)==7,"Stable wire seats")
 check(Roster.members(0)==[0,1,2,3] and Roster.heroes(1)==[4,5,6],"Team and field hero iteration")
 check(not Roster.allies(-1,0) and not Roster.allies(8,8),"Invalid slots never share a team")
 for id in 8:
  var a=sim.u[id]
  check(Roster.slot(a.t,a.role)==id and Roster.role(id)==a.role and Roster.team(id)==a.t,"Spawn and seat agree %d"%id)
  for other in 8:
   if Roster.allies(id,other)!=(a.t==sim.u[other].t):
    check(false,"Team routing mismatch %d/%d"%[id,other])
 for slot in [-1,8]:
  check(not Loadouts.take_seat(sim,slot,0),"Reject invalid seat %d"%slot)

func check_role(role:int):
 var total=[4,3,4,3][role]
 check(Loadouts.count(role)==total,"Lineage count for "+Roster.ROLES[role])
 var id=Roster.slot(1,role)
 for race in total:
  var sim=Match.new()
  var a=sim.u[id]
  var title=Loadouts.TITLES[role][race]
  check(not Loadouts.take_seat(sim,id,-1) and not Loadouts.take_seat(sim,id,total),"Reject invalid lineage before "+title)
  check(Loadouts.take_seat(sim,id,race) and Loadouts.lineage(sim,a)==race and sim.humans.has(id),"Claim "+title)
  check(not Loadouts.take_seat(sim,id,race),"Reject duplicate seat for "+title)
  for i in 4:
   var skill=Loadouts.skill(role,race,i)
   var duration=Loadouts.cooldown(role,race,i)
   if role==Roster.KING:
    check(skill.is_empty() and duration==0 and Loadouts.description(role,race,i).is_empty(),title+" has no active skills")
    continue
   check(not skill.is_empty() and duration>0 and not Loadouts.description(role,race,i).is_empty(),title+" ability "+skill)
  a.hp=42
  sim.Bots.handoff(sim,id,false)
  check(Loadouts.take_seat(sim,id,(race+1)%total) and Loadouts.lineage(sim,a)==race and a.hp==42 and sim.notices.has(id),"Replacement inherits "+title)

func _initialize():
 check_slots()
 for role in Roster.TEAM_SIZE: check_role(role)
 quit(failures)
