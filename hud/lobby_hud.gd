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

const Roster=preload("res://sim/roster.gd")

static func disconnect_label(game):
 if game.mode=="host": return "Close lobby" if game.lobby.staging else "End session"
 return "Disconnect" if game.mode=="join" else "Leave match"

static func confirm_disconnect(h):
 var game=h.game
 h.buttons.clear()
 var x=h.size.x*.5
 var y=h.size.y*.5
 h.box(0,0,h.size.x,h.size.y,Color("120806b0"))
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
 h.box(0,0,h.size.x,h.size.y,Color("120806bd"))
 h.frame(x,y,844,616)
 h.crown(Vector2(x+56,y+37),h.GOLD,.85)
 h.label(x+96,y+49,"Private lobby" if lobby.key!="" else "Open lobby",31,h.IVORY,h.display)
 h.label(x+744,y+44,"%d / 8 joined"%game.sim.humans.size(),18,h.GOLD,h.bold,true)
 var intro="Share the invite with friends." if host else "Waiting for the host to start."
 h.label(x+36,y+105,intro+"   Bots play any unfilled roles.",17,h.FAINT)
 for team in 2:
  var left=x+36+team*396
  var c=h.TEAMS[team]
  var count=0
  for job in Roster.TEAM_SIZE:
   if game.sim.humans.has(Roster.slot(team,job)): count+=1
  team_header(h,left,y+133,376,team,count)
  for role in 4:
   var id=Roster.slot(team,role)
   var top=y+181+role*54
   var taken=game.sim.humans.has(id)
   var mine=id==game.me
   var seat=Rect2(left,top,376,48)
   h.finish.face(h,seat,false,taken,c)
   if mine: h.draw_rect(seat,h.GOLD,false,2.)
   h.art.badge(h,Vector2(left+30,top+24),h.art.ROLE+role,36,c if taken else h.LINE,Color.WHITE if taken else h.FAINT)
   h.label(left+60,top+32,h.role_names[role],23,h.IVORY,h.title)
   var state="Reserved" if lobby.held(id) else "Open"
   if host and taken and not mine:
    h.button(left+267,top+6,101,36,REMOVE+id,"Remove")
   else:
    h.label(left+316,top+30,"YOU" if mine else ("Joined" if taken else state),16,h.GOLD if mine else (c if taken else h.FAINT),h.bold,true)
 if host:
  h.section(x+36,y+437,772,"HOST ADDRESS    /    UDP %d"%game.PORT)
  game.share_address.position=Vector2(x+36,y+450)
  game.share_address.size=Vector2(392,44)
  if lobby.addresses.size()>1: h.button(x+438,y+450,132,44,39,"Next IP")
  else: game.share_address.size.x=534
  h.button(x+580,y+450,228,44,38,h.invite_caption(),true)
  var hint="Invite includes the password. Share it privately." if lobby.key!="" else "Anyone with the address can join."
  if lobby.endpoint=="127.0.0.1": hint="This address works on this device only. Enter a reachable address for friends."
  h.label(x+36,y+518,hint,16,h.FAINT)
 else:
  h.art.portrait(h,Vector2(x+79,y+469),36,Roster.role(game.me),h.Loadouts.lineage(game.sim,game.sim.u[game.me]),h.GOLD)
  var job=Roster.role(game.me)
  h.label(x+137,y+461,h.Welcome.OPENINGS[job][0],24,h.GOLD,h.title)
  h.label(x+137,y+489,h.Welcome.OPENINGS[job][1],17,h.IVORY)
 h.button(x+36,y+546,216,46,31,"Close lobby" if host else "Disconnect")
 if host: h.button(x+482,y+546,326,46,6,"START MATCH     ›")

const Matching=preload("res://net/matchmaking.gd")
const PICK=50
const CONFIRM=60

const RACE=100

