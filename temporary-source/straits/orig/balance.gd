extends SceneTree
const Roster=preload("res://roster.gd")
const Match=preload("res://match.gd")
# Stop runaway simulations without imposing a time limit on live matches.
const TARGET_SECONDS=45*60
const LIMIT_SECONDS=75*60
const STEPS_PER_SECOND=20
const MAX_STEPS=LIMIT_SECONDS*STEPS_PER_SECOND

# Warrior, Shooter, Wizard, King. Every pairing also plays on opposite sides.
const PAIRS=[
 ["0000","1111"],["2222","3030"],["3101","0212"],["1020","2131"],
 ["0122","3201"],["2011","1132"],["3230","1021"],["0110","2202"],
 ["1221","3012"],["2132","0100"],["3020","1211"],["0202","2120"],
 # Second set with equal appearances of every race within its role.
 ["0120","1201"],["1212","2030"],["2001","3122"],["3130","0211"],
 ["0222","1000"],["1011","2132"],["2100","3221"],["3232","0010"],
 ["0021","1102"],["1110","2231"],["2202","3020"],["3031","0112"]]

# Vary one slot at a time. Preserve the original three-race suite's
# fixture order so historical pair IDs and side swaps stay comparable.
func control_pairs(heroes=false):
 var roles=[0,2] if heroes else [1,3]
 var backgrounds=["0000","1111","2222"]
 if not heroes: backgrounds.append("3031")
 var duels=[[0,1],[0,2],[0,3],[1,2],[1,3],[2,3]] if heroes else [[0,1],[1,2],[2,0]]
 var pairs=[]
 for role in roles:
  for base in backgrounds:
   for duel in duels:
    var pair=[]
    for race in duel:
     pair.append(base.substr(0,role)+str(race)+base.substr(role+1))
    pairs.append(pair)
 return pairs

# In rematches the policy follows the lineup across the side swap.
class Trial extends Match.Bots.SiegeRead:
 var policy:String

 func _init(mode:String):
  policy=mode

 func observe(sim,t):
  if policy=="neither": return
  super.observe(sim,t)
  if policy=="escort": threatened=false
  if policy=="intercept": escort_id=-1

# Override only the initial wake in experiments. Respawns use the live interval.
var wake=Match.Dragon.WAKE
var siege_policy="both"
var rosters=PAIRS

var wins=[0,0,0]
var lengths=[]
var total_seconds=0.
var finishes={siege=0,regicide=0,timeout=0}
var after_breach=[]
var snowballs=0
var shrine_counts=[0,0]
var peak_level=1
var role_results={}
var controlled=false

func median(samples):
 if samples.is_empty(): return null
 samples.sort()
 var mid=samples.size()/2
 if samples.size()%2: return samples[mid]
 return (samples[mid-1]+samples[mid])*.5

func record_roles(pair,winner):
 var teams=rosters[pair]
 for role in 4:
  if controlled and teams[0][role]==teams[1][role]: continue
  var key=Match.ROLES[role]
  if not role_results.has(key):
   var size=Match.Loadouts.count(role)
   role_results[key]={wins=[],appearances=[]}
   for i in size:
    role_results[key].wins.append(0)
    role_results[key].appearances.append(0)
  for side in 2:
   var race=int(teams[side][role])
   role_results[key].appearances[race]+=1
   if side==winner: role_results[key].wins[race]+=1


