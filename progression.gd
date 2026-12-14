extends RefCounted
const Cmd=preload("res://commands.gd")
const Roster=preload("res://roster.gd")
const MAX_LEVEL=30
const GATES=[[2,4,7,10],[2,4,7,10],[2,4,7,10],[6,12,18]]
const GEAR=["Striders","Bastion","Fang","Hourglass","Quicksilver","Bloom"]
const GLYPHS=["flag","heart","power","clock","blast","tree"]
const COST=[90,130,140,150,120,110]
const BONUS=["+12% movement","−8% damage taken","10% basic life steal","−10% cooldowns","+18% attack speed","+1% HP/s in recovery"]
const UPGRADE=180

static func rank(a,slot):
 return a.ranks[slot] if a.has("ranks") else 0

static func gate(a,slot):
 var n=rank(a,slot)
 return GATES[slot][n] if n<GATES[slot].size() else 0

static func cooldown(a,slot,seconds):
 var reduction=rank(a,slot)*(.08 if slot==3 else .06)
 return seconds*(1.-reduction)*(.9 if "Hourglass" in a.get("items",[]) else 1.)

static func train(sim,a,slot):
 if a.points<=0: return sim.note(a,"No talent points")
 var needed=gate(a,slot)
 if not needed: return sim.note(a,"Fully trained")
 if a.level<needed: return sim.note(a,"Requires level %d"%needed)
 a.points-=1
 a.ranks[slot]+=1
 sim.fx(a.p,a.p,Color.GOLD,1.4)
 return true

static func acquire(sim,a,index):
 if a.items.size()>=Cmd.ITEM_LIMIT or GEAR[index] in a.items: return sim.note(a,"Requires an empty slot and a new item")
 if a.gold<COST[index]: return sim.note(a,"Need %d gold"%COST[index])
 a.gold-=COST[index]
 Cmd.equip(a,GEAR[index])
 return true

static func improve(sim,a,index):
 if index>=a.items.size() or a.forged & (1<<index): return
 if a.gold<UPGRADE: return sim.note(a,"Need %d gold"%UPGRADE)
 a.gold-=UPGRADE
 a.forged|=1<<index
 a.cap+=180
 a.hp+=180
 a.power+=.08
 sim.fx(a.p,a.p,Color.GOLD,1.6)
 return true

static func award(sim,a,gold,xp):
 a.gold+=gold
 var prior=a.level
 var earned=0
 if Roster.click_hero(a.role) and prior<MAX_LEVEL:
  earned=mini(xp,(MAX_LEVEL-prior)*100-a.xp)
  a.xp+=earned
  while a.xp>=100:
   a.xp-=100
   a.level+=1
   var hp=135
   if a.level<=10: hp=150 if a.role==Roster.WIZARD else Cmd.LEVEL_HP
   a.cap+=hp
   if a.hp>0: a.hp=minf(a.cap,a.hp+hp)
   a.power+=Cmd.level_percent(a.role)*.01 if a.level<=10 else (.075 if a.role==Roster.WARRIOR else .065)
   a.points+=1
  if a.level>prior and a.hp>0: sim.fx(a.p,a.p,Color.GOLD,3.)
 return earned

static func kill_xp(a,b):
 if b.id>=Roster.SIZE: return 10 if b.life>0 else (35 if b.has("camp") else 20)
 var victim=b.level if Roster.click_hero(b.role) else 1+b.items.size()*2
 # Reward the strongest investment once. Extra loadouts cannot stack
 # and switching to a cheap backup cannot lower the payout.
 if b.role==Roster.SHOOTER:
  victim+=2*(b.boots+b.tuning.max())
 var gap=victim-a.level
 return clampi(50+3*(victim-1)+maxi(0,gap)*9+mini(0,gap)*3,20,240)

# Keep a short, cumulative receipt so one area hit still produces one readable payout.
static func receipt(sim,a,b,gold,xp,assist=false):
 var old=a.get("receipt",{})
 var combine=old.get("at",-1.)+.6>=sim.clock and old.get("assist",false)==assist
 var hero=b.id<Roster.SIZE
 a.receipt={at=sim.clock,assist=assist,count=1+(old.count if combine else 0),
  hero=hero or (combine and old.hero),gold=gold+(old.gold if combine else 0),xp=xp+(old.xp if combine else 0)}

static func bot(sim,a):
 if a.points>0:
  for slot in ([3,1,0,2] if a.role==0 else [3,0,1,2]):
   var needed=gate(a,slot)
   if needed and a.level>=needed and a.level%3!=0:
    sim.command(a.id,Cmd.TRAIN_SKILL+slot,a.p)
    return
  sim.command(a.id,Cmd.STRENGTH if a.level%2==0 else Cmd.FORTITUDE,a.p)
 if a.items.size()==Cmd.ITEM_LIMIT and a.gold>=UPGRADE:
  for i in Cmd.ITEM_LIMIT:
   if not a.forged & (1<<i):
    sim.command(a.id,Cmd.FORGE+i,a.p)
    return
