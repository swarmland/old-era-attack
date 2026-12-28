from helpers import edit
edit("lobby_hud.gd",("const Roster=", "const REMOVE=80\nconst Roster="),('''   h.label(left+316,top+30,"YOU" if mine else ("Joined" if taken else state),16,h.GOLD if mine else (c if taken else h.FAINT),h.bold,true)''','''   if host and taken and not mine:
    h.button(left+267,top+6,101,36,REMOVE+id,"Remove")
   else:
    h.label(left+316,top+30,"YOU" if mine else ("Joined" if taken else state),16,h.GOLD if mine else (c if taken else h.FAINT),h.bold,true)'''),('31,"Close lobby" if host else "Leave lobby"','31,"Close lobby" if host else "Disconnect"'),('if button==31: game.reset()','if button==31: game.leave_match()'))
edit("hud.gd",("func click(p):\n","func click(p):\n if game.leaving: return\n"),('''  if i==44:
''','''  if game.remove_peer!=0 or game.confirm_leave:
   if i==33:
    if game.remove_peer!=0: game.confirm_removal()
    else: game.leave_match()
   elif i==32:
    game.remove_peer=0
    game.confirm_leave=false
   buttons.clear()
   return
  if game.mode=="host" and (game.roster or game.lobby.staging) and i>=LobbyHUD.REMOVE and i<LobbyHUD.REMOVE+Roster.SIZE:
   var peer=game.peers.find_key(i-LobbyHUD.REMOVE)
   if peer!=null: game.remove_peer=peer
   buttons.clear()
   return
  if i==44:
'''),('   if i==31: game.leave_match()','   if i==31: game.request_leave()'),('   if i==34: game.reset()','   if i==34: game.leave_match()'),('''    31,32:
     game.confirm_leave=i==31
     buttons.clear()
    33: game.leave_match()''','''    31:
     game.confirm_leave=true
     buttons.clear()'''),('   if i==23: game.reset()','   if i==23: game.leave_match()'),(''' pointer=get_local_mouse_position()
 if game.matcher.visible():''',''' pointer=get_local_mouse_position()
 if game.leaving:
  buttons.clear()
  box(0,0,size.x,size.y,Color("030c18c0"))
  label(size.x*.5,size.y*.5,"Closing session…" if game.mode=="host" else "Disconnecting…",30,IVORY,title,true)
  return
 if game.remove_peer!=0 or game.confirm_leave:
  confirm_disconnect()
  return
 if game.matcher.visible():'''),('''  box(left+165,top+21,66,25,Color(c,.14) if human else BASE)
  label(left+198,top+39,"YOU" if mine else ("PLAYER" if human else "AI"),13,c if human else FAINT,bold,true)''','''  if game.mode=="host" and human and not mine and not finished:
   button(left+155,top+15,86,37,LobbyHUD.REMOVE+b.id,"Remove")
  else:
   box(left+165,top+21,66,25,Color(c,.14) if human else BASE)
   label(left+198,top+39,"YOU" if mine else ("PLAYER" if human else "AI"),13,c if human else FAINT,bold,true)'''),('''func match_options(sim,a):
''','''func disconnect_label():
 if game.mode=="host": return "Close lobby" if game.lobby.staging else "End session"
 return "Disconnect" if game.mode=="join" else "Leave match"

func confirm_disconnect():
 buttons.clear()
 var x=size.x*.5
 var y=size.y*.5
 box(0,0,size.x,size.y,Color("030c18b0"))
 frame(x-290,y-134,580,268)
 crown(Vector2(x,y-88),GOLD,.91)
 var action=disconnect_label()
 var question=action+"?"
 var warning="Your solo game will end."
 if game.remove_peer!=0:
  var id=game.peers[game.remove_peer]
  question="Remove %s %s?"%[Roster.TEAMS[Roster.team(id)],role_names[Roster.role(id)]]
  action="Remove player"
  warning="Their seat will open. They can join again."
 elif game.mode=="host": warning="All players will disconnect and return to the menu."
 elif game.mode=="join": warning="A bot will take over. Your seat will be open to others."
 label(x,y-26,question,34,IVORY,title,true)
 label(x,y+13,warning,18,FAINT,body,true)
 button(x-260,y+51,250,51,32,"Cancel")
 button(x+10,y+51,250,51,33,action)

func match_options(sim,a):
'''),(''' if game.confirm_leave:
  frame(x+138,y+112,580,268)
  crown(Vector2(x+428,y+158),GOLD,.91)
  label(x+428,y+220,"Leave this match?",34,IVORY,title,true)
  var warning="Your solo game will end."
  if game.mode=="host": warning="Hosting will stop and disconnect every player."
  if game.mode=="join": warning="An AI teammate will take your place."
  label(x+428,y+259,warning,18,FAINT,body,true)
  button(x+168,y+297,250,51,32,"Stay")
  button(x+438,y+297,250,51,33,"Leave match")
  return
''',''),('button(x+32,y+401,266,54,31,"Leave match")','button(x+32,y+401,266,54,31,disconnect_label())'))
edit("game.gd",(' if lobby.staging:\n  # Keep',' if lobby.staging:\n  share_address.visible=mode=="host" and not confirm_leave and remove_peer==0\n  # Keep'),(' if leaving:\n  hud.queue_redraw()', ' if leaving:\n  share_address.hide()\n  hud.queue_redraw()'))
edit("comms.gd",(" return game.me>=0 and not game.lobby.staging", " return game.me>=0 and not game.leaving and not game.lobby.staging"))
