from helpers import edit
edit("test_comms.gd",('func seat(slot,dedicated=false):','''func click_action(game,id):
 for i in 8:
  await process_frame
  for button in game.hud.buttons:
   if button[1]!=id: continue
   var press=InputEventMouseButton.new()
   press.button_index=MOUSE_BUTTON_LEFT
   press.pressed=true
   press.position=button[0].get_center()
   game._unhandled_input(press)
   return
 check(false,"Missing network menu action %d"%id)

func seat(slot,dedicated=false):'''),(''' host.remove_peer=departing
 host.confirm_removal()''',''' host.set_roster(true)
 await click_action(host,host.hud.LobbyHUD.REMOVE+1)
 check(host.remove_peer==departing and host.peers.has(departing),"Roster confirmation selects a connection without disconnecting it")
 await click_action(host,33)
 host.set_roster(false)'''),(''' host.leave_match()
 for i in 240:
  await process_frame
  if host.mode=="menu" and rival.mode=="menu": break''',''' host.set_options(true)
 await click_action(host,31)
 await click_action(host,33)
 for i in 240:
  await process_frame
  if host.mode=="menu" and rival.mode=="menu": break'''),(''' var ticket=ally.retry.ticket''',''' await click_action(host,31)
 check(host.confirm_leave and host.peers.size()==2,"Closing a populated lobby requires confirmation")
 await click_action(host,32)
 await click_action(host,host.hud.LobbyHUD.REMOVE+1)
 check(host.remove_peer==ally.multiplayer.get_unique_id(),"Lobby selects the current guest connection")
 await click_action(host,32)
 check(host.remove_peer==0 and host.peers.size()==2,"Cancel keeps both guests in the lobby")
 var ticket=ally.retry.ticket'''),(''' rival.leave_match()
 for i in 180:''',''' host.set_roster(true)
 await click_action(host,host.hud.LobbyHUD.REMOVE+7)
 rival.set_options(true)
 await click_action(rival,31)
 await click_action(rival,33)
 for i in 180:'''),(''' rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:''',''' check(host.remove_peer==0 and not host.seats.tickets.has(7),"Voluntary departure invalidates the pending removal")
 host.set_roster(false)
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:'''))
