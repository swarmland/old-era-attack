extends "res://tests/suite.gd"
const Snapshot=preload("res://net/snapshot.gd")
const Match=preload("res://sim/match.gd")
const Cmd=preload("res://sim/commands.gd")
const Gear=preload("res://sim/arsenal.gd")
const View=preload("res://net/team_view.gd")
const Shop=preload("res://hud/shooter_hud.gd")
const S=preload("res://sim/shooter.gd")

func arena():
 var m=Match.new()
 for b in m.u.values(): b.p=Vector2(-50,20)
 m.u[1].p=Vector2.ZERO
 m.u[1].aim=Vector3.RIGHT
 m.humans[1]=true
 return m

func helmet_hit(equipped,critical):
 var m=arena()
 var a=m.u[1]
 var b=m.u[5]
 b.p=Vector2(11,0)
 if equipped:
  b.gold=60
  m.command(5,Cmd.HELMET,b.p)
 var y=Gear.HEADS[1][b.lineage]+(.1 if critical else -.55)
 a.aim=Vector3(11,y-S.eye(a),0).normalized()
 var hp=b.hp
 m.shoot(a)
 return hp-b.hp

func impacts():
 var normal=helmet_hit(false,false)
 var bonus=helmet_hit(false,true)-normal
 var unchanged=is_equal_approx(helmet_hit(true,false),normal)
 check(normal>0 and bonus>0 and unchanged and is_equal_approx(helmet_hit(true,true),normal+bonus*.5),"Helmet halves only bonus headshot damage")
 var m=arena()
 var a=m.u[1]
 a.gold=Gear.PRICE[0]
 m.command(1,Cmd.BUY_GUN,a.p)
 m.command(1,Cmd.EQUIP,a.p)
 S.step(a,.3,m.clock)
 for role in [0,1,2]:
  var b=m.u[4+role]
  b.p=Vector2(11,0)
  for race in m.Loadouts.count(role):
   b.lineage=race
   var head=Gear.HEADS[role][race]
   a.aim=Vector3(11,head+.1-S.eye(a),0).normalized()
   m.shoot(a)
   check(a.critical and a.hit_damage>40,"Head socket hit for role %d variant %d"%[role,race])
   a.aim=Vector3(11,head-.55-S.eye(a),0).normalized()
   m.shoot(a)
   check(not a.critical and a.hit_damage<40,"Torso hit for role %d variant %d"%[role,race])
  b.p=Vector2(-50,20)
 var target=m.u[5]
 target.p=Vector2(9,0)
 target.lineage=0
 target.duck=1.
 a.aim=Vector3(9,-.04,0).normalized()
 m.shoot(a)
 check(a.critical,"Crouching shifts critical zone")
 target.duck=0.
 target.lift=1.
 a.aim=Vector3(9,1.48,0).normalized()
 m.shoot(a)
 check(a.critical and a.ammo[0]==0,"Airborne critical zone follows jump")
 Gear.fill(a,0)
 target.lift=0.
 target.prone=true
 target.crawl=1.
 target.face=-PI*.5
 a.aim=Vector3.RIGHT
 var hp=target.hp
 m.shoot(a)
 check(target.hp==hp,"Standing-height shot passes above prone model")
 a.aim=Vector3(8,-.95,0).normalized()
 m.shoot(a)
 check(target.hp<hp and a.critical,"Prone weak spot is low and forward")

