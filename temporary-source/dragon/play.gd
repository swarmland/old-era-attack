extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 var args=OS.get_cmdline_user_args()
 if args.size(): m.Bots.draft(m,int(args[0]))
 var last=-1
 for i in 54000:
  m.tick(.05)
  m.effects.clear()
  if m.raid.owner!=last or (i>=24000 and i%400==0 and i<25700) or m.winner>=0:
   last=m.raid.owner
   print(roundi(m.clock)," hp=",int(m.u[m.raid.id].hp) if m.Dragon.awake(m) else -1," brood=",m.raid.brood.size()," owner=",last," winner=",m.winner," ",m.u[0].p," ",m.u[4].p)
  if m.winner>=0: break
 quit()
