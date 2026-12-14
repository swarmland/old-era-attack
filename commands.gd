extends RefCounted
const Invest=preload("res://investments.gd")
const Roster=preload("res://roster.gd")
const Production=preload("res://production.gd")

# Stable command numbers shared by keyboard, HUD, AI and multiplayer.
# The first four slots are also indices into each hero's cooldown array.
enum {
 PRIMARY=0, SECONDARY=1, THIRD=2, ULTIMATE=3,
 POWER=5, VITALITY=6, BLAST=7, STRENGTH=8, FORTITUDE=9,
 MOVE=10, RECALL=11, GATHER_ONE=12, AUTO_GATHER=13, BACKUP=14, RALLY=15, RESCUE=16,
 FROST=17, PURIFY=18, SHATTER=19,
 TRAIN=20, BUILD=26, ADVANCE=30, DEFEND=34, REINFORCE=38, FARM=39,
 EQUIP=40, LAST_WEAPON=44, NEXT_WEAPON=45, PREV_WEAPON=46, RELOAD=47, JUMP=48,
 SHIPBUILDING=49, WARSHIP=50, TRANSPORT=51, SAIL=52, BOARD=53,
 GATHER=54, HOME_GUARD=55, CANCEL_CAST=56,
 EMBER_TONIC=57, OAK_TONIC=58, GALE_TONIC=59, MEND=60,
 TRAIN_SKILL=61, RELIC=65, FORGE=71,
 SELECT=75, BUY_GUN=84, SUPPLY=93, TUNE=102, SWIFT_ARMOR=111, PRONE=112, SQUAD=113, INVEST=114,
}
# The Shooter uses the first talent key for a fourth shop item.
const PRISM=STRENGTH
const FARM_INDEX=Production.FARM
const ITEM_COST=60
const ITEM_LIMIT=4
const BLAST_RADIUS=.85
const FORTITUDE_HP=260
const LEVEL_HP=200
const SHOOTER_GEAR_HP=200

const ITEMS=["Power","Vitality","Blast"]
const BOT_BUILDS=[
 [VITALITY,POWER,BLAST,VITALITY],
 [POWER,PRISM,VITALITY,POWER],
 [POWER,VITALITY,BLAST,POWER]
]

static func level_percent(role:int) -> int:
 return 2 if role==Roster.WARRIOR else 7

static func strength_percent(role:int) -> int:
 return 5 if role==Roster.WARRIOR else 7

static func equip(a,item:String):
 a.items.append(item)
 if a.role==Roster.SHOOTER:
  a.cap+=SHOOTER_GEAR_HP
  a.hp+=SHOOTER_GEAR_HP

static func power_percent(items) -> int:
 return 10 if "Power" in items else 20

static func vitality_hp(items) -> int:
 return 320 if "Vitality" in items else 550


static func production(index:int) -> int:
 if index==FARM_INDEX: return FARM
 if index<0 or index>=FARM_INDEX: return -1
 return TRAIN+index

static func production_index(action:int) -> int:
 if action==FARM: return FARM_INDEX
 if action<TRAIN or action>=ADVANCE: return -1
 return action-TRAIN

static func march(group:int,defend:bool) -> int:
 if group<0 or group>=DEFEND-ADVANCE: return -1
 return (DEFEND if defend else ADVANCE)+group

static func is_march(action:int) -> bool:
 return action>=ADVANCE and action<REINFORCE

static func shows_target(action:int,king:bool) -> bool:
 if action==MOVE: return true
 if not king: return false
 return action in [GATHER,GATHER_ONE,FARM] or (action>=BUILD and action<REINFORCE)

# Authorize the action family here. The match still decides whether the
# character can afford, reach or cast the requested action on this tick.
static func allowed(role:int,action:int) -> bool:
 if role<0 or role>=Roster.TEAM_SIZE: return false
 if action>=SELECT and action<=PRONE: return role==Roster.SHOOTER
 if action>=EQUIP and action<=JUMP: return role==Roster.SHOOTER
 if role==Roster.SHOOTER and action in [PRIMARY,SECONDARY]: return false
 if action>=PRIMARY and action<=ULTIMATE: return role!=Roster.KING
 if action==RECALL: return role!=Roster.KING
 if action in [BACKUP,RALLY]: return true
 if action in [CANCEL_CAST,MEND] or (action>=FROST and action<=SHATTER): return role==Roster.WIZARD
 if action==RESCUE: return role!=Roster.KING
 if action==MOVE: return Roster.click_hero(role)
 if action>=TRAIN_SKILL and action<FORGE+ITEM_LIMIT: return Roster.click_hero(role)
 if role==Roster.KING:
  if action>=INVEST and action<INVEST+Invest.OFFERS.size()*Invest.DISCOUNTS: return true
  if action==SQUAD or (action>=SHIPBUILDING and action<=BOARD): return true
  return action in [GATHER,GATHER_ONE,AUTO_GATHER,REINFORCE,HOME_GUARD] or production_index(action)>=0 or is_march(action)
 if action>=EMBER_TONIC and action<=GALE_TONIC: return true
 if action>=POWER and action<=BLAST: return true
 if role==Roster.SHOOTER: return action==PRISM
 return action in [STRENGTH,FORTITUDE]
