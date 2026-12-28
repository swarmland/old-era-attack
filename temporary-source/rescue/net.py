exec(open('.tmp/rescue/edit.py').read().split("edit('commands'")[0])
edit('test_comms',(' check(not rival.comms.history.is_empty() and server.comms.history.is_empty(),"Server relays chat without local playback")',''' check(not rival.comms.history.is_empty() and server.comms.history.is_empty(),"Server relays chat without local playback")
 var hero=server.sim.u[0]
 var helper=server.sim.u[1]
 hero.p=Vector2(-46,0)
 helper.p=hero.p+Vector2.RIGHT
 server.sim.hurt(server.sim.u[4],hero,hero.cap)
 for i in 120:
  await process_frame
  if ally.sim.u[0].hp==0 and rival.sim.u[0].hp==0: break
 rival.issue(rival.Cmd.RESCUE,Vector2.ZERO)
 for i in 120:
  await process_frame
  if ally.sim.u[0].has("carrier") and rival.sim.u[0].has("carrier"): break
 check(hero.get("carrier")==1 and ally.sim.u[0].get("carrier")==1 and rival.sim.u[0].get("carrier")==1,"Dedicated pickup reaches both clients")
 helper.p=server.sim.Rescue.shrine(0)
 for i in 120:
  await process_frame
  if ally.sim.u[0].hp>0 and rival.sim.u[0].hp>0: break
 check(hero.hp==hero.cap and not ally.sim.u[0].has("carrier") and rival.sim.u[0].respawn==0,"Shrine delivery clears the rescue link over ENet")'''))
edit('test_protocol',(' for action in [-1,4,16,19,40]:',' check(Cmd.RESCUE==16 and not Cmd.allowed(3,Cmd.RESCUE),"Rescue command is distinct from royal orders")\n for action in [-1,4,17,19,40]:'))
from pathlib import Path
for name in ['MULTIPLAYER.md','README.md','DEVOPS.md']:
 p=Path(name)
 s=p.read_text().replace('Protocol 7','Protocol 8').replace('protocol 7','protocol 8')
 if name=='MULTIPLAYER.md':
  s=s.replace('## Friends and private lobbies','''Upgrade host and clients together. Protocol 8 adds the rescue action (16). The server selects the nearest eligible fallen ally using its own positions. The client cannot specify a body, revive time or destination. Only teammates receive the carrier link and respawn timer. Automatic returns, early delivery and dropping a body clear the link on the next update.

## Friends and private lobbies''')
 p.write_text(s)
