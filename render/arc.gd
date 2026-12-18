extends Node3D

# Camera-local fantasy props. The glove and burst share a painted surface.
const FPS=preload("res://sim/shooter.gd")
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
const WALNUT="673a24"
const STEEL="53525a"
const SILVER="bba78c"
const JADE="225a56"
const LENS="204878"
const EMBER="ff7435"
const PRISM="96ebff"
# Surface codes in UV.x let the glass, leather and metal share one draw.
const FINISH={WALNUT:11,STEEL:12,SILVER:13,JADE:14,"44534c":3,"70428f":3,"387591":3,"85b5be":10,BRASS:1,EDGE:2,ENAMEL:3,WINE:3,RUNE:4,LEATHER:5,LENS:6,EMBER:7,PRISM:8}
const COLORS=[Color("65deff"),Color("76ffbd"),Color("ff9d51")]
var props=[]
var carried=[]
var relics=preload("res://render/relics.gd").new()
var camera_finishes={}
var vertex_count=0
var grip_start=0
var grip_end=0
var surf:SurfaceTool
var paint=ShaderMaterial.new()
var phase=0.
var stride=0.
var lateral=0.
var focus=0.
var running=0.
var low_stance=0.
var recharge=0.
var motion=preload("res://render/shooter_motion.gd").new()
var halo=MeshInstance3D.new()
var glow=ShaderMaterial.new()
var inertia=Vector2.ZERO
var last_look=Vector3.ZERO
var detailed=true

func triangle(a,b,c,color):
 vertex_count+=3
 var normal=(b-a).cross(c-a).normalized()
 surf.set_normal(normal)
 surf.set_color(color)
 for p in [a,c,b]: surf.add_vertex(p)

# Cross-sections travel toward the front of the view. Flat sides and
# chamfered edges catch different bands of the reflected sky.
func smooth_band(a,b,c,d,last_left,next_right,color):
 vertex_count+=6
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

