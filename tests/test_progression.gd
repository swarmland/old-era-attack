extends SceneTree
const Match=preload("res://sim/match.gd")
const Cmd=preload("res://sim/commands.gd")
const P=preload("res://sim/progression.gd")
const View=preload("res://net/team_view.gd")
const Snapshot=preload("res://net/snapshot.gd")
var failed=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failed+=1
  push_error(label)

func test_fang():
 var m=Match.new()
 var a=m.u[0]
 a.items=["Fang"]
 a.hp=100.
 for kind in ["wall","tower","vine","soldier"]:
  var victim=m.spawn(kind,1,a.p+Vector2.RIGHT)
  victim.hp=10.
  var hp=a.hp
  m.basic_attack(a,victim,m.STATS.warrior,true)
  check(victim.hp==0 and is_equal_approx(a.hp,hp+(1. if kind=="soldier" else 0.)),"Fang on final hit against "+kind)

func test_curve():
 for role in [0,2]:
  var m=Match.new()
  var a=m.u[role]
  var target=m.u[5]
  var last=0.
  for level in range(1,11):
   if level>1: m.reward(a,0,100)
   var hp=target.hp
   m.basic_attack(a,target,m.STATS[a.k],true)
   var damage=hp-target.hp
   check(damage>last,"Early attack damage grows at level %d for role %d"%[level,role])
   last=damage
  check(a.cap==(5750 if role==0 else 4750) and P.opening_damage(a)==0,"Level ten baseline restored")
  for slot in 4:
   a.ranks[slot]=P.GATES[slot].size()
   check(is_equal_approx(P.cooldown(a,slot,100.),76.),"Max-rank cooldown cap")

func test_unlocks():
 for role in [0,2]:
  for race in 4:
   var m=Match.new()
   var a=m.u[role]
   a.lineage=race
   var label="%d/%d "%[role,race]
   check(a.points==1 and a.ranks==[0,0,0,0],label+"one opening point, no active skills")
   a.return_until=10.
   var start=a.p
   for action in [0,1,2,3,Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER,Cmd.MEND]:
    m.command(role,action,start+Vector2.RIGHT*3)
   m.command(role,1,start,PackedVector2Array([start,start+Vector2.RIGHT]))
   check(a.p==start and a.get("return_until")==10. and a.mana==100 and not a.get("spell",{}) and a.cd.max()==0,label+"locked casts have no side effects")
   for action in [Cmd.STRENGTH,Cmd.FORTITUDE,Cmd.TRAIN_SKILL+3]: m.command(role,action,start)
   check(a.points==1 and a.ranks.max()==0,label+"first point reserved for a basic skill")
   var choice=race%3
   m.command(role,Cmd.TRAIN_SKILL+choice,start)
   m.command(role,Cmd.TRAIN_SKILL+(choice+1)%3,start)
   check(a.ranks[choice]==1 and a.ranks.count(0)==3 and a.points==0,label+"only the chosen slot unlocks")
   m.reward(a,0,100)
   m.command(role,Cmd.TRAIN_SKILL+choice,start)
   check(a.points==1,label+"cannot upgrade twice by level two")
   m.reward(a,0,300)
   m.command(role,Cmd.TRAIN_SKILL+3,start)
   check(a.ranks[3]==0 and a.points==4,label+"banking points cannot rush an ultimate")
   m.reward(a,0,100)
   m.command(role,Cmd.TRAIN_SKILL+3,start)
   check(a.ranks[3]==1 and a.points==4,label+"ultimate costs a point at level six")
   if role==2:
    m.command(role,Cmd.SHATTER,start)
    check(a.spell.get("slot")==3,label+"Shift shares the unlocked slot")
   var bot=m.u[role+4]
   for level in range(1,19):
    if level>1: m.reward(bot,0,100)
    m.equip_bot(bot)
    if level in [6,12,18]: check(bot.ranks[3]==level/6,label+"bot buys ultimate at "+str(level))
   check(bot.ranks.min()>0,label+"bot learns all four skills")
 for id in [1,3]:
  var other=Match.new().u[id]
  check(other.points==0 and not other.has("ranks"),"Non-leveling role "+str(id))

