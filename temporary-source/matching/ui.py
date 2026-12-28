p='hud.gd'
s=open(p).read().replace('  if game.lobby.staging:\n','  if game.matcher.visible():\n   preload("res://lobby_hud.gd").choose(game,i)\n   return\n  if game.lobby.staging:\n',1).replace(' if game.lobby.staging:\n  preload',' if game.matcher.visible():\n  preload("res://lobby_hud.gd").draw_picker(self)\n  return\n if game.lobby.staging:\n  preload').replace('"CREATE LOBBY","JOIN MATCH"','"CREATE LOBBY","FIND A SEAT"')
open(p,'w').write(s)
p='matchmaking.gd'
s=open(p).read().replace('# Count returning players. Avoid recommending a change to or from King\n# unless the player\'s preferred role is unavailable on both sides.', '''# A held seat counts towards balance. Keep King opt-in while there is
# another hero available and preserve a King preference when possible.''').replace('  var score=0 if r==role else (16 if r==Roster.KING else 8)','  var score=0 if r==role else (64 if Roster.KING in [r,role] else 8)')
s=s.replace('const BROWSE=-7','const BROWSE=-7\nconst FINISHED=-8')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace('entry.refresh=elapsed+1.', '''if sim.winner>=0:
  entry.browsing=false
  accept_slot.rpc_id(peer,Matching.FINISHED)
  return
 entry.refresh=elapsed+1.''').replace(' if elapsed-entry.since>=Matching.BROWSE_SECONDS or elapsed<entry.claim_at: return',''' if elapsed-entry.since>=Matching.BROWSE_SECONDS: return
 if elapsed<entry.claim_at:
  entry.rejected=true
  return''').replace('   elif entry.browsing and elapsed>=entry.refresh: send_board(peer)','''   elif entry.browsing and elapsed>=entry.refresh:
    send_board(peer,entry.get("rejected",false))
    entry.rejected=false''').replace('   Lobby.DENIED: reset','   Matching.FINISHED: reset("This match has ended.")\n   Lobby.DENIED: reset')
open(p,'w').write(s)