# Bind a race tile to its seat as well as its index. A live refresh can
# invalidate a choice between the frame being drawn and the next click.
static func choose(game,button):
 var m=game.matcher
 if button==31: game.leave_match()
 elif m.pending: return
 elif button>=RACE:
  var id=(button-RACE)/4
  if id!=m.selected or not Matching.available(m.states,id) or m.states[id]!=Matching.OPEN: return
  var role=Roster.role(id)
  var race=(button-RACE)%4
  if race<game.Loadouts.count(role): game.choices[role]=race
 elif button>=CONFIRM: game.confirm_seat(button-CONFIRM)
 elif button>=PICK: m.select(button-PICK)

static func picker_key(game,code):
 var m=game.matcher
 if m.pending: return
 if code in [KEY_ENTER,KEY_KP_ENTER]:
  if m.selected>=0: game.confirm_seat(m.selected)
 elif code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
  var slot=m.selected
  if slot<0: return m.select(m.recommended)
  var step=-1 if code in [KEY_LEFT,KEY_UP] else 1
  if code in [KEY_LEFT,KEY_RIGHT]:
   slot=Roster.slot(1-Roster.team(slot),Roster.role(slot))
   step=1
  else: slot=Roster.slot(Roster.team(slot),posmod(Roster.role(slot)+step,Roster.TEAM_SIZE))
  for i in Roster.TEAM_SIZE:
   var id=Roster.slot(Roster.team(slot),posmod(Roster.role(slot)+i*step,Roster.TEAM_SIZE))
   if Matching.available(m.states,id): return m.select(id)
 elif code>=KEY_1 and code<=KEY_4 and m.selected>=0:
  choose(game,RACE+m.selected*4+code-KEY_1)

static func team_header(h,x,y,width,t,count):
 var c=h.TEAMS[t]
 h.gradient(Rect2(x,y,width,40),Color(c,.23),Color(c,.03),true)
 h.box(x,y,3,40,c)
 h.crown(Vector2(x+27,y+21),c,.57)
 h.label(x+55,y+28,Roster.TEAMS[t],22,h.IVORY,h.display)
 h.label(x+width-48,y+27,"%d / 4"%count,18,c,h.bold,true)

static func seat_card(h,rect,slot):
 var m=h.game.matcher
 var state=m.states[slot]
 var free=Matching.available(m.states,slot)
 var selected=m.selected==slot
 var role=Roster.role(slot)
 var c=h.TEAMS[Roster.team(slot)]
 var x=rect.position.x
 var y=rect.position.y
 if free and not m.pending: h.tile(rect,PICK+slot,selected,c)
 else:
  h.box(x,y,rect.size.x,rect.size.y,Color(h.BASE,.82))
  h.draw_rect(rect,Color(c if selected else h.LINE,.55),false)
 h.art.badge(h,Vector2(x+32,y+30),h.art.ROLE+role,42,c if free else h.LINE,Color.WHITE if free else Color("98847c"))
 h.label(x+66,y+26,h.role_names[role],22,h.IVORY if free else h.FAINT,h.title)
 var summary=h.Welcome.ROLES[role][0] if state<0 else Roster.RACES[state]+"   ·   Inherit character"
 h.label(x+66,y+48,summary,15,h.FAINT)
 var info="Held" if state==Matching.HELD else "Joined"
 if free: info="Best fit" if m.recommended==slot else "Open"
 var tx=rect.end.x-80
 if not free: h.glyph("lock",tx-39,y+30,h.FAINT,.63)
 if free and m.recommended==slot: h.box(tx-44,y+15,88,30,Color(h.GOLD,.12))
 h.label(tx,y+36,info,16,h.GOLD if free and slot==m.recommended else (c if free else h.FAINT),h.bold,true)