func economy():
 var m=arena()
 var a=m.u[1]
 a.home=Vector2(50,12)
 m.command(1,Cmd.SELECT+5,a.p)
 m.command(1,Cmd.BUY_GUN+5,a.p)
 check(a.gold==80 and not Gear.owned(a,5) and a.weapon==Gear.PISTOL,"Locked slot cannot be selected or bought on credit")
 a.gold=1500+Gear.PRICE[0]
 m.command(1,Cmd.BUY_GUN,a.p)
 for i in 2: m.command(1,Cmd.BUY_GUN+5,a.p)
 check(a.gold==1320 and Gear.full(a,5),"Owned weapon cannot be bought twice")
 for j in 4: m.command(1,Cmd.TUNE+5,a.p)
 check(a.gold==840 and a.tuning[5]==3 and a.tuning[0]==0,"Three upgrades affect only the purchased weapon")
 m.command(1,Cmd.SWIFT_ARMOR,a.p)
 check(S.pace(a)>1. and a.boots==1 and a.cap==3700,"Swiftness applies on top of gear weight")
 m.command(1,Cmd.SELECT+5,a.p)
 var heavy=S.pace(a)
 m.command(1,Cmd.SELECT+4,a.p)
 check(S.pace(a)>heavy*1.4,"Pistol moves faster than machine gun")
 S.trigger(m,a)
 m.clock=.25
 m.tick_unit(a,.25)
 check(a.ammo[4]==15,"A short click during draw fires once at readiness")
 a.ammo[4]=0
 a.reserve[4]=3
 S.reload_cell(a)
 S.step(a,1.,m.clock)
 check(a.ammo[4]==3 and a.reserve[4]==0,"Partial reload consumes only remaining reserve")
 a.ammo[4]=0
 S.reload_cell(a)
 check(a.loading==0.,"Empty reserves cannot create bullets")
 a.reserve[0]=0

 check(Snapshot.valid_kit(a),"Upgraded inventory survives validation")
 var invalid=a.duplicate(true)
 invalid.items=m.Armor.NAMES.duplicate()
 check(Snapshot.valid_kit(invalid),"Complete armor set survives validation")
 invalid.items[0]=invalid.items[1]
 check(not Snapshot.valid_kit(invalid),"Reject duplicate armor")
 invalid.items=["Power"]
 check(not Snapshot.valid_kit(invalid),"Reject hero relics on a Shooter")
 invalid.items=[]
 invalid.reserve[4]=-1
 check(not Snapshot.valid_kit(invalid),"Reject an invalid reserve count")
 check(is_equal_approx(Gear.multiplier(a,5),2.63) and Gear.multiplier(a,4)==1.,"Damage upgrades stay bound to their slot")
 var funds=a.gold
 m.command(1,Cmd.SUPPLY,a.p)
 check(a.gold==funds and a.reserve[0]==0,"Base refill rejected in field")
 a.p=a.home
 m.command(1,Cmd.SUPPLY+4,a.p)
 check(a.gold==funds and Gear.full(a,4),"Free sidearm supply")
 for j in 2: m.command(1,Cmd.SUPPLY,a.p)
 check(a.gold==funds-Gear.COST[0] and Gear.full(a,0),"Paid supply never double charges")
 a.p=Vector2.ZERO
 var site=m.spawn("gold",2,Vector2(3,0))
 site.rich=true
 a.reserve[0]=0
 Gear.restock(m,a)
 Gear.restock(m,a)
 check(a.reserve[0]==Gear.RESERVE[0]/2,"A neutral chest has a cooldown")
 m.clock+=Gear.REFRESH
 Gear.restock(m,a)
 check(a.reserve[0]==Gear.RESERVE[0],"Chest is reusable after cooldown")
 a.ammo[2]=0
 m.hurt(m.u[5],a,99999)
 check(a.tuning[5]==3 and a.ammo[2]==0 and a.boots==1,"Death preserves purchases without restocking bombs")

func utility():
 var m=arena()
 var a=m.u[1]
 var b=m.u[5]
 var view=View.new()
 b.p=Vector2(12,0)
 m.command(5,Cmd.PRONE,b.p)
 check(view.build(m,0,[]).u[5].get("hidden",false) and not m.visible_to(b,0),"Distant prone opponent is absent from enemy stream")
 b.p=Vector2(7,0)
 check(view.build(m,0,[]).u[5].prone and m.visible_to(b,0),"Proximity reveals prone opponent")
 b.prone=false
 var wall=m.spawn("wall",1,Vector2(4,0))
 check(Gear.landing(m,a,false).x<4.,"Solid wall stops a low throw")
 wall.hp=0.
 var near=Gear.landing(m,a,true)
 var far=Gear.landing(m,a,false)
 check(near.length()<far.length() and far.length()<=24.,"Lob and overhand arc have different ranges")
 b.p=far
 a.gold=200
 for slot in [3,2,6]:
  m.command(1,Cmd.BUY_GUN+slot,a.p)
  m.command(1,Cmd.SELECT+slot,a.p)
  S.step(a,.3,m.clock)
  var hp=b.hp
  S.trigger(m,a)
  check(a.ammo[slot]==1 and m.strikes.size()==1 and b.hp==hp,"Thrown orb %d spends one charge and waits for fuse"%slot)
  m.clock=m.strikes[0].ends
  m.resolve_strikes()
  if slot==3: check(b.blind>0,"Stun lands after fuse")
  if slot==2: check(b.hp<hp,"Explosive damage resolves after fuse")
  if slot==6:
   check(view.build(m,0,[]).u[5].get("hidden",false) and not m.visible_to(b,0),"Cloud masks opponents in network and local views")
   m.clock+=10.
   m.resolve_strikes()
   check(m.visible_to(b,0) and not view.build(m,0,[]).u[5].get("hidden",false),"Smoke fades and restores sight")

