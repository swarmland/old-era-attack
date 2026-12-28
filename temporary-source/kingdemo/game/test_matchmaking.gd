extends SceneTree
const Matching=preload("res://matchmaking.gd")
const Match=preload("res://match.gd")
const Reconnect=preload("res://reconnect.gd")
const Loadouts=preload("res://loadouts.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 var choices=PackedInt32Array([0,1,2,0])
 var sim=Match.new()
 var seats=Reconnect.Seats.new()
 var picker=Matching.new()
 var lobby=preload("res://lobby.gd").new()
 var board=Matching.board(sim,seats,0.)
 check(Matching.valid(board) and board.count(Matching.OPEN)==8,"Fresh seats allow every lineage")
 check(Matching.suggest(board,1,1,choices)==5,"Preferred team and role break an even tie")
 Loadouts.take_seat(sim,0,2)
 board=Matching.board(sim,seats,1.)
 check(Matching.suggest(board,0,2,choices)==6,"Smaller team wins when both offer the preferred role")
 check(Matching.suggest(board,0,0,choices)==4,"Find matching role across the map")
 seats.admit(4)
 seats.hold(4,2.)
 lobby.refresh_holds(seats,3.)
 check(lobby.held(4) and not lobby.held(0),"Waiting room marks the reserved seat")
 lobby.refresh_holds(seats,2.+Reconnect.HOLD_SECONDS)
 check(not lobby.held(4),"Expired waiting room hold clears")
 board=Matching.board(sim,seats,3.)
 check(board[4]==Matching.HELD and Matching.counts(board)==[1,1],"Reservations count towards balance")
 check(not Matching.available(board,0) and not Matching.available(board,4),"Occupied and reserved seats cannot be selected")
 check(Matching.board(sim,seats,2.+Reconnect.HOLD_SECONDS)[4]==Matching.OPEN,"Expired reservations reopen automatically")
 sim.Bots.handoff(sim,0,false)
 board=Matching.board(sim,seats,3.+Reconnect.HOLD_SECONDS)
 check(board[0]==2 and Matching.suggest(board,0,0,choices)==4,"Prefer the desired lineage over inheriting a different hero")
 picker.update(board,0,0,choices)
 picker.select(0)
 picker.update(board,0,0,choices)
 check(picker.selected==0,"A manual choice survives a refresh")
 board[0]=Matching.TAKEN
 picker.update(board,0,0,choices)
 check(picker.selected==-1 and picker.lost,"A contested choice never silently switches the player")
 board.fill(Matching.TAKEN)
 picker.update(board,0,0,choices)
 check(picker.recommended==-1,"A full match offers no occupied seat")
 board[7]=Matching.OPEN
 board[2]=Matching.OPEN
 check(Matching.suggest(board,1,1,choices)==2 and Matching.suggest(board,1,3,choices)==7,"Preserve King preference and avoid unexpected ruler duty")
 board[7]=3
 check(not Matching.valid(board) and not Matching.valid(PackedInt32Array()),"Reject invalid lineage and incomplete board")
 var correct=true
 for mask in 256:
  for id in 8: board[id]=Matching.TAKEN if mask & (1<<id) else Matching.OPEN
  for t in 2:
   for role in 4:
    var pick=Matching.suggest(board,t,role,choices)
    if not (pick==-1 if mask==255 else Matching.available(board,pick)): correct=false
 check(correct,"Every occupancy pattern returns a legal seat or a full match")
 quit(int(failures>0))
