from helpers import edit
edit('rescue_hud.gd',('  text="Drop   ·   B  Recall" if a.return_cd<=0 else "Drop   ·   B in %ds"%ceili(a.return_cd)','''  var recall="B  Recall" if a.return_cd<=0 else "B in %ds"%ceili(a.return_cd)
  text="Drop   ·   %s   ·   %dm"%[recall,ceili(a.p.distance_to(home))]'''))
edit('render_review.gd',('  if k!="play-rescue-pickup": g.sim.command(0,g.Cmd.RESCUE,Vector2.ZERO)','''  if k!="play-rescue-pickup": g.sim.command(0,g.Cmd.RESCUE,Vector2.ZERO)
  if k in ["play-rescue-channel","play-rescue-passenger"]:
   g.sim.command(0,g.Cmd.RECALL,helper.p)
   g.sim.channel(helper,1.)'''),('  await shot("play-rescue-dead",2,Vector2(-31.,0),-.2)','''  await shot("play-rescue-dead",2,Vector2(-31.,0),-.2)
  await shot("play-rescue-channel",0,Vector2(-60.,0),-.1)
  await shot("play-rescue-passenger",2,Vector2(-31.,0),-.2)'''))
edit('resurrection.gd',('   if b.respawn<= (sim.RECALL_SECONDS if recall else walk_time)+.5: continue','   var trip=sim.RECALL_SECONDS if recall else walk_time\n   if b.respawn<=trip+.5: continue'))
