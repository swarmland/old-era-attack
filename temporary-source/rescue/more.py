exec(open('.tmp/rescue/edit.py').read().split("edit('commands'")[0])
edit('resurrection',('static func delay(','''static func reserved(p:Vector2,radius:float) -> bool:
 for team in 2:
  if p.distance_to(shrine(team))<RADIUS+radius: return true
 return false

static func delay('''),('   if a.p.distance_to(b.p)>REACH or carried(sim,a): continue','   if a.p.distance_to(b.p)>REACH: continue'))
edit('wizard',('  var free=sim.clamp_map(at)==at','  var free=sim.clamp_map(at)==at and not sim.Rescue.reserved(at,sim.STATS.wall[5])'))
edit('production',('if p.distance_to(sim.Rescue.shrine(t))<sim.Rescue.RADIUS+radius(sim,index):','if sim.Rescue.reserved(p,radius(sim,index)):'))
edit('bots',('and b.task!=Task.RALLY\n','and b.task!=Task.RALLY and not sim.Rescue.carried(sim,b)\n'))
edit('snapshot',('or units[helper].hp<=0: return false','or units.get(helper,{}).get("hp",0)<=0: return false\n   if not number(hero.get("respawn")) or hero.respawn<=0: return false'))
edit('render_review',(' if "dragon" in k:', ''' if k.begins_with("play-rescue"):
  var body=g.sim.u[2]
  var helper=g.sim.u[0]
  helper.p=p
  helper.goal=p
  body.p=p+Vector2(2.,0.)
  body.level=7
  g.sim.hurt(g.sim.u[4],body,body.cap)
  if k!="play-rescue-pickup": g.sim.command(0,g.Cmd.RESCUE,Vector2.ZERO)
 if "dragon" in k:'''),(' if "valley" in OS.get_cmdline_user_args():',''' if "rescue" in OS.get_cmdline_user_args():
  await shot("play-rescue-pickup",0,Vector2(-18.,0),-.1)
  await shot("play-rescue-return",0,Vector2(-60.,0),-.1)
  await shot("play-rescue-dead",2,Vector2(-31.,0),-.2)
  g.queue_free()
  await create_timer(.3).timeout
  quit(result)
  return
 if "valley" in OS.get_cmdline_user_args():'''))
