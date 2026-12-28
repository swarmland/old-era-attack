extends Node3D

# Camera-local fantasy props. Each slot is baked into one coloured surface.
const FPS=preload("res://shooter.gd")
const SHADE="res://art/armory/arc.shade"
const DARK="293340"
const INK="161b22"
const BRASS="b67435"
const EDGE="ffce78"
const ENAMEL="164465"
const SPARK="fff1ca"
const TIPS=[-.77,-1.09,0.,0.,-.39,-.9,0.,-.65,-.98]
const RUNE="78fff6"
const LEATHER="49291f"
const WINE="672436"
const LENS="204878"
const EMBER="ff7435"
const PRISM="96ebff"
# Surface codes in UV.x let the glass, leather and metal share one draw.
const FINISH={"44534c":3,"70428f":3,"387591":3,"85b5be":10,BRASS:1,EDGE:2,ENAMEL:3,WINE:3,RUNE:4,LEATHER:5,LENS:6,EMBER:7,PRISM:8}
const COLORS=[Color("65deff"),Color("76ffbd"),Color("ff9d51")]
var props=[]
var surf:SurfaceTool
var paint=ShaderMaterial.new()
var phase=0.
var stride=0.
var focus=0.
var last_lift=0.
var settle=0.
var recharge=0.
var previous_slot=-1
var halo=MeshInstance3D.new()
var glow=ShaderMaterial.new()
var inertia=Vector2.ZERO
var last_look=Vector3.ZERO
var detailed=true

func triangle(a,b,c,color):
 var normal=(b-a).cross(c-a).normalized()
 surf.set_normal(normal)
 surf.set_color(color)
 for p in [a,c,b]: surf.add_vertex(p)

# Cross-sections travel toward the front of the view. Flat sides and
# chamfered edges catch different bands of the reflected sky.
func smooth_band(a,b,c,d,last_left,next_right,color):
 var left=(b-last_left).cross(d-a).normalized()
 var right=(next_right-a).cross(c-b).normalized()
 # Match the radial normal at adjacent faces while keeping the end caps flat.
 surf.set_color(color)
 for v in [a,c,b,a,d,c]:
  surf.set_normal(left if v==a or v==d else right)
  surf.add_vertex(v)

# Cut back both end faces to leave a narrow bevel for grazing highlights.
func eased(row,amount,inset):
 return [row[0]+amount,row[1]-inset,row[2]-inset,row[3]]

func shell(center,profile,dye,roundness=0):
 var start=profile[0]
 var end=profile[-1]
 var cut=minf(.0038,minf(start[1],start[2])*.09)
 cut=minf(cut,minf(end[1],end[2])*.09)
 cut=minf(cut,minf(start[0]-profile[1][0],profile[-2][0]-end[0])*.24)
 if cut>.00091 and dye not in [LENS,RUNE,LEATHER,EMBER,PRISM]:
  profile=[eased(start,0.,cut),eased(start,-cut,0.)]+profile.slice(1,-1)+[eased(end,cut,0.),eased(end,0.,cut)]
 var last=[]
 var color=Color(dye)
 surf.set_uv(Vector2(FINISH.get(dye,0),0))
 for row in profile:
  var ring=[]
  var shape=[Vector2(.69,1),Vector2(1,.64),Vector2(1,-.68),Vector2(.67,-1),
   Vector2(-.67,-1),Vector2(-1,-.68),Vector2(-1,.64),Vector2(-.69,1)]
  for i in (roundness if roundness else 8):
   var p=Vector2.from_angle(-TAU*i/roundness) if roundness else shape[i]
   ring.append(center+Vector3(p.x*row[1],p.y*row[2]+row[3],row[0]))
  for i in ring.size():
   var j=(i+1)%ring.size()
   if last and roundness>=10:
    smooth_band(last[i],last[j],ring[j],ring[i],last[i-1],last[(j+1)%last.size()],color)
   elif last:
    triangle(last[i],last[j],ring[j],color)
    triangle(last[i],ring[j],ring[i],color)
   else: triangle(center+Vector3(0,row[3],row[0]),ring[j],ring[i],color)
  last=ring
 for i in range(1,last.size()-1): triangle(last[0],last[i],last[i+1],color)

func trim(x,y,z,w,h,length,c,n=0):
 shell(Vector3(x,y,z),[[0,w,h,0],[-length,w,h,0]],c,n)