func gun(index):
 var long=index in [1,8]
 var end=TIPS[index]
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
 grip_start=vertex_count
 gauntlet()
 grip_end=vertex_count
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
 # One continuous oiled stock under the forged spine. The rear sweeps
 # down into the palm, clear of the top edge of the glove.
 shell(Vector3.ZERO,[[.226,.009,.012,-.129],[.219,.025,.041,-.116],[.202,.034,.059,-.091],[.185,.044,.067,-.065],
  [.151,.047,.072,-.034],[.098,.052,.054,-.012],[.054,.054,.051,-.006],
  [-.038,.053,.045,-.004],[-.14,.046,.035,-.001],[-.226,.031,.02,.006],
  [-.277,.018,.01,.013]],WALNUT,24)
 var spine=Vector3(0,.042,0)
 shell(spine,[[.181,.024,.019,-.042],[.157,.035,.025,-.016],
  [.104,.041,.033,0],[.048,.041,.034,0],[-.078,.038,.032,0],
  [-.234,.031,.029,0],[-.354,.025,.025,0],[-.388,.027,.027,0]],STEEL)
 # Rounded heel is visible on the carried prop and its shop portrait.
 shell(Vector3.ZERO,[[.246,.013,.021,-.185],[.239,.033,.043,-.18],
  [.213,.041,.057,-.157],[.185,.04,.074,-.132],[.145,.039,.081,-.116],
  [.113,.036,.077,-.111],[.081,.024,.046,-.082],[.068,.008,.015,-.061]],WALNUT,18)
 shell(Vector3.ZERO,[[.246,.011,.01,-.202],[.228,.033,.017,-.212],
  [.187,.043,.019,-.2],[.145,.04,.016,-.188],[.12,.032,.014,-.184],
  [.107,.019,.009,-.178]],BRASS,14)
 # Rubbed edges and narrow lips on either side of the chased collar.
 for side in [-1,1]:
  var x=side*.041
  shell(Vector3(x,0,0),[[.149,.003,.002,.015],[.105,.005,.003,.033],
   [.061,.006,.003,.035],[-.038,.005,.003,.034],[-.147,.002,.002,.025]],SILVER,8)
  shell(Vector3(side*.05,0,0),[[.135,.002,.004,-.014],[.098,.005,.006,-.024],
   [.059,.006,.008,-.023],[.02,.007,.009,-.011],[-.017,.006,.005,-.019],
   [-.054,.004,.003,-.02],[-.094,.001,.001,-.009]],BRASS,10)
  trim(side*.052,-.015,.046,.009,.012,.022,BRASS,16)
  trim(side*.054,-.015,.047,.006,.007,.004,INK,12)
  trim(side*.026,.075,.106,.0014,.0015,.167,SILVER,6)
  trim(side*.022,.072,-.065,.0013,.0013,.09,SILVER,6)
  trim(side*.015,.049,.148,.003,.003,.031,WINE,8)
 for band in [[.042,.06,.069,.011,.036],[-.177,.042,.047,.025,.013],
   [-.309,.031,.031,.042,.018],[-.379,.029,.029,.042,.009]]:
  var z=band[0]
  trim(0,band[3],z,band[1],band[2],band[4],BRASS,16)
  for edge in [z+.001,z-band[4]+.002]:
   trim(0,band[3],edge,band[1]+.002,band[2]+.002,.003,SILVER,16)
 # A worn backstrap follows the grip into the palm.
 shell(Vector3.ZERO,[[.224,.011,.005,-.1],[.213,.016,.009,-.061],
  [.194,.019,.008,-.021],[.18,.022,.01,.006],[.16,.023,.011,.011]],STEEL,12)
 for side in [-1,1]:
  shell(Vector3(side*.016,0,0),[[.215,.001,.001,-.07],[.209,.002,.003,-.052],
   [.192,.002,.003,-.02],[.179,.002,.002,.005],[.167,.001,.001,.009]],BRASS,8)
  # Chased leaves below the raised thumb piece.
  shell(Vector3(side*.014,0,0),[[.154,.001,.002,.045],[.14,.006,.002,.057],
   [.124,.007,.002,.067],[.109,.001,.002,.074]],BRASS,10)
  shell(Vector3(side*.014,0,0),[[.15,.001,.001,.05],[.135,.003,.002,.062],
   [.112,.001,.001,.074]],WINE,8)
  trim(side*.029,.072,-.008,.003,.003,.068,BRASS,8)
 # Raised thumb spur with a hammered face and narrow cross ridges.
 shell(Vector3(.009,0,0),[[.124,.008,.006,.072],[.108,.011,.017,.082],
  [.097,.011,.026,.093],[.084,.009,.022,.1],[.073,.009,.009,.116]],STEEL,12)
 trim(.009,.121,.118,.015,.012,.044,STEEL,12)
 trim(.009,.121,.12,.013,.01,.003,BRASS,12)
 trim(.009,.121,.121,.01,.007,.002,INK,12)
 trim(.009,.121,.123,.007,.005,.003,STEEL,12)
 trim(.009,.121,.124,.005,.001,.002,INK,6)
 for i in 5: trim(.009,.132,.114-.008*i,.011,.002,.003,INK,6)
 for z in [.059,.086]:
  trim(-.012,.075,z,.006,.004,.011,STEEL,10)
  trim(-.012,.078,z-.002,.004,.0015,.006,BRASS,8)
 # Sloping bezel and domed cabochon facing back toward the camera.
 var seat=Vector3(0,.024,.17)
 for ring in [[.0,.028,.023,STEEL],[.004,.023,.019,BRASS],[.007,.018,.014,INK]]:
  trim(0,seat.y,seat.z+ring[0],ring[1],ring[2],.013,ring[3],24)
 shell(seat,[[.016,.003,.003,0],[.015,.008,.007,0],[.012,.013,.011,0],
  [.007,.016,.013,0]],JADE,20)
 grip_start=vertex_count
 # The palm wraps the heel. The raised web between thumb and first
 # finger covers the bottom of the backstrap in the centred pose.
 shell(Vector3(.01,0,0),[[.455,.082,.069,-.275],[.298,.083,.072,-.183],
  [.262,.084,.078,-.15],[.23,.079,.074,-.121],[.217,.073,.062,-.11],
  [.19,.064,.056,-.104],[.131,.056,.045,-.134]],LEATHER,18)
 # Curl the fingers back under the thumb. Stagger the knuckles and
 # taper the last finger instead of stacking identical rings.
 for i in 4:
  var y=[-.067,-.104,-.14,-.173][i]
  var z=[.081,.117,.144,.163][i]
  var radius=[.018,.021,.019,.016][i]
  var pad=Vector3(-.022-.004*sin(i*1.44),y,z)
  shell(pad,[[.042,.02,.007,-.007],[.031,.046,radius*.69,-.006],
   [.017,.061,radius,-.002],[.007,.064,radius*.95,-.001],
   [.002,.061,radius*.83,.0],[-.006,.067,radius,.002],
   [-.026,.059,radius*.98,.005],[-.046,.044,radius*.76,.006],
   [-.06,.023,.009,.004]],LEATHER,14)
 # Thumb pad, joint and a pair of folds over the base of the thumb.
 shell(Vector3(-.05,0,0),[[.284,.009,.012,-.14],[.254,.036,.041,-.105],
  [.222,.041,.041,-.081],[.209,.039,.036,-.072],[.202,.037,.035,-.068],
  [.195,.039,.038,-.065],[.177,.037,.036,-.061],[.161,.031,.03,-.056],
  [.152,.029,.028,-.052],[.145,.032,.031,-.049],[.129,.031,.03,-.04],
  [.111,.028,.026,-.037],[.1,.026,.023,-.036],[.094,.026,.025,-.034],
  [.081,.027,.026,-.032],[.061,.023,.021,-.031],[.051,.016,.016,-.031],
  [.045,.008,.008,-.03]],LEATHER,20)
 shell(Vector3(.05,0,0),[[.267,.014,.019,-.149],[.242,.033,.044,-.111],
  [.218,.037,.048,-.082],[.195,.033,.042,-.077],[.167,.03,.041,-.078],
  [.132,.024,.028,-.083],[.097,.018,.02,-.076],[.061,.015,.015,-.072]],LEATHER,16)
 trim(0,-.198,.302,.089,.081,.039,LEATHER,18)
 for z in [.269,.3]: trim(0,-.198,z,.091,.083,.005,DARK,16)

