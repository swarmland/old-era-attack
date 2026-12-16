extends RefCounted

# Only local, replicated health is needed. Never infer a hidden attacker's location.
const FALL=.88
var health=-1.
var last_clock=-INF
var between=0.
var struck=-INF
var strength=0.
var side=1.
var pulse=0.
var flinch=0.
var down=0.
var fall=0.
var eye=0.
var start_pitch=0.
var start_yaw=0.
var show_hands=false
var held_pose=Transform3D.IDENTITY

func sample(a,clock,dt,paused=false):
 if clock<last_clock or clock-last_clock>1. or (health<=0. and a.hp>0.):
  health=a.hp
  struck=-INF
  strength=0.
  side=1.
 if last_clock!=clock: between=clampf(last_clock+between-clock,0.,.085) if clock>last_clock else 0.
 elif not paused: between=minf(.085,between+dt)
 last_clock=clock
 if a.hp<health:
  side=-side
  strength=clampf(.28+(health-a.hp)*5./maxf(a.cap,1.),.28,1.)
  struck=clock
 health=a.hp
 var age=clock+between-struck
 var peak=smoothstep(0.,.048,age)
 pulse=strength*(.46+.54*peak)*(1.-smoothstep(.055,.43,age))
 flinch=strength*(peak*(1.-smoothstep(.05,.21,age))-.19*smoothstep(.13,.21,age)*(1.-smoothstep(.21,.39,age)))
 down=0. if health>0. else maxf(0.,a.get("respawn_time",0.)-a.get("respawn",0.)+between)
 fall=smoothstep(.08,FALL,down)

func camera(cam,a,base,pitch,yaw):
 if a.hp>0.:
  eye=cam.position.y-base.y
  start_pitch=pitch
  start_yaw=yaw
  show_hands=not (a.scope and a.weapon==1)
  return
 # The eye follows the fall, with a single damped contact at the floor.
 var drop=smoothstep(.04,.78,down*down)
 var rebound=sin(PI*clampf((down-FALL)/.19,0.,1.))
 cam.position=base+Vector3.UP*(lerpf(maxf(eye,.31),.31,drop)+.038*rebound)
 # Ease the horizon back while reading the respawn panel.
 var roll=.83*fall-.045*rebound-.69*smoothstep(1.02,1.95,down)
 cam.rotation=Vector3(lerpf(start_pitch,.055,fall)-.16*sin(PI*fall),start_yaw,side*roll)

func hands(node):
 var release=smoothstep(.015,.46,down)
 node.position+=Vector3(.025*side*flinch,-.035*flinch-.47*release,.018*flinch)
 node.rotation+=Vector3(-.13*flinch-.68*release,.055*flinch*side,side*(.135*flinch+.74*release))

func edges(h):
 if pulse<.001: return
 var w=h.size.x
 var height=h.size.y
 var depth=height*(.09+.16*pulse)
 var red=Color(.95,.14,.065,.62*pulse)
 var clear=Color(red,0.)
 h.gradient(Rect2(0,0,w,depth),red,clear)
 h.gradient(Rect2(0,height-depth,w,depth),clear,red)
 h.gradient(Rect2(0,0,depth,height),red,clear,true)
 h.gradient(Rect2(w-depth,0,depth,height),clear,red,true)
