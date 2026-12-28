extends RefCounted
const REMOVE=80
const BREAK=91
const RETURN=92
const EXIT=93

static func draw_break(h):
 var game=h.game
 var host=game.mode=="host"
 var x=h.size.x*.5
 var y=h.size.y*.5
 var seconds=ceili(maxf(0.,game.break_until-game.elapsed))
 var title="Hosting in background" if host else "Disconnected"
 var detail="Seat held for %d:%02d   ·   Keep the game open."%[seconds/60,seconds%60]
 var hint="Main menu discards your ticket. The hold expires on its own."
 if host:
  detail="%d online   ·   A bot controls your %s."%[game.peers.size(),h.role_names[game.away_slot]]
  if game.peers.is_empty(): detail="Match paused until someone returns."
  if game.sim.winner>=0: detail="Match finished. Return to see the result."
  hint="Keep this game open and your computer online."
 h.buttons.clear()
 h.box(0,0,h.size.x,h.size.y,h.BASE)
 h.frame(x-290,y-134,580,268)
 h.label(x,y-65,title,34,h.IVORY,h.title,true)
 h.label(x,y-16,detail,19,h.GOLD,h.bold,true)
 h.label(x,y+16,hint,17,h.FAINT,h.body,true)
 h.button(x-260,y+51,250,51,EXIT,"End session" if host else "Main menu")
 h.button(x+10,y+51,250,51,RETURN,"Return to match",true)

const Roster=preload("res://roster.gd")

static func disconnect_label(game):
 if game.mode=="host": return "Close lobby" if game.lobby.staging else "End session"
 return "Disconnect" if game.mode=="join" else "Leave match"

static func confirm_disconnect(h):
 var game=h.game
 h.buttons.clear()
 var x=h.size.x*.5
 var y=h.size.y*.5
 h.box(0,0,h.size.x,h.size.y,Color("030c18b0"))
 h.frame(x-290,y-134,580,268)
 h.crown(Vector2(x,y-88),h.GOLD,.91)
 var action=disconnect_label(game)
 var question=action+"?"
 var warning="Your solo game will end."
 if game.remove_peer!=0:
  var id=game.peers[game.remove_peer]
  question="Remove %s %s?"%[Roster.TEAMS[Roster.team(id)],h.role_names[Roster.role(id)]]
  action="Remove player"
  warning="Their seat will open. They can join again."
 elif game.mode=="host": warning="All players will disconnect and return to the menu."
 elif game.mode=="join": warning="A bot will take over. Your seat will be open to others."
 h.label(x,y-26,question,34,h.IVORY,h.title,true)
 h.label(x,y+13,warning,18,h.FAINT,h.body,true)
 if game.remove_peer==0 and game.mode in ["host","join"] and game.me>=0 and not game.lobby.staging:
  var host=game.mode=="host"
  var hint="Keep hosting and a bot plays for you. Leave this game open."
  if not host: hint="Take a break to hold your seat for %d minutes."%int(game.Reconnect.BREAK_SECONDS/60.)
  h.label(x,y+39,hint,16,h.GOLD,h.body,true)
  h.button(x-266,y+60,120,48,32,"Cancel")
  h.button(x-136,y+60,228,48,BREAK,"Keep hosting" if host else "Take a break",true)
  h.button(x+102,y+60,164,48,33,action)
 else:
  h.button(x-260,y+51,250,51,32,"Cancel")
  h.button(x+10,y+51,250,51,33,action)

