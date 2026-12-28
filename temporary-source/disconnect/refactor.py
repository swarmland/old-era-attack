from helpers import edit
from pathlib import Path
import re
edit('comms.gd',(' return game.me>=0 and not game.leaving and not game.lobby.staging',' if game.leaving: return false\n return game.me>=0 and not game.lobby.staging'))
edit('game.gd',('finish_leave','_finish_leave'),('end_connection','_end_connection'),('session_ended','_session_ended'),('release_slot','_release_slot'),('''func request_leave():
 if mode=="host" and (not peers.is_empty() or not waiting.is_empty()):
  confirm_leave=true
  hud.buttons.clear()
 else: leave_match()

''',''),('func leave_match():\n if leaving or dedicated: return','''func leave_match(ask=false):
 if leaving or dedicated: return
 if ask and mode=="host" and (not peers.is_empty() or not waiting.is_empty()):
  confirm_leave=true
  hud.buttons.clear()
  return'''),('request_leave()', 'leave_match(true)'))
p=Path('hud.gd')
s=p.read_text()
body=s[s.index('func disconnect_label()'):s.index('func match_options(')]
s=s.replace(body,'').replace('game.request_leave()', 'game.leave_match(true)').replace('31,disconnect_label()', '31,LobbyHUD.disconnect_label(game)').replace('  confirm_disconnect()', '  LobbyHUD.confirm_disconnect(self)')
body=body.replace('func disconnect_label():','static func disconnect_label(game):').replace('func confirm_disconnect():','static func confirm_disconnect(h):\n var game=h.game').replace('var action=disconnect_label()', 'var action=disconnect_label(game)')
body=re.sub(r'\b(buttons|size|box|frame|crown|label|button|role_names|GOLD|FAINT|IVORY|title|body)\b',r'h.\1',body)
start=s.index('  if game.remove_peer!=0 or game.confirm_leave:')
end=s.index('  if i==44:',start)
logic=s[start:end].replace('  if game.mode=="host" and (game.roster or game.lobby.staging) and i>=LobbyHUD.REMOVE and i<LobbyHUD.REMOVE+Roster.SIZE:', '  if game.mode=="host" and (game.roster or game.lobby.staging) and i>=REMOVE and i<REMOVE+Roster.SIZE:').replace('LobbyHUD.REMOVE','REMOVE').replace('buttons.clear()', 'h.buttons.clear()').replace('   return\n','   return true\n')
s=s[:start]+'  if LobbyHUD.handle_disconnect(self,i): return\n'+s[end:]
p.write_text(s)
edit('lobby_hud.gd',('static func draw(h):',body+'static func handle_disconnect(h,i):\n var game=h.game\n'+'\n'.join(l[1:] for l in logic.splitlines())+'\n return false\n\nstatic func draw(h):'))
