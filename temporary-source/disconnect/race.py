from helpers import edit
edit('test_comms.gd',(''' check(rival.matcher.visible(),"A departing guest can browse again")
 host.leave_match()''',''' check(rival.matcher.visible(),"A departing guest can browse again")
 # Cancel before the server reply is delivered. The request and release
 # share the reliable control channel, even with no local slot ID yet.
 rival.matcher.select(7)
 rival.confirm_seat(7)
 rival.leave_match()
 for i in 240:
  await process_frame
  if rival.mode=="menu" and host.waiting.is_empty(): break
 check(rival.mode=="menu" and not host.seats.tickets.has(7) and not host.sim.humans.has(7),"Canceling an in-flight seat claim leaves no ghost reservation")
 rival.address.text=invite
 rival.start("join",true,true)
 for i in 180:
  await process_frame
  if rival.matcher.visible(): break
 host.leave_match()'''))
