extends Node3D

# Camera-local fantasy props. Each slot is baked into one coloured surface.
const FPS=preload("res://shooter.gd")
const DARK="182433"
const INK="0f141b"
const BRASS="bb7640"
const EDGE="ffce78"
const ENAMEL="20516a"
const RUNE="78fff6"
const LEATHER="63382a"
const COLORS=[Color("65deff"),Color("76ffbd"),Color("ff9d51")]
var props=[]
var surf:SurfaceTool
var paint=ShaderMaterial.new()
var phase=0.
var stride=0.
var focus=0.
var last_lift=0.
var settle=0.
var draw=0.
var recharge=0.
var previous_slot=-1

func triangle(a,b,c,color):
 var normal=(b-a).cross(c-a).normalized()
 surf.set_normal(normal)
 surf.set_color(color)
 for p in [a,b,c]: surf.add_vertex(p)

# Cross-sections travel toward the front of the view. Flat sides and
# chamfered edges catch different bands of the reflected sky.
func shell(center,profile,dye,roundness=0):
 var last=[]
 var color=Color(dye)
 if dye==RUNE: color.a=.25
 for row in profile:
  var ring=[]
  var shape=[Vector2(.69,1),Vector2(1,.64),Vector2(1,-.68),Vector2(.67,-1),
   Vector2(-.67,-1),Vector2(-1,-.68),Vector2(-1,.64),Vector2(-.69,1)]
  for i in (roundness if roundness else 8):
   var p=Vector2.from_angle(-TAU*i/roundness) if roundness else shape[i]
   ring.append(center+Vector3(p.x*row[1],p.y*row[2]+row[3],row[0]))
  for i in ring.size():
   var j=(i+1)%ring.size()
   if last:
    triangle(last[i],last[j],ring[j],color)
    triangle(last[i],ring[j],ring[i],color)
   else: triangle(center+Vector3(0,row[3],row[0]),ring[j],ring[i],color)
  last=ring
 for i in range(1,last.size()-1): triangle(last[0],last[i],last[i+1],color)

func trim(x,y,z,w,h,length,c,n=0):
 shell(Vector3(x,y,z),[[0,w,h,0],[-length,w,h,0]],c,n)

func gun(long):
 var end=-1.09 if long else -.77
 var panel="643846" if long else ENAMEL
 shell(Vector3.ZERO,[[.43,.079,.105,-.056],[.27,.09,.102,-.03],[.18,.088,.115,0],[-.21,.081,.093,.012],[-.34,.064,.081,0]],DARK)
 shell(Vector3.ZERO,[[-.21,.074,.088,.009],[-.47,.065,.073,.007],[end+.17,.041,.041,.016]],panel)
 trim(0,.019,end+.24,.036,.036,.29,INK,14)
 trim(0,.019,end+.082,.044,.044,.102,BRASS,14)
 trim(0,.019,end+.011,.045,.045,.012,RUNE,14)
 for side in [-1,1]:
  shell(Vector3(side*.082,0,0),[[.245,.012,.038,-.025],[.16,.016,.071,0],[-.16,.014,.066,0],[-.31,.006,.031,.018]],panel)
  for y in [-.054,.057]: trim(.094*side,y,.144,.006,.007,.301,BRASS)
  for i in 5:
   trim(side*.096,.015,.107-i*.045,.005,.026,.016,EDGE if i==0 else INK)
  trim(.069*side,.051,-.24,.009,.006,.25,RUNE)
 for z in [.21,.166,-.181,-.264,-.466]:
  var r=.101 if z>-.2 else (.082 if z>-.4 else .068)
  trim(0,.005,z,r,r*1.12,.022,BRASS)
  trim(0,.005,z,r+.002,r*1.12+.002,.005,EDGE)
 trim(0,.111,.135,.042,.011,.395,INK)
 for i in 9: trim(0,.126,.121-i*.04,.044,.006,.017,DARK)
 shell(Vector3.ZERO,[[.014,.062,.033,-.093],[-.075,.063,.117,-.148],[-.181,.057,.132,-.17]],INK)
 if long:
  trim(0,.172,.206,.079,.079,.563,DARK,24)
  for z in [.25,.19,-.25,-.365]:
   trim(0,.172,z,.093,.093,.045,BRASS,24)
  trim(0,.172,.259,.084,.084,.013,INK,24)
  trim(0,.172,.261,.068,.068,.009,"265887",24)
  trim(-.018,.192,.264,.021,.013,.004,RUNE,16)
 else:
  for sign_x in [-1,1]:
   trim(sign_x*.044,.153,.175,.008,.041,.039,BRASS)
   trim(sign_x*.044,.184,.177,.006,.006,.007,RUNE)
  trim(0,.117,-.532,.008,.038,.026,DARK)
  trim(0,.151,-.53,.006,.008,.015,RUNE)
 # A gauntlet supports the floating crystal housing.
 shell(Vector3.ZERO,[[.19,.074,.08,-.372],[-.208,.076,.089,-.204],[-.42,.082,.072,-.104]],LEATHER,12)
 for i in 4:
  trim(-.061,-.075,-.284-i*.043,.042,.062,.04,DARK,10)
  trim(-.089,-.068,-.285-i*.043,.019,.049,.036,BRASS,8)