func orb(flash,smoke=false):
 var c="85b5be" if smoke else (PRISM if flash else EMBER)
 var n=8 if flash else 40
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
 grip_start=vertex_count
 # The palm curves into the heel of the thumb. Each fingertip rolls
 # toward the camera a different amount, resting against the globe.
 shell(Vector3.ZERO,[[.38,.071,.058,-.312],[.226,.094,.072,-.218],[.12,.101,.073,-.167],
  [.047,.115,.069,-.129],[-.054,.105,.063,-.133],[-.119,.048,.046,-.139]],LEATHER,24)
 shell(Vector3(-.073,0,0),[[.164,.029,.041,-.153],[.099,.067,.072,-.104],
  [.026,.066,.097,-.075],[-.079,.036,.063,-.092]],LEATHER,24)
 for i in 4:
  var y=-.113+i*.042
  var x=-.113+.007*absf(i-2.)
  var z=[-.039,-.014,.007,.004][i]
  var radius=[.017,.02,.022,.02][i]
  var origin=Vector3(x,y,z)
  shell(origin,[[.136,.004,.006,-.012],[.13,.017,radius*.79,-.008],
   [.114,.024,radius,-.005],[.096,.025,radius*.96,0.],[.086,.023,radius*.81,0.],
   [.079,.027,radius,0.],[.046,.034,radius*1.04,.002],[.019,.032,radius,.006],
   [-.045,.022,radius*.91,.005],[-.078,.009,.014,0]],LEATHER,18)
  var plate=origin+Vector3(-.023,0,0)
  shell(plate,[[.093,.005,.01,0],[.078,.01,.018,0],[.043,.014,radius,.002],[.013,.008,.014,.006]],DARK,14)
  trim(plate.x-.006,plate.y,plate.z+.061,.012,radius,.006,BRASS,14)
  # Small saddle stitches follow the seam down the exposed finger.
  for j in 4:
   trim(x-.019,y+.009,z+.124-j*.009,.002,.002,.004,"a8784f",6)
 shell(Vector3(.063,0,0),[[.197,.015,.023,-.156],[.157,.033,.041,-.114],
  [.142,.041,.045,-.079],[.115,.041,.04,-.053],[.086,.035,.029,-.025],[.063,.011,.015,-.017]],LEATHER,24)
 shell(Vector3(.065,0,0),[[.181,.008,.011,-.099],[.166,.024,.023,-.071],
  [.149,.031,.026,-.053],[.127,.021,.021,-.037]],DARK,18)
 trim(.065,-.059,.158,.03,.025,.008,BRASS,18)
 for j in 3:
  trim(.065,-.072-.008*j,.175+j*.003,.018-.003*j,.004,.013,INK,12)
 shell(Vector3.ZERO,[[.36,.106,.082,-.31],[.227,.108,.088,-.21],[.215,.105,.084,-.204]],DARK,24)
 trim(0,-.205,.226,.109,.089,.012,BRASS,24)

