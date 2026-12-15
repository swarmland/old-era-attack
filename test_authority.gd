extends SceneTree

const Match=preload("res://match.gd")
const View=preload("res://team_view.gd")
const Stream=preload("res://state_stream.gd")
const Replication=preload("res://replication.gd")
const Roster=preload("res://roster.gd")
const Cmd=preload("res://commands.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func team_frames(team):
 var host=Match.new()
 var player=Roster.king(team)
 var other=1-team
 var enemy=host.u[Roster.slot(other,Roster.SHOOTER)]
 var local=host.u[player]
 var hidden=host.spawn("cavalry",other,enemy.p)
 host.note(enemy,"Private note")
 host.note(local,"Local note")
 enemy.hp=17
 enemy.gold=23456
 enemy.goal=Vector2(27,-39)
 enemy.items.append("Combat gloves")
 host.give_order(other,0,Vector2(10,9),true)
 host.fx(enemy.p,enemy.p,Color.GOLD)
 host.fx(local.p,enemy.p,Color.CYAN)
 host.fx(local.p,local.p,Color.WHITE)
 host.windup(enemy,enemy.p,2.,1.,2.)
 host.windup(enemy,local.p,2.,1.,2.)
 var original=hash([host.u,host.banks,host.crowns,host.effects,host.strikes])
 var projector=View.new()
 var view=projector.build(host,team,host.effects)
 var wire=Stream.new()
 wire.advance(view,view.effects,2)
 var client=Match.new()
 var name=Roster.TEAMS[team]+" "
 check(Stream.install(client,player,-1,wire.frame(view,view.effects,-1),{}),name+"filtered full snapshot")
 var mask=client.u[enemy.id]
 check(mask.hidden and mask.p!=enemy.p and mask.hp==0 and not client.u.has(hidden.id),name+"hidden actors absent")
 check(not mask.has("weapon") and not mask.has("shot_at"),name+"hidden Shooter pose is private")
 check(not mask.has("gold") and not mask.has("items") and not mask.has("aim") and not mask.has("goal"),name+"no hidden actor secrets")
 check(client.banks[other]==[0,0,0,0] and not client.crowns[other].has("orders") and client.crowns[other].town.is_empty(),name+"enemy economy and plans private")
 check(client.banks[team]==host.banks[team] and client.crowns[team]==host.crowns[team],name+"friendly economy retained")
 check(client.notices.has(player) and not client.notices.has(enemy.id),name+"other team notices omitted")
 check(client.strikes.size()==1 and client.strikes[0].p==local.p and client.strike_team(client.strikes[0])==other,name+"visible hazard without caster tracking")
 check(client.effects.size()==1 and client.effects[0][2]==Color.WHITE,name+"hidden effects and tracers suppressed")
 check(client.king_alive(other) and client.u[enemy.id].kills==enemy.kills,name+"public scoreboard intact")
 check(hash([host.u,host.banks,host.crowns,host.effects,host.strikes])==original,name+"projection leaves server unchanged")
 var fighter=host.u[Roster.slot(other,Roster.WARRIOR)]
 fighter.lineage=Roster.Race.ORC
 var home=fighter.p
 fighter.p=local.p+Vector2.RIGHT*3
 host.command(fighter.id,Cmd.TRAIN_SKILL+2,local.p)
 host.command(fighter.id,Cmd.THIRD,local.p)
 var origin=enemy.p
 enemy.p=local.p+Vector2.ONE
 hidden.p=enemy.p
 view=projector.build(host,team,[])
 wire.advance(view,[],4)
 check(Stream.install(client,player,2,wire.frame(view,[],2),{}),name+"entering sight delta")
 var guard=client.u[fighter.id]
 check(guard.get("guard_dir")==Vector2.LEFT and guard.guard_until>host.clock and not guard.has("momentum"),name+"visible guard reveals only the arc")
 host.clock=host.Warrior.GUARD_TIME
 check(not projector.build(host,team,[]).u[fighter.id].has("guard_dir"),name+"expired guard direction stays private")
 fighter.p=home
 fighter.counter_until=host.clock+.2
 var visible=client.u[enemy.id]
 check(visible.p==enemy.p and visible.hp==17 and client.u.has(hidden.id),name+"visible enemy can be rendered")
 check(visible.weapon==enemy.weapon and visible.loading==enemy.loading and not visible.has("ammo") and not visible.has("aim"),name+"visible Shooter pose omits ammo and aim")
 check(not visible.has("items") and not visible.has("cd") and not visible.has("goal") and not visible.has("gold"),name+"visible opponents still keep private stats")
 enemy.p=origin
 hidden.p=origin
 view=projector.build(host,team,[])
 wire.advance(view,[],6)
 check(Stream.install(client,player,4,wire.frame(view,[],4),{}),name+"leaving sight delta")
 check(not client.u[fighter.id].has("guard_dir") and not client.u[fighter.id].has("counter_until"),name+"fog removes guard state")
 check(not client.u.has(hidden.id) and client.u[enemy.id].hidden and client.u[enemy.id].p!=origin,name+"fog removes stale actors")
 check(Stream.install(client,player,2,wire.frame(view,[],2),{}) and client.u[enemy.id].hidden,name+"recovery frame preserves fog")

func requests():
 var spells=Replication.new(0.)
 for spell in [Cmd.FROST,Cmd.PURIFY,Cmd.SHATTER]:
  check(spells.allow_action(Roster.WIZARD,spell,Vector2.RIGHT,1.),"Wizard may issue alternate %d"%spell)
  check(not spells.allow_action(Roster.SHOOTER,spell,Vector2.RIGHT,1.),"Non-Wizard cannot issue alternate %d"%spell)
 var stream=Replication.new(0.)
 stream.sent(4,.2)
 stream.sent(8,.4)
 check(not stream.accepts_input(6,9,20) and stream.accepts_input(4,9,20),"Only frames sent to this peer may anchor input")
 check(not stream.allow_controls(Roster.KING,Vector2.ZERO,Vector3.RIGHT,1.),"King cannot send continuous movement")
 check(not stream.allow_controls(Roster.SHOOTER,Vector2.ONE,Vector3.RIGHT,1.),"Reject excess movement")
 for role in [Roster.WARRIOR,Roster.WIZARD]:
  check(not stream.allow_controls(role,Vector2.RIGHT,Vector3.RIGHT,1.),"Click heroes reject continuous movement")
  check(stream.allow_action(role,Cmd.MOVE,Vector2.RIGHT,1.),"Click heroes accept map destinations")
 check(not stream.allow_controls(Roster.SHOOTER,Vector2.ZERO,Vector3.ZERO,1.),"Reject degenerate aim")
 check(not stream.allow_action(Roster.WARRIOR,Cmd.FARM,Vector2.ZERO,1.),"Hero cannot issue construction")
 check(not stream.allow_action(Roster.KING,Cmd.POWER,Vector2.ZERO,1.),"King cannot issue hero purchases")
 check(not stream.allow_action(Roster.SHOOTER,Cmd.MOVE,Vector2.ZERO,1.),"Mouse-look roles cannot issue overhead movement")
 check(not stream.allow_action(Roster.KING,Cmd.FARM,Vector2(NAN,0.),1.),"Nonfinite point rejected")
 for i in 20: stream.allow_action(Roster.SHOOTER,Cmd.RELOAD,Vector2.ZERO,1.)
 check(not stream.allow_action(Roster.SHOOTER,Cmd.RELOAD,Vector2.ZERO,1.),"Bound bursts of actions")
 check(stream.allow_controls(Roster.SHOOTER,Vector2.LEFT,Vector3.RIGHT,1.),"Separate continuous input budget")
 check(stream.allow_action(Roster.SHOOTER,Cmd.RELOAD,Vector2.ZERO,2.),"Budget replenishes")

func spell_frames():
 var host=Match.new()
 var mage=host.u[2]
 host.command(2,Cmd.TRAIN_SKILL,mage.p)
 host.command(2,Cmd.PRIMARY,mage.p)
 var view=View.new()
 var stream=Stream.new()
 var client=Match.new()
 var state=view.build(host,0,[])
 stream.advance(state,[],2)
 check(Stream.install(client,2,-1,stream.frame(state,[],-1),{}) and client.u[2].spell==mage.spell,"Allies receive cast and target")
 check(not view.build(host,1,[]).u[2].has("spell"),"Fog hides enemy casts")
 host.u[4].p=mage.p+Vector2.RIGHT
 var visible=view.build(host,1,[]).u[2]
 check(visible.spell.size()==2 and visible.spell.ends==mage.spell.ends and not visible.spell.has("q"),"Visible cast exposes timing only")
 host.command(2,Cmd.CANCEL_CAST,mage.p)
 state=view.build(host,0,[])
 stream.advance(state,[],4)
 check(Stream.install(client,2,2,stream.frame(state,[],2),{}) and client.u[2].spell.is_empty(),"Cancellation clears the client cast bar")
 check(Cmd.allowed(2,Cmd.CANCEL_CAST) and not Cmd.allowed(3,Cmd.CANCEL_CAST),"Only Wizard can cancel a spell")

func _initialize():
 spell_frames()
 requests()
 for team in 2: team_frames(team)
 quit(failures)
