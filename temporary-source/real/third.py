exec(open('.tmp/real/edit.py').read().split("edit('architecture")[0])
p='hud.gd'
s=open(p).read()
s=s[:s.index('   if r==Roster.KING and game.marker_label')]+s[s.index('   draw_arc(center,radius,0,TAU,32,Color(INK,.8*fade)'):]
open(p,'w').write(s)
edit('rts_hud.gd',('  h.draw_dashed_line(start+dir*10,end-dir*12,Color(tint,.8),1.6,7.)','''  h.draw_dashed_line(start+dir*10,end-dir*12,Color(h.INK,.67),3.8,7.)
  h.draw_dashed_line(start+dir*10,end-dir*12,Color(tint,.92),1.8,7.)'''))
edit('meadow.gdshader',(' float wet=1.-smoothstep(2.29,2.46,shore);',''' float wet=1.-smoothstep(2.29,2.46,shore);
 float waterline=1.-smoothstep(2.37,2.94,shore+.32*(split-.5));
 land*=mix(vec3(1.),vec3(.52,.62,.65),waterline);'''),('vec3(.035,.225,.241)','vec3(.047,.177,.175)'),('vec3(.036,.129,.116)','vec3(.057,.091,.066)'),('float edge_foam=1.-smoothstep(.01,.094+.25*footprint,abs(lip-2.17));','''float edge_foam=1.-smoothstep(.01,.143+.34*footprint,abs(lip-2.17));
  float eddy=sin(31.*shore+4.2*TIME+3.4*current+2.*n);
  edge_foam+=smoothstep(1.57,2.2,lip)*smoothstep(.54,.94,eddy)*.39;'''),('edge_foam*(.12+.68*bubbles)','edge_foam*(.18+.79*bubbles)'))
edit('architecture.gd',(' # Access at the side keeps the entrance clear.',''' # The upper floor is framed before the roofer closes the gable.
 if lifts==2:
  for i in 5:
   var z=(i-2)*.73
   timber(Vector3(-1.81,2.39,z),Vector3(1.81,2.39,z),.12,.13)
   for side in [-1.,1.]:
    timber(Vector3(1.9*side,2.33,z),Vector3(0.,4.14,z),.115,.127)
 # Access at the side keeps the entrance clear.'''),('  var course=.32+(bounds.end.y-.32)*progress','''  var stage_height=progress
  if project.blueprint in HALLS:
   # Raise the walls first, leaving the second lift open for timber work.
   stage_height=lerpf(0.,.34,progress/.57) if progress<.57 else lerpf(.34,1.,(progress-.57)/.43)
  var course=.32+(bounds.end.y-.32)*stage_height'''))
edit('game.gd',('const HERO_DISTANCE=16.','const HERO_DISTANCE=14.5'))
edit('.tmp/real/view.gd',('  if key=="site":','  var troops=[]\n  if key=="site":'),('   works.progress=.64','   works.progress=.51'),('   m.spawn("villager",0,p+Vector2(-2.,1.))','   var worker=m.spawn("villager",0,p+Vector2(-2.,1.))\n   worker.directive={verb=g.RTS.BUILD,p=works.p,target=works.id}'),('    m.spawn("cavalry" if i<8 else "soldier",side,point)','''    var troop=m.spawn("cavalry" if i<8 else "soldier",side,point)
    troops.append(troop)
    if side==0 and key=="orders":
     g.squad_ui.ids.append(troop.id)
     troop.directive={verb=g.RTS.MARCH,p=p+Vector2(4.,3.),target=-1}'''),('   if j==3 and key=="orders": m.fx(p+Vector2(2,-2),p+Vector2(2,-2),Color.ORANGE,2.5)','''   if j==3 and key=="orders":
    m.fx(p+Vector2(2,-2),p+Vector2(2,-2),Color.ORANGE,2.5)
    for target in troops:
     if target.t==1 and target.p.distance_to(p+Vector2(2,-2))<2.5: m.hurt(m.u[0],target,24.)'''),('   for i in 24: g.world.render(m,g.me,.08)','''   for i in 48:
    for troop in troops:
     troop.p+=Vector2(.056 if troop.t==0 else .083,.073 if troop.t==0 else -.068)
     troop.hit=maxf(0.,troop.hit-.04)
    m.clock+=.04
    g.world.render(m,g.me,.04)'''),('   m.winner=0','   m.clock=633.\n   m.hurt(m.u[0],m.u[7],999999.)\n   m.winner=0'),(' get_tree().quit()',' g.queue_free()\n await get_tree().process_frame\n get_tree().quit()'))