func geometry(index):
 vertex_count=0
 grip_start=0
 surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 if index==4: sidearm()
 elif index in FPS.Gear.BOMBS: orb(index==3,index==6)
 else: gun(index)
 surf.index()
 return surf.commit_to_arrays()

# SurfaceTool indexes vertices in first-use order. Cut the mesh at the
# glove boundary so remote actors use their own animated hands, and never
# include camera-only flash triangles in world shadows.
func carried_mesh(data):
 var indices=data[Mesh.ARRAY_INDEX].slice(0,grip_start)
 var last=0
 for id in indices: last=maxi(id,last)
 var subset=[]
 subset.resize(Mesh.ARRAY_MAX)
 for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
  subset[field]=data[field].slice(0,last+1)
 subset[Mesh.ARRAY_INDEX]=indices
 var mesh=ArrayMesh.new()
 mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,subset)
 return mesh

func attach_relic(prop,index,data,mesh):
 # The original assembly still supplies glove occlusion from arc.shade.
 # Keep only vertices referenced by the hand and transient light.
 var indices=data[Mesh.ARRAY_INDEX].slice(grip_start)
 var first=indices[0]
 for id in indices: first=mini(first,id)
 for i in indices.size(): indices[i]-=first
 for field in [Mesh.ARRAY_VERTEX,Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV,Mesh.ARRAY_TEX_UV2]:
  data[field]=data[field].slice(first)
 data[Mesh.ARRAY_INDEX]=indices
 var body=MeshInstance3D.new()
 body.mesh=mesh
 body.material_override=relics.finish(relics.SLOTS[index],0,COLORS[0],true)
 body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 prop.add_child(body)
 camera_finishes[index]=body.material_override

func _ready():
 paint.shader=preload("res://render/shaders/arc.gdshader")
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
  # Move the support glove independently without splitting the draw call.
  var weights=PackedVector2Array()
  weights.resize(pigment.size())
  if index!=FPS.Gear.PISTOL and index not in FPS.Gear.BOMBS:
   var indices=data[Mesh.ARRAY_INDEX]
   for i in range(grip_start,grip_end):
    weights[indices[i]]=Vector2.RIGHT
  data[Mesh.ARRAY_TEX_UV2]=weights
  var body=relics.model(relics.SLOTS[index]) if index in relics.SLOTS else null
  if body: attach_relic(prop,index,data,body)
  carried.append(body if body else carried_mesh(data))
  prop.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
  prop.material_override=paint
  prop.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
  add_child(prop)
  props.append(prop)
 surf=null
 var quad=QuadMesh.new()
 quad.size=Vector2(.56,.56)
 glow.shader=preload("res://render/shaders/arc_flare.gdshader")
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

