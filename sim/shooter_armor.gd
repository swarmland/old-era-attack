extends RefCounted
# Inventory stores the four unique pieces. Boots keep their separate rank.
const Cmd=preload("res://sim/commands.gd")
enum { HELMET, VEST, BRACELET, GLOVES }
const NAMES=["Helmet","Body armor","Ward bracelet","Combat gloves"]
const PRICE=[60,60,60,100]
const HEALTH=[200,750,200,200]
const MAGIC_RESIST=.30
const CRITICAL_RESIST=.50
const BONUS=["−50% crit bonus","+750 HP","−30% magic","2-hit charge"]
const HELP=[
 "Halves extra damage from headshots. Normal hits are unchanged.",
 "Adds 750 current and maximum HP.",
 "Reduces damage from Wizards by 30%.",
 "Charge your lineage trait in two hits instead of three."]

static func price(a,index):
 if a.items.size()>=Cmd.ITEM_LIMIT or NAMES[index] in a.items: return -1
 return PRICE[index]

static func purchase(sim,a,index):
 var cost=price(a,index)
 if cost<0: return
 if a.gold<cost: return sim.note(a,"Need %d gold"%cost)
 a.gold-=cost
 a.cap+=HEALTH[index]
 a.hp+=HEALTH[index]
 Cmd.equip(a,NAMES[index])
 if index==GLOVES: a.charge=mini(a.charge,1)
 sim.note(a,NAMES[index]+" equipped")
 return true
