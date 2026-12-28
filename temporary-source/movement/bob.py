from edit import edit
edit("test_motion.gd",(' check_falls(game,actor)\n game.queue_free()', ''' check_first_person(world,sim)
 check_falls(game,actor)
 game.queue_free()'''),('func check_shooter(world):','''func check_first_person(world,sim):
 var s=sim.u[1]
 var start=s.p
 var view=world.view_model
 var body=world.models[1]
 var steps=[]
 var listen=func(hero): steps.append(hero.id)
 world.footstep.connect(listen)
 s.move=Vector2.RIGHT
 for frame in 68:
  s.p.x+=.088
  world.render(sim,1,.016)
 check(steps.size()>=2 and steps.all(func(id): return id==1),"First-person contacts belong to the local runner")
 check(view.stride>.8 and view.phase==body.phase,"Hand sway follows the hidden body's stride")
 world.eagle=true
 var phase=body.phase
 s.p.x+=.088
 world.render(sim,1,.016)
 check(body.visible and absf(angle_difference(phase,body.phase))<.3,"Eagle view picks up mid-step")
 world.eagle=false
 for frame in 64: world.render(sim,1,.016)
 check(view.stride<.01 and absf(view.lateral)<.01,"Pushing against a wall settles the hands")
 steps.clear()
 s.p=start
 world.render(sim,1,.016)
 check(steps.is_empty(),"Teleport emits no contact")
 s.lift=.65
 for frame in 29:
  s.p.y+=.09
  world.render(sim,1,.016)
 check(steps.is_empty(),"Jumping over a stride emits no contact")
 s.lift=0.
 world.render(sim,1,.016)
 check(steps.size()==1 and view.settle>0.,"Landing contact and hand compression share a frame")
 world.footstep.disconnect(listen)
 s.p=start
 s.move=Vector2.ZERO

func check_shooter(world):'''))
