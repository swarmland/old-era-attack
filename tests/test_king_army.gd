extends "res://tests/suite.gd"

const Match=preload("res://sim/match.gd")
const Arena=preload("res://tools/fight_times.gd")
const R=preload("res://sim/roster.gd")
const DT=.05
const LINES={
 "field":["cavalry","soldier","soldier","archer","archer"],
 "heavy":["cavalry","cavalry","archer","siege","siege"],
 "levy":["soldier","soldier","archer","archer","archer"]
}


# Open field. No towers, economy, reinforcements or allied heroes in range.
# Both sides use live orders, collision, cooldowns and damage at 20 Hz.
func duel(role,lineage,race,army,spacing,drill,mastery,count=40):
 var m=Match.new()
 for id in m.u.keys():
  if id>=R.SIZE: m.u.erase(id)
  else: m.humans[id]=true
 m.next_wave=INF
 m.development=INF
 m.shrine.opens=INF
 var a=m.u[R.slot(1,role)]
 a.p=Vector2.ZERO
 a.goal=a.p
 a.lineage=lineage
 a.gold=10000
 if role==R.SHOOTER:
  for i in 12: m.equip_bot(a)
  for i in 3: m.command(a.id,m.Cmd.TUNE+2,a.p)
  if spacing>m.Gear.RANGE[0]: Arena.sniper_loadout(m,a)
  if a.boots!=3 or a.tuning[0]!=3 or a.tuning[2]!=3: return {}
 else:
  m.reward(a,0,100*(m.MAX_LEVEL-1))
  for slot in 4:
   for rank in m.Progress.GATES[slot]: m.command(a.id,m.Cmd.TRAIN_SKILL+slot,a.p)
  for i in a.points: m.command(a.id,m.Cmd.STRENGTH if i%2==0 else m.Cmd.FORTITUDE,a.p)
  for item in m.Cmd.BOT_BUILDS[role]: m.command(a.id,item,a.p)
  for i in m.Cmd.ITEM_LIMIT: m.command(a.id,m.Cmd.FORGE+i,a.p)
  if a.level!=30 or a.points or a.forged!=15 or a.ranks!=[4,4,4,3]: return {}
 var f=m.crowns[0].fort
 var upgrades=m.Cmd.Invest
 f.picks=[upgrades.GRANARIES,upgrades.DRILL if drill else upgrades.PLATE,mastery]
 f.ready=true
 f.study=m.Fort.RESEARCH
 f.age=2
 m.crowns[0].race=race
 var troops=[]
 var ids=[]
 # Five equal rows with alternating archers and siege in the field rear.
 var width=count/5
 for row in LINES[army].size():
  for col in width:
   var pos=Vector2(-spacing-2.1*row,(col-(width-1)*.5)*2.)
   var kind=LINES[army][row]
   if army=="field" and row==4 and col%2==1: kind="siege"
   var b=m.spawn(kind,0,pos)
   troops.append(b)
   ids.append(b.id)
 if ids.size()!=count or not m.RTS.order(m,R.king(0),ids,m.RTS.MARCH if spacing>36. else m.RTS.ATTACK,a.p,a.id): return {}
 var plan=m.TurnPlan.new()
 var alive=count
 for step in 1800:
  var nearest=null
  alive=0
  for b in troops:
   if b.hp<=0: continue
   alive+=1
   if not nearest or a.p.distance_squared_to(b.p)<a.p.distance_squared_to(nearest.p): nearest=b
  if not nearest or a.hp<=0: break
  if a.blind<=0:
   a.target=nearest.id
   a.goal=nearest.p
   var rise=0.
   if role==R.SHOOTER:
    # Keep the same upper-body aim point across troop sizes and mounts.
    rise=.75*m.Gear.target_height(nearest,false,m.crowns)-m.Shooter.eye(a)
   a.aim=Vector3(nearest.p.x-a.p.x,rise,nearest.p.y-a.p.y).normalized()
   a.stamp=m.clock
   a.fire=true
   if role==R.SHOOTER: Arena.select_gun(m,a,nearest)
   if role==R.WARRIOR and not m.Warrior.front(a) and a.cd[3]<=0 and a.p.distance_to(nearest.p)<6.:
    m.command(a.id,3,nearest.p)
   if step%4==0: m.use_bot_skills(a,nearest,a.p.distance_to(nearest.p)-nearest.r,plan)
  m.tick(DT)
  m.effects.clear()
 return {survivors=alive,hp=a.hp,time=m.clock}

func _initialize():
 var args=OS.get_cmdline_user_args()
 # The 14 m matchup is the regression target. Custom distances and the
 # defensive upgrade are exploratory runs, where counterplay is expected.
 var spacing=14. if args.is_empty() else float(args[0])
 var mastery=Match.Cmd.Invest.WATCH if "watch" in args else Match.Cmd.Invest.ENGINES
 for kind in ["heavy","levy"]:
  for race in 3:
   for drill in [false,true]:
    for role in 3:
     for lineage in Match.Loadouts.count(role):
      var result=duel(role,lineage,race,kind,spacing,drill,mastery)
      var label="%s %s %s vs %s %s"%[R.RACES[race],kind,"drills" if drill else "plate",R.ROLES[role],Match.Loadouts.TITLES[role][lineage]]
      if not result:
       check(false,label+" setup failed")
       continue
      var won=result.hp<=0 and result.survivors>0
      var lost=result.hp>0 and result.survivors==0
      var summary="%s   %.2fs   %d troops left   %.0f hero HP"%[label,result.time,result.survivors,result.hp]
      if args.is_empty(): check(won if kind=="heavy" else lost,summary)
      else: print("ARMY " if won else ("HERO " if lost else "DRAW "),summary)
 quit(int(failures>0))
