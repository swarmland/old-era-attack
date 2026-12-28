from helpers import edit,Path
p=Path("game.gd")
s=p.read_text()
a=s.index('  if elapsed>=retry.until:')
b=s.index(' elif mode=="connecting" and elapsed-connecting>',a)
s=s[:a]+'''  retry.poll(self)
'''+s[b:]
p.write_text(s)
edit('game.gd',('var retry=Reconnect.Retry.new()', '''var retry=Reconnect.Retry.new()
var votes=preload("res://match_pause.gd").new()'''),
(' multiplayer.server_relay=false',' votes.name="MatchPause"\n add_child(votes)\n multiplayer.server_relay=false'),
('  seats.hold(slot,elapsed,hold_seconds)','  votes.forget(slot)\n  seats.hold(slot,elapsed,hold_seconds)'),
('func reset(msg=""):', 'func reset(msg=""):\n votes.reset()'),
('return mode=="host" and not lobby.staging and streams.has(peer)', 'return mode=="host" and not lobby.staging and not votes.paused and tick>=votes.input_floor \\\n  and streams.has(peer)'),
(' if tutorial_paused() or stalled() or leaving',' if votes.paused or tutorial_paused() or stalled() or leaving'),
('orders:Dictionary,holds:int):','orders:Dictionary,holds:int,pause_state:PackedInt32Array):'),
(' lobby.held_mask=maxi(0,holds)',' lobby.held_mask=maxi(0,holds)\n votes.install(pause_state)'),
(' var views=[null,null]',' var views=[null,null]\n var pause_state=votes.state()'),
('lobby.held_mask if lobby.staging else -1)','lobby.held_mask if lobby.staging else -1,pause_state)'),
(' if comms.handle(e): return',' if comms.handle(e) or votes.key(e): return'),
('func advance_match(dt):','func advance_match(dt):\n if votes.frozen(): return'),
(' elapsed+=dt\n check_connections()', ' elapsed+=dt\n check_connections()\n votes.update()'),
('   seats=Reconnect.Seats.new()','   votes.reset()\n   seats=Reconnect.Seats.new()'),
('  if not stalled(): controls.rpc_id', '  if not votes.paused and not stalled(): controls.rpc_id'))
edit('reconnect.gd',('const HOLD_SECONDS=30.\nconst BREAK_SECONDS=90.\nconst RETRY_SECONDS=20.', '''const HOLD_SECONDS=600.
const BREAK_SECONDS=HOLD_SECONDS
const RETRY_SECONDS=HOLD_SECONDS'''),
(' func connected():',''' func poll(game):
  if game.elapsed>=until:
   game.reset("Reconnect timed out. Join again.")
  elif next_attempt>0.:
   if game.elapsed>=next_attempt:
    next_attempt=0.
    game.connecting=game.elapsed
    game.start("join")
    if game.multiplayer.multiplayer_peer is OfflineMultiplayerPeer: game.connection_lost("Retry failed")
  elif game.elapsed-game.connecting>ATTEMPT_SECONDS: game.connection_lost("Retry timed out")

 func connected():'''),
(' game.away_slot=game.me',' game.votes.forget(game.me)\n game.away_slot=game.me'))
edit('replication.gd',('# A guest can request a timed reservation before leaving the transport.\nconst VERSION=27','# Snapshots include the authoritative pause ballot and recovery status.\nconst VERSION=28'))
edit('hud.gd',('    6: game.set_options(false)','    6: game.set_options(false)\n    94: game.votes.vote()'),
('  if game.retry.until>0.: phase="Reconnecting   %ds"%ceili(maxf(0.,game.retry.until-game.elapsed))','''  if game.retry.until>0.:
   var left=ceili(maxf(0.,game.retry.until-game.elapsed))
   phase="Reconnecting   %d:%02d"%[left/60,left%60]'''),
(' draw_overlays(sim,a,objective)\n if game.build_open:', ' draw_overlays(sim,a,objective)\n game.votes.draw(self)\n if game.build_open:'),
(' label(x+32,y+107,"Solo game paused" if game.mode=="solo" else "Online match continues",17,GOLD,bold)',''' if game.mode=="solo": label(x+32,y+107,"Solo game paused",17,GOLD,bold)
 else: button(x+32,y+81,266,35,game.votes.BUTTON,game.votes.action())'''))
edit('lobby_hud.gd',('hold your seat for %d seconds."%game.Reconnect.BREAK_SECONDS','hold your seat for %d minutes."%int(game.Reconnect.BREAK_SECONDS/60.)'))
edit('test_matchmaking.gd',('seats,32.', 'seats,2.+Reconnect.HOLD_SECONDS'),('seats,33.', 'seats,3.+Reconnect.HOLD_SECONDS'))
edit('test_recovery.gd',('seats.check(2,ticket,70.)','seats.check(2,ticket,40.+Reconnect.HOLD_SECONDS)'),('seats.check(2,"",70.)','seats.check(2,"",40.+Reconnect.HOLD_SECONDS)'),('retry.until==25.', 'retry.until==605.'),('ticket,30.)','ticket,599.)'))
edit('test_comms.gd',('server.elapsed+91.', 'server.elapsed+server.Reconnect.BREAK_SECONDS+1.'),('host.elapsed+80.', 'host.elapsed+590.'))
