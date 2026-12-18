extends RefCounted
const Progress=preload("res://sim/progression.gd")
const Cmd=preload("res://sim/commands.gd")
const Roster=preload("res://sim/roster.gd")

const Resonance=preload("res://sim/resonance.gd")
const Arcana=preload("res://sim/arcana.gd")
const Forest=preload("res://sim/forest.gd")
const TITLES=["Arcanist","Wildkeeper","Geomancer","Stormbinder"]
const SKILLS=[
 ["Destruction","Fireball","Arcane Shield","Mountains"],
 ["Healing Cloud","Trapping Roots","Clearing Restoration","Raise of the Forest"],
 ["Runic Ward","Fault Line","Rune Golem","Citadel"],
 ["Surge","Chain Storm","Stormheart","Thunder Cage"]]
const TIMES=[Arcana.TIMES,Forest.TIMES,[8,7,22,36],[7,5,23,40]]
const DETAILS=[
 ["Drain both teams. Q again to heal at the cursor.","Deal 110 damage in a 5 m blast.",
  "Reflect 40% of incoming damage for 30s.","Raise a peak for 30s. R collapses it on both teams."],
 ["Channel healing rain for 4s within 7 m.","Draw with E. Roots grow after 5s and persist.",
  "Meditate near trees or water. Restore HP and MP.","Awaken all unguarded trees within 10 m for 30s."],
 ["Heal 45 and shield for 1.5s. Runes repeat it.","75 damage and a 3s slow. Runes add a stun.",
  "Summon a walking rune for 16s on open ground.","Build five rune walls in a V for 12s."],
 ["Heal 50 and hasten for 3s. Jumps to allies.","Hit for 85, drain up to 45 and arc to two foes.",
  "Awaken a tree for 18s. Double nearby jumps.","Trap foes in an arc with three lightning pulses."]]
const HEAL=[85,60,45,50]
const HEAL_RADIUS=[5.,8.,4.,5.]
const DAMAGE=[110,132,75,85]
const RADIUS=[5.,2.5,5.,4.]
const LIFE=[38.,22.,16.,18.]
const HEALTH=[260,360,300,230]
const WALL_LIFE=[10.,7.,12.,6.]
# Server seconds. E's warning and its cast run on the same clock.
const CAST_SECONDS=[.55,.65,1.15,.90]
const SHIFT_SECONDS=[.55,.35,.40,.60]
const COST=20
const REFUND=4
const REACH=18.
# Alternate spells occupy the same four cooldowns as the lineage kit.
const PURIFY_SHIELD=1.
const SHIFT_NAMES=["Self heal","Frost pulse","Purify","Shatter"]
const SHIFT_HELP=[
 "Center your healing spell on yourself.",
 "Deal 45 damage around you and slow enemy troops and heroes by 40% for 2s.",
 "Remove stuns, taunts, blindness, slows and Sunmark. Shield cleansed allies for 1s.",
 "Break conjured wall sections in the circle, including your own."]
const SHIFT_RADIUS=[0.,6.,5.,5.]
const SHIFT_COLOR=[Color.AQUAMARINE,Color("7cdaff"),Color("76ffbd"),Color("ffb369")]

static func afflicted(sim,b):
 return b.get("stun_until",0.)>sim.clock or b.get("taunt_until",0.)>sim.clock or b.blind>0 or b.get("slow_until",0.)>sim.clock or b.get("mark_end",0.)>sim.clock

static func cleanse_target(sim,a,b,q):
 return b.t==a.t and b.p.distance_squared_to(q)<=SHIFT_RADIUS[2]*SHIFT_RADIUS[2] and sim.active(b) and not sim.solid(b) and afflicted(sim,b)

static func progress(spell,clock):
 return clampf(1.-(spell.ends-clock)/spell.duration,0.,1.)

static func cost(a,action):
 return 0 if action==Cmd.THIRD and Forest.elf(a) else COST

static func bolt_bonus(a):
 match a.lineage:
  Roster.Race.DWARF: return 8
  Roster.Race.ORC: return 10
  Roster.Race.ELF: return mini(5,a.level/2)
 return 0