func spent_throwables():
 var m=arena()
 var a=m.u[1]
 a.gold=300
 m.command(1,Cmd.BUY_GUN,a.p)
 for slot in Gear.BOMBS:
  if not Gear.owned(a,slot): m.command(1,Cmd.BUY_GUN+slot,a.p)
  m.command(1,Cmd.SELECT+4,a.p)
  m.command(1,Cmd.SELECT+slot,a.p)
  S.step(a,.3,m.clock)
  a.ammo[slot]=1
  S.throw_orb(m,a,slot==3)
  check(a.weapon==4 and a.ammo[slot]==0,"Last charge returns to the selected pistol %d"%slot)
  S.step(a,.3,m.clock)
  m.command(1,Cmd.LAST_WEAPON,a.p)
  check(a.weapon==0,"Quick switch returns to a usable slot after the last throw %d"%slot)
  m.command(1,Cmd.SELECT+slot,a.p)
  check(a.weapon==0,"Number key cannot draw a spent throwable %d"%slot)
  check(Shop.option(a,slot,0)[1]==-1,"Shop disables spent throwable %d"%slot)
  a.p=a.home
  m.command(1,Cmd.SUPPLY+slot,a.p)
  m.command(1,Cmd.SELECT+slot,a.p)
  check(a.weapon==slot,"Refilled throwable can be drawn again %d"%slot)

func pistol_start():
 for race in 3:
  var m=Match.new()
  var a=m.u[1]
  S.claim(a,race)
  check(a.weapon==Gear.PISTOL and a.owned==1<<Gear.PISTOL and Gear.full(a,Gear.PISTOL),"Only the Swift pistol starts unlocked "+str(race))
  for i in Gear.NAMES.size():
   if i==Gear.PISTOL: continue
   m.command(1,Cmd.SELECT+i,a.p)
   m.command(1,Cmd.SUPPLY+i,a.p)
   check(Gear.stock(a,i)==0 and a.weapon==Gear.PISTOL,"Cannot equip or refill locked slot "+str(i))
  for action in [Cmd.LAST_WEAPON,Cmd.PREV_WEAPON,Cmd.NEXT_WEAPON,Cmd.PRIMARY]:
   m.command(1,action,a.p)
  check(a.weapon==Gear.PISTOL and not a.drawing and m.strikes.is_empty(),"No free explosives or phantom weapon switch")
  check(m.troop_stats(a)[2]==Gear.RANGE[Gear.PISTOL],"Pistol users approach to the correct range")
  m.command(1,Cmd.BUY_GUN+2,a.p)
  m.command(1,Cmd.BUY_GUN+3,a.p)
  for i in [2,3]: m.command(1,Cmd.SELECT+i,a.p)
  S.step(a,.3,m.clock)
  S.throw_orb(m,a,false)
  check(a.weapon==Gear.PISTOL and not Gear.owned(a,0),"Consecutive utility selections return to the pistol")
  a.ammo[4]=3
  S.reset_kit(a)
  check(a.weapon==4 and a.ammo[4]==3 and a.ammo[0]==0,"Reset preserves limited inventory")

