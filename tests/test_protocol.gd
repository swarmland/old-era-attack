extends SceneTree

const Match=preload("res://sim/match.gd")
const Cmd=preload("res://sim/commands.gd")
const Stream=preload("res://net/state_stream.gd")
const Replication=preload("res://net/replication.gd")
const Snapshot=preload("res://net/snapshot.gd")
var failures=0

func check(ok:bool,label:String):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func command_ids():
 var expected=[20,21,22,23,24,25,26,27,28,29,39]
 check(Match.Production.CATALOG.size()==expected.size(),"Every production item has a wire ID")
 for i in expected.size():
  check(Cmd.production(i)==expected[i] and Cmd.production_index(expected[i])==i,"Round trip "+Match.Production.CATALOG[i].kind)
 for group in 4:
  var advance=Cmd.march(group,false)
  var defend=Cmd.march(group,true)
  check(advance==30+group and defend==34+group and Cmd.production_index(advance)==-1 and Cmd.production_index(defend)==-1,
   "Army commands are distinct from production for group %d"%group)
 var m=Match.new()
 var before=hash([m.u,m.banks,m.crowns])
 for id in [-1,8,100]: m.command(id,Cmd.RECALL,Vector2.ZERO)
 check(Cmd.RESCUE==16 and not Cmd.allowed(3,Cmd.RESCUE),"Rescue command is distinct from royal orders")
 for action in [-1,4,17,19,40]: m.command(3,action,Vector2.ZERO)
 check(hash([m.u,m.banks,m.crowns])==before,"Invalid slots and unmapped commands have no effect")

func snapshots():
 var duel=Match.new()
 duel.crowns[0].fort.ready=true
 var fort=duel.crowns[1].fort
 duel.u[fort.gate].hp=0.
 for guard in fort.watch: duel.u[guard].hp=0.
 duel.u[0].p=duel.u[7].p
 duel.u[1].kills=6
 duel.hurt(duel.u[0],duel.u[7],999999.)
 var Results=preload("res://hud/results.gd")
 check(Results.featured(duel)==0 and Results.leader(duel)==1,"Regicide credits the actual final blow over the kill leader")
 for side in 2:
  var frame=preload("res://net/team_view.gd").new().build(duel,side,[])
  check(Results.regicide(frame)==0,"Ending credits the same hero for team %d"%side)
 duel.u[7].erase("slain_by")
 check(Results.regicide(duel)==-1 and Results.featured(duel)==1,"A missing final blow never guesses from the kill leader")
 var host=Match.new()
 var client=Match.new()
 host.humans[3]=true
 host.command(3,Cmd.RALLY,Vector2(-23,33))
 host.give_order(0,0,Vector2(12,1),true)
 host.clock=12.5
 host.fx(Vector2.LEFT,Vector2.RIGHT,Color.CYAN)
 client.fx(Vector2.ZERO,Vector2.UP,Color.GOLD)
 var pending=[[Vector2.UP,Vector2.DOWN,Color.WHITE,2.]]
 var raw=Snapshot.encode(host,pending)
 var legacy=[host.u,host.banks,host.clock,host.winner,pending,host.notices,host.humans,host.shrine,host.strikes,host.feed,host.crowns,host.raid]
 check(raw==var_to_bytes(legacy),"Shared snapshot preserves the wire layout and excludes team rallies")
 var state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 check(Snapshot.install(client,state,3,host.rallies[0]),"Compressed snapshot installs")
 check(client.clock==host.clock and client.crowns[0].orders[0]==Vector2(12,1),"All-army order survives replication")
 check(client.effects.size()==2 and client.effects.back()==pending[0],"Pending effects append to unrendered effects")
 check(client.rallies[0].has(3) and client.rallies[1].is_empty(),"Only receiving team's rally list installs")
 var previous=hash([client.u,client.banks,client.clock,client.effects,client.rallies])
 check(not Snapshot.install(client,state.slice(0,3),3,{}),"Truncated snapshot rejected")
 state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 state[2]=10.
 check(not Snapshot.install(client,state,3,{}),"Older state cannot rewind the client")
 state[2]=90.
 check(not Snapshot.install(client,state,3,{4:{}}),"Opponent orders rejected")
 state[1][0].clear()
 check(not Snapshot.install(client,state,3,{}),"Truncated treasury rejected")
 state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 state[2]=90.
 state[-1]=[]
 check(not Snapshot.install(client,state,3,{}),"Wrong field type rejected")
 check(hash([client.u,client.banks,client.clock,client.effects,client.rallies])==previous,"Late validation failure leaves previous state intact")
 check(Snapshot.decode(raw,Snapshot.MAX_BYTES+1).is_empty(),"Oversized snapshot rejected before decompression")

