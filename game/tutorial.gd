extends RefCounted
const Cmd=preload("res://sim/commands.gd")
const Roster=preload("res://sim/roster.gd")
const Loadouts=preload("res://sim/loadouts.gd")

enum { MAP, WATER, INSPECT, MOVE, FIRST, SECOND, SPECIAL, BACKUP, DONE }
const SKILLS=[
 [Cmd.SECONDARY,Cmd.PRIMARY,Cmd.THIRD],
 [Cmd.THIRD,-1,Cmd.RELOAD],
 [Cmd.SECONDARY,Cmd.PRIMARY,Cmd.ULTIMATE],
 [-1,-1,-1]
]
var step=MAP
var origin:Vector2
var distance=0.
var water_seen=false
var inspected=false
var skipped=0

func _init(position):
 origin=position

func paused():
 return step<=INSPECT

func map_changed(open,water):
 if step>WATER: return
 if open:
  step=WATER
  if water: water_seen=true
 elif water_seen: step=INSPECT
 else: step=MAP

func inspect(hud,p:Vector2):
 if step!=INSPECT: return
 for i in 4:
  if hud.inspect_box(i).has_point(p):
   inspected=true
   return

func movement(a,focus):
 if step!=MOVE or a.hp<=0: return
 var point=focus if a.role==Roster.KING else a.p
 distance=point.distance_to(origin)
 if distance>=2.: step=FIRST

func farm(sim,team):
 for b in sim.u.values():
  if b.k=="farm" and b.t==team and b.hp>0: return b
 return null

func slot(role):
 if step<FIRST or step>SPECIAL: return -1
 return SKILLS[role][step-FIRST]

# Practice grants just enough XP to teach each required unlock.
func prepare(sim,a):
 var i=slot(a.role)
 if not Roster.click_hero(a.role) or i<0 or a.ranks[i]>0: return
 var needed=maxi(sim.Progress.gate(a,i),a.level+int(a.points==0))
 if needed>a.level: sim.reward(a,0,(needed-a.level)*100-a.xp)

func shot(a,fire,previous_wait):
 if step==SECOND and a.role==Roster.SHOOTER and fire and a.wait>previous_wait:
  step=SPECIAL

# Only credit a command after the simulation accepted the requested action.
func command(sim,a,i,p,old_cd,old_call,accepted):
 if step==BACKUP:
  if i==Cmd.BACKUP and a.call_ready>old_call: step=DONE
  return
 if step<FIRST or step>SPECIAL: return
 if a.role==Roster.KING:
  if not accepted: return
  match step:
   FIRST:
    if i==Cmd.AUTO_GATHER: step=SECOND
   SECOND:
    if i>=Cmd.ADVANCE and i<Cmd.DEFEND: step=SPECIAL
   SPECIAL:
    if i in [Cmd.GATHER,Cmd.GATHER_ONE] and sim.Pop.field_at(sim,a.t,p): step=BACKUP
  return
 if a.role==Roster.SHOOTER and step==SPECIAL:
  if i==Cmd.RELOAD and a.loading>0: step=BACKUP
  return
 if a.role==Roster.WIZARD: return
 if i!=slot(a.role) or i<0 or a.cd[i]<=old_cd[i]: return
 if step==FIRST and a.role==Roster.SHOOTER and not a.scope: return
 step+=1

func released(a,spell):
 if spell.slot!=slot(Roster.WIZARD) or a.cd[spell.slot]<=0: return
 if step==SECOND and spell.q!=a.p: return
 step+=1

# Each card has a key, an action and one explanation.
func prompt(a,sim):
 var role=a.role
 match step:
  MAP:
   return ["M","Open the tactical map","Check the four assault goals. Destroy the keep or defeat the King."]
  INSPECT:
   if inspected: return ["F1","Release F1 to start","Use F1 anytime to check an unfamiliar icon."]
   if role==Roster.KING: return ["F1","Inspect a training order","Hold F1 over a unit to see its cost and requirements."]
   if role==Roster.SHOOTER: return ["F1","Hold F1 and inspect your equipment","Hover over one of the four numbered slots."]
   return ["F1","Hold F1 and hover over a skill","The four glowing icons show effects and cooldowns."]
  MOVE:
   match role:
    Roster.WARRIOR,Roster.WIZARD: return ["LMB","Left click the gold ring to move","Click an enemy to chase and attack. Scroll to zoom."]
    Roster.KING: return ["WASD","Pan across your city","Scroll to zoom. Space returns to your King."]
    _: return ["WASD","Move a few steps","Turn with the mouse and follow the road out of town."]
  FIRST,SECOND,SPECIAL:
   return role_prompt(a,sim)
  BACKUP:
   if a.call_ready>sim.clock: return ["V","Call for backup in %ds"%ceili(a.call_ready-sim.clock),"Rally and backup share a cooldown."]
   if not sim.Bots.helper_for(sim,a): return ["V","Wait for a free ally","Try again when another hero is available."]
   return ["V","Call an ally to your side","An AI teammate will escort you for %d seconds."%sim.Bots.DURATION]
 var next=preload("res://hud/objective_guide.gd").plan(sim,a).action
 return ["Enter","Ready for battle" if not skipped else "Practice finished",next+". Press M to check your team's progress."]

