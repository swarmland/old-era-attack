from helpers import edit
edit("test_comms.gd",(''' ally.reset()
 rival.reset()
 host.reset()
 await create_timer(.2).timeout
 await private_session''',''' # A host can revoke one connection without affecting the opposing side.
 var departing=ally.multiplayer.get_unique_id()
 var before=rival.last_state_tick
 host.remove_peer=departing
 host.confirm_removal()
 check(not host.sim.humans.has(1) and not host.seats.tickets.has(1) and not host.streams.has(departing),"Removal immediately frees the seat, credential and stream")
 for i in 240:
  await process_frame
  if ally.mode=="menu" and rival.last_state_tick>before and host.closing.is_empty(): break
 check(ally.mode=="menu" and ally.status.contains("removed") and ally.retry.ticket.is_empty(),"Removed client gets a reason and does not reconnect")
 check(host.closing.is_empty() and rival.mode=="join" and rival.last_state_tick>before,"Unaffected client keeps playing through removal")
 host.leave_match()
 for i in 240:
  await process_frame
  if host.mode=="menu" and rival.mode=="menu": break
 check(host.mode=="menu" and host.peers.is_empty() and host.closing.is_empty(),"Host finishes graceful shutdown")
 check(rival.mode=="menu" and rival.status.contains("closed") and rival.retry.until==0.,"Host shutdown skips retries for remaining clients")
 await create_timer(.2).timeout
 await private_session'''),(''' ally.reset()
 rival.reset()
 host.reset()
 ally.address.text="127.0.0.1"''',''' rival.leave_match()
 for i in 180:
  await process_frame
  if rival.mode=="menu" and not host.sim.humans.has(7): break
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:
  await process_frame
  if rival.matcher.visible(): break
 check(rival.matcher.visible(),"A departing guest can browse again")
 host.leave_match()
 for i in 240:
  await process_frame
  if host.mode=="menu" and ally.mode=="menu" and rival.mode=="menu": break
 check(ally.status.contains("closed") and rival.status.contains("closed") and host.mode=="menu","Host closure notifies seated guests and seat browsers")
 ally.address.text="127.0.0.1"'''))
