extends "res://balance.gd"
func _initialize():
 var ok=median([])==null and median([6])==6 and median([6,2,4])==4 and median([4,1,6,3])==3.5
 print("PASS median" if ok else "FAIL median")
 quit(0 if ok else 1)
