extends RefCounted

enum { TOOLS, CANALS, PLATE, DRILL, ENGINES, WATCH }
const TIERS=["Craft age","Steel age","Mastery"]
const OFFERS=[
 {title="Harvest tools",icon="villager",effect="+2 per harvest",gold=400,wood=240,stone=0},
 {title="Canals",icon="site3",effect="−1 water, +25% food",gold=300,wood=0,stone=120},
 {title="Plate armor",icon="soldier",effect="+20% HP for new troops",gold=900,wood=0,stone=360},
 {title="Field drills",icon="archer",effect="+15% non-siege troop dmg",gold=1050,wood=540,stone=0},
 {title="Siege works",icon="siege",effect="+25% siege · Heavy armor",gold=1800,wood=960,stone=0},
 {title="Citadel watch",icon="tower",effect="+25% tower & guard damage",gold=1450,wood=0,stone=650}
]
const HERO_RESISTANCE=55
const DISCOUNTS=4

static func unlocked(sim,f):
 return mini(TIERS.size(),floori(3.*f.study/sim.Fort.RESEARCH))

static func discount(f):
 return mini(DISCOUNTS-1,f.held)

static func gold(i,claims):
 return OFFERS[i].gold*(10-claims)/10

# Each command includes the quoted discount. Losing a claim in transit
# must never make a purchase more expensive than the order the King signed.
static func action(sim,f,i):
 return sim.Cmd.INVEST+discount(f)*OFFERS.size()+i

static func reason(sim,t,i):
 var f=sim.crowns[t].fort
 var tier=i/2
 if tier<f.picks.size(): return "Already chosen"
 if tier>f.picks.size(): return "Choose "+TIERS[f.picks.size()]+" first"
 if tier>=unlocked(sim,f): return "Research required   ·   %d%%"%ceili((tier+1)*100./3.)
 if not sim.has(t,"academy"): return "Build a University   ·   9"
 var bank=sim.banks[t]
 var offer=OFFERS[i]
 var cost=gold(i,discount(f))
 if bank[0]<cost: return "Need %d more gold"%(cost-bank[0])
 if bank[1]<offer.wood: return "Need %d more wood"%(offer.wood-bank[1])
 if bank[2]<offer.stone: return "Need %d more stone"%(offer.stone-bank[2])
 return ""

static func buy(sim,king,order):
 var code=order-sim.Cmd.INVEST
 if king.role!=sim.Roster.KING or code<0 or code>=OFFERS.size()*DISCOUNTS: return false
 var t=king.t
 var f=sim.crowns[t].fort
 var i=code%OFFERS.size()
 var error=reason(sim,t,i)
 if code/OFFERS.size()>discount(f): error="Site lost   ·   Review the new price"
 if error!="":
  sim.note(king,error)
  return false
 var bank=sim.banks[t]
 bank[0]-=gold(i,discount(f))
 bank[1]-=OFFERS[i].wood
 bank[2]-=OFFERS[i].stone
 f.picks.append(i)
 f.age=mini(2,f.picks.size())
 sim.announce(TIERS[i/2]+"   ·   "+OFFERS[i].title,t)
 return true

static func attack(f,a):
 if a.k=="tower" or a.has("royal"): return 1.25 if WATCH in f.picks else 1.
 if a.k=="siege": return 1.25 if a.job!=-2 and ENGINES in f.picks else 1.
 if a.k in ["soldier","archer","scout","cavalry"] and not a.has("summoner") and DRILL in f.picks: return 1.15
 return 1.

static func govern(sim,king):
 var t=king.t
 var f=sim.crowns[t].fort
 if sim.humans.has(king.id) or f.picks.size()>=unlocked(sim,f): return
 var bank=sim.banks[t]
 var prefer=[bank[3]<90 or sim.crowns[t].town.food<sim.Pop.census(sim,t),sim.crowns[t].race==1,f.alarm>sim.clock]
 var first=2*f.picks.size()+int(prefer[f.picks.size()])
 for i in [first,first^1]:
  if bank[0]<gold(i,discount(f))+40 or reason(sim,t,i)!="": continue
  buy(sim,king,action(sim,f,i))
  return
