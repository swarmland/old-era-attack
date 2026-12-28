extends SceneTree

const Match=preload("res://.tmp/reuse/original/match.gd")
const Cmd=preload("res://.tmp/reuse/original/commands.gd")
const Snapshot=preload("res://.tmp/reuse/original/snapshot.gd")
var failures=0

func check(ok:bool,label:String):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func command_ids():
 var expected=[20,21,22,23,24,25,26,27,28,29,39]
 check(Match.ORDERS.size()==expected.size(),"Every production item has a wire ID")
 for i in expected.size():
  check(Cmd.production(i)==expected[i] and Cmd.production_index(expected[i])==i,"Round trip "+Match.ORDERS[i])
 for group in 4:
  var advance=Cmd.march(group,false)
  var defend=Cmd.march(group,true)
  check(advance==30+group and defend==34+group and Cmd.production_index(advance)==-1 and Cmd.production_index(defend)==-1,
   "Army commands are distinct from production for group %d"%group)
 var m=Match.new()
 var before=hash([m.u,m.banks,m.crowns])
 for id in [-1,8,100]: m.command(id,Cmd.RECALL,Vector2.ZERO)
 for action in [-1,4,16,19,40]: m.command(3,action,Vector2.ZERO)
 check(hash([m.u,m.banks,m.crowns])==before,"Invalid slots and unmapped commands have no effect")

func snapshots():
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
 var state=Snapshot.decode(raw.compress(),raw.size())
 check(Snapshot.install(client,state,3,host.rallies[0]),"Compressed snapshot installs")
 check(client.clock==host.clock and client.crowns[0].orders[0]==Vector2(12,1),"All-army order survives replication")
 check(client.effects.size()==2 and client.effects.back()==pending[0],"Pending effects append to unrendered effects")
 check(client.rallies[0].has(3) and client.rallies[1].is_empty(),"Only receiving team's rally list installs")
 var previous=hash([client.u,client.banks,client.clock,client.effects,client.rallies])
 check(not Snapshot.install(client,state.slice(0,3),3,{}),"Truncated snapshot rejected")
 state[2]=90.
 state[-1]=[]
 check(not Snapshot.install(client,state,3,{}),"Wrong field type rejected")
 check(hash([client.u,client.banks,client.clock,client.effects,client.rallies])==previous,"Late validation failure leaves previous state intact")
 check(Snapshot.decode(raw,Snapshot.MAX_BYTES+1).is_empty(),"Oversized snapshot rejected before decompression")

func _initialize():
 command_ids()
 snapshots()
 quit(failures)
