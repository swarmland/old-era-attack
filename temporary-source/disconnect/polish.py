from helpers import edit
edit('game.gd',('const EMPTY_RESET_SECONDS=90.', 'const EMPTY_RESET_SECONDS=Reconnect.BREAK_SECONDS'),
(' # Clear the old world, controls and delta baseline before opening a new peer.',''' _reset_for_return()
 retry.schedule(elapsed)
 mode="connecting"
 status="Reconnecting"

# Clear the old world, controls and delta baseline before opening a new peer.
func _reset_for_return():'''),
(' retry=saved\n retry.schedule(elapsed)\n mode="connecting"\n status="Reconnecting"',' retry=saved'),
('  var saved=[retry,lobby,break_until]\n  reset()\n  retry=saved[0]\n  lobby=saved[1]\n  break_until=saved[2]', '''  var deadline=break_until
  _reset_for_return()
  break_until=deadline'''),
('  break_until=elapsed+Reconnect.BREAK_SECONDS','  leave_reason="Seat hold unconfirmed. Join again."\n  break_until=elapsed+Reconnect.BREAK_SECONDS'),
(' drop(peer)\n seats.deadlines[slot]=elapsed+Reconnect.BREAK_SECONDS',' drop(peer,Reconnect.BREAK_SECONDS)'),
(' var slot=peers[peer]\n drop(peer,Reconnect.BREAK_SECONDS)',' drop(peer,Reconnect.BREAK_SECONDS)'),
('func drop(peer):','func drop(peer,hold_seconds=Reconnect.HOLD_SECONDS):'),
('seats.hold(slot,elapsed)','seats.hold(slot,elapsed,hold_seconds)'))
edit('reconnect.gd',('func hold(slot:int,now:float):','func hold(slot:int,now:float,duration:float=HOLD_SECONDS):'),('deadlines[slot]=now+HOLD_SECONDS','deadlines[slot]=now+duration'))
edit('replication.gd',('# Host shutdown and player removal now have explicit reliable notifications.','# A guest can request a timed reservation before leaving the transport.'))
edit('lobby_hud.gd',(' var hint="Returning to the menu gives up your ticket."',' var hint="Main menu discards your ticket. The hold expires on its own."'),
('  var host=game.mode=="host"\n  h.label(x,y+39,"Stay open to host while a bot plays for you." if host else "Take a break to hold your seat for 90 seconds.",16,h.GOLD,h.body,true)','''  var host=game.mode=="host"
  var hint="Keep hosting lets a bot play for you while this game stays open."
  if not host: hint="Take a break holds your seat for %d seconds."%game.Reconnect.BREAK_SECONDS
  h.label(x,y+39,hint,16,h.GOLD,h.body,true)'''),
('Keep hosting lets a bot play for you while this game stays open.', 'Keep hosting and a bot plays for you. Leave this game open.'),
('Take a break holds your seat for %d seconds.', 'Take a break to hold your seat for %d seconds.'))
edit('test_comms.gd',(' ally.reset()\n rival.reset()\n for i in 100:', ''' ally.set_options(true)
 await click_action(ally,31)
 await click_action(ally,ally.hud.LobbyHUD.BREAK)
 for i in 120:
  await process_frame
  if ally.away_slot>=0 and not ally.leaving: break
 var old_ticket=ally.retry.ticket
 check(ally.away_slot==0 and server.seats.check(0,"",server.elapsed)==server.Reconnect.RESERVED,"Dedicated server protects a guest on break")
 ally.elapsed=ally.break_until+1.
 await process_frame
 await process_frame
 check(ally.mode=="menu" and ally.retry.ticket.is_empty() and ally.away_slot<0,"Expired break returns to the menu without credentials")
 check(server.seats.check(0,old_ticket,server.elapsed+91.)==server.Reconnect.EXPIRED,"Expired guest ticket cannot reclaim a seat")
 rival.reset()
 for i in 100:'''))