func hitbox_rules():
 var m=arena()
 var a=m.u[1]
 a.gold=Gear.PRICE[0]
 m.command(1,Cmd.BUY_GUN,a.p)
 m.command(1,Cmd.EQUIP,a.p)
 S.step(a,.3,m.clock)
 # Above-head misses for all Shooter lineages.
 var b=m.u[5]
 b.p=Vector2(10,0)
 for race in 3:
  b.lineage=race
  var head=Gear.HEADS[1][race]
  var before=b.hp
  a.aim=Vector3(10,head+.08-S.eye(a),0).normalized()
  m.shoot(a)
  check(b.hp<before and a.critical,"Shooter lineage %d head +.08 registers critical"%race)
  before=b.hp
  a.aim=Vector3(10,head+.65-S.eye(a),0).normalized()
  m.shoot(a)
  check(b.hp==before,"Shooter lineage %d head +.65 misses"%race)
 # King uses kingdom crown race rather than defaulting to race 0.
 b.p=Vector2(-50,20)
 var king=m.u[7]
 m.crowns[0].fort.ready=true
 m.u[m.crowns[1].fort.gate].hp=0
 for id in m.crowns[1].fort.watch: m.u[id].hp=0
 a.p=m.Fort.point(1,76.,0.)
 king.p=m.Fort.point(1,84.,0.)
 var king_dx=king.p.x-a.p.x
 for race in 3:
  m.crowns[1].race=race
  Gear.fill(a,0)
  var head=Gear.HEADS[3][race]
  var before=king.hp
  a.aim=Vector3(king_dx,head+.08-S.eye(a),0).normalized()
  m.shoot(a)
  check(king.hp<before and a.critical,"King race %d head +.08 registers critical"%race)
  before=king.hp
  a.aim=Vector3(king_dx,head+.65-S.eye(a),0).normalized()
  m.shoot(a)
  check(king.hp==before,"King race %d head +.65 misses"%race)
 # At a steep angle the torso can shield the chin. A higher ray clears it.
 m=arena()
 a=m.u[1]
 a.gold=Gear.PRICE[0]
 m.command(1,Cmd.BUY_GUN,a.p)
 m.command(1,Cmd.EQUIP,a.p)
 S.step(a,.3,m.clock)
 var foe=m.u[5]
 foe.lineage=1
 m.crowns[1].summit={p=Vector2(6,0),ends=m.clock+30.}
 a.p=Vector2(0,0)
 a.duck=1.
 foe.p=Vector2(6,0)
 var foe_floor=m.Arcana.elevation(m.crowns,foe.p)
 var aim_y=foe_floor+Gear.HEADS[1][1]-(S.eye(a)+m.Arcana.elevation(m.crowns,a.p))
 a.aim=Vector3(6,aim_y+.08,0).normalized()
 var before_elev=foe.hp
 m.shoot(a)
 check(foe.hp<before_elev and not a.critical,"Uphill shot hits torso before reaching the chin")
 a.aim=Vector3(6,aim_y+.30,0).normalized()
 before_elev=foe.hp
 m.shoot(a)
 check(foe.hp<before_elev and a.critical,"Upward shot at elevated hero face registers headshot")
 # Cover and nearest-hit ordering preserved.
 m.crowns[1].erase("summit")
 a.duck=0.
 a.p=Vector2.ZERO
 foe.p=Vector2(10,0)
 var front=m.u[4]
 front.p=Vector2(6,0)
 a.aim=Vector3(10,1.2-S.eye(a),0).normalized()
 var f_hp=front.hp
 var b_hp=foe.hp
 m.shoot(a)
 check(front.hp<f_hp and foe.hp==b_hp,"Nearest enemy stops shot before farther target")
 var wall=m.spawn("wall",1,Vector2(3,0))
 f_hp=front.hp
 m.shoot(a)
 check(front.hp==f_hp and wall.hp<wall.cap,"Cover stops shot before enemy behind it")
 # Mounted cavalry rider head height hits instead of missing above 1.8m.
 wall.hp=0
 front.p=Vector2(-50,20)
 foe.p=Vector2(-50,20)
 m.crowns[1].race=0
 var cav=m.spawn("cavalry",1,Vector2(10,0))
 a.aim=Vector3(10,2.35-S.eye(a),0).normalized()
 var cav_hp=cav.hp
 m.shoot(a)
 check(cav.hp<cav_hp and a.critical,"Mounted cavalry rider head height registers hit")

func _init():
 pistol_start()
 spent_throwables()
 impacts()
 hitbox_rules()
 economy()
 utility()
 quit(failures)
