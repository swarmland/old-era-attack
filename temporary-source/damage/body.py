exec(open('.tmp/damage/first.py').read().split("edit('game'")[0])
edit('gait',('var champion_rig','''var collapse
var last_site:Vector2
var hit_time=1.
var last_hit=0.
var impact_side=1.
var champion_rig'''),
 ('func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):','''func fall(id,age):
 if not collapse:
  collapse=preload("res://collapse.gd").new(champion_rig,id)
  if has_meta("martial"): get_meta("martial").update(self,{hp=0.},0.)
 collapse.apply(champion_rig,age)
 if ground_shadow: ground_shadow.set_shader_parameter("prone",smoothstep(.12,.82,age))

func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):
 if collapse:
  collapse=null
  champion_rig.transform=Transform3D.IDENTITY
  initialized=false
  hit_time=1.
  pace=0.
 if unit.hit>last_hit:
  hit_time=0.
  impact_side=-impact_side
 else: hit_time+=dt
 last_hit=unit.hit
 var hit=pulse(hit_time,-.025,.055,.24)-.18*pulse(hit_time,.16,.24,.39)'''),
 ('champion_rig.animate(self,distance,overlay,clampf(unit.hit/.13,0.,1.),','champion_rig.animate(self,distance,overlay,hit,'),
 (' var hit=clampf(unit.hit/.13,0.,1.)\n',''),
 ('-.119*step*travel.z+twist,','-.119*step*travel.z+twist+.14*impact_side*hit,'))
edit('champion',(' var twist=.14+arc*',' var reaction=impact*actor.impact_side\n var twist=.14+.21*reaction+arc*'),
 ('Vector3(lean*.4,twist*.48,.032+breath)','Vector3(lean*.4,twist*.48,.032+breath+.115*reaction)'),
 ('Vector3(-lean*.64-crawl*.9,actor.turn-.76*twist+.055*sin(actor.breath_time*.49),-.025)','Vector3(-lean*.64-crawl*.9-.19*impact,actor.turn-.76*twist+.055*sin(actor.breath_time*.49),-.025+.14*reaction)'),
 ('var dip=.19*shot.change+.075*shot.tilt','var dip=.19*shot.change+.075*shot.tilt+.058*impact'),
 ('PI+.12+.08*shot.tilt,.04+shot.roll','PI+.12+.08*shot.tilt+.13*reaction,.04+.22*reaction+shot.roll'))
