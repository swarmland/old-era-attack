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
   var seat=Rect2(left,top,376,48)
   h.gradient(seat,c.darkened(.76) if taken else h.PANEL,h.BASE,true)
   h.draw_rect(seat,Color(c,.55) if taken else h.LINE,false,1.5)
   if mine: h.box(left,top,3,48,h.GOLD)
   h.role_icon(Vector2(left+30,top+24),role,c if taken else h.FAINT)
   h.label(left+60,top+32,h.role_names[role],23,h.IVORY,h.title)
   var state="Held" if lobby.held(id) else "Open"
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
 h.button(x+36,y+546,216,46,31,"Close lobby" if host else "Leave lobby")
 if host: h.button(x+482,y+546,326,46,6,"START MATCH     ›")

const Matching=preload("res://matchmaking.gd")
const PICK=50
const CONFIRM=60

static func choose(game,button):
 if button==31: game.reset()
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
