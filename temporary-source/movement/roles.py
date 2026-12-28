from edit import edit
edit('gait.gd',('var action=0.', '''var action=0.
var captures=0
var work=0.
var burden=0.
var build_time=0.'''),(' if unit.has("cd")',''' if unit.k=="king":
  var count=unit.get("captures",0)
  acting=acting or count>captures
  captures=count
 if unit.k=="villager":
  var loaded=unit.get("cargo",0)>0
  burden=move_toward(burden,float(loaded),dt*4.)
  var building=unit.get("directive",{}).get("verb",-1)==preload("res://rts.gd").BUILD
  var busy=building or (unit.get("job",-1)>=0 and unit.wait>0.)
  var hard_at_work=busy and not loaded and pace<.22
  work=move_toward(work,float(hard_at_work),dt*4.)
  build_time=fposmod(build_time+dt*(1.56 if building else 1.),1.)
  if busy or loaded: acting=false
 if unit.has("cd")'''),(' if unit.k=="warrior":\n  var raised',''' if work>0.:
  windup=lerpf(windup,pulse(build_time,0.,.28,.54),work)
  strike=lerpf(strike,pulse(build_time,.27,.5,.91),work)
  follow=lerpf(follow,pulse(build_time,.48,.68,1.),work)
 if unit.k=="warrior":
  var raised'''))
edit('champion.gd',(' var reaction=impact*actor.impact_side',''' var idle=(1.-actor.pace)*(1.-actor.action)*(1.-actor.gesture)
 var shift=idle*sin(actor.breath_time*.43)
 var reaction=impact*actor.impact_side'''),(' rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27))',''' if role=="villager":
  lean+=.32*actor.burden+.48*actor.work*drive
  twist*=1.-.69*actor.work
 if role=="king":
  twist=.11+.12*shift-.26*wind+.39*drive
  lean=.035+breath+.066*drive-impact*.14
 rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27+.036*shift))'''),('actor.turn-.76*twist+.055*sin(actor.breath_time*.49)','actor.turn-.76*twist+.055*sin(actor.breath_time*.49)+.09*idle*sin(actor.breath_time*.67)'),
(' if brace>.001:', ''' if role=="king":
  # Acknowledge a capture with the free hand, keeping the crown steady.
  rotate_joint("RightArm",Vector3(-.13+.026*shift,-.12,.34))
  rotate_joint("RightForeArm",Vector3(-.54+breath,.09,.12))
  rotate_joint("LeftArm",Vector3(-.2-.58*wind-1.15*drive-.39*recover,.11,-.4-.42*drive))
  rotate_joint("LeftForeArm",Vector3(-.47-.72*wind+.21*drive,-.18,-.15))
 if brace>.001:'''),
(' elif role=="shooter":\n  rotate_joint("RightArm"', '''  if role=="villager":
   for side in ["Left","Right"]:
    var s=1. if side=="Left" else -1.
    blend_joint(side+"Arm",Vector3(-.46-.69*wind+.24*drive,-s*.11,-s*.28),actor.work)
    blend_joint(side+"ForeArm",Vector3(-.34-.81*wind,s*.14,-s*.25),actor.work)
    blend_joint(side+"Arm",Vector3(-.54+.11*s*swing,s*.08,-s*.24),actor.burden)
    blend_joint(side+"ForeArm",Vector3(-1.57,s*.12,-s*.14),actor.burden)
 elif role=="shooter":
  rotate_joint("RightArm"'''),('  if i==0 and role=="warrior":','  if role=="king": angle=Vector3(.63+.034*shift,-.18,.26)\n  if i==0 and role=="warrior":'))
edit('world.gd',('   if b.k=="warrior": n.get_meta("martial").update(n,b,sim.clock)','''   if b.k=="villager" and b.cargo>0:
    var grain=n.get_node("Grain")
    grain.position=Vector3(.046*sin(n.phase)*n.pace,1.18+.034*cos(2.*n.phase)*n.pace,-.36)
    grain.rotation=Vector3(.22*n.burden,.08*sin(n.phase)*n.pace,-.065*n.turn)
   if b.k=="warrior": n.get_meta("martial").update(n,b,sim.clock)'''))
edit('warrior_visual.gd',('var spectral=false','var spectral=false\nvar dance_start=0.\nvar dance_end=-1.'),('''  actor.rotation.y=TAU*(.33*t+.23*t*t)''','''  if dance_end!=b.dance_until:
   dance_end=b.dance_until
   dance_start=actor.rotation.y
  var extend=smoothstep(0.,.28,t)*(1.-smoothstep(W.DANCE-.22,W.DANCE,t))
  actor.rotation.y=dance_start+TAU*(.33*t+.23*t*t)
  var dip=.12*sin(TAU*2.*t)*extend-.34*(1.-extend)
  axes.position.y=dip
  axes.scale.x=.55+.45*extend'''),('var reach=1.95/actor.scale.x','var reach=1.95*axes.scale.x/actor.scale.x'),('var height=1.48/actor.scale.y','var height=(1.48+dip)/actor.scale.y'))