func delivery():
 var stream=Replication.new(0.)
 stream.sent(20,10.)
 stream.sent(22,10.1)
 check(not stream.available() and not stream.expired(11.),"Queue bounded from first unacknowledged send")
 check(not stream.acknowledge(30,11.) and not stream.available(),"Unknown acknowledgement cannot open the window")
 check(stream.acknowledge(22,12.) and stream.outstanding.is_empty(),"Latest complete update supersedes earlier ticks")
 check(not stream.acknowledge(20,13.),"Duplicate acknowledgement ignored")
 check(stream.accepts_input(22,26,20) and not stream.accepts_input(22,44,20) and not stream.accepts_input(24,26,20),"Only recent input from a sent state is valid")
 stream.sent(24,14.)
 check(stream.expired(24.),"Silent peer expires")
 check(not stream.acknowledge(22,25.) and stream.expired(25.),"Old acknowledgement cannot reset timeout")

func incremental():
 var source=Match.new()
 var client=Match.new()
 var stream=Stream.new()
 stream.advance(source,[],2)
 var first=stream.frame(source,[],-1)
 check(first[0]==-1 and Stream.install(client,0,-1,first,{}),"Join uses a full frame")
 source.u[0].cd[1]=4.
 var added=source.spawn("soldier",0,Vector2.ONE)
 stream.advance(source,[],4)
 var delta=stream.frame(source,[],2)
 var before=hash(client.u)
 check(delta[0]==2 and not Stream.install(client,0,0,delta,{}) and hash(client.u)==before,"Missing baseline cannot partially apply changes")
 check(Stream.install(client,0,2,delta,{}) and client.u.has(added.id) and client.u[0].cd[1]==4.,"Spawns and nested cooldowns replicate")
 source.u.erase(added.id)
 source.u[0].extra=true
 stream.advance(source,[],6)
 var catch_up=stream.frame(source,[],2)
 check(catch_up[0]==-1 and Stream.install(client,0,2,catch_up,{}),"Skipped send recovers through a full frame")
 source.u[0].erase("extra")
 source.u[0].other=2
 stream.advance(source,[],8)
 check(Stream.install(client,0,6,stream.frame(source,[],6),{}) and not client.u[0].has("extra") and client.u[0].other==2,"Same-size field replacement")
 var dead=source.spawn("soldier",1,Vector2.ZERO)
 stream.advance(source,[],10)
 Stream.install(client,0,8,stream.frame(source,[],8),{})
 source.u.erase(dead.id)
 stream.advance(source,[],12)
 check(Stream.install(client,0,10,stream.frame(source,[],10),{}) and not client.u.has(dead.id),"Unit removal on a delta")
 stream.advance(source,[],42)
 check(stream.frame(source,[],12)[0]==-1,"Periodic refresh limits delta chain length")
 source.winner=0
 stream.advance(source,[],44)
 check(stream.frame(source,[],42)[0]==-1,"Final frame is self-contained")
 var flow=Replication.new(0.)
 flow.sent(44,1.,true)
 check(not flow.available(),"No repeated traffic at match end")
 flow.acknowledge(44,1.1,false)
 check(flow.force_full and flow.available(),"Failed final frame can be retried")

func melee_effect():
 var host=Match.new()
 var client=Match.new()
 var attacker=host.spawn("soldier",0,Vector2.LEFT)
 var target=host.spawn("soldier",1,Vector2(.6,0.))
 host.basic_attack(attacker,target,host.troop_stats(attacker),false)
 var raw=Snapshot.encode(host,host.effects)
 var state=Snapshot.decode(raw.compress(Snapshot.COMPRESSION),raw.size())
 check(Snapshot.install(client,state,3,{}),"Snapshot with sword strike installs")
 check(not client.effects.is_empty() and client.effects.back()[3]==Match.Clash.CONTACT,"Sword contact remains distinct from a projectile on the client")

func _initialize():
 melee_effect()
 incremental()
 delivery()
 command_ids()
 snapshots()
 quit(failures)
