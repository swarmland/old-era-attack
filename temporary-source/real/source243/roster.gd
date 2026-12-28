extends RefCounted

# Slot order is part of the wire format. The first eight spawned units own
# these IDs for the whole match, including during bot and player handoffs.
enum { WARRIOR, SHOOTER, WIZARD, KING }
enum Race { HUMAN, ELF, DWARF, ORC }
const TEAMS=["Tide","Ember"]
const ROLES=["warrior","shooter","wizard","king"]
const TEAM_SIZE=KING+1
const SIZE=TEAM_SIZE*2
# Keep heroes legible alongside ordinary infantry without dwarfing a mounted rider.
const HERO_SCALE=1.1
const RACES=["Humans","Elves","Dwarves","Orcs"]
const COLORS=[Color("ffcb69"),Color("82e8ae"),Color("ffa374"),Color("d7a0ff")]

static func valid(id:int) -> bool:
 return id>=0 and id<SIZE

static func slot(side:int,job:int) -> int:
 return side*TEAM_SIZE+job

static func king(side:int) -> int:
 return slot(side,KING)

static func team(id:int) -> int:
 return id/TEAM_SIZE

static func role(id:int) -> int:
 return id%TEAM_SIZE

static func allies(first:int,second:int) -> bool:
 return valid(first) and valid(second) and team(first)==team(second)

static func members(side:int) -> Array:
 return range(slot(side,WARRIOR),slot(side+1,WARRIOR))

static func heroes(side:int) -> Array:
 return range(slot(side,WARRIOR),king(side))

static func mouse_look(job:int) -> bool:
 return job==SHOOTER

static func click_hero(job:int) -> bool:
 return job==WARRIOR or job==WIZARD
