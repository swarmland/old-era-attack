extends RefCounted

# Presentation only. The simulation owns the clock, equipment and aim.
const FPS=preload("res://sim/shooter.gd")
# Pitch, backward travel, time to settle. Orbs use the throw pose instead.
const CURVES=[
 Vector3(.087,.064,.23),Vector3(.132,.106,.43),Vector3.ZERO,Vector3.ZERO,
 Vector3(.172,.046,.27),Vector3(.058,.047,.18),Vector3.ZERO,
 Vector3(.071,.05,.19),Vector3(.115,.083,.34)]
var held=-1
var change=0.
var age=10.
var kick=0.
var pitch=0.
var travel=0.
var roll=0.
var flash=0.
var reload_phase=1.
var tilt=0.
var hand=0.
var seat=0.
var last_clock=-INF
var between=0.
var last_shot=-INF
var prior_wait=0.
var canceled_shot=-INF

func sample(a,clock,dt):
 # Fill the gaps between replicated ticks without advancing a paused pose indefinitely.
 if last_clock==clock and a.get("shot_at",last_shot)==last_shot: between=minf(.095,between+dt)
 else: between=0.
 if clock<last_clock or clock-last_clock>.5:
  held=-1
  canceled_shot=-INF
  prior_wait=a.get("wait",0.)
  last_shot=-INF
 last_clock=clock
 var slot=a.get("weapon",0)
 var drawing=a.get("drawing",0.)
 var progress=clampf(1.-(drawing-between)/FPS.DRAW_TIME,0.,1.)
 var outgoing=progress<.43 and held>=0
 if not outgoing: held=slot
 change=smoothstep(0.,.43,progress) if outgoing else 1.-smoothstep(.43,1.,progress)
 var duration=FPS.RELOAD_TIME[slot]
 reload_phase=clampf(1.-(a.get("loading",0.)-between)/duration,0.,1.) if duration>0. else 1.
 tilt=smoothstep(.0,.29,reload_phase)*(1.-smoothstep(.62,.97,reload_phase))
 hand=smoothstep(.1,.38,reload_phase)*(1.-smoothstep(.51,.74,reload_phase))
 seat=smoothstep(.66,.75,reload_phase)*(1.-smoothstep(.75,.84,reload_phase))
 # Legacy views and stand-alone pose studies may only have the attack timer.
 if a.has("shot_at"): last_shot=a.shot_at
 elif a.get("wait",0.)>prior_wait+.035:
  # Timer-only poses first observe the event at the end of the frame.
  # Start within the attack curve even if the pose clock advances every draw.
  between=0.
  last_shot=clock-clampf(dt,0.,.022)
 prior_wait=a.get("wait",0.)
 if drawing>0.: canceled_shot=last_shot
 age=clock-last_shot+between if last_shot!=canceled_shot else 10.
 var curve=CURVES[held]
 if curve.z==0. or age<0. or drawing>0. or age>=curve.z:
  kick=0.
  pitch=0.
  travel=0.
  roll=0.
  flash=0.
  return
 var t=age/curve.z
 var attack=smoothstep(0.,.022,age)
 var lift=attack*(1.-smoothstep(.12,.7,t))
 var return_arc=sin(PI*smoothstep(.46,1.,t))
 kick=lift-.15*return_arc
 pitch=curve.x*kick
 travel=curve.y*(attack*(1.-smoothstep(.08,.58,t))-.12*return_arc)
 roll=kick*(.026+.024*sin(last_shot*71.))
 flash=1.-smoothstep(.014,.094,age)