static func handle_disconnect(h,i):
 var game=h.game
 if game.remove_peer!=0 or game.confirm_leave:
  if i==BREAK and game.remove_peer==0: game._take_break()
  elif i==33:
   if game.remove_peer!=0: game.confirm_removal()
   else: game.leave_match()
  elif i==32:
   game.remove_peer=0
   game.confirm_leave=false
  h.buttons.clear()
  return true
 if game.away_slot>=0:
  if i==RETURN: game.Reconnect.resume(game)
  elif i==EXIT:
   if game.mode=="host": game.confirm_leave=true
   else: game.reset()
  h.buttons.clear()
  return true
 if game.mode=="host" and (game.roster or game.lobby.staging) and i>=REMOVE and i<REMOVE+Roster.SIZE:
  var peer=game.peers.find_key(i-REMOVE)
  if peer!=null: game.remove_peer=peer
  h.buttons.clear()
  return true
 return false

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
   var seat=Rect2(left,top,376,48)
   h.gradient(seat,c.darkened(.76) if taken else h.PANEL,h.BASE,true)
   h.draw_rect(seat,Color(c,.55) if taken else h.LINE,false,1.5)
   if mine: h.box(left,top,3,48,h.GOLD)
   h.art.badge(h,Vector2(left+30,top+24),h.art.ROLE+role,36,c if taken else h.LINE,Color.WHITE if taken else h.FAINT)
   h.label(left+60,top+32,h.role_names[role],23,h.IVORY,h.title)
   var state="Held" if lobby.held(id) else "Open"
   if host and taken and not mine:
    h.button(left+267,top+6,101,36,REMOVE+id,"Remove")
   else:
    h.label(left+316,top+30,"YOU" if mine else ("Joined" if taken else state),16,h.GOLD if mine else (c if taken else h.FAINT),h.bold,true)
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
 h.button(x+36,y+546,216,46,31,"Close lobby" if host else "Disconnect")
 if host: h.button(x+482,y+546,326,46,6,"START MATCH     ›")

const Matching=preload("res://matchmaking.gd")
const PICK=50
const CONFIRM=60

static func choose(game,button):
 if button==31: game.leave_match()
 elif button>=CONFIRM: game.confirm_seat(button-CONFIRM)
 elif button>=PICK: game.matcher.select(button-PICK)

static func draw_picker(h):
 h.buttons.clear()
 var g=h.game
 var m=g.matcher
 var x=h.size.x*.5-422
 var y=h.size.y*.5-311
 var sizes=Matching.counts(m.states)
 h.box(0,0,h.size.x,h.size.y,Color("030c18ce"))
 h.frame(x,y,844,622)
 h.crown(Vector2(x+422,y+43),h.GOLD,.9)
 h.label(x+422,y+98,"Choose your seat",42,h.IVORY,h.title,true)
 var phase="Match in progress" if m.live else "Waiting room"
 h.label(x+422,y+131,"%s     ·     %ds to join"%[phase,maxi(0,ceili(m.deadline-g.elapsed))],17,h.FAINT,h.body,true)
 for t in 2:
  var left=x+36+t*396
  var c=h.TEAMS[t]
  h.section(left,y+174,376,"%s     %d / 4"%[Roster.TEAMS[t].to_upper(),sizes[t]])
  for r in 4:
   var slot=Roster.slot(t,r)
   var top=y+191+r*64
   var free=Matching.available(m.states,slot)
   var state=m.states[slot]
   var selected=m.selected==slot
   var rect=Rect2(left,top,376,56)
   if free: h.tile(rect,PICK+slot,selected,c)
   else: h.box(left,top,376,56,h.BASE)
   h.role_icon(Vector2(left+31,top+28),r,c if free else h.FAINT)
   h.label(left+62,top+36,h.role_names[r],23,h.IVORY if free else h.FAINT,h.title)
   var info="Held" if state==Matching.HELD else "Joined"
   if free: info="Best fit" if m.recommended==slot else "Open"
   var recommended=free and m.recommended==slot
   if recommended: h.box(left+254,top+13,92,30,Color(h.GOLD,.13))
   h.label(left+300,top+34,info,16,h.GOLD if recommended else h.FAINT,h.bold,true)
 var tip="All seats taken. Waiting for an opening…"
 if m.lost and m.recommended>=0: tip="Seat changed. Select another open role."
 if m.selected>=0:
  var role=Roster.role(m.selected)
  var fixed=m.states[m.selected]>=0
  var race=m.states[m.selected] if fixed else g.choices[role]
  var team=Roster.team(m.selected)
  tip="%s   ·   %s   ·   %s"%[Roster.TEAMS[team],h.role_names[role],Roster.RACES[race]]
  if fixed: tip+="   ·   Inherited"
  var caption="Joining…" if m.pending else "JOIN "+Roster.TEAMS[team].to_upper()+"     ›"
  h.button(x+482,y+540,326,50,CONFIRM+m.selected,caption,true)
 h.label(x+422,y+482,tip,21,h.IVORY,h.bold,true)
 h.label(x+422,y+511,"Best fit favors balanced teams and your preferred role.",16,h.FAINT,h.body,true)
 h.button(x+36,y+540,216,50,31,"Back")
