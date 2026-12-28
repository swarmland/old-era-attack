from edit import edit
edit('gait.gd',(' phase=id*2.4',' phase=fposmod(id*2.4,TAU)'),(''' var frequency=2.18 if mounted else 2.95
 var before=floori((phase+PI*.5)/PI)
 phase+=minf(distance*frequency,dt*18.)
 var speed=distance/maxf(.001,dt)
 pace=lerpf(pace,clampf(speed*(.26 if mounted else .35),0.,1.),1.-exp(-13.*dt))
 return before!=floori((phase+PI*.5)/PI) and pace>.28''',''' var speed=distance/maxf(.001,dt)
 pace=lerpf(pace,clampf(speed*(.26 if mounted else .35),0.,1.),1.-exp(-13.*dt))
 var length=2.44 if mounted else lerpf(1.55,2.55,smoothstep(.55,.98,pace))
 var before=floori((phase+PI*.5)/PI)
 var next=phase+minf(TAU*distance/length,dt*18.)
 phase=fposmod(next,TAU)
 return before!=floori((next+PI*.5)/PI) and pace>.28'''),
(' var distance=delta_pos.length()/stride_scale',' delta_pos.y=0.\n var distance=delta_pos.length()/stride_scale'),
('champion_rig.animate(self,distance,','champion_rig.animate(self,'),('champion_rig.animate(self,0.,null','champion_rig.animate(self,null'))
edit('champion.gd',('var stride=0.\n',''),('func animate(actor,distance,','func animate(actor,'),(' stride=fposmod(stride+minf(distance,.25)/lerpf(1.55,2.55,running),1.)',' var stride=actor.phase/TAU'),('steed.trot(actor,distance,','steed.trot(actor,'))
edit('steed.gd',('var phase=0.\n',''),('func trot(actor,distance,','func trot(actor,'),(' phase=fposmod(phase+TAU*minf(distance,.24)/2.44,TAU)',' var phase=actor.phase'),(' bend("tail1",.12*sin(actor.breath_time+phase*.5),Vector3.BACK)\n bend("tail2",-.23*pace)',''' var swish=.12*sin(actor.breath_time)+.055*pace*sin(phase-.47)
 bend("tail1",swish,Vector3.BACK)
 bend("tail2",-.23*pace+.066*sin(actor.breath_time-.52)+.046*pace*cos(phase-.84))'''))
edit('formation.gd',(' actor.advance_stride(delta.length()/maxf(.65,actor.scale.y),dt)',''' actor.advance_stride(Vector2(delta.x,delta.z).length()/maxf(.65,actor.scale.y),dt)
 actor.update_action(unit,dt,-1.)
 actor.initialized=true
 actor.previous_yaw=actor.rotation.y
 var swing=.5+.46*actor.strike-.27*actor.windup+.13*actor.follow'''),('clampf(unit.wait,0.,1.)','swing'))
edit('formation.gdshader',('  VERTEX.z+=.11*smoothstep(.89,1.,INSTANCE_CUSTOM.w)*max(0.,VERTEX.y-.6);','''  float swing=INSTANCE_CUSTOM.w-.5;
  VERTEX.z+=.37*swing*max(0.,VERTEX.y-.6);
  VERTEX.y-=.064*abs(swing)*upper;
  VERTEX.x+=.105*swing*upper;'''))
