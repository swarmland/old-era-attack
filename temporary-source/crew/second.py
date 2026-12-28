exec(open('.tmp/crew/edit.py').read().split("edit('match'")[0])
edit('world',('var cart_flash=', 'var tower_art=preload("res://tower_art.gd").new()\nvar cart_flash='),(' for tri in data[1]:',''' for tri in data[1]:
  # Replace the decorative spire above the watch platform with an open parapet.
  if k=="tower" and points[int(tri[1])].y>3.42 and points[int(tri[2])].y>3.42 and points[int(tri[3])].y>3.42: continue'''),('Vector3(1.76,1.14,1.76)','Vector3(1.76,sim.Garrison.GATE_SCALE,1.76)'),('   if b.k in REALMS and b.k!="siege":','   if b.k=="tower": tower_art.setup(self,node,b,variant)\n   elif b.k in REALMS and b.k!="siege":'),('  if b.k=="dragon":\n   n.rotation.y=rotate_toward','  if b.k=="tower":\n   tower_art.update(n,b,dt,flash)\n  elif b.k=="dragon":\n   n.rotation.y=rotate_toward'))
edit('rts',(' if building.k=="tower": building.face=site.face\n',''))
edit('rts_controls',('func worker(g):','func worker(g): return has_kind(g,"villager")\n\nfunc has_kind(g,kind):'),('g.sim.u[id].k=="villager": return true','g.sim.u[id].k==kind: return true'),(' if chosen:\n  var work',' if chosen:\n  if chosen.t==g.side and chosen.k=="tower": return g._unit_command(RTS.GARRISON,chosen.p,chosen.id)\n  var work'),(' var workers=worker(g)\n var best',' var workers=worker(g)\n var archers=has_kind(g,"archer")\n var best'),('  if d>=best or d>b.r+g.zoom*.025: continue','''  if archers and b.k=="tower" and b.t==g.side:
   var roof=g.world.point(g.world.cam.unproject_position(g.world.pos(b.p,g.sim.Garrison.deck(b)+2.)))
   d=p.distance_to(Geometry2D.get_closest_point_to_segment(p,b.p,roof))
   if d<best and d<=b.r+g.zoom*.025:
    chosen=b
    best=d
   continue
  if d>=best or d>b.r+g.zoom*.025: continue'''),(' if town: task=', ' elif has_kind(g,"archer"): task="Right-click a tower to station one archer"\n if town: task='))
edit('hud',('  if b.k=="villager" and b.cargo>0','  if b.k=="tower" and r==3 and b.t==a.t: Field.Command.tower_crew(self,sim,b,q)\n  if b.k=="villager" and b.cargo>0'))
edit('rts_hud',('   icon="settle" if target.k=="foundation" else "pick"','   icon="archer" if target.k=="tower" else ("settle" if target.k=="foundation" else "pick")'))
edit('garrison',('   var id=sim.serial','   var worker=sim.Production.conversion_worker(sim,king)\n   if not worker or sim.Pop.farming(sim,worker): return\n   var id=sim.serial'))
edit('test_shooter',(' check(gate.hp<gate.cap,"Starter rifle still damages the gate")',''' check(gate.hp<gate.cap,"Starter rifle still damages the gate")
 behind.p=Vector2(-40,20)
 gate.crew.p=gate.p
 var remaining=gate.hp
 a.weapon=sniper
 a.tuning[sniper]=0
 a.ammo[sniper]=2
 a.aim=Vector3(24,m.Garrison.deck(gate)+1.15-Shooter.eye(a),0).normalized()
 m.shoot(a)
 check(not m.Garrison.staffed(gate) and gate.hp==remaining,"Aimed Star rifle shot removes the sentry and preserves the gate")
 gate.wait=0.
 hp=a.hp
 m.tick_unit(gate,.05)
 check(a.hp==hp and gate.wait==0 and m.sight_radius(gate)==4,"Empty gate cannot fire or scout at range")'''))
edit('test_king_ui',(' g.queue_free()', ''' var tower=sim.spawn("tower",0,start+Vector2(5,0))
 var recruit=sim.spawn("archer",0,start)
 ui.select(g,PackedInt32Array([recruit.id]),false)
 mouse(g.world.cam.unproject_position(g.world.pos(tower.p,3.4)),2)
 check(sim.Garrison.incoming(sim,tower),"Right-clicking the platform dispatches a selected archer")
 var pop=sim.Pop.census(sim,0)
 for i in 100:
  if sim.Garrison.staffed(tower): break
  sim.navigation.begin_turn()
  sim.tick_unit(recruit,.05)
 check(sim.Garrison.staffed(tower) and not sim.u.has(recruit.id) and sim.Pop.census(sim,0)==pop,"Arrival staffs tower without duplicating unit or losing population")
 g.queue_free()'''))
