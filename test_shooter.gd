extends SceneTree
const TeamView=preload("res://team_view.gd")
const Match=preload("res://match.gd")
const Shooter=preload("res://shooter.gd")
const Cmd=preload("res://commands.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func arena(race):
 var m=Match.new()
 Shooter.claim(m.u[1],race)
 for b in m.u.values(): b.p=Vector2(-40,20)
 m.u[1].p=Vector2.ZERO
 m.u[4].p=Vector2(10,0)
 m.u[4].hp=500.
 return m

func volley(m,n=3):
 for i in n: m.shoot(m.u[1])

func reflected_hit():
 var m=arena(1)
 var a=m.u[1]
 var mage=m.u[6]
 m.u[4].p=Vector2(-40,20)
 mage.p=Vector2.RIGHT*10
 mage.arcane_end=30.
 a.hp=1.
 a.charge=2
 m.shoot(a)
 check(mage.hp<mage.cap and a.hp==0. and a.respawn>0.,"Reflected damage can end a Shooter streak")
 check(a.charge==0 and a.hit_until==0. and a.charge_until==0.,"A fatal reflection cannot restart a streak while down")

func _initialize():
 reflected_hit()
 tower_rules()
 equipment()
 var m=arena(0)
 var a=m.u[1]
 var b=m.u[4]
 m.claim_crown(0,2)
 check(a.lineage==0 and m.crowns[0].race==2,"King can join with a different race")
 check(not Shooter.claim(a,1) and a.lineage==0,"Replacement inherits the Shooter")
 check(not Shooter.claim(m.u[5],-1) and not Shooter.claim(m.u[0],2),"Invalid choices rejected")
 volley(m,2)
 check(a.charge==2 and not b.has("mark_end"),"Two hits prime Sunmark")
 m.clock=4.1
 Shooter.tick(m,a)
 check(a.charge==0,"Charge expires")
 volley(m)
 check(b.mark_end==m.clock+4 and a.charge==0,"Three hits mark the enemy")
 m.hurt(b,a,100)
 check(a.hp==a.cap-80,"Sunmark softens return damage against the marking Shooter")
 m.hurt(b,m.u[0],100)
 check(m.u[0].hp==m.u[0].cap-100,"Sunmark does not protect the whole team")
 m.hurt(m.u[5],a,100)
 check(a.hp==a.cap-180,"Unmarked enemies still deal full damage")
 var hp=b.hp
 m.hurt(m.u[0],b,10)
 check(b.hp==hp-11.2,"Ally benefits from mark")
 m.hurt(m.spawn("guard",2,Vector2.UP),b,10)
 check(is_equal_approx(b.hp,hp-91.2),"Neutral pressure gets no Sunmark bonus")
 m.clock+=4.
 m.hurt(b,a,100)
 check(a.hp==a.cap-280,"Sunmark protection ends when the mark expires")
 m.hurt(a,b,10)
 check(is_equal_approx(b.hp,hp-101.2),"Mark expires")
 m.u[0].p=Vector2.UP*9
 check(Shooter.nearby_allies(m,a)==1,"Rally counts another ally at its edge")
 m.command(1,3,a.p)
 check(a.boost==4 and m.u[0].boost==4 and b.boost==0 and m.u[2].boost==0,"Rally only hastens nearby allies")
 m.command(1,8,a.p)
 check(a.items.is_empty() and a.cap==3200,"Combat gloves requires funds")
 var before_gloves=a.hp
 a.gold=200
 for i in 2: m.command(1,8,a.p)
 check(a.cap==3400 and a.hp==before_gloves+200,"Combat gloves grants gear health exactly once")
 check(a.items==["Combat gloves"] and a.gold==100,"Combat gloves is unique and costs 100")
 volley(m,2)
 check(b.mark_end>m.clock,"Combat gloves charges in two hits")
 b.hp=1
 volley(m,1)
 check(a.gold>100 and a.level==1 and a.xp==0,"Kill grants gold without XP")
 m.hurt(m.u[5],a,a.cap)
 check(a.charge==0 and a.hp==0,"Death clears charge")

 m=arena(1)
 a=m.u[1]
 a.hp-=30
 volley(m)
 check(a.hp==a.cap-5 and a.boost>0,"Renewal restores health and speed")
 check(a.renew_at==0,"Renewal saves team heal when no ally is hurt")
 m.u[0].p=Vector2.UP*15
 m.u[0].hp=120
 m.u[2].p=Vector2.DOWN*4
 m.u[2].hp=150
 m.u[3].p=Vector2.DOWN*15.1
 m.u[3].hp=1
 volley(m)
 check(m.u[0].hp==155 and m.u[2].hp==150 and m.u[3].hp==1,"Renewal picks lowest health fraction within 15 m")
 check(m.support[0].has(1),"Renewal earns support credit")
 m.clock=2.99
 a.hp-=30
 volley(m)
 check(a.hp==a.cap-5 and m.u[0].hp==155,"Only ally healing has a cooldown")
 m.clock=3.
 m.u[0].hp=0
 volley(m)
 check(m.u[0].hp==0 and m.u[2].hp==185,"Renewal recharges and skips fallen heroes")
 m.command(1,3,Vector2.RIGHT)
 check(a.p==Vector2(7,0) and a.cd[3]==8,"Slipstep follows aim")
 m.command(1,3,Vector2.RIGHT)
 check(a.p==Vector2(7,0),"Cooldown prevents second dash")
 a.cd[3]=0
 a.move=Vector2.UP
 var tree=m.spawn("tree",-1,a.p+Vector2.UP*4)
 m.command(1,3,Vector2.RIGHT)
 check(a.p.y<0 and a.p.y>tree.p.y and a.p.distance_to(tree.p)>=tree.r+a.r,"Movement overrides aim and trees stop the dash")
 a.cd[3]=0
 a.p=Vector2(0,-m.Vale.LIMIT.y)
 m.command(1,3,a.p)
 check(a.p.y==-m.Vale.LIMIT.y and a.cd[3]==0,"Blocked dash keeps cooldown ready")

 m=arena(2)
 a=m.u[1]
 var wall=m.spawn("wall",1,Vector2(5,0))
 volley(m,1)
 check(a.charge==0,"Structures do not build charge")
 wall.hp=0
 volley(m,6)
 check(a.barrier==16,"Stoneguard refreshes without stacking")
 m.hurt(m.u[4],a,35)
 check(a.barrier==0 and a.hp==a.cap-19,"Excess damage reaches health")
 m.u[0].p=Vector2.UP
 m.u[5].p=Vector2.DOWN
 m.spawn("tower",0,a.p)
 check(Shooter.nearby_allies(m,a)==1,"Haven count excludes caster, buildings and enemies")
 m.command(1,3,a.p)
 check(a.shield>0 and m.u[0].shield>0 and m.u[5].shield==0 and m.u[2].shield==0,"Haven protects allies inside only")
 a.p=Vector2(8,0)
 a.shield=0
 Shooter.tick(m,a)
 check(a.shield==0,"Haven stays at cast position")
 m.clock=5.1
 m.u[0].shield=0
 Shooter.tick(m,a)
 check(m.u[0].shield==0,"Haven expires")
 m=arena(2)
 a=m.u[1]
 a.gold=Shooter.Armor.PRICE[Shooter.Armor.GLOVES]
 m.command(1,Cmd.GLOVES,a.p)
 volley(m,2)
 check(a.barrier==18 and a.barrier==Shooter.barrier_cap(a),"Combat gloves refreshes a full 18 HP Stoneguard after two hits")
 m.hurt(m.u[4],a,9)
 volley(m,2)
 check(a.barrier==18,"Combat gloves refreshes rather than stacking partially spent barriers")
 m.clock=5.
 Shooter.tick(m,a)
 check(a.barrier==0,"Combat gloves preserves the normal expiry")
 quit(1 if failures else 0)

func equipment():
 var m=arena(0)
 var a=m.u[1]
 m.humans[1]=true
 check(Shooter.binding(KEY_1)==Cmd.EQUIP and Shooter.binding(KEY_5)==Cmd.SELECT+4 and Shooter.binding(KEY_8)==Cmd.SELECT+7,"Equipment keys cannot spend gold")
 check(Shooter.binding(KEY_Q)==Cmd.LAST_WEAPON and Shooter.binding(KEY_E)==Cmd.ULTIMATE and Shooter.binding(KEY_R)==Cmd.RELOAD,"FPS key bindings")
 check(not Cmd.allowed(2,Cmd.JUMP) and not Cmd.allowed(0,Cmd.RELOAD) and not Cmd.allowed(1,Cmd.PRIMARY),"Only the Shooter has equipment commands and no direct throw RPC")
 a.gold=300
 m.command(1,Cmd.BUY_GUN,a.p)
 m.command(1,Cmd.BUY_GUN+2,a.p)
 m.command(1,Cmd.EQUIP,a.p)
 Shooter.step(a,.3,m.clock)
 var total=a.ammo[0]
 Shooter.trigger(m,a)
 Shooter.trigger(m,a)
 check(a.ammo[0]==total-1,"A single trigger respects the fire interval")
 m.command(1,Cmd.RELOAD,a.p)
 check(a.loading>0 and not a.scope,"Recharge started")
 m.command(1,Cmd.BUY_GUN+1,a.p)
 m.command(1,Cmd.EQUIP+1,a.p)
 a.wait=0.
 Shooter.trigger(m,a)
 check(a.weapon==1 and a.loading==0 and a.ammo[1]==Shooter.CAPACITY[1],"Swap cancels recharge and draw blocks fire")
 Shooter.step(a,.26,m.clock)
 Shooter.trigger(m,a)
 m.command(1,Cmd.LAST_WEAPON,a.p)
 check(a.weapon==0 and a.ammo.slice(0,2)==[total-1,Shooter.CAPACITY[1]-1] and a.wait>1.,"Separate ammo with shared recovery across switches")
 Shooter.step(a,.3,m.clock)
 m.command(1,Cmd.RELOAD,a.p)
 Shooter.step(a,1.1,m.clock)
 check(a.ammo[0]==total and a.ammo[1]<Shooter.CAPACITY[1],"Only the active cell refills")
 a.wait=0.
 a.ammo[0]=0
 Shooter.trigger(m,a)
 check(a.loading>0 and a.ammo[0]==0,"Empty trigger begins a reload")
 m.command(1,Cmd.PREV_WEAPON,a.p)
 check(a.weapon==4,"Wheel wraps backwards")
 m.command(1,Cmd.NEXT_WEAPON,a.p)
 check(a.weapon==0,"Wheel wraps forwards")
 m.command(1,Cmd.EQUIP+2,a.p)
 Shooter.step(a,.26,m.clock)
 Shooter.trigger(m,a)
 check(a.cd[0]>0 and a.weapon==0 and m.strikes.size()==1,"Utility uses the selected slot then returns to a gun")
 m.command(1,Cmd.EQUIP+2,a.p)
 Shooter.step(a,.3,m.clock)
 Shooter.trigger(m,a)
 check(m.strikes.size()==1,"Equipping again cannot reset utility cooldown")
 a.stance=Shooter.CROUCH
 Shooter.step(a,.2,m.clock)
 check(Shooter.eye(a)<1.2 and Shooter.pace(a)<.5,"Crouch lowers perspective and speed")
 m.command(1,Cmd.JUMP,a.p)
 Shooter.step(a,.31,m.clock)
 var air=a.air
 m.command(1,Cmd.JUMP,a.p)
 check(a.air==air and a.lift>1. and a.duck==0,"Midair jump ignored")
 Shooter.step(a,.4,m.clock+1.)
 check(a.lift==0 and a.stance==0,"Landing and expired stance input")
 a.stance=Shooter.RUN
 check(Shooter.pace(a)>1.3,"Shift increases travel speed")
 var b=m.u[5]
 b.p=Vector2(6,0)
 b.duck=1.
 a.weapon=0
 a.ammo[0]=total
 a.aim=Vector3(6,1.12,0).normalized()
 var hp=b.hp
 m.shoot(a)
 check(b.hp==hp,"A crouched player clears a high ray")
 b.duck=0.
 m.shoot(a)
 check(b.hp<hp,"Standing at the same position is exposed")
 b.lift=1.
 var view=TeamView.new().opponent(m,b,true)
 check(view.lift==1. and view.duck==0 and not view.has("ammo"),"Visible pose replicates without disclosing enemy ammo")
 var remaining=a.ammo.duplicate()
 m.hurt(b,a,a.cap*2)
 check(a.ammo==remaining and not a.scope and a.loading==0. and a.stance==0,"Death clears transients")

func tower_rules():
 var m=arena(0)
 var a=m.u[1]
 a.gold=300
 m.command(1,Cmd.BUY_GUN,a.p)
 m.command(1,Cmd.BUY_GUN+1,a.p)
 var behind=m.u[4]
 var tower=m.spawn("tower",1,Vector2(24,0))
 m.Garrison.station(m,tower,m.spawn("archer",1,tower.p))
 var radius=m.Gear.RANGE[m.Gear.CARBINE]
 check(m.STATS.tower[2]==radius and m.sight_radius(tower)>radius,"Tower fire matches carbine with wider scouting")
 var view=TeamView.new()
 a.p=tower.p+Vector2.RIGHT*59.
 check(m.visible_to(a,1) and not view.build(m,1,[]).u[a.id].get("hidden",false),"Tower spots distant enemies in team snapshots")
 a.p.x+=2.
 check(not m.visible_to(a,1) and view.build(m,1,[]).u[a.id].hidden,"Tower sight ends outside 60 m")
 a.p=tower.p+Vector2.RIGHT*(radius+a.r+.1)
 var hp=a.hp
 m.tick_unit(tower,.05)
 check(a.hp==hp and tower.wait==0,"Scouting beyond attack range does not fire")
 a.p.x-=.2
 m.tick_unit(tower,.05)
 check(a.hp<hp and tower.wait>0,"Tower fires at the rifle boundary")
 a.p=Vector2.ZERO
 a.aim=Vector3.RIGHT
 behind.p=Vector2(30,0)
 m.crowns[0].fort.ready=true
 var sniper=m.Gear.SNIPER
 a.weapon=sniper
 a.tuning[sniper]=3
 a.ammo[sniper]=2
 m.shoot(a)
 check(tower.hp==tower.cap and behind.hp==500 and a.ammo[sniper]==1 and a.wait>0,"Tower stops upgraded sniper shots without taking damage")
 m.Gear.resolve(m,a,{orb=2,p=tower.p+Vector2.LEFT*1.5,r=3.,damage=50.})
 check(tower.hp<tower.cap,"Delayed orb still damages tower after switching to sniper")
 tower.p=Vector2(-40,20)
 var gate=m.u[m.crowns[1].fort.gate]
 gate.p=Vector2(24,0)
 m.shoot(a)
 check(gate.hp==gate.cap and a.ammo[sniper]==0,"Gate stays immune after assault unlock")
 a.weapon=m.Gear.CARBINE
 m.shoot(a)
 check(gate.hp<gate.cap,"Carbine still damages the gate")
 behind.p=Vector2(-40,20)
 gate.crew.p=gate.p
 var visible=view.build(m,0,[]).u[gate.id]
 check(visible.has("crew") and not visible.crew.has("id"),"Visible tower reports crew health without private archer orders")
 a.p=Vector2(-90,60)
 check(not view.build(m,0,[]).u[gate.id].has("crew"),"Public gate objective hides crew behind fog")
 a.p=Vector2.ZERO
 var remaining=gate.hp
 a.weapon=sniper
 a.tuning[sniper]=0
 a.ammo[sniper]=2
 a.aim=Vector3(24,m.Garrison.deck(gate)+1.15-Shooter.eye(a),0).normalized()
 m.shoot(a)
 check(not m.Garrison.staffed(gate) and gate.hp==remaining,"Aimed Star rifle shot removes the sentry and preserves the gate")
 gate.wait=0.
 hp=a.hp
 gate.hit=.04
 m.tick_unit(gate,.05)
 check(gate.hit==0,"Vacant tower damage flash expires")
 check(a.hp==hp and gate.wait==0 and m.sight_radius(gate)==4,"Empty gate cannot fire or scout at range")
