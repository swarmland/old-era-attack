from pathlib import Path as P
def patch(f,a,b):
 p=P(f);s=p.read_text();assert a in s,(f,a);p.write_text(s.replace(a,b,1))
patch('gait.gd','  closest=gap\n  var impulse','  closest=gap\n  melee_hit=event[3]==Clash.CONTACT\n  var impulse')
patch('gait.gd','func sample_hit(unit,dt):','''func contact_pending():
 return melee_hit and hit_time<Clash.BEAT

func sample_hit(unit,dt):''')
p=P('gait.gd');s=p.read_text();a=s.index(' var heavy=smoothstep(.76,1.39,impact_strength)',s.index('func sample_hit'));b=s.index('func pose(',a)
s=s[:a]+''' # Damage labels and the health trail use the simulation clock.
 # Only the physical reaction waits for the incoming weapon.
 var elapsed=hit_time-(Clash.BEAT if melee_hit else 0.)
 if elapsed<0.:
  recovery_step=0.
  buckle=0.
  return 0.
'''+s[a:b].replace('hit_time','elapsed')+s[b:];p.write_text(s)
patch('gait.gd','  champion_rig.animate(self,overlay,hit,duck,air,settle,crawl)','  champion_rig.animate(self,null if contact_pending() else overlay,hit,duck,air,settle,crawl)')
patch('formation.gd',' var flash=unit.hit/.13',' var flash=0. if actor.contact_pending() else unit.hit/.13')
patch('impacts.gd',' contact_burst(actor,mounted,tier,actor.previous_hp-unit.hp>=unit.cap*.15)',''' contact_burst(actor,mounted,tier,actor.previous_hp-unit.hp>=unit.cap*.15)
 if actor.melee_hit and REACTIONS[tier]:
  var mark=reactions.back()
  mark.delay=Clash.BEAT
  # Contact is on the incoming side, near the shield boss.
  if unit.k=="soldier": mark.pose.origin-=mark.pose.basis.x*.29+mark.pose.basis.z*.15''')
patch('impacts.gd','  pool[i].time+=dt*pool[i].rate','''  if batch_mesh==sparks and pool[i].has("delay"):
   pool[i].time=-pool[i].delay*pool[i].rate
   pool[i].erase("delay")
  else: pool[i].time+=dt*pool[i].rate''')
patch('impacts.gd','   if e[3]>0 and blasts','   if e[3]==Clash.CONTACT: continue\n   if e[3]>0 and blasts')
patch('reaction.gdshader',' height_above_ground=p.y-start;',''' // A delayed spark collapses to a point through the wind-up.
 if(age<0.) p=MODEL_MATRIX[3].xyz;
 height_above_ground=p.y-start;''')
patch('champion.gd',' if startle>.001:\n  blend_joint("LeftArm"', ''' # Drive the wrist forward on the sword side, keeping the blade
 # in line with the shield during the short contact hold.
 var thrust=drive if style=="soldier" and not steed and actor.quick_contact else 0.
 if thrust>.001:
  var palm=rig.get_bone_global_pose(bones.RightHand).origin
  reach("Right",palm.lerp(Vector3(-.27,1.29,.57),thrust))
 if startle>.001:
  blend_joint("LeftArm"''')
patch('champion.gd','  if i==0 and mounted_guard>.001:', '''  if i==0 and thrust>.001:
   angle=angle.lerp(Vector3(1.64,.0,.0),thrust)
  if i==0 and mounted_guard>.001:''')