func gun(long,held=false,index=-1):
 var end=TIPS[int(long) if index<0 else index]
 var panel={5:"44534c",7:"70428f",8:"387591"}.get(index,WINE if long else ENAMEL)
 if index==5:
  trim(0,-.16,.1,.16,.14,.25,INK,24)
  for z in [.105,-.116]: trim(0,-.16,z,.17,.148,.027,BRASS,32)
  for i in 16:
   var rib=Vector2.from_angle(TAU*i/16)
   trim(.163*rib.x,-.16+.142*rib.y,.079,.006,.005,.194,DARK,8)
  for step in [[.108,.125,INK],[.112,.116,panel],[.116,.064,BRASS],[.12,.057,DARK],[.124,.029,RUNE]]:
   trim(0,-.16,step[0],step[1],step[1]*.9,.006,step[2],32)
  for i in 6: trim(0,.02,-.53-i*.045,.074,.074,.021,DARK,14)
 if index==7:
  for side in [-1,1]:
   for i in 3:
    var z=-.13+i*.082
    shell(Vector3(side*.093,.064,z),[[.035,.012,.009,0],[.0,.017,.048,.007],[-.05,.006,.011,.063]],BRASS)
    trim(side*.093,.084,z+.017,.018,.012,.041,RUNE,12)
 if index==8:
  for side in [-1,1]: trim(side*.067,.04,-.35,.021,.022,.48,"69cfff",8)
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
 # Inset enamel spine and scalloped gilt frame.
 shell(Vector3.ZERO,[[.41,.069,.013,.052],[.21,.072,.013,.112],[.13,.055,.012,.112]],panel)
 for side in [-1,1]:
  shell(Vector3(side*.052,0,0),[[.41,.005,.004,.064],[.21,.005,.004,.124],[.14,.004,.003,.124]],BRASS)
  trim(side*.081,.079,.135,.004,.004,.325,EDGE,8)
  for i in 5:
   trim(side*.103,.009,.106-i*.045,.003,.016,.009,RUNE)
 # Raised diamond seal, following the slope of the back plate.
 for ring in [[.0,.045,INK],[.002,.04,BRASS],[.004,.032,DARK],[.006,.023,EDGE],[.008,.018,RUNE]]:
  var r=ring[1]
  var y=.109+ring[0]
  shell(Vector3(0,0,.27),[[r*1.32,.001,.003,y-r*.396],[0,r,.005,y],[-r*1.32,.001,.003,y+r*.396]],ring[2])
 trim(0,.111,.135,.042,.011,.395,INK)
 for i in 9:
  trim(0,.126,.121-i*.04,.044,.006,.017,DARK)
  trim(0,.133,.12-i*.04,.009,.001,.013,BRASS if i%3 else RUNE)
 shell(Vector3.ZERO,[[.014,.062,.033,-.093],[-.075,.063,.117,-.148],[-.181,.057,.132,-.17]],INK)
 if long:
  if index==8:
   for i in 8:
    var spike=Vector2.from_angle(TAU*i/8)*.094
    trim(spike.x,.181+spike.y,.218,.012,.012,.078,PRISM,6)
  var barrel=Vector3(0,.181,0)
  shell(barrel,[[.25,.089,.089,0],[.20,.095,.095,0],[.116,.074,.074,0],[.07,.059,.059,0],
   [-.172,.059,.059,0],[-.25,.086,.086,0],[-.363,.086,.086,0]],DARK,40)
  for z in [.245,.175,-.242,-.345]:
   trim(0,.181,z,.097,.097,.017,BRASS,40)
   trim(0,.181,z,.098,.098,.003,EDGE,40)
  for i in 32:
   var p=Vector2.from_angle(i*TAU/32)*.094
   trim(p.x,.181+p.y,.223,.004,.004,.025,INK,6)
  for z in [.105,.066,-.114,-.153]: trim(0,.181,z,.07,.07,.015,BRASS,28)
  trim(0,.181,.25,.09,.09,.009,INK,40)
  trim(0,.181,.254,.078,.078,.007,BRASS,40)
  trim(0,.181,.256,.075,.075,.006,INK,40)
  trim(0,.181,.258,.069,.069,.005,LENS,48)
 else:
  for side in [-1,1]:
   shell(Vector3(side*.045,0,0),[[.189,.009,.029,.145],[.178,.013,.034,.148],[.152,.011,.031,.147],[.13,.007,.013,.135]],DARK)
   trim(side*.045,.149,.19,.006,.021,.003,BRASS)
   trim(side*.045,.167,.193,.004,.005,.004,RUNE,8)
  trim(0,.117,-.532,.008,.038,.026,DARK)
  trim(0,.151,-.53,.006,.008,.015,RUNE)
 # The inlaid ribbons follow the curved shoulder of the painted housing.
 for side in [-1,1]:
  for i in 6:
   var z=.12-.049*i
   trim(side*.077,.085,z,.007,.007,.008,BRASS,10)
  shell(Vector3(side*.079,0,0),[[.398,.004,.016,-.055],[.288,.009,.037,-.032],[.222,.01,.042,-.011]],LEATHER)
  shell(Vector3(side*.081,0,0),[[.398,.004,.004,-.038],[.288,.009,.004,.005],[.222,.01,.004,.031]],BRASS)
 if held: return
 gauntlet()
 # Small shards of light bloom and collapse in the same surface as the prop.
 for i in 9:
  var dir=Vector2.from_angle(i*TAU/9)
  var tip=.052+.039*sin(i*14.3)
  var point=Vector3(0,.019,end-.05)
  surf.set_uv(Vector2(9,end-.05))
  var v=Vector3(dir.x,dir.y,0)
  var tangent=Vector3(-dir.y,dir.x,0)
  var peak=point+v*tip+Vector3.FORWARD*(.085+.018*i)
  triangle(point-tangent*.011,peak,point+tangent*.011,Color(SPARK))


