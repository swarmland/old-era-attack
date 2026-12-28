extends SceneTree
const Match=preload("res://match.gd")

# Warrior, Shooter, Wizard, King. Every pairing also plays on opposite sides.
const PAIRS=[
 ["0000","1111"],["2222","3030"],["3101","0212"],["1020","2131"],
 ["0122","3201"],["2011","1132"],["3230","1021"],["0110","2202"],
 ["1221","3012"],["2132","0100"],["3020","1211"],["0202","2120"],
 # Second set with equal appearances of every race within its role.
 ["0120","1201"],["1212","2030"],["2001","3122"],["3130","0211"],
 ["0222","1000"],["1011","2132"],["2100","3221"],["3232","0010"],
 ["0021","1102"],["1110","2231"],["2202","3020"],["3031","0112"]]

func play(pair,swap):
 var m=Match.new()
 for t in 2:
  var roles=PAIRS[pair][t^swap]
  for role in 3: m.u[4*t+role].lineage=int(roles[role])
  m.claim_crown(t,int(roles[3]))
 var deaths=[0,0,0,0,0,0,0,0]
 var shrines=[0,0]
 var captured=-1
 var first=-1
 var last=0
 var first_palace=-1
 for step in 9000:
  m.tick(.05)
  m.effects.clear()
  if m.shrine.owner!=-1 and captured!=m.shrine.round:
   captured=m.shrine.round
   shrines[m.shrine.owner]+=1
  for id in 8:
   if m.u[id].hp<=0 and not (last & (1<<id)):
    deaths[id]+=1
    if first<0: first=1-m.u[id].t
   if m.u[id].hp<=0: last|=1<<id
   else: last &= ~(1<<id)
  if first_palace<0 and (not m.has(0,"palace") or not m.has(1,"palace")): first_palace=roundi(m.clock)
  if m.winner>=0: break
 var levels=[]
 for id in [0,2,4,6]: levels.append(m.u[id].level)
 print("RESULT ",JSON.stringify({pair=pair,swap=swap,winner=m.winner,seconds=roundi(m.clock),first=first,breach=first_palace,deaths=deaths,shrines=shrines,levels=levels,west=PAIRS[pair][swap],east=PAIRS[pair][1-swap]}))
 return m.winner>=0

func _initialize():
 var args=OS.get_cmdline_user_args()
 var ok=true
 for i in PAIRS.size():
  if args and i!=int(args[0]): continue
  for side in 2:
   if not play(i,side): ok=false
 quit(0 if ok else 1)