func play(pair,swap):
 var m=Match.new()
 m.raid.opens=wake
 for t in 2:
  var lineup=t^swap
  if siege_policy in ["neither","escort","intercept"]:
   m.siege_reads[t]=Trial.new(siege_policy)
  elif siege_policy!="both" and siege_policy!=["first","second"][lineup]:
   m.siege_reads[t]=Trial.new("neither")
  var roles=rosters[pair][lineup]
  for role in 3: m.u[Roster.slot(t,role)].lineage=int(roles[role])
  m.claim_crown(t,int(roles[3]))
 var deaths=[0,0,0,0,0,0,0,0]
 var shrines=[0,0]
 var captured=-1
 var first=-1
 var last=0
 var peak_population=[0,0]
 var breaches=[-1,-1]
 var entries=[-1,-1]
 var first_hit=[-1,-1]
 var dragons=[]
 var claim=0.
 for step in MAX_STEPS:
  m.tick(1./STEPS_PER_SECOND)
  m.effects.clear()
  if m.shrine.owner!=-1 and captured!=m.shrine.round:
   captured=m.shrine.round
   shrines[m.shrine.owner]+=1
  for id in Roster.SIZE:
   if m.u[id].hp<=0 and not (last & (1<<id)):
    deaths[id]+=1
    if first<0: first=1-m.u[id].t
   if m.u[id].hp<=0: last|=1<<id
   else: last &= ~(1<<id)
  if m.raid.until>claim:
   claim=m.raid.until
   dragons.append([roundi(m.clock),m.raid.owner])
  if step%10==0 or m.winner>=0:
   for t in 2:
    if step%200==0: peak_population[t]=maxi(peak_population[t],m.Pop.census(m,t))
    var f=m.crowns[1-t].fort
    if breaches[t]<0 and not m.Fort.living(m,f.gate): breaches[t]=roundi(m.clock)
    if first_hit[t]<0 and m.u[f.keep].hp<m.u[f.keep].cap: first_hit[t]=roundi(m.clock)
    if entries[t]<0 and breaches[t]>=0:
     for id in Roster.heroes(t):
      if m.Fort.inside(1-t,m.u[id].p): entries[t]=roundi(m.clock)
  if m.winner>=0: break
 var levels=[]
 for id in [0,2,4,6]: levels.append(m.u[id].level)
 var method="timeout"
 if m.winner>=0:
  method="regicide" if m.u[Roster.king(1-m.winner)].hp<=0 else "siege"
  var first_breach=breaches.max() if breaches.min()<0 else breaches.min()
  if first_breach>=0: after_breach.append(roundi(m.clock)-first_breach)
 finishes[method]+=1
 print("RESULT ",JSON.stringify({
  pair=pair,swap=swap,siege_policy=siege_policy,keep_hp=[roundi(m.u[m.crowns[0].fort.keep].hp),roundi(m.u[m.crowns[1].fort.keep].hp)],
  population=peak_population,famine=[m.crowns[0].town.losses,m.crowns[1].town.losses],
  food=[m.crowns[0].town.delivered,m.crowns[1].town.delivered],
  winner=m.winner,method=method,
  assault=[m.crowns[0].fort.opened,m.crowns[1].fort.opened],
  seconds=roundi(m.clock),ticks=roundi(m.clock*STEPS_PER_SECOND),research=Match.Fort.RESEARCH,first=first,gates=breaches,entries=entries,keep_hits=first_hit,
  wake=wake,dragons=dragons,guards=[m.Fort.guards(m,0),m.Fort.guards(m,1)],
  deaths=deaths,shrines=shrines,levels=levels,
  west=rosters[pair][swap],east=rosters[pair][1-swap]}))
 record_roles(pair,-1 if m.winner<0 else m.winner^swap)
 wins[2 if m.winner<0 else m.winner]+=1
 if m.winner>=0:
  lengths.append(m.clock)
  total_seconds+=m.clock
 if first>=0 and first==m.winner: snowballs+=1
 for t in 2: shrine_counts[t]+=shrines[t]
 peak_level=maxi(peak_level,levels.max())

func _initialize():
 var args=OS.get_cmdline_user_args()
 var sides=[0,1]
 var all_drafts=args.size()==1 and args[0]=="pace"
 if all_drafts:
  # Preserve the recorder's pair IDs even when the draft order changes.
  for draft in Match.Bots.LINEUPS:
   if draft not in rosters:
    push_error("Missing draft in balance fixtures: %s"%[draft])
    quit(2)
    return
  args=[]
 elif args and args[0]=="pace":
  if args.size()!=3 or args[2] not in ["0","1"]:
   push_error("Expected pace <pair index> <swap 0 or 1>")
   quit(2)
   return
  sides=[int(args[2])]
  args=[args[1]]
 elif args and args[0]=="raid":
  if args.size()!=3 or not args[1].is_valid_int() or int(args[1])<30 or int(args[1])>=LIMIT_SECONDS:
   push_error("Expected raid <initial wake seconds from 30 to %d> <pair index>"%(LIMIT_SECONDS-1))
   quit(2)
   return
  wake=float(args[1])
  args=args.slice(2)
 elif args and args[0]=="siege":
  if args.size()!=3 or args[1] not in ["neither","first","second","both","escort","intercept"]:
   push_error("Expected siege <neither|first|second|both|escort|intercept> <pair index>")
   quit(2)
   return
  siege_policy=args[1]
  args=args.slice(2)
 elif args and args[0] in ["control","heroes"]:
  controlled=true
  rosters=control_pairs(args[0]=="heroes")
  args=args.slice(1)
 if args and (not args[0].is_valid_int() or int(args[0])<0 or int(args[0])>=rosters.size()):
  push_error("Expected a matchup index from 0 through %d"%(rosters.size()-1))
  quit(2)
  return
 for i in rosters.size():
  if all_drafts and rosters[i] not in Match.Bots.LINEUPS: continue
  if args and i!=int(args[0]): continue
  for side in sides: play(i,side)
 # A timeout is censored. Never label the completed subset as the full mean.
 var mean=total_seconds/lengths.size() if not lengths.is_empty() else null
 print("SUMMARY ",JSON.stringify({tide=wins[0],ember=wins[1],timeouts=wins[2],target_seconds=TARGET_SECONDS,limit_seconds=LIMIT_SECONDS,
  completed=lengths.size(),completed_mean_seconds=mean,mean_seconds=mean if wins[2]==0 else null,median_seconds=median(lengths) if wins[2]==0 else null,
  finishes=finishes,breached_games=after_breach.size(),median_after_breach_seconds=median(after_breach),
  roles=role_results,peak_level=peak_level,shrines=shrine_counts,wins_without_first_death=snowballs}))
 quit(1 if wins[2]>0 else 0)
