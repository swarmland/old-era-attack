extends Node3D

# Blender pigment keys map to material classes in the shared wyrm shader.
const CORNER="772938"
const SURFACES={
 "bd764c":0., "572036":.1, "802237":.1, "bd3930":.1, "eed2a2":.2,
 "ff5121":.3, "c43420":.3, "7b3231":.3, CORNER:.3,
 "180e15":.4, "200f1b":.4, "35111b":.4, "632331":.5,
 "ffaf19":.6, "572225":.7, "ac7648":.8, "f1d5a1":.9
}

# Pivots are in the Blender model's local coordinates. All five surfaces
# share one material per animal, including its hit response.
var skin:ShaderMaterial
var contact:ShaderMaterial
var body:MeshInstance3D
var skull:Node3D
var jaw:Node3D
var wings=[]
var small=false
var last_sample=-1.
var spread=0.
var extension=0.
var tracking=0.
var attention=0.
var settled=0.
var close_impact=-10.
const NECK=Vector3(0,4.19,1.89)
const HINGE=Vector3(0,3.992,2.389)

func joint(world,parent,pivot,mesh):
 var hinge=Node3D.new()
 parent.add_child(hinge)
 hinge.position=pivot
 var part=world.mesh_node(mesh,-pivot,hinge)
 part.material_override=skin
 part.extra_cull_margin=3.4
 return hinge

func ground_contact(shadow):
 contact=ShaderMaterial.new()
 contact.shader=preload("res://render/shaders/veyra_contact.gdshader")
 shadow.material_override=contact
 shadow.scale=Vector3(4.6,1.,6.1)

func assemble(world,hatchling):
 small=hatchling
 skin=world.scales.duplicate()
 skin.set_shader_parameter("jaw_pivot",HINGE)
 skin.set_shader_parameter("flying",small)
 body=world.mesh_node(world.kit.dragon0,Vector3.ZERO,self)
 body.material_override=skin
 body.extra_cull_margin=.8
 skull=joint(world,body,NECK,world.kit.dragon08)
 skull.scale=Vector3(.87,.87,.87)
 jaw=joint(world,skull,HINGE,world.kit.dragon09)
 jaw.position-=NECK
 for side in [-1,1]:
  wings.append(joint(world,body,Vector3(side,2.48,0),world.kit["dragon0"+str(side*7)]))
 if small: body.scale*=.21

# Fast close, slower release. Keep a second, shorter blink out of phase.
static func eyelids(t:float) -> float:
 var phase=fposmod(t,5.7)
 var closing=phase if phase<3. else (phase-3.73)*1.28
 return smoothstep(0.,.079,closing)*(1.-smoothstep(.109,.265,closing))

# The first circle of a rolling breath is underneath the muzzle. The
# host and team views both carry its position and scheduled impact time.
func aim_down(sim,b):
 if small or not sim.raid.fight: return 0.
 for warn in sim.strikes:
  if warn.get("source",b.id)!=b.id or warn.get("side",2)!=2: continue
  if not is_equal_approx(warn.r,sim.Dragon.BREATH_RADIUS) or warn.p.distance_squared_to(b.p)>10.: continue
  close_impact=warn.ends
  break
 var phase=sim.clock-close_impact
 return smoothstep(-.49,-.04,phase)*(1.-smoothstep(.05,.51,phase))