func _init():
 test_unlocks()
 test_curve()
 test_fang()
 for role in [0,2]:
  var m=Match.new()
  var a=m.u[role]
  var b=m.u[role+4]
  m.reward(a,1000,400)
  var equal=P.kill_xp(a,a)
  check(P.kill_xp(a,b)<equal and P.kill_xp(b,a)>equal,"Level gaps affect XP for role %d"%role)
  for j in 4: m.command(role,Cmd.TRAIN_SKILL,a.p)
  m.command(role,Cmd.TRAIN_SKILL+3,a.p)
  check(a.ranks==[3,0,0,0] and a.points==2,"Level gates preserve unspent points")
  m.command(role,Cmd.STRENGTH,a.p)
  m.command(role,Cmd.FORTITUDE,a.p)
  m.command(role,Cmd.TRAIN_SKILL+1,a.p)
  check(a.points==0 and a.ranks[1]==0,"Stats and abilities share a finite budget")
  m.reward(b,0,5000)
  check(b.level==30 and b.xp==0 and b.points==30 and b.cap>a.cap*1.6 and b.power>a.power*2,"Level 30 dominates level 5 in health and power")
  m.command(role,Cmd.RELIC+3,a.p)
  var base=m.Warrior.CRY_CD[m.Warrior.cry_index(a)] if role==0 else m.Wizard.TIMES[a.lineage][0]
  m.command(role,0,a.p)
  if role==2:
   m.clock=a.spell.ends
   m.resolve_strikes()
   if a.spell: m.command(role,0,a.p)
  check(is_equal_approx(a.cd[0],base*.84*.9),"Skill ranks and Hourglass reduce actual cooldown")
  m.hurt(a,b,999999.)
  check(a.receipt.hero and a.receipt.xp==240 and a.level==7 and a.xp==40,"Shutdown pays multiple levels and carries the remainder")
  var view=View.new().build(m,0,[])
  check(Snapshot.valid_units(view.u,role) and not view.u[b.id].has("ranks"),"Friendly build survives team filtering")
  view.u[role]=a.duplicate(true)
  view.u[role].ranks[3]=4
  check(not Snapshot.valid_units(view.u,role),"Reject malformed skill rank")
 var rival=Match.new()
 var scorer=rival.u[0]
 var shooter=rival.u[5]
 check(P.kill_xp(scorer,shooter)==50,"Starting Shooter pays base XP")
 shooter.gold=2000
 rival.command(5,Cmd.BUY_GUN,shooter.p)
 rival.command(5,Cmd.SWIFT_ARMOR,shooter.p)
 rival.command(5,Cmd.TUNE,shooter.p)
 var value=P.kill_xp(scorer,shooter)
 check(value==98,"Armor and strongest weapon upgrade raise Shooter defeat XP")
 rival.command(5,Cmd.TUNE+4,shooter.p)
 rival.command(5,Cmd.SELECT+4,shooter.p)
 check(shooter.weapon==4 and P.kill_xp(scorer,shooter)==value,"Backup upgrades cannot stack XP")
 rival.command(5,Cmd.TUNE,shooter.p)
 check(P.kill_xp(scorer,shooter)==value+24,"Strongest upgrade counts while unequipped")
 var sim=Match.new()
 for i in P.GEAR.size():
  var a=sim.u[0]
  a.items=[]
  a.gold=P.COST[i]-1
  sim.command(0,Cmd.RELIC+i,a.p)
  check(a.items.is_empty(),"Reject unaffordable "+P.GEAR[i])
  a.gold+=1001
  for j in 2: sim.command(0,Cmd.RELIC+i,a.p)
  check(a.items==[P.GEAR[i]] and a.gold==1000,"Charge only once for "+P.GEAR[i])
 var hero=sim.u[0]
 var hp=hero.cap
 for index in [3,0,0,4]: sim.command(0,Cmd.FORGE+index,hero.p)
 check(hero.forged==1 and hero.cap==hp+180 and hero.gold==820,"Only occupied slots can be forged once")
 for role in [1,3]:
  for action in range(Cmd.TRAIN_SKILL,Cmd.FORGE+4): sim.command(role,action,hero.p)
  check(sim.u[role].items.is_empty() and sim.u[role].level==1,"Build commands excluded for role %d"%role)
 sim.reward(hero,0,100)
 sim.equip_bot(hero)
 check(hero.ranks[2]==1,"Unclaimed bots spend talent points")
 quit(failed)