func gauntlet():
 # Taper from the cuff toward four separately curled fingers.
 shell(Vector3(-.045,0,0),[[-.119,.068,.072,-.22],[-.29,.078,.072,-.141],[-.46,.081,.062,-.092]],LEATHER,18)
 # All cuff edges share a centerline and tessellation to prevent intersections.
 for i in 4:
  var z=.119-i*.077
  var y=-.198-(z+.143)*.70
  var r=.109-.007*i
  var origin=Vector3(-.06,y,z)
  shell(origin,[[0,r,r,0],[-.006,r+.002,r+.002,.004],[-.011,r+.002,r+.002,.007]],BRASS,20)
  shell(origin,[[-.011,r+.002,r+.002,.007],[-.016,r,r,.011],[-.068,r-.006,r-.006,.048]],DARK,20)
  # Embossed seams on the bracer plates.
  for j in range(3,11):
   var edge=Vector2.from_angle(TAU*(j+.5)/20)
   var emboss=origin+Vector3(edge.x*(r-.001),edge.y*(r-.001)+.013,-.017)
   shell(emboss,[[0,.002,.002,0],[-.04,.001,.001,.028]],EDGE,6)
  shell(origin,[[-.068,r-.006,r-.006,.048],[-.077,r-.007,r-.007,.054]],LEATHER,20)
 shell(Vector3(-.084,0,0),[[-.16,.041,.048,-.194],[-.226,.061,.064,-.12],[-.32,.058,.067,-.079],[-.44,.019,.043,-.08]],LEATHER,16)
 for i in 4:
  var y=-.064+.012*i
  var z=-.255-i*.045
  trim(-.094,y,z,.042,.064,.044,LEATHER,14)
  trim(-.119,y,z-.003,.024,.043,.038,DARK,10)
  trim(-.124,y+.005,z-.009,.021,.031,.02,BRASS,10)
 shell(Vector3(-.092,0,0),[[-.207,.027,.031,-.094],[-.262,.039,.045,-.023],[-.356,.029,.032,.024],[-.393,.018,.023,.033],[-.402,.003,.008,.036]],LEATHER,16)
 trim(-.093,.025,-.351,.032,.034,.012,BRASS,16)
 # Raised leather piping and articulated plates across the glove.
 for i in 3:
  var origin=Vector3(-.129+i*.007,-.027+.012*i,-.254-.036*i)
  shell(origin,[[0,.009,.014,0],[-.012,.01,.02,.01],[-.03,.005,.012,.018]],DARK,12)
  trim(origin.x-.008,origin.y+.016,origin.z-.005,.003,.004,.018,BRASS,8)

