exec(open('.tmp/rescue/edit.py').read().split("edit('commands'")[0])
edit('world',(' view_model.visible=not menu and role==Roster.SHOOTER and not sim.u[me].scope',' view_model.visible=not menu and role==Roster.SHOOTER and sim.u[me].hp>0 and not sim.u[me].scope'),('''   # Lay the actual character mesh across the recovery ring. Hide it
   # during transport, when the map and squad badge track the carrier.
   n.visible=not b.has("carrier")
   n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
   n.rotation=Vector3(PI*.5,0.,0.)
   continue
  if b.id<Roster.SIZE and n.rotation.x!=0.: n.rotation=Vector3(0,b.face,0)''','''   n.visible=not b.has("carrier")
   n.position=pos(b.p,.48)+Vector3(0,0,-1.1)
   n.rotation=Vector3(PI*.5,0.,0.)
   if n is Gait: n.pose(b,Vector3.ZERO,dt,null)
   else: n.material_overlay=null
   continue
  if b.id<Roster.SIZE and (n.rotation.x!=0. or n.rotation.z!=0.):
   n.rotation=Vector3(0,b.face,0)
   n.position=pos(b.p)'''),(' formation.finish()',''' # Attach after interpolation so both meshes move together between snapshots.
 if not menu:
  for id in Roster.heroes(t):
   var b=sim.u[id]
   if not b.has("carrier") or not models.has(id) or not models.has(b.carrier): continue
   var helper=models[b.carrier]
   var passenger=models[id]
   passenger.visible=not (b.carrier==me and role==Roster.SHOOTER)
   var yaw=helper.rotation.y
   passenger.rotation=Vector3(0.,yaw,-PI*.5)
   passenger.position=helper.position+Vector3(-1.16,1.87,-.46).rotated(Vector3.UP,yaw)
 formation.finish()'''))
edit('test_map',(' var mage=g.sim.u[2]',''' var mage=g.sim.u[2]
 var ally=g.sim.u[0]
 mage.p=Vector2(-31,0)
 ally.p=mage.p+Vector2.RIGHT
 g.sim.hurt(g.sim.u[4],ally,ally.hp)
 key(KEY_G)
 check(ally.get("carrier")==2,"G picks up a nearby teammate for the Wizard")
 key(KEY_G)
 check(not ally.has("carrier") and ally.p==mage.p,"G drops the teammate at the current position")
 g.sim.Rescue.revive(g.sim,ally)
 mage.p=mage.home'''))
edit('snapshot',('   if Roster.role(helper)==Roster.KING or hero.role==Roster.KING or hero.hp>0 or units.get(helper,{}).get("hp",0)<=0: return false','''   if Roster.role(helper)==Roster.KING or hero.role==Roster.KING or hero.hp>0 or units.get(helper,{}).get("hp",0)<=0: return false
   if hero.get("hidden",false): return false'''))
