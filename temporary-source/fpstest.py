from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('test_shooter',('Shooter.binding(KEY_5)==Cmd.POWER and Shooter.binding(KEY_8)==Cmd.PRISM','Shooter.binding(KEY_5)==Cmd.SELECT+4 and Shooter.binding(KEY_8)==Cmd.SELECT+7'),('a.ammo==[total-1,Shooter.CAPACITY[1]-1]','a.ammo.slice(0,2)==[total-1,Shooter.CAPACITY[1]-1]'),('a.weapon==3,"Wheel','a.weapon==4,"Wheel'),('Shooter.pace(a)<1 and Shooter.pace(a)>.5,"Walk changes travel speed"','Shooter.pace(a)>1.3,"Shift increases travel speed"'),('Vector3(6,.71,0)','Vector3(6,1.12,0)'),(' m.hurt(b,a,a.cap*2)\n check(a.ammo==Shooter.CAPACITY',' var remaining=a.ammo.duplicate()\n m.hurt(b,a,a.cap*2)\n check(a.ammo==remaining'))
change('test_graphics',('model.props.size()==4','model.props.size()==9'),(' for slot in 4:\n  a.weapon=slot',' for slot in model.props.size():\n  a.weapon=slot'),('model.halo.visible==(slot<2)','model.halo.visible==(slot not in [2,3,6])'))
change('test_map',('  if role==g.Roster.SHOOTER: check(cam.near<.1,"Leaving follow mode restores close first-person meshes")','''  if role==g.Roster.SHOOTER:
   check(cam.near<.1,"Leaving follow mode restores close first-person meshes")
   key(KEY_F)
   mouse(atlas.project(target),1)
   mouse(atlas.project(target),1,false)
   g.camera(.05)
   check(g.eagle and not g.active_input() and g.focus.distance_to(target)<.1 and cam.near>.4,"Shooter can inspect remote terrain without moving or firing")
   key(KEY_F)
   g.camera(.05)
   check(not g.eagle and cam.near<.1,"Eagle exits into the same first-person camera")
   key(KEY_Z)
   check(g.sim.u[1].prone,"Z toggles prone without a rally")
   key(KEY_Z)
   g.sim.u[1].gold=500
   key(KEY_K)
   await process_frame
   var market=g.hud.ShooterHUD
   var corner=market.panel(g.hud).position
   mouse(corner+market.button(5,0).get_center(),1)
   mouse(corner+market.button(5,2).get_center(),1)
   mouse(corner+market.button(5,0).get_center(),1)
   check(not g.build_open and g.sim.u[1].weapon==5 and g.sim.u[1].tuning[5]==1,"Armory buys, tunes and equips one weapon")
   key(KEY_1)'''))