func sidearm():
 shell(Vector3.ZERO,[[.16,.055,.07,0],[.12,.062,.08,0],[-.32,.056,.072,0],[-.38,.042,.05,0]],INK)
 shell(Vector3.ZERO,[[.134,.042,.013,.074],[.076,.051,.018,.076],[-.282,.044,.012,.069],[-.36,.03,.006,.057]],WINE)
 for side in [-1,1]:
  trim(side*.036,.089,.119,.003,.003,.412,BRASS,8)
  trim(side*.058,.005,-.008,.007,.041,.286,WINE)
  for y in [-.033,.043]: trim(side*.065,y,-.009,.002,.002,.271,BRASS,8)
  for i in 6: trim(side*.062,.0,.15-i*.021,.004,.037,.007,DARK)
 for mark in [[.163,.049,DARK],[.167,.042,BRASS],[.17,.038,INK],[.173,.027,WINE],[.176,.014,EDGE],[.179,.009,RUNE]]:
  trim(0,.008,mark[0],mark[1],mark[1],.007,mark[2],12)
 for i in 5: trim(0,.092,.114-i*.03,.016,.003,.009,BRASS)
 trim(0,.014,-.34,.051,.051,.06,BRASS,16)
 trim(0,.076,-.29,.008,.014,.024,RUNE)
 trim(0,-.13,.15,.05,.13,.12,LEATHER)
 shell(Vector3.ZERO,[[.45,.079,.07,-.29],[.16,.09,.08,-.16],[.04,.09,.08,-.13]],LEATHER,14)
 for i in 4: trim(0,-.09-.038*i,.084,.076,.021,.109,DARK,12)
 shell(Vector3(-.054,0,0),[[.225,.024,.023,-.14],[.162,.039,.041,-.074],[.067,.032,.035,-.048],[.014,.009,.016,-.046]],LEATHER,20)
 for i in 3:
  trim(-.077,-.071,.164-i*.024,.021,.029,.019,DARK,12)
 trim(0,-.195,.27,.098,.087,.05,BRASS,24)
 trim(0,-.206,.292,.095,.085,.022,DARK,24)

func orb(flash,smoke=false):
 var c="85b5be" if smoke else (PRISM if flash else EMBER)
 var n=6 if flash else 24
 shell(Vector3.ZERO,[[.138,.019,.022,0],[.112,.074,.094,0],[.056,.111,.137,0],[0,.12,.15,0],
  [-.056,.111,.137,0],[-.112,.074,.094,0],[-.138,.019,.022,0]],c,n)
 for z in [.089,-.069]:
  trim(0,0,z,.108,.134,.02,DARK,n)
  for rim in [z+.001,z-.016]: trim(0,0,rim,.111,.137,.005,BRASS,n)
 for i in 6:
  var d=Vector2.from_angle(TAU*i/6)
  var x=.119*d.x
  var y=.149*d.y
  shell(Vector3(x,y,0),[[.091,.008,.011,-y*.17],[.036,.009,.01,0],[0,.017,.019,0],[-.036,.009,.01,0],[-.091,.008,.011,-y*.17]],BRASS,8)
  trim(x,y,.008,.011,.012,.016,RUNE,6)
 for j in 12:
  var d=Vector2.from_angle(TAU*(j+.5)/12)
  var mount=Vector3(.07*d.x,.086*d.y,.089)
  shell(mount,[[.043,.003,.004,-.036*d.y],[.016,.009,.01,-.017*d.y],[-.014,.002,.004,0]],BRASS,8)
 for ring in [[.14,.044,INK],[.147,.038,BRASS],[.152,.03,DARK],[.156,.017,c]]:
  trim(0,0,ring[0],ring[1],ring[1]*1.13,.012,ring[2],n)
 shell(Vector3.ZERO,[[.29,.066,.055,-.28],[.13,.089,.076,-.197],[0,.105,.075,-.149],[-.116,.059,.043,-.142]],LEATHER,16)
 for i in 4:
  var y=-.12+i*.043
  var x=-.104+.006*absf(i-2.)
  shell(Vector3(x,y,0),[[.126,.006,.007,-.017],[.1,.029,.021,-.009],[.04,.037,.024,0],[-.031,.029,.021,0],[-.078,.009,.014,0]],LEATHER,14)
  trim(x-.018,y,.065,.023,.021,.054,DARK,10)
  trim(x-.02,y,.053,.024,.019,.008,BRASS,10)
  for k in 3:
   trim(x-.025,y+.001,.105-k*.012,.006,.015,.005,LEATHER,10)
 shell(Vector3(.078,0,0),[[.183,.026,.029,-.133],[.148,.037,.038,-.088],[.106,.039,.04,-.045],[.074,.021,.028,-.021]],LEATHER,18)
 trim(.089,-.056,.126,.032,.033,.024,DARK,16)
 trim(.089,-.056,.117,.034,.035,.005,BRASS,16)

