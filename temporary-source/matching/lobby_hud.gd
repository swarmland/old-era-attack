extends RefCounted
const Roster=preload("res://roster.gd")

static func draw(h):
 var game=h.game
 h.buttons.clear()
 var x=h.size.x*.5-422
 var y=h.size.y*.5-308
 var host=game.mode=="host"
 var lobby=game.lobby
 h.box(0,0,h.size.x,h.size.y,Color("030c18bd"))
 h.frame(x,y,844,616)
 h.crown(Vector2(x+422,y+42),h.GOLD,.9)
 h.label(x+422,y+97,"Private lobby" if lobby.key!="" else "Open lobby",42,h.IVORY,h.title,true)
 h.label(x+422,y+129,"%d / 8 joined     ·     Bots fill open seats"%game.sim.humans.size(),17,h.FAINT,h.body,true)
 for team in 2:
  var left=x+36+team*396
  var c=h.TEAMS[team]
  h.section(left,y+175,376,Roster.TEAMS[team].to_upper())
  for role in 4:
   var id=Roster.slot(team,role)
   var top=y+190+role*54
   var taken=game.sim.humans.has(id)
   var mine=id==game.me
   h.box(left,top,376,48,Color(c,.15) if taken else h.BASE)
   if mine: h.box(left,top,3,48,h.GOLD)
   h.role_icon(Vector2(left+30,top+24),role,c if taken else h.FAINT)
   h.label(left+60,top+32,h.role_names[role],23,h.IVORY,h.title)
   h.label(left+320,top+30,"YOU" if mine else ("Joined" if taken else "Open"),16,h.GOLD if mine else (c if taken else h.FAINT),h.bold,true)
 if host:
  h.section(x+36,y+437,772,"HOST ADDRESS    /    UDP %d"%game.PORT)
  game.share_address.position=Vector2(x+36,y+450)
  game.share_address.size=Vector2(392,44)
  h.button(x+438,y+450,132,44,39,"Next IP")
  h.button(x+580,y+450,228,44,38,h.invite_caption(),true)
  var hint="Invite includes the password. Share it privately." if lobby.key!="" else "Anyone with the address can join."
  if lobby.endpoint=="127.0.0.1": hint="This address works on this device only. Enter a reachable address for friends."
  h.label(x+36,y+518,hint,16,h.FAINT)
 else:
  h.label(x+422,y+475,"Waiting for the host to start",23,h.GOLD,h.bold,true)
 h.button(x+36,y+546,216,46,31,"Close lobby" if host else "Leave lobby")
 if host: h.button(x+482,y+546,326,46,6,"START MATCH     ›")
