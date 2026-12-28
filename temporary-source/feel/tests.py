exec(open('.tmp/feel/edit.py').read().split("edit('gait")[0])
edit("world.gd",('if n.position.distance_squared_to(cam.position)<6400.:','if n.position.distance_squared_to(cam.position)<6400. and (b.t==t or in_sight(b.p)):'))
edit("test_graphics.gd",('"daylight","enamel"','"daylight","enamel","lingering","pasture"'),(' check_particles(world,m)',''' check_particles(world,m)
 check_settlement(world,m)
 g.begin(0)
 g.sound.enabled=true
 m.winner=0
 g.play_effects()
 var ending=g.result_time
 var cue=g.sound.voices[g.sound.LOCAL-1]
 check(ending>=0. and cue.stream==g.sound.samples.triumph,"Victory plays the rising cadence")
 g.elapsed+=1.
 g.play_effects()
 check(g.result_time==ending,"Repeated end snapshots do not restart the celebration")
 g.begin(4)
 g.play_effects()
 check(cue.stream==g.sound.samples.lament,"Losing team hears the descending cadence")
 m.winner=-1
 g.begin(3)'''),('func check_particles(world,m):','''func check_settlement(world,m):
 var node=MeshInstance3D.new()
 node.mesh=world.kit.armory0
 node.position=Vector3(2.,0.,3.)
 node.scale=Vector3(.95,1.1,.95)
 var fx=world.impacts
 var hall={k="armory",id=22,hp=100.,cap=100.}
 fx.start_smoke()
 fx.building_smoke(node,hall)
 check(fx.stacks==2,"Both forge pots have smoke")
 hall.hp=22.
 fx.start_smoke()
 fx.building_smoke(node,hall)
 check(fx.stacks==3,"Damaged hall adds structural smoke")
 for i in 30: fx.building_smoke(node,hall)
 check(fx.stacks==fx.smoke.instance_count,"Settlement smoke respects the batch limit")
 node.free()
 fx.start_smoke()
 var p=Vector2(24.,0.)
 fx.scorch(world,p,3.,fx.Style.FIRE)
 fx.scorch(world,p,2.,fx.Style.FROST)
 check(fx.scars.size()==1 and fx.scars[0].style==fx.Style.FROST,"Overlapping spells replace the earlier mark")
 fx.scorch(world,Vector2(-1.4,-6.),3.,fx.Style.FIRE)
 check(fx.scars.size()==1,"No scorch decal floats over the river")
 fx.render(world,[],.2,false,3)
 check(fx.ground_marks.visible_instance_count==1,"Ground marks survive the first impact")
 fx.render(world,[],5.,false,3)
 check(fx.ground_marks.visible_instance_count==0,"Ground marks fade out")

func check_particles(world,m):'''),(' var styles=[]',''' check(world.daylight.mesh.material.get_shader_parameter("glow").w>0.,"Local light scatters through the valley air")
 var styles=[]'''),(' check(fx.plumes.visible_instance_count==0 and fx.lines.visible_instance_count>0,',''' check(world.daylight.mesh.material.get_shader_parameter("glow")==Vector4.ZERO and fx.scars.is_empty(),"Low detail releases scattering and terrain marks")
 check(fx.plumes.visible_instance_count==0 and fx.lines.visible_instance_count>0,'''))
edit("test_motion.gd",(' check_channels(world)',''' check_reactions(world,mage)
 check_channels(world)'''),('func check_first_person(world,sim):','''func check_reactions(world,mage):
 var rig=world.Gait.new()
 world.add_child(rig)
 rig.assemble(world,"wizard0",2)
 var state={p=mage.p,k="wizard",hit=0.,wait=0.,hp=100.,cap=100.}
 var events=[[mage.p+Vector2.RIGHT,mage.p,Color.YELLOW,0.]]
 rig.contact_reaction(state,events,world.sight)
 check(rig.impact_side>.99,"Side contact bends the body away")
 events[0][0]=Vector2(800.,800.)
 rig.contact_reaction(state,events,world.sight)
 check(rig.impact_side==0. and rig.impact_depth==1.,"Hidden origin produces a centered flinch")
 for i in 40: rig.pose(state,Vector3.BACK*.08,.016,null)
 state.hit=.13
 state.hp=97.
 rig.pose(state,Vector3.ZERO,.016,null)
 var small=rig.impact_strength
 check(rig.inertia.z<-.15,"Stopping transfers the running weight")
 state.hit=0.
 for i in 90: rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.inertia.length()<.001,"Braking settles at rest")
 state.hit=.13
 state.hp=72.
 rig.pose(state,Vector3.ZERO,.016,null)
 check(rig.impact_strength>small*2.,"Large health loss has a stronger reaction")
 rig.free()

func check_first_person(world,sim):'''),(' check(view.stride>.8',''' check(world.pasture.pressed and world.pasture.heel.x<s.p.x,"Moving parts the grass along the recent path")
 check(view.stride>.8'''),(' check(body.visible and absf',''' check(not world.pasture.pressed,"Eagle view clears the hero trail")
 check(body.visible and absf'''),(' check_first_person(world,sim)',''' sim.u[1].scope=true
 game.camera(.016)
 check(world.cam.fov>54. and world.cam.fov<75.,"First person eases into zoom")
 sim.u[1].scope=false
 game.camera(.32)
 check(is_equal_approx(world.cam.fov,75.),"Field of view returns to the unzoomed lens")
 check_first_person(world,sim)'''))
edit("test_king_ui.gd",(' check(before.distance_to(g.world.point(tile))<.02,"Zoom anchors the ground under the pointer")',''' check(before.distance_to(g.world.point(tile))<.02,"Zoom anchors the ground under the pointer")
 check(g.zoom>30. and g.zoom<33.,"Strategy zoom eases into its first frame")
 for i in 18: g.camera(.02)
 check(is_equal_approx(g.zoom,30.) and before.distance_to(g.world.point(tile))<.02,"Zoom finishes on the anchored tile")'''))
edit("test_sound.gd",('["bolt","clash","step"]','["bolt","clash","step","road","wade"]'),(' var volley=[]',''' var right=[Vector2.RIGHT*5.,Vector2.RIGHT*6.,Color.YELLOW,0.]
 bank.battle([right],sight,p)
 var voice=bank.voices[bank.LOCAL]
 var center=bank.get_viewport().get_visible_rect().size*.5
 check(voice.position.x>center.x,"East pans right from north-facing camera")
 bank.reset()
 bank.battle([right],sight,p,Vector2.LEFT)
 check(voice.position.x<center.x,"Reversing the camera reverses the stereo bearing")
 bank.reset()
 var volley=[]'''),(' hero.loading=.8',''' for key in ["wade","road"]:
  hero.p=Vector2(-1.4,-6.) if key=="wade" else Vector2(24.,15.*(1.-smoothstep(9.,69.,24.)))
  var channel=bank.voices[bank.cursor]
  bank.footstep(hero)
  check(channel.stream==bank.samples[key+str(bank.variants.get(key,-1))],"Footstep matches "+key)
 hero.loading=.8'''))
