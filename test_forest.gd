extends SceneTree
const Match=preload("res://match.gd")
const Forest=preload("res://forest.gd")
const View=preload("res://team_view.gd")
const Snapshot=preload("res://snapshot.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func arena():
 var m=Match.new()
 for id in m.u.keys():
  if id>=8: m.u.erase(id)
  else:
   m.humans[id]=true
   if m.u[id].has("ranks"): m.u[id].ranks=[1,1,1,1]
   m.u[id].p=Vector2(-40+id*3,22)
 m.u[2].p=Vector2.ZERO
 for b in m.u.values(): b.goal=b.p
 m.Wizard.claim(m.u[2],1)
 return m

func channels():
 var m=arena()
 var a=m.u[2]
 var hero=m.u[0]
 hero.hp-=500
 hero.p=Vector2.RIGHT*6
 a.hp=500.
 var foe=m.u[4]
 foe.p=hero.p
 foe.hp=500.
 m.command(2,0,a.p)
 m.clock=.49
 m.resolve_strikes()
 check(a.spell and a.hp==500 and a.mana==100,"Cloud has startup time")
 m.clock=.5
 m.resolve_strikes()
 check(a.hp==524 and hero.hp==hero.cap-452 and foe.hp==500,"First rain heals nearby allies only")
 check(a.mana==80 and a.cd[0]==13 and m.support[0].has(2),"First pulse commits mana and support")
 hero.p=Vector2.RIGHT*9
 m.clock=1.5
 m.resolve_strikes()
 check(a.hp==572 and hero.hp==hero.cap-452,"Moving out stops healing and time skips retain pulses")
 m.command(2,m.Cmd.CANCEL_CAST,a.p)
 m.clock=5.
 m.resolve_strikes()
 check(a.hp==572 and not a.spell and a.mana==80,"Stopping the cloud never refunds spent mana")
 a.mana=0.
 m.command(2,2,a.p)
 check(not a.spell,"Meditation needs nature")
 var source=m.spawn("water",2,Vector2.RIGHT*5)
 hero.p=a.p
 m.command(2,2,Vector2.RIGHT*15)
 check(a.spell and a.spell.q==a.p,"Zero mana meditation anchors on the caster")
 m.clock+=1.
 m.resolve_strikes()
 check(a.hp==742 and a.mana==18 and hero.hp==hero.cap-420,"Meditation restores health, mana and allied health")
 m.hurt(foe,a,10.)
 check(not a.spell and a.cd[2]>0,"Damage interrupts after recovery begins")
 source.hp=0
 a.cd[2]=0
 var tree=m.spawn("tree",2,Vector2.UP*5)
 m.command(2,2,a.p)
 check(a.spell,"Tree permits meditation")
 tree.hp=0
 m.clock+=.5
 m.resolve_strikes()
 check(not a.spell and a.cd[2]==0,"Losing the last tree before first pulse cancels for free")

func grove():
 var m=arena()
 var a=m.u[2]
 var q=Vector2.RIGHT*9
 var shape=PackedVector2Array([Vector2(3,-6),Vector2(15,-6),Vector2(15,6),Vector2(3,6)])
 m.command(2,1,q,PackedVector2Array([Vector2(NAN,0)]))
 check(not a.spell,"Reject nonfinite root points")
 m.command(2,1,q,shape)
 check(a.spell and a.spell.ends==5 and a.spell.outline.size()==4,"Draw a four-corner grove")
 m.clock=4.99
 m.resolve_strikes()
 check(not m.has(0,"vine") and not m.has(2,"tree"),"No early growth")
 var start=m.serial
 m.clock=5.
 m.resolve_strikes()
 var vine=m.u[start]
 var trees=Forest.forest(m,q)
 check(vine.k=="vine" and vine.life<0 and trees.size()==3,"Persistent heart and three trees grow together")
 check(a.mana==80 and a.cd[1]==24,"Growth pays once")
 var b=m.u[4]
 b.p=Vector2(14,5)
 m.tick_unit(vine,.05)
 check(b.hp==b.cap-10 and b.slow_until>m.clock,"Inside takes damage and slow")
 b.p=Vector2(16,5)
 m.clock+=2.
 m.tick_unit(vine,2.)
 check(b.hp==b.cap-10 and b.slow_until<m.clock,"Outside the polygon is safe")
 m.hurt(b,vine,1.)
 check(vine.hit>0,"Damaged root heart briefly signals combat")
 m.tick_unit(vine,.2)
 check(vine.hit==0,"Persistent vines cannot sustain combat music after one hit")
 var view=View.new().build(m,1,[])
 var raw=Snapshot.encode(view,[])
 var state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 var client=Match.new()
 check(Snapshot.install(client,state,4,{}) and client.u[start].outline==vine.outline,"Visible root outline survives a network round trip")
 var tree=trees[0]
 m.hurt(b,tree,100000.)
 check(tree.hp>0,"Attacks cannot cut the trees")
 var worker=m.spawn("villager",0,tree.p)
 worker.job=tree.id
 worker.manual=true
 var wood=m.banks[0][1]
 for i in 10:
  worker.wait=0
  m.Vale.work(m,worker,.05,4.)
  if tree.hp==0: break
 check(tree.hp==0 and m.banks[0][1]==wood+45,"Harvest produces finite wood")
 var gold=b.gold
 m.hurt(b,vine,500)
 check(vine.hp==0 and b.gold==gold and trees[1].hp>0,"Destroying the heart gives no bounty and leaves trees")
 var guarded=m.spawn("tree",2,q)
 guarded.guards=[b.id]
 var distant=m.spawn("tree",2,q+Vector2.UP*12)
 var first=m.serial
 m.command(2,3,q)
 check(a.spell and trees[1].hp>0,"Awakening has a cast time")
 m.clock=a.spell.ends
 m.resolve_strikes()
 check(m.serial==first+2 and guarded.hp>0 and distant.hp>0,"Raise all nearby unguarded trees only")
 for id in range(first,m.serial):
  var unit=m.u[id]
  check(unit.k=="treant" and unit.life==30 and unit.summoner==a.id and unit.t==a.t,"Treants join caster and expire")
  var hp=b.hp
  m.basic_attack(unit,b,m.troop_stats(unit),false)
  check(b.hp<hp,"Treant attacks")
 a.cd[3]=0
 m.command(2,3,q)
 check(not a.spell and a.mana==60,"No empty recast")

func rain_visibility():
 var m=arena()
 var caster=m.u[2]
 var victim=m.u[4]
 for slot in range(4,8): m.u[slot].p=Vector2(110.,30.)
 victim.p=Vector2(12.,0.)
 m.command(2,0,Vector2(5.,0.))
 var view=View.new()
 var raw=Snapshot.encode(view.build(m,1,[]),[])
 var state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 var client=Match.new()
 check(Snapshot.install(client,state,4,{}),"Remote team can receive a healing cloud")
 var remote=client.u[2]
 var cue=remote.get("shower",{})
 check(cue=={p=caster.spell.q,r=Forest.RAIN+caster.spell.rad,rest=false},"Visible enemy rain has a matching centre and radius")
 check(remote.spell.size()==2 and not remote.spell.has("pulses"),"Public weather does not expose private channel state")
 var malformed=client.u.duplicate(true)
 malformed[2].shower.p=Vector2.INF
 check(not Snapshot.valid_units(malformed,4),"Invalid weather coordinates never reach the renderer")
 malformed[2].shower=cue
 malformed[2].drain=cue
 check(not Snapshot.valid_units(malformed,4),"A channel cannot show opposing area effects at once")
 victim.p=Vector2(-16.,0.)
 var enemy=view.build(m,1,[]).u[2]
 check(enemy.has("spell") and not enemy.has("shower"),"A visible caster cannot disclose an unseen cloud")
 victim.p=Vector2(80.,0.)
 check(not view.build(m,1,[]).u[2].has("shower"),"Fog conceals the cloud")
 victim.p=Vector2(4.,0.)
 m.command(2,m.Cmd.CANCEL_CAST,Vector2.ZERO)
 check(not view.build(m,1,[]).u[2].has("shower"),"Cancellation removes public weather")
 m.spawn("tree",2,Vector2(1.,0.))
 m.command(2,2,caster.p)
 check(view.build(m,1,[]).u[2].get("shower",{})=={p=caster.p,r=Forest.REST,rest=true},"Visible meditation uses its smaller aura")

func _initialize():
 rain_visibility()
 channels()
 grove()
 quit(failures)
