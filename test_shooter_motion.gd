extends SceneTree

const Motion=preload("res://shooter_motion.gd")
var failures=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  failures+=1
  push_error(label)

func _initialize():
 var pose=Motion.new()
 var actor={weapon=0,shot_at=1.,drawing=0.,loading=0.}
 var before=actor.duplicate()
 pose.sample(actor,1.,.016)
 check(pose.flash==1. and pose.travel==0.,"Flash precedes displacement")
 pose.sample(actor,1.,.022)
 check(pose.travel>.06 and pose.pitch>0.,"Motion advances between simulation ticks")
 var first=pose.pitch
 pose.sample(actor,1.022,.01)
 check(is_equal_approx(first,pose.pitch),"Sampling the same age gives the same pose")
 pose.sample(actor,1.18,.016)
 check(pose.pitch<0. and pose.flash==0.,"Recovery settles past neutral after flash fades")
 pose.sample(actor,1.25,.016)
 check(pose.pitch==0. and pose.roll==0. and actor==before,"Rest clears motion without changing game state")
 for slot in Motion.CURVES.size():
  actor.weapon=slot
  actor.shot_at=2.+slot
  pose.sample(actor,actor.shot_at+.025,.016)
  check((pose.pitch>0.)==(slot not in Motion.FPS.Gear.BOMBS),"Correct motion for slot "+str(slot))
 actor.weapon=4
 actor.drawing=.2
 pose.sample(actor,10.05,.016)
 check(pose.held==8 and pose.flash==0.,"Lower old prop without transferring flash")
 actor.drawing=.08
 pose.sample(actor,10.17,.016)
 check(pose.held==4 and pose.change>0.,"Raise the replacement after the handoff")
 actor.drawing=0.
 pose.sample(actor,10.22,.016)
 check(pose.pitch==0.,"Previous shot cannot move a newly drawn prop")
 actor.weapon=0
 actor.loading=.5
 pose.sample(actor,11.,.016)
 check(pose.hand>.99 and pose.tilt>.99,"Glove moves separately at mid-reload")
 actor.loading=.25
 pose.sample(actor,11.25,.016)
 check(pose.hand==0. and pose.seat>.9,"Hand returns before settling")
 actor.loading=0.
 pose.sample(actor,11.5,.016)
 check(pose.hand==0. and pose.tilt==0. and pose.seat==0.,"No residual reload pose")
 damage_checks()
 quit(int(failures>0))

func damage_checks():
 var fx=preload("res://damage_motion.gd").new()
 var hero={hp=1000.,cap=1000.,scope=false,weapon=4,respawn=0.}
 var cam=Camera3D.new()
 cam.position.y=2.
 fx.sample(hero,1.,.016)
 fx.camera(cam,hero,Vector3.ZERO,0.,.2)
 var original=cam.transform
 hero.hp=900.
 fx.sample(hero,1.05,.016)
 fx.sample(hero,1.05,.04)
 fx.camera(cam,hero,Vector3.ZERO,0.,.2)
 check(fx.flinch>0. and fx.pulse>0. and cam.transform==original,"A hit moves the hands but preserves live aim")
 var frozen=fx.flinch
 fx.sample(hero,1.05,.04,true)
 check(fx.flinch==frozen,"Pause holds the hit pose")
 fx.sample(hero,1.55,.04)
 check(fx.flinch==0. and fx.pulse==0.,"Reaction ends without drift")
 hero.hp=0.
 hero.respawn_time=12.
 hero.respawn=12.
 fx.sample(hero,2.,.01)
 fx.camera(cam,hero,Vector3.ZERO,0.,.2)
 check(cam.position.y==2. and fx.fall==0.,"Fatal hit starts at previous eye height")
 hero.respawn=11.
 fx.sample(hero,3.,.01)
 fx.camera(cam,hero,Vector3.ZERO,0.,.2)
 check(cam.position.y<.4 and cam.position.y>.25 and fx.fall==1.,"Camera settles above ground")
 hero.hp=1000.
 hero.respawn=0.
 fx.sample(hero,3.1,.016)
 check(fx.down==0. and fx.fall==0. and fx.pulse==0.,"Revival clears the fall")
 cam.free()
