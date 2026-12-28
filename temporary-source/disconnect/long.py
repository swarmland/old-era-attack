from helpers import edit,Path
p=Path("game.gd")
s=p.read_text()
a=s.index('func _reset_for_return():')
b=s.index('func _take_break():',a)
p.write_text(s[:a]+s[b:])
edit('game.gd',(' _reset_for_return()', ' retry.clear_connection(self)'),('# Clear the old world, controls and delta baseline before opening a new peer.\n',''),(' if votes.frozen(): return',' if votes.frozen(): return'))
edit('reconnect.gd',(' func poll(game):',''' # A prolonged outage can need dozens of attempts. Drop only the failed
 # transport once the previous world and snapshot baseline have been cleared.
 func clear_connection(game):
  if game.mode=="connecting" and until>0.:
   game.mode="menu"
   game.multiplayer.multiplayer_peer.close()
   game.multiplayer.multiplayer_peer=OfflineMultiplayerPeer.new()
   game.joining_slot=-1
   return
  var route=game.lobby
  game.reset()
  game.lobby=route
  game.lobby.staging=false
  game.retry=self

 func poll(game):'''))
edit('test_comms.gd',(' check(ally.mode=="connecting" and rival.votes.held&2,"Other players see the disconnected seat during pause")',''' check(ally.mode=="connecting" and rival.votes.held&2,"Other players see the disconnected seat during pause")
 # Advance the outage clock three minutes while the other guest stays healthy.
 host.elapsed+=180.
 host.streams[peer].last_progress+=180.
 ally.elapsed+=180.
 var blank=ally.sim
 ally.connection_lost("Simulated failed retry")
 check(ally.sim==blank and ally.retry.until>ally.elapsed and ally.retry.ticket==ticket,"Long outage retains credentials without rebuilding the world")
 ally.retry.next_attempt=ally.elapsed'''),
(' check(host.votes.ballot_end==0.,"Cooldown blocks an immediate repeat")',''' check(host.votes.ballot_end==0.,"Cooldown blocks an immediate repeat")
 host.votes.cooldown=0.
 ballot_key(host,KEY_F9)
 var epoch=host.votes.generation
 host.votes.ballot_end=host.elapsed
 host.votes.update()
 check(host.votes.generation>epoch and not host.votes.yes and not host.votes.paused,"Expired ballot clears earlier votes")'''),
(' ally.set_options(true)\n await click_action(ally,31)\n await click_action(ally,ally.hud.LobbyHUD.BREAK)',''' ballot_key(ally,KEY_F9)
 ballot_key(rival,KEY_F9)
 for i in 140:
  await process_frame
  if ally.votes.paused and rival.votes.paused: break
 check(server.votes.paused and ally.votes.paused and rival.votes.paused,"Dedicated pause counts only the two connected humans")
 server.votes.deadline=server.elapsed
 server.votes.update()
 check(server.votes.ending and server.votes.paused,"Pause cap starts the countdown without a resume vote")
 server.votes.deadline=server.elapsed
 server.votes.update()
 check(not server.votes.paused,"Pause cap returns the server to live play")
 ally.set_options(true)
 await click_action(ally,31)
 await click_action(ally,ally.hud.LobbyHUD.BREAK)'''))