func style(a,clock,dt,gait=null,delta=Vector3.ZERO):
 var previous_slot=motion.held
 motion.sample(a,clock,dt)
 var held=motion.held
 if previous_slot!=held: paint.set_shader_parameter("sidearm",held==FPS.Gear.PISTOL)
 for i in props.size(): props[i].visible=i==held
 var speed=gait.pace if gait else 0.
 var side=delta.dot(get_parent().basis.x)/maxf(.001,dt)
 lateral=lerpf(lateral,clampf(side*.18,-1.,1.),1.-exp(-11.*dt))
 var blend=1.-exp(-18.*dt)
 if previous_slot!=held:
  focus=0.
  recharge=0.
 var change=motion.change
 var release=1.-smoothstep(0.,.16,clock-a.get("throw_at",-1.))
 var gun_equipped=not held in FPS.Gear.BOMBS
 paint.set_shader_parameter("refill",motion.reload_phase)
 paint.set_shader_parameter("glove_offset",Vector3(-.085,-.105,.198)*motion.hand)
 recharge=lerpf(recharge,motion.tilt,blend)
 focus=lerpf(focus,float(a.scope),blend)
 var landing=gait.compression() if gait else 0.
 stride=lerpf(stride,speed*(1.-smoothstep(0.,.22,a.lift)),1.-exp(-12.*dt))
 if gait: phase=gait.phase
 var sway=stride*(1.-.77*focus)
 var sprint=a.stance==FPS.RUN and not a.scope and not a.prone
 running=lerpf(running,minf(1.,speed) if sprint else 0.,1.-exp(-10.*dt))
 low_stance=lerpf(low_stance,.38*a.duck+.62*a.crawl,blend)
 var age=motion.age
 var brace=1.-.48*focus-.16*low_stance
 var offset=Vector3(.322,-.277,-.798) if gun_equipped else Vector3(.29,-.24,-.61)
 if held==4: offset=Vector3(.21,-.2,-.58)
 if not gun_equipped: offset+=Vector3(-.12,.18,-.25)*release
 # Leave more of the path visible at rest. Ease back into the existing
 # hand framing during a gesture and preserve the focused camera pose.
 var relaxed=(1.-recharge)*(1.-change)*(1.-release)
 offset+=Vector3(.121,-.147,-.194)*relaxed
 offset=offset.lerp(Vector3(.035,-.221,-.957),focus)
 offset+=Vector3(.016*sin(phase),.011*cos(phase*2.),.008*sin(phase*2.))*sway
 offset+=Vector3(-.058,-.052,.017)*running
 offset.x-=.024*lateral*(1.-.83*focus)
 offset+=Vector3(-.019,.012,-.031)*low_stance*(1.-focus)
 offset+=Vector3(.007*motion.kick,.012*motion.seat,-.024*motion.seat)
 offset+=Vector3(-.09*recharge,-.38*change-.086*recharge-.037*a.lift-.055*landing,motion.travel*brace)
 var breath=sin(clock*1.85)*(.0035-.003*focus)*(1.-minf(stride,1.))
 position=offset+Vector3(0.,breath,0.)+look_offset(dt)
 rotation=Vector3(.078+motion.pitch*brace-.46*change-.087*landing-.027*motion.seat-.08*running,
  lerpf(.19,.024,focus)+.19*running-.092*recharge+.013*sin(phase-.63)*sway,
  -.056-.69*recharge+.27*change+.031*sin(phase)*sway-.23*running+.076*low_stance)
 rotation.z+=motion.roll*brace-.08*motion.hand+.046*lateral*(1.-.83*focus)
 var intensity=motion.flash
 halo.visible=detailed and gun_equipped and a.drawing<=0. and age>=0. and age<.2
 if halo.visible:
  halo.position=Vector3(0,.019,TIPS[held]-.074)
  glow.set_shader_parameter("strength",intensity)
  glow.set_shader_parameter("phase",age*5.)
  glow.set_shader_parameter("seed_angle",fmod(a.shot_at*41.,TAU))
  glow.set_shader_parameter("tint",COLORS[a.lineage])
 paint.set_shader_parameter("flare",intensity)
 paint.set_shader_parameter("charge",float(a.charge)/FPS.threshold(a))
 paint.set_shader_parameter("lineage",a.lineage)
 paint.set_shader_parameter("rune",COLORS[a.lineage])
 var pulse=maxf(motion.flash,float(a.proc_until>clock))
 paint.set_shader_parameter("pulse",pulse)
 if held in camera_finishes:
  var finish=camera_finishes[held]
  finish.set_shader_parameter("lineage",a.lineage)
  finish.set_shader_parameter("rune",COLORS[a.lineage])
  finish.set_shader_parameter("pulse",pulse)
