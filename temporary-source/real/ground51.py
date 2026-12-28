exec(open('.tmp/real/impl51.py').read().split('edit("gait.gd"')[0])
edit("world.gd",('''  if batchable and n.shock>0.:
   follow_rate=minf(follow_rate,n.steering_rate(b.k in ["cavalry","scout"]))
  if b.k=="dragon":''','''  elif b.k=="dragon":'''),('  n.position=n.position.lerp(goal,1.-exp(-follow_rate*dt))','''  if batchable and n.shock>0.:
   follow_rate=minf(follow_rate,n.steering_rate(b.k in ["cavalry","scout"]))
  n.position=n.position.lerp(goal,1.-exp(-follow_rate*dt))'''))
edit("meadow.gdshader",('  soot=mix(soot,land*.62,cooled*.17);','''  // The exposed floor loses the original turf colour even after the
  // light dies. Cooler ash catches on raised flakes of earth.
  float bed=1.-smoothstep(.14,.49,d);
  float burnt=1.-smoothstep(.38,1.51,d-.19*cuts);
  vec3 mineral=mix(vec3(.078,.059,.048),vec3(.247,.206,.172),flakes);
  mineral*=.71+.36*fine+.31*face;
  soot=mix(soot,mineral,bed);
  if(burns[i].w>0.){
   weight=max(weight,burns[i].w*max(bed,burnt*(.82+.18*grain)));
   slope=mix(slope,dirt_n*.74,burns[i].w*bed);
  }'''))
edit("pasture.gdshader",('float pressure=burns[i].w*(1.-smoothstep(.09,1.05,d+.42*(tuft-.5)));','float pressure=burns[i].w*(1.-smoothstep(.34,1.22,d+.27*(tuft-.5)));'),('VERTEX.y=mix(VERTEX.y,-.002,pressure);','VERTEX.y=mix(VERTEX.y,-.038,pressure);'))
edit("ejecta.gdshader",("  VERTEX.y=mix(-.059,min(VERTEX.y,VERTEX.y*.61),lift);",'''  // Break up the lip with low saddles where the turf tore away.
  float breach=smoothstep(.42,.81,salt+.14*sin(soil.z*23.+soil.x*17.));
  VERTEX.y=mix(-.059,min(VERTEX.y,VERTEX.y*mix(.66,.18,breach))-.012*breach,lift);'''),("  ALBEDO=mix(loam*.69,turf*shade,top*(layer<2.5?.28:.96));","""  float cinder=smoothstep(.3,.79,crack+.21*(fleck-.5));
  vec3 ash=mix(vec3(.084,.064,.05),vec3(.274,.24,.207),cinder);
  ALBEDO=mix(ash,loam,top*.74)*(.7+.51*fleck);
  ALBEDO=mix(ALBEDO,turf*shade,top*(layer<2.5?.17:.57));"""))
edit("test_motion.gd",(' var home=actor.position',''' check(actor.buckle>.98 and shift.y<-.45,"A heavy hit sinks the hips into the support knee")
 check(actor.steering_rate(false)<1. and actor.steering_rate(true)<1.,"Heavy landings hold the facing through the impact")
 var home=actor.position'''),(' check(actor.follow_rate()==18.', ''' check(actor.buckle==0. and actor.steering_rate(false)==17.,"Steering and body height recover after the catch")
 check(actor.follow_rate()==18.'''),(' check(rig.impact_strength>small*2.', ''' check(small<.76,"Minor damage stays below the stagger threshold")
 check(rig.impact_strength>small*2.'''))
