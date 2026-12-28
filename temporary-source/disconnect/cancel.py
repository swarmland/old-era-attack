from helpers import edit
edit("game.gd",(' elif mode=="join" or (mode=="connecting" and joining_slot>=0):',''' elif mode in ["join","connecting"] and 1 in multiplayer.get_peers():
  # A claim can be accepted before its reply arrives. Release by peer even
  # when the local client is still showing the seat picker.'''),(' elif not closing.has(peer): return',' elif not closing.has(peer) and not waiting.has(peer): return'),('func request_seat(nonce:String):\n if mode!="connecting": return','func request_seat(nonce:String):\n if mode!="connecting" or leaving: return'),(' if mode!="connecting" or not matcher.requested',' if leaving or mode!="connecting" or not matcher.requested'))