func pose(sim,b,dt=0.,between=0.):
 var t=sim.clock+between
 var beat=t*(8. if small else 1.61)+b.id+.19*sin(t*.81)
 var surge=0.
 if small:
  # Climb and bank independently of the wing stroke. The visual body
  # stays centred on the height used by the simulation.
  var climb=cos(t*2.3+b.phase)
  var bank=clampf(angle_difference(rotation.y,b.face),-.67,.67)
  var target=-.43*bank+.093*sin(t*1.4+b.phase)
  body.position.y=sim.Dragon.height(b,t)-.48
  body.rotation.x=-.026-.149*climb+.042*cos(beat)
  body.rotation.z=lerpf(body.rotation.z,target,1.-exp(-7.2*dt) if dt>0. and t>=last_sample and t-last_sample<.24 else 1.)
  # The hatchling attack timer restarts at 1.6, well above spawn wait.
  surge=smoothstep(1.23,1.52,b.wait-between)
 elif sim.raid.fight:
  surge=smoothstep(.015,.38,b.wait)*(1.-smoothstep(1.14,2.,b.wait))
 # A basic attack resets wait in one tick. Let the throat open ahead
 # of the slower shoulder sweep. Snap on first sight or a replay seek.
 var step=dt>0. and t>=last_sample and t-last_sample<.24
 if not step: close_impact=-10.
 var dip=aim_down(sim,b)
 last_sample=t
 var response=1.-exp(-14.*dt) if step else 1.
 extension=lerpf(extension,surge,response)
 attention=lerpf(attention,float(sim.raid.fight),response)
 surge=extension
 skin.set_shader_parameter("breath",surge)
 skin.set_shader_parameter("fury",float(not small and sim.raid.angry))
 skin.set_shader_parameter("impact",clampf(b.hit/.13,0.,1.))
 # The long attack timer begins with a weight shift and inhalation.
 # The shorter bite starts at full extension. Both use simulation time.
 var draw_back=0. if small or not sim.raid.fight else smoothstep(1.24,1.65,b.wait)*(1.-smoothstep(1.72,2.,b.wait))
 # The gaze leads the chest through a turn. Use the displayed heading
 # for the lag, so network snapshots do not require another pose channel.
 var lead=clampf(angle_difference(rotation.y,b.face),-.66,.66)
 tracking=lerpf(tracking,lead,response)
 lead=tracking
 skin.set_shader_parameter("pivot",lead/.66)
 skin.set_shader_parameter("gait",t*9.8)
 if contact:
  contact.set_shader_parameter("gait",t*9.8)
  contact.set_shader_parameter("pivot",lead/.66)
 var inhale=sin(t*1.73+.31*sin(t*.93))*.75+draw_back
 var alert=0. if small else attention
 # The head rises ahead of the slower unfurling of the wings.
 settled=lerpf(settled,0. if small or sim.raid.fight else 1.,1.-exp(-4.8*dt) if step else 1.)
 skin.set_shader_parameter("settled",settled)
 var flex=0. if small else clampf(.805-.27*alert-.42*surge+.075*sin(beat*.57),0.,1.)
 spread=lerpf(spread,flex,1.-exp(-5.8*dt) if step else 1.)
 flex=spread
 skin.set_shader_parameter("inhale",inhale)
 skin.set_shader_parameter("fold",flex)
 skin.set_shader_parameter("blink",eyelids(t-sim.Dragon.WAKE-.84+b.id*.11*float(small)))
 skin.set_shader_parameter("beat",beat)
 skin.set_shader_parameter("tail_phase",t*1.47)
 var shift=Vector3(.074*sin(beat*.58)+lead*.17,.077*inhale+.102*draw_back-.171*surge,.23*surge-.142*draw_back)
 skin.set_shader_parameter("weight_shift",shift)
 var scan=(sin(t*.93)+.32*sin(t*2.04))*(1.-.83*alert)
 skull.position=NECK+Vector3(.6*scan+.83*lead,.14*inhale-.02-.49*surge+.46*draw_back,.57+.091*inhale+.39*surge-.31*draw_back)
 skull.position+=Vector3(-.11,-.586,.648)*settled
 skull.position+=Vector3(0,.36,-1.21)*dip
 skin.set_shader_parameter("neck_shift",skull.position-NECK)
 skull.rotation=Vector3(.145+.054*sin(t*1.68)+.081*surge-.19*draw_back,.29*scan+.67*lead,.073*sin(t*1.3)-.053*scan-.16*lead)
 skull.rotation.x+=.772*dip+.122*settled
 jaw.rotation.x=-.011+.013*inhale+.43*surge+.053*draw_back
 skin.set_shader_parameter("gape",jaw.rotation.x)
 for i in 2:
  var flap=sin(beat+.14*i)
  if small: flap=sin(beat+.14*i+.22*cos(beat))
  var side=2*i-1
  var sweep=(flap+.18*(1.-flap*flap))*(.69 if small else .055)
  if small: sweep+=side*.24*body.rotation.z
  wings[i].position=Vector3(side,2.48,0)+shift*.86
  wings[i].rotation=Vector3(.043*cos(beat),side*(.105*flex-.055*flap),side*(sweep+.089*surge-.045*draw_back))
 var palate=skull.global_transform*(Vector3(0,3.89,4.21)-NECK)
 var chin=jaw.global_transform*(Vector3(0,3.834,4.21)-HINGE)
 return palate.lerp(chin,.46)