static func race_strip(h,x,y):
 var g=h.game
 var m=g.matcher
 if m.selected<0:
  var tip="All seats taken. Waiting for an opening…"
  if m.recommended>=0: tip="Your seat was taken. Choose another open role."
  h.label(x+434,y+58,tip,23,h.GOLD,h.title,true)
  return
 var id=m.selected
 var role=Roster.role(id)
 var fixed=m.states[id]>=0
 var race=m.states[id] if fixed else g.choices[role]
 var c=h.TEAMS[Roster.team(id)]
 var section=Roster.TEAMS[Roster.team(id)].to_upper()+"   /   "+h.role_names[role].to_upper()
 h.section(x,y+19,868,section+("    ·    INHERITED" if fixed else "    ·    CHOOSE RACE"))
 if fixed:
  h.art.portrait(h,Vector2(x+31,y+70),26,role,race,c)
  h.label(x+76,y+65,h.Loadouts.TITLES[role][race],23,h.IVORY,h.title)
  h.label(x+76,y+90,"You take over this character with its existing race and progress.",16,h.FAINT)
  return
 var count=h.Loadouts.count(role)
 var width=(868.-(count-1)*10)/count
 for i in count:
  var left=x+i*(width+10)
  var rect=Rect2(left,y+36,width,68)
  if not m.pending: h.tile(rect,RACE+id*4+i,i==race,c)
  else: h.finish.face(h,rect,false,i==race,c)
  h.art.portrait(h,Vector2(left+32,y+70),23,role,i,c if i==race else h.LINE)
  h.label(left+66,y+65,Roster.RACES[i],20,h.IVORY,h.title)
  var caption=h.Loadouts.TITLES[role][i]
  h.label(left+66,y+87,caption,h.fit(caption,h.bold,15,width-92),h.FAINT,h.bold)

static func draw_picker(h):
 h.buttons.clear()
 var g=h.game
 var m=g.matcher
 var x=h.size.x*.5-468
 var y=h.size.y*.5-346
 var sizes=Matching.counts(m.states)
 h.box(0,0,h.size.x,h.size.y,Color("120806ce"))
 h.frame(x,y,936,692)
 h.crown(Vector2(x+56,y+37),h.GOLD,.85)
 h.label(x+96,y+49,"Choose your seat",31,h.IVORY,h.display)
 var left=maxi(0,ceili(m.deadline-g.elapsed))
 var time_color=h.GOLD if left>10 else h.TEAMS[1]
 h.glyph("clock",x+781,y+37,time_color,.94)
 h.label(x+803,y+43,"%ds to join"%left,18,time_color,h.bold)
 h.bar(x+12,y+69,912,3,left/Matching.BROWSE_SECONDS,time_color)
 var phase="Match in progress" if m.live else "Waiting room"
 h.label(x+34,y+104,phase+"    ·    Best fit favors balanced teams and your preferred role.",17,h.FAINT)
 for team in 2:
  var start=x+34+team*440
  team_header(h,start,y+127,428,team,sizes[team])
  for r in Roster.TEAM_SIZE:
   seat_card(h,Rect2(start,y+175+r*66,428,60),Roster.slot(team,r))
 race_strip(h,x+34,y+455)
 h.box(x+34,y+581,868,1,h.LINE)
 h.button(x+34,y+606,146,52,31,"Esc    Back")
 var keys="Arrows   Seat"
 if m.selected>=0 and m.states[m.selected]==Matching.OPEN: keys+="      1–%d   Race"%h.Loadouts.count(Roster.role(m.selected))
 if not m.pending: h.label(x+202,y+638,keys,16,h.FAINT,h.bold)
 if m.selected<0: return
 var caption="Join "+Roster.TEAMS[Roster.team(m.selected)]+"   ·   "+h.role_names[Roster.role(m.selected)]
 if m.pending: h.label(x+734,y+638,"Joining…",19,h.GOLD,h.bold,true)
 else:
  h.button(x+566,y+606,336,52,CONFIRM+m.selected,caption,true)
  h.label(x+514,y+638,"Enter",16,h.GOLD,h.bold,true)
