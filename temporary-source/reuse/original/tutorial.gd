extends RefCounted
const Cmd=preload("res://.tmp/reuse/original/commands.gd")

enum { MAP, MOVE, FIRST, SECOND, BACKUP, DONE }
var step=MAP
var origin:Vector2

func _init(position):
 origin=position

func movement(a,focus):
 if step!=MOVE or a.hp<=0: return
 var point=focus if a.role==3 else a.p
 if point.distance_to(origin)>=2.: step=FIRST

# Check the simulation's response so blocked casts and failed calls don't count.
func command(a,i,p,old_cd,old_call):
 if step==BACKUP and a.call_ready>old_call:
  step=DONE
 elif step==FIRST:
  match a.role:
   0,2:
    if i==1 and a.cd[1]>old_cd[1]: step=SECOND
   1:
    if i==2 and a.scope: step=SECOND
   3:
    if i==Cmd.AUTO_GATHER and a.cd[0]>old_cd[0]: step=SECOND
 elif step==SECOND:
  match a.role:
   0,2:
    if i==0 and a.cd[0]>old_cd[0] and (a.role==0 or p==a.p): step=BACKUP
   3:
    if i>=Cmd.ADVANCE and i<Cmd.DEFEND and a.cd[1]>old_cd[1]: step=BACKUP

func prompt(a,sim):
 var enemy="Ember in the east" if a.t==0 else "Tide in the west"
 match step:
  MAP:
   return ["Open the tactical map","Press M to find "+enemy+".","Gather at rich sites and level up. Siege the keep or defeat the King."]
  MOVE:
   match a.role:
    0: return ["Take the road","Click the ground a few steps ahead to move.","Click an enemy to chase. You strike automatically up close."]
    3: return ["Survey your city","Hold W, A, S or D to pan away from your King.","Scroll to zoom. Press Space to center the camera again."]
    _: return ["Leave the palace","Hold W, A, S or D to move a few steps.","Turn with the mouse. Follow the road toward the river."]
  FIRST,SECOND:
   var i=1 if step==FIRST else 0
   match a.role:
    0:
     return [sim.Warrior.SKILLS[a.lineage][i],
      "Point along the road and press E to rush." if i else "Press Q to strike around you, even on empty ground.",
      sim.Warrior.DETAILS[a.lineage][i]]
    1:
     if i: return ["Look down the scope","Right-click to zoom in. Move the mouse to aim.","The scope extends your range and slows your fire."]
     return ["Take a practice shot","Aim down the road and hold the left mouse button.","Right-click again to switch back to rapid fire."]
    2:
     return [sim.Wizard.SKILLS[a.lineage][i],
      "Aim the ground circle and press E to cast." if i else "Press Shift + Q to cast on yourself." if a.mana>=20 else "Wait for 20 mana, then press Shift + Q.",
      sim.Wizard.DETAILS[a.lineage][i]]
    3:
     if i: return ["Put villagers to work","Press G to assign your workers automatically.","If you have no workers, press 1 to train a villager."]
     return ["Set a rally point","Point down the road and press E to order a march.","New troops follow your orders. Shift + E sets a guard post."]
  BACKUP:
   var action="Press V to call an AI teammate to your side."
   if a.call_ready>sim.clock: action="Press V again in %d seconds."%ceili(a.call_ready-sim.clock)
   elif not sim.Bots.helper_for(sim,a): action="Wait for an ally to return, then press V."
   return ["Call for backup",action,"Your ally will escort you for ten seconds."]
 return ["Tutorial complete","Press Enter to hide this guide. Esc opens your role guide.","Keep your King safe and push toward "+enemy+"."]