static func begin(sim,a,action,p,path=PackedVector2Array()):
 if a.hp<=0 or a.blind>0: return
 var human=Arcana.human(a)
 if action==Cmd.MEND and not human: return
 var shifted=action>=Cmd.FROST
 var slot=action-Cmd.FROST+1 if shifted else action
 if action==Cmd.MEND: slot=0
 if Progress.rank(a,slot)==0: return
 if human and Arcana.reissue(sim,a,action,p): return true
 if a.cd[slot]>0 or a.spell: return
 if a.mana<cost(a,action): return sim.note(a,"Need 20 mana")
 var q=a.p if action in [Cmd.FROST,Cmd.MEND] else aim(sim,a,p)
 var seconds=SHIFT_SECONDS[slot] if shifted else CAST_SECONDS[slot]
 if human and not shifted: seconds=Arcana.CAST[slot]
 var spell={action=action,slot=slot,q=q,duration=seconds,ends=sim.clock+seconds,rad=a.items.count("Blast")*Cmd.BLAST_RADIUS}
 var woodland=Forest.elf(a) and not shifted
 if human and not shifted:
  if slot==0:
   spell.charge=0.
   spell.ticks=0
  elif slot==3 and not Arcana.valid_peak(sim,q): return sim.note(a,"Choose land away from other peaks")
 elif woodland:
  if not Forest.prepare(sim,a,spell,path): return
  q=spell.q
 elif action==Cmd.THIRD:
  var site=summon_site(sim,a,q)
  if not site: return sim.note(a,"Choose open ground" if a.lineage==Roster.Race.DWARF else "Aim near an unguarded tree within 18 m")
  spell.tree=site.get("id",-1)
  spell.q=site.p
 if not human and not woodland and action==Cmd.ULTIMATE and not layout(sim,a,q).any(func(part): return part.free):
  return sim.note(a,"No open ground for a wall")
 sim.interrupt(a)
 a.spell=spell
 if q!=a.p: a.face=atan2(q.x-a.p.x,q.y-a.p.y)
 if action==Cmd.SECONDARY and not woodland:
  sim.windup(a,q,RADIUS[a.lineage]+spell.rad,DAMAGE[a.lineage],seconds)
  sim.strikes.back().school=a.lineage

static func cancel(sim,a):
 if not a.spell: return
 if a.spell.get("charge",0.)>0 and a.hp>0:
  a.orb=a.spell.charge
  a.orb_end=sim.clock+12.
 if a.spell.action==Cmd.SECONDARY:
  for i in range(sim.strikes.size()-1,-1,-1):
   var strike=sim.strikes[i]
   if strike.source==a.id and strike.has("school"): sim.strikes.remove_at(i)
 a.spell={}

static func advance(sim,a):
 var spell=a.spell
 if not spell: return
 if a.hp<=0 or a.blind>0 or a.recall>0:
  cancel(sim,a)
  return
 if spell.has("charge"): return Arcana.channel(sim,a,spell)
 if spell.has("pulses"): return Forest.channel(sim,a,spell)
 if sim.clock+.00001<spell.ends: return
 a.spell={}
 var success=false
 if spell.action==Cmd.MEND:
  a.hp=minf(a.cap,a.hp+85.)
  sim.fx(a.p,a.p,Color.AQUAMARINE,1.5)
  success=true
 elif spell.action>=Cmd.FROST: success=release_alternate(sim,a,spell.action,spell.q)
 elif Arcana.human(a): success=Arcana.release(sim,a,spell)
 elif Forest.elf(a):
  success=Forest.grow(sim,a,spell) if spell.slot==1 else Forest.raise_forest(sim,a,spell)
 else: success=release(sim,a,spell)
 if success:
  a.mana-=COST
  a.cd[spell.slot]=Progress.cooldown(a,spell.slot,TIMES[a.lineage][spell.slot])