func orb(flash):
 var c=RUNE if flash else "ff7435"
 var n=5 if flash else 12
 shell(Vector3.ZERO,[[.145,.018,.022,0],[.081,.095,.127,0],[0,.118,.159,0],[-.085,.081,.119,0],[-.151,.025,.025,0]],c,n)
 for z in [.103,.025,-.044]:
  var r=.094 if z>.1 else .125
  trim(0,0,z,r,r*1.36,.024,BRASS,n)
 trim(0,-.18,.22,.086,.093,.318,LEATHER,12)
 for i in 4: trim(-.093,-.093+i*.045,.083,.037,.024,.139,DARK,10)

func _ready():
 paint.shader=preload("res://arc.gdshader")
 for index in 4:
  surf=SurfaceTool.new()
  surf.begin(Mesh.PRIMITIVE_TRIANGLES)
  if index<2: gun(index==1)
  else: orb(index==3)
  surf.index()
  var prop=MeshInstance3D.new()
  prop.mesh=surf.commit()
  prop.material_override=paint
  prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(prop)
  props.append(prop)
 surf=null

func style(a,clock,dt):
 for i in props.size(): props[i].visible=i==a.weapon
 var speed=a.move.length()*FPS.pace(a)
 var blend=1.-exp(-18.*dt)
 if previous_slot!=a.weapon:
  draw=a.drawing/FPS.DRAW_TIME
  previous_slot=a.weapon
  focus=0.
  recharge=0.
 draw=lerpf(draw,a.drawing/FPS.DRAW_TIME,1.-exp(-35.*dt))
 var change=smoothstep(.0,1.,draw)
 var refill=sin(PI*a.loading/FPS.RELOAD_TIME[a.weapon]) if a.loading>0. else 0.
 recharge=lerpf(recharge,refill,blend)
 focus=lerpf(focus,float(a.scope),blend)
 if a.lift<=0. and last_lift>0.: settle=.25
 else: settle=maxf(0.,settle-dt)
 last_lift=a.lift
 var landing=sin(PI*settle/.25)*settle*4.
 stride=lerpf(stride,speed*(1.-smoothstep(0.,.22,a.lift)),1.-exp(-12.*dt))
 phase+=dt*stride*10.
 var sway=stride*(1.-.77*focus)
 var impulse=1.-smoothstep(.0,.16,clock-a.shot_at)
 var offset=Vector3(.305,-.294,-.755) if a.weapon<2 else Vector3(.29,-.24,-.61)
 offset=offset.lerp(Vector3(.115,-.213,-.94),focus)
 offset+=Vector3(.014*sin(phase),.011*cos(phase*2.),0)*sway
 offset+=Vector3(-.09*recharge,-.38*change-.086*recharge-.037*a.lift-.055*landing,.072*impulse)
 position=offset
 rotation=Vector3(.078+.09*impulse-.46*change-.087*landing,lerpf(.204,.081,focus),
  -.056-.69*recharge+.27*change+.028*sin(phase)*sway)
 paint.set_shader_parameter("rune",COLORS[a.lineage])
 paint.set_shader_parameter("pulse",maxf(impulse,float(a.proc_until>clock)))
