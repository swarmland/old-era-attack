from pathlib import Path
def edit(p,*changes):
 s=Path(p).read_text()
 for before,after in changes:
  assert before in s,before
  s=s.replace(before,after,1)
 Path(p).write_text(s)
edit('gait.gd',('var impact_side=1.', '''var impact_side=0.
var impact_depth=1.
var impact_strength=1.
var previous_hp=-1.
var momentum=Vector3.ZERO
var inertia=Vector3.ZERO'''),('  hit_time=1.\n  pace','  hit_time=1.\n  previous_hp=-1.\n  momentum=Vector3.ZERO\n  inertia=Vector3.ZERO\n  pace'),('func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):','''# Match only a visible contact at this foot position. A missed snapshot
# still gives a centered flinch without pointing at an unseen actor.
func contact_reaction(unit,events,sight):
 impact_side=0.
 impact_depth=1.
 var closest=.64
 for event in events:
  if event[3]>0.: continue
  var gap=unit.p.distance_squared_to(event[1])
  if gap>=closest or not sight.contains(event[0]) or not sight.contains(event[1]): continue
  var dir=event[0].direction_to(event[1])
  if dir==Vector2.ZERO: continue
  closest=gap
  var impulse=Basis(Vector3.UP,-rotation.y)*Vector3(dir.x,0.,dir.y)
  impact_side=-impulse.x
  impact_depth=-impulse.z

func pose(unit,delta_pos:Vector3,dt:float,overlay,clock=-1.):'''),('  impact_side=-impact_side','''  var lost=previous_hp-unit.get("hp",previous_hp)
  impact_strength=clampf(.48+lost*4./maxf(unit.get("cap",1.),1.),.48,1.45) if lost>0 else .72'''),(' last_hit=unit.hit\n var hit=pulse(hit_time,-.025,.055,.24)-.18*pulse(hit_time,.16,.24,.39)',''' previous_hp=unit.get("hp",-1.)
 last_hit=unit.hit
 var hit=impact_strength*(pulse(hit_time,-.025,.055,.24)-.18*pulse(hit_time,.16,.24,.39))'''),(' previous_yaw=rotation.y\n var air',''' previous_yaw=rotation.y
 # Compare the current stride to the body's slower transfer of weight.
 # Rotate stored motion into the new frame so a pivot alone adds no shove.
 var stride=local.limit_length(5.*dt)/maxf(.001,5.*dt)
 momentum=momentum.rotated(Vector3.UP,-yaw)
 inertia=inertia.rotated(Vector3.UP,-yaw).lerp((stride-momentum).limit_length(),1.-exp(-23.*dt))
 momentum=momentum.lerp(stride,1.-exp(-6.8*dt))
 var air'''))
edit('world.gd',('   var footfall=n.pose','   if b.hit>n.last_hit: n.contact_reaction(b,sim.effects,sight)\n   var footfall=n.pose'))
edit('champion.gd',(' var reaction=impact*actor.impact_side',''' var reaction=impact*actor.impact_side
 var recoil_depth=impact*actor.impact_depth
 var balance=actor.inertia*(1.-tuck)*(1.-crawl)*(1.-actor.meditation)
 if steed: balance*=.35'''),('drive*.15-impact*.14','drive*.15-impact*.14*actor.impact_depth'),('wind-.12*impact','wind-.12*recoil_depth'),('drive-impact*.14','drive-.14*recoil_depth'),(' rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27+.036*shift))',''' lean+=.19*balance.z
 rotate_joint("Spine",Vector3(lean*.6,twist*.52,-actor.turn*.27+.036*shift-.21*balance.x+.12*reaction))'''),('crawl*.9-.19*impact','crawl*.9-.19*recoil_depth'))
edit('sound.gd',('  var voice=AudioStreamPlayer.new()','''  var voice=AudioStreamPlayer.new() if i<LOCAL else AudioStreamPlayer2D.new()
  if i>=LOCAL:
   # Distance gain is already handled in battle(). Use the viewport for
   # stereo placement only, independent of the zoom of the 3D camera.
   voice.max_distance=1000000.
   voice.panning_strength=1.35'''),('func nearby(events,sight,listener,now):','func nearby(events,sight,listener,now,locations=null):'),('  if sight.contains(e[0]) and sight.contains(e[1]): best[key]=distance','''  if sight.contains(e[0]) and sight.contains(e[1]):
   best[key]=distance
   if locations!=null:
    locations[key]=e[0] if listener.distance_squared_to(e[0])<listener.distance_squared_to(e[1]) else e[1]'''),('func battle(events,sight,listener):','func battle(events,sight,listener,right=Vector2.RIGHT):'),(' var best=nearby(events,sight,listener,now)',' var locations={}\n var best=nearby(events,sight,listener,now,locations)\n var center=get_viewport().get_visible_rect().size*.5'),('  play(voices[index],key,gain','''  var offset=locations[key]-listener
  var pan=offset.dot(right)/maxf(3.,offset.length())
  voices[index].position=center+Vector2.RIGHT*center.x*.84*pan
  play(voices[index],key,gain'''))
edit('game.gd',(' sound.battle(events,visibility,listener)',' var axis=world.cam.basis.x\n sound.battle(events,visibility,listener,Vector2(axis.x,axis.z).normalized())'))
