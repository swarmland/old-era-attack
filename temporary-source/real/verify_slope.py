from pathlib import Path
src=Path('test_motion.gd').read_text()
s=src[:src.index(' var sim=game.sim')]+''' var actor=world.Gait.new()
 world.add_child(actor)
 actor.assemble(world,"cavalry0",14)
 var mount=actor.champion_rig.steed
 var terrain=Slope.new()
 terrain.crowns=[{summit={p=Vector2.ZERO}}]
 terrain.show_fragments=true
 terrain.fragments=world.arcana.fragments
 terrain.index_fragments()
 var rig=mount.rig
 var shoes=shoe_vertices(mount)
 var rng=RandomNumberGenerator.new()
 rng.seed=916805
 var gaps=[]
 var elapsed=[]
 var worst=null
 for j in 1500:
  var p=Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*10.8
  actor.position=Vector3(p.x,0.,p.y)
  actor.rotation=Vector3(0.,rng.randf()*TAU,0.)
  mount.lead=rng.randf_range(-1.,1.)
  actor.pace=0.
  world.formation.align_mount(actor,terrain)
  mount.trot(actor,null)
  var start=Time.get_ticks_usec()
  mount.plant(actor,terrain)
  elapsed.append(Time.get_ticks_usec()-start)
  for i in 4:
   var gap=sole_gap(rig,shoes[i],terrain)
   if not worst or absf(gap)>absf(worst[0]): worst=[gap,p,actor.rotation.y,i,mount.lead]
   gaps.append(gap)
 gaps.sort()
 elapsed.sort()
 print("Gaps ",gaps.size()," min ",gaps.front()," 1% ",gaps[60]," median ",gaps[3000]," 99% ",gaps[5940]," max ",gaps.back())
 print("Outliers buried ",gaps.filter(func(d): return d<-.05).size()," floating ",gaps.filter(func(d): return d>.05).size()," worst ",worst)
 print("Plant median us ",elapsed[750]," p95 ",elapsed[1425]," max ",elapsed.back())
 game.queue_free()
 await process_frame
 quit()
'''+src[src.index('func shoe_vertices('):src.index('func check_running_boots')]
out=Path('.tmp/real')
(out/'survey118.gd').write_text(s)
(out/'terrain111'/'arcana_art.gd').write_text(Path('arcana_art.gd').read_text().replace('res://arcana.gd','res://.tmp/real/terrain111/arcana.gd'))
(out/'survey111.gd').write_text(s.replace('res://arcana_art.gd','res://.tmp/real/terrain111/arcana_art.gd'))
