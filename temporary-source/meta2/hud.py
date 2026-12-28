p='hud.gd'
s=open(p).read().replace('  if game.me>=0 and game.sim.winner>=0:', '''  if game.lobby.staging:
   if i==31: game.leave_match()
   elif i==6: game.launch_lobby()
   elif i==38: game.copy_invite()
   elif i==39:
    var lobby=game.lobby
    lobby.endpoint=lobby.addresses[(lobby.addresses.find(lobby.endpoint)+1)%lobby.addresses.size()]
    game.share_address.text=lobby.endpoint
    lobby.feedback_until=0.
   return
  if game.me>=0 and game.sim.winner>=0:''').replace('    37: compact=not compact','    37: compact=not compact\n    38: game.copy_invite()')
s=s.replace('   game.address.release_focus()', '''   game.address.release_focus()
   if lobby_mode==2 and game.address.text=="127.0.0.1": game.address.clear()
  elif i==40 or i==41: game.locked=i==40
  elif i==42:
   var invite=DisplayServer.clipboard_get().strip_edges()
   if game.Lobby.new().parse(invite):
    game.address.text=invite
    game.address.secret=invite.begins_with(game.Lobby.PREFIX)
    game.status=""
   else: game.status="Clipboard needs an invite or host address"''')
s=s.replace('game.start(["solo","host","join"][lobby_mode])','game.start(["solo","host","join"][lobby_mode],true,true)')
s=s.replace(' game.address.size=Vector2(440,40)',' game.address.size=Vector2(334,40)').replace('  label(266,y+754,"Friends join by IP. Bots fill open seats.",16,FAINT,body,true)','''  button(46,y+730,216,40,40,"Invite only",game.locked)
  button(270,y+730,216,40,41,"Open by IP",not game.locked)
 else:
  button(390,y+730,96,40,42,"Paste")''').replace('"HOST MATCH"','"CREATE LOBBY"')
s=s.replace(' if game.me<0:\n  menu()', ' if game.lobby.staging:\n  draw_lobby()\n  return\n if game.me<0:\n  menu()')
s=s.replace('func match_options(sim,a):','''func invite_caption():
 return game.lobby.feedback if game.elapsed<game.lobby.feedback_until else "Copy invite"

func draw_lobby():
 buttons.clear()
 var x=size.x*.5-422
 var y=size.y*.5-308
 var host=game.mode=="host"
 var lobby=game.lobby
 box(0,0,size.x,size.y,Color("030c18bd"))
 frame(x,y,844,616)
 crown(Vector2(x+422,y+42),GOLD,.9)
 label(x+422,y+97,"Private lobby" if lobby.key!="" else "Open lobby",42,IVORY,title,true)
 label(x+422,y+129,"%d / 8 joined     ·     Bots fill open seats"%game.sim.humans.size(),17,FAINT,body,true)
 for team in 2:
  var left=x+36+team*396
  var c=TEAMS[team]
  section(left,y+175,376,Roster.TEAMS[team].to_upper())
  for role in 4:
   var id=Roster.slot(team,role)
   var top=y+190+role*54
   var taken=game.sim.humans.has(id)
   var mine=id==game.me
   box(left,top,376,48,Color(c,.15) if taken else BASE)
   if mine: box(left,top,3,48,GOLD)
   role_icon(Vector2(left+30,top+24),role,c if taken else FAINT)
   label(left+60,top+32,role_names[role],23,IVORY,title)
   label(left+320,top+30,"YOU" if mine else ("Joined" if taken else "Open"),16,GOLD if mine else (c if taken else FAINT),bold,true)
 if host:
  section(x+36,y+437,772,"HOST ADDRESS    /    UDP %d"%game.PORT)
  game.share_address.position=Vector2(x+36,y+450)
  game.share_address.size=Vector2(392,44)
  button(x+438,y+450,132,44,39,"Next IP")
  button(x+580,y+450,228,44,38,invite_caption(),true)
  var hint="Invite includes the password. Share it privately." if lobby.key!="" else "Anyone with the address can join."
  if lobby.endpoint=="127.0.0.1": hint="This address works on this device only. Enter a reachable address for friends."
  label(x+36,y+518,hint,16,FAINT)
 else:
  label(x+422,y+475,"Waiting for the host to start",23,GOLD,bold,true)
 button(x+36,y+546,216,46,31,"Close lobby" if host else "Leave lobby")
 if host: button(x+482,y+546,326,46,6,"START MATCH     ›")

func match_options(sim,a):''')
s=s.replace(' button(x+32,y+148,266,57,6,"RESUME     ›")',''' if game.mode=="host":
  button(x+32,y+122,266,40,6,"RESUME     ›")
  button(x+32,y+170,266,40,38,invite_caption())
 else: button(x+32,y+148,266,57,6,"RESUME     ›")''')
open(p,'w').write(s)
