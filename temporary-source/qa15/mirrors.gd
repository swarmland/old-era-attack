extends "res://balance.gd"
func _initialize():
 rosters=[]
 for side in 2:
  for pair in Match.Bots.LINEUPS: rosters.append([pair[side],pair[side]])
 for i in rosters.size(): play(i,0)
 print("SUMMARY ",wins," ",total_seconds/lengths.size()," ",finishes)
 quit(1 if wins[2] else 0)
