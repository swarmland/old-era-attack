import re
p='match.gd'
s=open(p).read()
def part(a,b,n=1):
 i=s.index(a,s.index('func tick'))
 return ''.join(l[n:] for l in s[i:s.index(b,i)].splitlines(True))
start=s.index(' if clock>=income:',s.index('func tick'))
economy=part(' if clock>=income:', ' # Turn off the central',0)
plan=part(' # Turn off the central','  if a.life>0:',0)
setup=part('  if a.life>0:', '  if hero:\n').replace('continue','return')
hero=part('   if a.target>=0','   if channel(a,dt)',2)
turn=part('  if a.k in ["dragon","whelp"]:', '  var dest =').replace('continue','return')
villager=part('  if a.k=="villager":','  var directed').replace('continue','return')
intent=part('  var dest =','  if hero and not player and a.role==2')+part('  var directed','  var enemy =')
heal=part('   var injured=null','  if a.k=="villager":',2)
select=part('  var enemy =','  var crossing=false')
cross=part('  var crossing=false','  if enemy:\n')
skill=part('    if a.role==0:', '   if gap<=s[2]',3).replace('if enemy.hp<=0: continue','if enemy.hp<=0: return gap')
attack=part('    var dir = enemy.p-a.p','   if (not player and (not runner',3)
chase=part('   if (not player and (not runner','  if hero and not player and a.role!=3:',1)
dodge=part('   for strike in strikes:', '  if speed>0 and',2)
def names(code):
 code=re.sub(r'(?<!\.)\b(dest|runner|escort|rallying|mission|guarding|clearing|hunting|raiding|directed|crossing)\b',r'plan.\1',code)
 return code.replace('var plan.','plan.').replace('plan.dest','plan.destination').replace('s[2]','stats[2]').replace('s[3]','stats[3]').replace('s[4]','stats[4]')
intent=names(intent).replace(' plan.guarding=false\n','').replace(' plan.raiding=false\n','')
select=names(select).replace('and fort.ready','and crowns[a.t].fort.ready')
cross=names(cross).replace(' plan.crossing=false\n','')
dodge=dodge.replace('   dest=strike.p+away*(strike.r+a.r+.4)\n   break','   return strike.p+away*(strike.r+a.r+.4)')
out=s[:start]+''' update_economy()
'''+plan+'''  tick_unit(a,dt)
 reset_index()

func update_economy():
'''+economy+'''
func update_hero(a,dt):
'''+hero+''' return channel(a,dt)

func tick_unit(a,dt):
'''+setup+''' if hero and update_hero(a,dt): return
'''+turn.replace('var s =','var stats =').replace('s[3]','stats[3]').replace('s[1]','stats[1]')+villager+''' if hero and not player and a.role==2 and a.cd[0]<=0 and a.mana>=20:
  heal_lowest_ally(a)
 var plan=plan_turn(a,hero,player)
 var enemy=select_target(a,stats,plan,hero,player)
 if plan.raiding: enemy=approach_gate(a,plan,enemy)
 if enemy:
  var gap=a.p.distance_to(enemy.p)-enemy.r
  if hero and not player:
   gap=use_bot_skills(a,enemy,gap,plan)
   if enemy.hp<=0: return
  if gap<=stats[2] and a.wait<=0: basic_attack(a,enemy,stats,hero)
'''+names(chase)+''' if hero and not player and a.role!=3:
  plan.destination=avoid_strikes(a,plan.destination)
 if speed>0 and (not player or a.role in [0,3]): walk(a,plan.destination,dt,speed)

func heal_lowest_ally(a):
'''+heal+'''
# Tactical decisions last one turn. They never enter the replicated unit state.
class TurnPlan:
 var destination:Vector2
 var guarding=false
 var directed=false
 var runner=false
 var escort=false
 var rallying=false
 var mission
 var hunting=false
 var raiding=false
 var clearing=false
 var crossing=false

func plan_turn(a,hero:bool,player:bool) -> TurnPlan:
 var plan=TurnPlan.new()
'''+intent+''' return plan

# Keep spawn-order tie breaking. Only test sight lines for candidates
# that beat the current score.
func select_target(a,stats,plan:TurnPlan,hero:bool,player:bool):
'''+select+''' return enemy

func approach_gate(a,plan:TurnPlan,enemy):
'''+cross.replace('if plan.raiding and not','if not')+''' return enemy

func use_bot_skills(a,enemy,gap,plan:TurnPlan):
'''+names(skill)+''' return gap

func basic_attack(a,enemy,stats,hero:bool):
'''+names(attack)+'''
func avoid_strikes(a,dest:Vector2) -> Vector2:
'''+dodge+''' return dest
'''
open(p,'w').write(out)
