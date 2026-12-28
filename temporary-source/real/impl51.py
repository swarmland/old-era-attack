from pathlib import Path
def edit(file,*edits):
 p=Path(file)
 s=p.read_text()
 for a,b in edits:
  assert a in s,a
  s=s.replace(a,b,1)
 p.write_text(s)
edit("gait.gd",("var recovery_step=0.","""var recovery_step=0.
var buckle=0.
var shock=0.
var catch_delay=0."""),
("  hit_time=1.\n  previous_hp", "  hit_time=1.\n  buckle=0.\n  shock=0.\n  recovery_step=0.\n  previous_hp"),
("func catch_weight", """# A planted hind pair or supporting knee must not pivot with a new order.
# Resume steering as the feet come back under the centre of mass.
func steering_rate(mounted):
 if shock<=0. or hit_time>=.61: return 17.
 var planted=1.-smoothstep(.39 if mounted else .29,.61,hit_time)
 return lerpf(17.,.28,planted*shock)

func catch_weight"""),
("  recovery_step=0.\n  return 0.","  recovery_step=0.\n  buckle=0.\n  shock=0.\n  return 0."),
("  impact_strength=clampf", """  shock=smoothstep(.19,.345,lost/maxf(unit.get("cap",1.),1.))
  catch_delay=.082*fmod(unit.get("id",0)*.618034,1.)
  impact_strength=clampf"""),
(" var reflex=pulse", """ # A hard landing follows the initial kick. Stagger the catch across a
 # group so they do not all touch down in the same frame.
 var landing_time=hit_time-catch_delay
 buckle=shock*smoothstep(.035,.205,landing_time)*(1.-smoothstep(.32,.606,landing_time))
 recovery_step=maxf(recovery_step,buckle*.86)
 var reflex=pulse"""),
(" var footfall=ground_step(distance,air,dt)", """ var footfall=ground_step(distance,air,dt)
 if buckle>.18: footfall=false"""))
edit("world.gd",("  if b.k==\"dragon\":\n   n.rotation.y=rotate_toward", """  if batchable and n.shock>0.:
   follow_rate=minf(follow_rate,n.steering_rate(b.k in ["cavalry","scout"]))
  if b.k=="dragon":
   n.rotation.y=rotate_toward"""))
edit("formation.gd",(" actor.sample_hit(unit,dt)"," actor.sample_hit(unit,dt)\n if actor.buckle>.18: stride_contact=false"),("actor.pace,flash,swing","actor.pace*(1.-actor.buckle),flash,swing"))
edit("champion.gd",(" var shift=(.235*push-Vector3.UP*.204)*force",""" var fall=actor.buckle
 var shift=(.235*push-Vector3.UP*.204)*force-Vector3.UP*.298*fall"""),
('  if outward==support:', '''  # The receiving foot steps wide. Fold the other knee down, bringing
  # the trailing foot behind the hips instead of skating through the ground.
  if fall>0.:
   var rest=rig.get_bone_global_rest(bones[side+"Foot"]).origin
   var brace=Vector3(.163*outward,rest.y,.305 if outward==support else -.39)
   ankle=ankle.lerp(brace+.23*push,fall)
  if outward==support:'''),
('  plant(side,ankle,Vector3.ZERO,1.)','''  var fold=-.75*fall if outward!=support else 0.
  plant(side,ankle,Vector3(fold,0.,0.),1.)'''),
('  reaction+=.63*actor.impact_side*actor.recovery_step','''  reaction+=.63*actor.impact_side*actor.recovery_step
  if not steed:
   lean+=actor.buckle*(.71+.23*actor.impact_depth)
   twist+=.32*actor.impact_side*actor.buckle
  else:
   lean+=.37*actor.buckle'''))
edit("steed.gd",(" var pace=actor.pace"," var pace=actor.pace*(1.-actor.buckle)"),
(" rotation.x=.74*rise", """ rise=maxf(rise,.96*actor.buckle)
 rotation.x=(.74+.14*actor.shock)*rise"""))
edit("formation.gdshader",("float pitch=-.41*weight;", "float pitch=-.66*weight;"),("  }else VERTEX.y-=.24*bend;", """  }else{
   // Compress the legs and fold the upper body over the support knee.
   float chest=smoothstep(.91,1.92,VERTEX.y);
   VERTEX.y-=weight*(.38*smoothstep(.03,.92,VERTEX.y)+.24*chest);
   VERTEX.z+=weight*.33*chest;
  }"""))