func geometry(index):
 surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 if index==4: sidearm()
 elif index in FPS.Gear.BOMBS: orb(index==3,index==6)
 else: gun(index in [1,8],false,index)
 surf.index()
 return surf.commit_to_arrays()

func _ready():
 paint.shader=preload("res://arc.gdshader")
 var bake=FileAccess.open(SHADE,FileAccess.READ)
 if not bake: push_warning("Missing first-person shading. Run bake_arc.gd.")
 for index in FPS.NAMES.size():
  var prop=MeshInstance3D.new()
  prop.mesh=ArrayMesh.new()
  var data=geometry(index)
  var pigment=data[Mesh.ARRAY_COLOR]
  if bake:
   var count=bake.get_32()
   if count==pigment.size() and bake.get_length()-bake.get_position()>=count:
    var shade=bake.get_buffer(count)
    for i in count: pigment[i].a=shade[i]/255.
    data[Mesh.ARRAY_COLOR]=pigment
   else:
    push_warning("Stale first-person shading. Run bake_arc.gd.")
    bake=null
  prop.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
  prop.material_override=paint
  prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(prop)
  props.append(prop)
 surf=null
 var quad=QuadMesh.new()
 quad.size=Vector2(.42,.42)
 glow.shader=preload("res://arc_flare.gdshader")
 quad.material=glow
 halo.mesh=quad
 halo.visible=false
 halo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(halo)

func set_detail(level):
 detailed=level>=2
 paint.set_shader_parameter("detailed",detailed)

func look_offset(dt):
 var look=get_parent().basis.z
 if last_look!=Vector3.ZERO and look.dot(last_look)>.8:
  var relative=get_parent().basis.transposed()*last_look
  inertia=(inertia+Vector2(relative.x,relative.y)*.13).limit_length(.034)
 else: inertia=Vector2.ZERO
 last_look=look
 inertia*=exp(-11.*dt)
 return Vector3(-inertia.x,-inertia.y,0.)*(1.-.78*focus)

func style(a,clock,dt):
 var progress=1.-a.drawing/FPS.DRAW_TIME
 var outgoing=progress<.43 and previous_slot>=0
 var held=previous_slot if outgoing else a.weapon
 for i in props.size(): props[i].visible=i==held
 var speed=a.move.length()*FPS.pace(a)
 var blend=1.-exp(-18.*dt)
 if not outgoing and previous_slot!=a.weapon:
  previous_slot=a.weapon
  focus=0.
  recharge=0.
 var change=smoothstep(0.,.43,progress) if outgoing else 1.-smoothstep(.43,1.,progress)
 var release=1.-smoothstep(0.,.16,clock-a.get("throw_at",-1.))
 var gun_equipped=not held in FPS.Gear.BOMBS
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
 var age=clock-a.shot_at
 var impulse=1.-smoothstep(.0,.16,age) if gun_equipped and age>=0. and a.drawing<=0. else 0.
 var offset=Vector3(.322,-.277,-.798) if gun_equipped else Vector3(.29,-.24,-.61)
 if held==4: offset=Vector3(.21,-.2,-.58)
 if not gun_equipped: offset+=Vector3(-.12,.18,-.25)*release
 offset=offset.lerp(Vector3(.035,-.221,-.957),focus)
 offset+=Vector3(.014*sin(phase),.011*cos(phase*2.),0)*sway
 offset+=Vector3(-.09*recharge,-.38*change-.086*recharge-.037*a.lift-.055*landing,.072*impulse)
 var breath=sin(clock*1.85)*(.0035-.003*focus)*(1.-minf(stride,1.))
 position=offset+Vector3(0.,breath,0.)+look_offset(dt)
 rotation=Vector3(.078+.09*impulse-.46*change-.087*landing,lerpf(.19,.024,focus),
  -.056-.69*recharge+.27*change+.028*sin(phase)*sway)
 var intensity=impulse*impulse
 halo.visible=detailed and intensity>.02
 if halo.visible:
  halo.position=Vector3(0,.019,TIPS[held]-.074)
  glow.set_shader_parameter("strength",intensity)
  glow.set_shader_parameter("tint",COLORS[a.lineage])
 paint.set_shader_parameter("flare",intensity)
 paint.set_shader_parameter("charge",float(a.charge)/FPS.threshold(a))
 paint.set_shader_parameter("lineage",a.lineage)
 paint.set_shader_parameter("rune",COLORS[a.lineage])
 paint.set_shader_parameter("pulse",maxf(impulse,float(a.proc_until>clock)))