static func release_alternate(sim,a,action,q):
 var slot=action-Cmd.FROST+1
 var radius=SHIFT_RADIUS[slot]
 var hit=false
 for b in sim.u.values():
  if not sim.active(b) or b.p.distance_squared_to(q)>radius*radius: continue
  match action:
   Cmd.FROST:
    if b.get("shadow_until",0.)>sim.clock or b.t==a.t or b.t==2 or sim.solid(b) or not sim.Fort.permitted(sim,a,b): continue
    b.slow_until=maxf(b.get("slow_until",0.),sim.clock+2.)
    sim.hurt(a,b,45)
   Cmd.PURIFY:
    if not cleanse_target(sim,a,b,q): continue
    b.erase("taunt_until")
    b.erase("taunter")
    b.erase("stun_until")
    b.blind=0.
    b.slow_until=0.
    b.mark_end=0.
    b.shield=maxf(b.shield,PURIFY_SHIELD)
    sim.helped(a,b)
   Cmd.SHATTER:
    if b.k!="wall" or not b.has("summoner") or not sim.seen(b.p,a.t): continue
    b.hp=0
  hit=true
 if not hit:
  return sim.note(a,["","No enemies within 6 m","No afflicted allies","Aim at a conjured wall"][slot])
 sim.fx(q,q,SHIFT_COLOR[slot],radius)
 return true

static func bot_response(sim,a,enemy,gap):
 if a.mana<2*COST: return
 if Progress.ready(a,2):
  for id in Roster.members(a.t):
   var ally=sim.u[id]
   if ally.hp>0 and afflicted(sim,ally) and a.p.distance_to(ally.p)<=REACH:
    sim.command(a.id,Cmd.PURIFY,ally.p)
    return
 if enemy.k=="wall" and enemy.has("summoner") and Progress.ready(a,3) and gap<REACH:
  sim.command(a.id,Cmd.SHATTER,enemy.p)
 # Slow an approaching melee unit before it reaches striking distance.
 elif a.hp<a.cap*.4 and Progress.ready(a,1) and enemy.t!=2 and not sim.solid(enemy) and a.p.distance_to(enemy.p)<=SHIFT_RADIUS[1]:
  var reach=sim.troop_stats(enemy)[2]
  if gap<=reach or enemy.get("slow_until",0.)>sim.clock: return
  sim.command(a.id,Cmd.FROST,a.p)


static func setup(a):
 a.merge({lineage=a.t,claimed=false,refund_until=0.,spell={}})

static func claim(a,choice):
 if a.k!="wizard" or a.claimed or choice<0 or choice>=TITLES.size(): return false
 a.claimed=true
 a.lineage=choice
 for i in 4: a.cd[i]=minf(a.cd[i],TIMES[choice][i])
 return true

static func aim(sim,a,p):
 return a.p+(sim.clamp_map(p)-a.p).limit_length(REACH)

static func summon_site(sim,a,q):
 if a.lineage==Roster.Race.DWARF:
  return {p=q} if sim.open_space(q,sim.STATS.treant[5]) else {}
 var nearest={}
 var distance=4.
 for b in sim.u.values():
  if b.k!="tree" or b.hp<=0 or a.p.distance_to(b.p)>REACH or sim.Vale.guarded(sim,b): continue
  var d=b.p.distance_to(q)
  if d<distance:
   distance=d
   nearest=b
 return nearest

static func bot_site(sim,a,enemy):
 if a.lineage==Roster.Race.DWARF:
  return summon_site(sim,a,a.p+a.p.direction_to(enemy.p)*3.)
 var nearest={}
 var distance=12.
 for b in sim.u.values():
  if b.k!="tree" or b.hp<=0 or a.p.distance_to(b.p)>REACH or sim.Vale.guarded(sim,b): continue
  var d=b.p.distance_to(enemy.p)
  if d<distance:
   nearest=b
   distance=d
 return nearest

# The preview and server use the same ground samples. Sections can join each
# other, but must leave room for every unit already on the field.
static func layout(sim,a,q,preview=false):
 var line=[]
 var forward=a.p.direction_to(q)
 if forward==Vector2.ZERO: return line
 var side=forward.orthogonal()
 var race=a.lineage
 var half=1 if race==Roster.Race.HUMAN else 2
 for j in range(-half,half+1):
  var at=q+side*3.3*j
  if race==Roster.Race.DWARF: at=q+side*2.8*j-forward*1.8*abs(j)
  if race==Roster.Race.ORC: at=q+forward.rotated(j*.88)*3.9
  var free=sim.Vale.Isles.walkable(at) and sim.clamp_map(at)==at and not sim.Rescue.reserved(at,sim.STATS.wall[5])
  for b in sim.u.values():
   if b.hp>0 and at.distance_to(b.p)<b.r+sim.STATS.wall[5]:
    if preview and b.t!=a.t and sim.active(b) and not sim.visible_to(b,a.t): continue
    free=false
    break
  line.append({p=at,free=free})
 return line

