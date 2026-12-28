extends SceneTree
func _initialize():
 var m=preload("res://match.gd").new()
 var args=OS.get_cmdline_user_args()
 if args.size(): m.Bots.draft(m,int(args[0]))
 for i in 48000:
  m.tick(.05)
  m.effects.clear()
  if i%2400==0 or m.winner>=0:
   var status=[]
   for t in 2:
    var f=m.crowns[t].fort
    status.append([f.sites.size(),f.held,f.supply,int(f.study),m.Fort.levels(m,t),int(m.u[f.keep].hp),m.Fort.living(m,f.gate),m.Fort.guards(m,t),int(f.opened),m.has(t,"armory"),m.has(t,"academy"),int(f.next_engine)])
   print(int(m.clock)," ",status," n=",m.u.size()," winner=",m.winner)
  if m.winner>=0: break
 quit()