func role_prompt(a,sim):
 var role=a.role
 var i=slot(role)
 if role==Roster.KING:
  if step==FIRST:
   if not sim.has(a.t,"villager"): return ["1","Train a villager","You need 10 food, 20 gold and a free slot."]
   return ["G","Start gathering resources","N selects a villager. Right-click a resource or farm."]
  if step==SECOND: return ["E","Aim down the road and send your army","Drag to select troops. Right-click to move. Esc clears selection."]
  if not farm(sim,a.t): return ["Y","Place a farm beside the castle","Choose open ground outside the walls."]
  if not sim.has(a.t,"villager"): return ["1","Train a villager","A farmer carries grain back to the castle."]
  return ["Q","Check the marked farm with Q","One farmer delivers automatically. Q fills an empty job."]
 if role==Roster.SHOOTER and a.weapon in sim.Gear.BOMBS: return ["5","Equip the Swift pistol","Switch with 1–9, the wheel or Q."]
 if role==Roster.SHOOTER and step==SPECIAL:
  if a.ammo[a.weapon]==sim.Shooter.CAPACITY[a.weapon]: return ["LMB","Fire a practice shot","Then press R to recharge."]
  return ["R","Reload your weapon","Switch with 1–9 or the wheel. Q returns to the last slot."]
 if i<0: return ["LMB","Hold left click for a practice shot","Aim down the road. Right click switches zoom."]
 var key="RMB" if role==Roster.SHOOTER else ["Q","E","F","R"][i]
 var name=Loadouts.skill(role,a.lineage,i)
 if Roster.click_hero(role) and not a.ranks[i]:
  return ["Ctrl+"+key,"Learn "+name,"Click the + on the skill or press Ctrl + "+key+". Practice grants XP for each lesson."]
 var detail=Loadouts.description(role,a.lineage,i)
 if a.cd[i]>0: return [key,"%s ready in %.1fs"%[name,a.cd[i]],detail]
 if role==Roster.WIZARD and a.spell:
  return ["Space","Finish casting","Space cancels. Channels spend mana on the first pulse."]
 if role==Roster.WIZARD and a.mana<sim.Wizard.COST: return [key,"Wait for %d mana"%sim.Wizard.COST,"Basic hits restore 4 mana."]
 if role==Roster.WIZARD:
  if sim.Arcana.human(a):
   if i==0: return ["Shift Q","Practice self-healing","Q on terrain drains both teams. Press Q again to send the orb to allies."]
   if i==3: return ["R","Raise a mountain","Hold right click to preview the peak. Press R again to collapse it."]
  if sim.Wizard.Forest.elf(a):
   if i==1: return ["E","Draw roots on open ground","Hold E to outline a patch, then release. Stay for 5s while the trees grow."]
   if i==3: return ["R","Awaken your new trees","Hold right click to preview the forest, then aim R at the grove."]
  if a.lineage==Roster.Race.DWARF and i==3:
   return ["R","Raise a Citadel on open ground","Hold right click to preview. Hit walls with Q to spread healing or E to stun."]
  if a.lineage==Roster.Race.ORC and i==3:
   return ["R","Trap a group in Thunder Cage","Hold right click to preview. Block the escape route and aim E into the storm."]
  if i==0: return ["Shift Q","Cast %s on yourself"%name,detail]
  if i==3: return ["R","Hold right click to preview, then cast","Aim for open ground. "+detail]
  return [key,"Aim the ground circle and cast "+name,detail]
 if role==Roster.SHOOTER:
  if i==2: return ["RMB","Right click to zoom in","Move the mouse to aim. Ctrl crouches and Space jumps."]
  return [key,"Use "+name,detail]
 return [key,("Aim down the road and use " if i==1 else "Use ")+name,detail]