static func heal(sim,a,q,rad):
 var race=a.lineage
 var reach=HEAL_RADIUS[race]+rad
 var runes=Resonance.ring(sim,a,q,reach) if race==Roster.Race.DWARF else []
 var hits={}
 sim.fx(q,q,Color.AQUAMARINE,reach)
 for b in sim.u.values():
  if b.t!=a.t or not sim.active(b): continue
  if b.p.distance_to(q)>reach+b.r and (sim.solid(b) or not Resonance.covers(runes,b.p)): continue
  if not sim.solid(b): hits[b.id]=true
  if b.hp<b.cap: sim.helped(a,b)
  var assist=b.id<sim.Roster.SIZE and b.id!=a.id
  b.hp=minf(b.cap,b.hp+HEAL[race]*(2 if assist else 1))
  if sim.solid(b): continue
  if race==Roster.Race.DWARF:
   b.shield=maxf(b.shield,1.5)
   sim.helped(a,b)
  if race==Roster.Race.ORC:
   b.boost=maxf(b.boost,3.)
   sim.helped(a,b)

 if race==Roster.Race.ORC: Resonance.arc(sim,a,q,reach,hits,true,1.)

static func resolve(sim,a,strike):
 var race=strike.school
 var drain=0.
 var hits={}
 var runes=Resonance.ring(sim,a,strike.p,strike.r) if race==Roster.Race.DWARF else []
 # Only the human fireball ignites the ground. Keep the gold rally cue separate.
 var tint=Color.ORANGE if race==Roster.Race.HUMAN else Roster.COLORS[race]
 sim.fx(strike.p,strike.p,tint,strike.r)
 for b in sim.u.values():
  if b.t==a.t or not sim.active(b) or b.p.distance_to(strike.p)>strike.r+b.r: continue
  var mobile=not sim.solid(b)
  if mobile and race==Roster.Race.DWARF and b.get("shadow_until",0.)<=sim.clock and sim.Warrior.can_contact(sim,a,b):
   b.slow_until=maxf(b.get("slow_until",0.),sim.clock+3.)
   if Resonance.covers(runes,b.p): sim.Warrior.control(sim,a,b,false)
  var before=b.hp
  sim.hurt(a,b,strike.damage)
  if mobile and race==Roster.Race.ORC and before>b.hp:
   hits[b.id]=true
   drain+=before-b.hp
 if hits: Resonance.arc(sim,a,strike.p,strike.r,hits,false,strike.damage/DAMAGE[race])
 if drain>0 and a.hp>0:
  a.hp=minf(a.cap,a.hp+minf(45.,drain))
  sim.fx(a.p,a.p,Color.AQUAMARINE,1.6)

static func release(sim,a,spell):
 var race=a.lineage
 var q=spell.q
 match spell.action:
  Cmd.PRIMARY: heal(sim,a,q,spell.rad)
  Cmd.SECONDARY: pass # The existing warning resolves once in Match.resolve_strikes.
  Cmd.THIRD:
   var site=summon_site(sim,a,q)
   if not site or site.get("id",-1)!=spell.tree: return sim.note(a,"Summon site unavailable")
   if race!=Roster.Race.DWARF: site.hp=0
   var ally=sim.spawn("treant",a.t,site.p)
   ally.summoner=a.id
   ally.school=race
   ally.life=LIFE[race]
   ally.cap=HEALTH[race]
   ally.hp=ally.cap
   if race==Roster.Race.ORC: ally.boost=ally.life
   sim.fx(site.p,site.p,Roster.COLORS[race],2.5)
  Cmd.ULTIMATE:
   var walls=[]
   for section in layout(sim,a,q):
    if not section.free: continue
    var wall=sim.spawn("wall",a.t,section.p)
    wall.life=WALL_LIFE[race]
    wall.summoner=a.id
    wall.school=race
    if race==Roster.Race.DWARF:
     wall.cap=450
     wall.hp=450
    sim.fx(section.p,section.p,Roster.COLORS[race],1.8)
    walls.append(wall.id)
   if not walls: return sim.note(a,"No open ground for a wall")
   if race==Roster.Race.ORC: Resonance.storm(sim,a,q,walls)
 return true
