from helpers import edit
edit("lobby_hud.gd",('const REMOVE=80','''const REMOVE=80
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
 var hint="Returning to the menu gives up your ticket."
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
'''),
(' h.button(x-260,y+51,250,51,32,"Cancel")\n h.button(x+10,y+51,250,51,33,action)',''' if game.remove_peer==0 and game.mode in ["host","join"] and game.me>=0 and not game.lobby.staging:
  var host=game.mode=="host"
  h.label(x,y+39,"Stay open to host while a bot plays for you." if host else "Take a break to hold your seat for 90 seconds.",16,h.GOLD,h.body,true)
  h.button(x-266,y+60,120,48,32,"Cancel")
  h.button(x-136,y+60,228,48,BREAK,"Keep hosting" if host else "Take a break",true)
  h.button(x+102,y+60,164,48,33,action)
 else:
  h.button(x-260,y+51,250,51,32,"Cancel")
  h.button(x+10,y+51,250,51,33,action)'''),
('  if i==33:', '''  if i==BREAK and game.remove_peer==0: game._take_break()
  elif i==33:'''),
(' if game.mode=="host" and (game.roster',''' if game.away_slot>=0:
  if i==RETURN: game.Reconnect.resume(game)
  elif i==EXIT:
   if game.mode=="host": game.confirm_leave=true
   else: game.reset()
  h.buttons.clear()
  return true
 if game.mode=="host" and (game.roster'''))
