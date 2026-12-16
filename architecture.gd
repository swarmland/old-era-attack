extends RefCounted

# Extend the local kit before faction recolouring. Each detail shares the
# parent's draw, construction scale, shadows, damage flash and cutaway.
const BUILDINGS=["stable","academy","armory","farm","palace","tower","curtain"]
const HALLS=["stable","academy","armory"]
const STONE="d2c2ac"
const CAP="fff0c6"
const OAK="544038"
const IRON="353534"
const BRASS="bc743a"
const LIGHT="ffbb56"
const SLATE="344959"
const TERRA="ad573b"
const COPPER="49837d"
const ROOFS={"stable":TERRA,"academy":COPPER,"armory":"414054"}
var points=[]
var faces=[]
var shade=[]

func finish(key,source):
 points=source[0].duplicate()
 faces=source[1].duplicate()
 shade=source[2].duplicate()
 if key in HALLS:
  banner(4.23,0.,.96 if key=="academy" else 0.)
  # The hall roof reaches the eaves at z = ±1.7. The spire stays inside that line.
  for i in faces.size():
   var f=faces[i]
   if f[0]=="304654" and absf(points[int(f[1])][2])>1.6:
    faces[i]=[ROOFS[key],f[1],f[2],f[3],f[4]]
  hall(key)
 elif key=="palace":
  banner(11.71,-.58)
  keep()
 elif key=="farm":
  for side in [-1,1]:
   box(OAK,side*1.02,1.90,-.79,2.06,.105,.105,0.,-side*.44)
  box(TERRA,0,2.45,-1.55,.28,.14,1.88)
 elif key=="tower":
  for i in 6:
   var angle=i*PI/3.
   var axis=Vector3(sin(angle),0,cos(angle))
   box("ab9689",axis.x*1.07,2.77,axis.z*1.07,.28,.4,.23,angle)
   box(CAP,axis.x*1.11,2.99,axis.z*1.11,.33,.11,.31,angle)
 elif key=="curtain":
  for i in 5:
   var x=1.2*(i-2)
   box("ab9689",x,4.285,-.4,1.175,.088,1.13)
   box(STONE,x,3.56,-.93,.27,.51,.29)
  for side in [-1,1]:
   for x in [-.84,.84]:
    box("a99385",x,1.59,.778*side,.49,1.47,.12)
    box(IRON,x,1.76,.849*side,.14,1.14,.038)
    box(CAP,x,1.55,.877*side,.54,.115,.22)
 return [points,faces,shade]

# Replace the kit's thick flag strips while retaining the mast and finial.
# UV.x below -1 marks the cloth and stores distance from the pole.
func banner(base,z,shift=0.):
 for i in range(faces.size()-1,-1,-1):
  var f=faces[i]
  if f[0] not in ["team","ffb733"]: continue
  var p=points[int(f[1])]
  if p[1]>base+.5 and p[1]<base+1.76 and absf(p[2]-z)<.25:
   faces.remove_at(i)
 # Move the academy mast along the ridge to clear the adjoining spire.
 if shift!=0.:
  for i in points.size():
   var p=points[i]
   if p[1]>=base and absf(p[0])<.15 and absf(p[2]-z)<.15:
    points[i]=[p[0],p[1],p[2]+shift]
  z+=shift
 var start=points.size()
 var rows=[0.,.06,.5,.94,1.]
 for i in 19:
  var u=i/18.
  for j in rows.size():
   var t=rows[j]
   var tail=maxf(0.,1.-absf(2.*t-1.))*pow(u,5.)
   var x=.034+1.91*u-.29*tail
   var y=base+.84+.91*t-u*(.19+.096*sin(6.*u))
   points.append([x,y,z+u*.214*sin(8.*u+.6*t),Vector2(-2.-u,t)])
   shade.append(roundi(33.*(1.-u)))
   if i==0 or j==0: continue
   var b=start+i*rows.size()+j
   var a=b-rows.size()
   var color="ffb733" if j==1 or j==4 else "team"
   faces.append([color,a-1,b-1,b,0])
   faces.append([color,a-1,b,a,0])

# Bottom centre, yaw and roll. Lower corners carry contact shade in UV2.
func box(color,x,y,z,w,h,d,yaw=0.,roll=0.):
 var basis=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,roll)
 var start=points.size()
 for level in [0.,1.]:
  for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1)]:
   var v=Vector3(x,y,z)+basis*Vector3(corner.x*w*.5,level*h,corner.y*d*.5)
   points.append([v.x,v.y,v.z])
   shade.append(64 if level==0. else 9)
 for q in [[0,1,2,3],[4,7,6,5],[0,4,5,1],[1,5,6,2],[2,6,7,3],[3,7,4,0]]:
  faces.append([color,start+q[0],start+q[1],start+q[2],0])
  faces.append([color,start+q[0],start+q[2],start+q[3],0])

func hall(key):
 # Dressed plinth and a deep, framed double door with straps and bosses.
 box("a99385",0,0,0,3.96,.3,3.14)
 box(STONE,0,.29,0,4.01,.095,3.18)
 box(IRON,0,.06,1.59,1.65,2.01,.09)
 for i in 10:
  box("864734" if i%3 else "623a31",(i-4.5)*.148,.12,1.645,.139,1.77,.067)
 for s in [-1,1]:
  box(OAK,s*.82,0,1.64,.16,2.06,.23)
  for y in [.41,1.5]:
   box(IRON,s*.445,y,1.694,.64,.077,.053)
   for x in [.19,.65]: box(BRASS,s*x,y+.015,1.73,.042,.043,.029)
  box(BRASS,s*.103,.94,1.698,.079,.156,.075)
  box(STONE,s*1.52,.95,1.602,.55,.105,.22)
  box(OAK,s*1.52,1.44,1.595,.425,.044,.052)
  box(OAK,s*1.52,1.91,1.58,.53,.106,.144)
  box(OAK,s*1.84,0,1.51,.16,2.32,.19)
  box(OAK,s*1.84,0,-1.51,.16,2.32,.19)
  # The rear wall is visible on the far side of the court.
  for x in [.54,1.39]: window(s*x,1.01,-1.53,-1)
 box(OAK,0,1.93,1.62,1.97,.21,.25)
 box(STONE,0,0,1.82,1.92,.12,.55)
 box(OAK,0,2.19,-1.52,3.91,.16,.15)
 box(ROOFS[key],0,4.24,0,.33,.116,3.68)
 for i in 10:
  box(BRASS,0,4.236,(i-4.5)*.35,.351,.143,.032)
 match key:
  "stable":
   # Bronze horseshoe on the gable.
   for i in 11:
    var a=lerpf(-2.12,2.12,i/10.)
    box(BRASS,sin(a)*.26,3.51-cos(a)*.26,1.635,.131,.072,.062,0.,a)
   # Tiled lean-to, open stalls and diagonal knee braces.
   for s in [-1,1]:
    box(OAK,s*1.36,0,2.08,.15,1.98,.15)
    box(STONE,s*1.36,0,2.08,.26,.32,.26)
    box(OAK,s*1.18,1.68,2.08,.58,.103,.126,0.,-s*.74)
   for i in 4: box(TERRA,0,2.38-i*.102,1.45+i*.251,3.31,.084,.31)
   box(OAK,0,1.95,2.108,3.15,.13,.169)
  "armory":
   for i in 5:
    box(IRON,0,3.224+i*.116,1.642,.512,.055,.084)
   # Flared stack with twin clay chimney pots.
   box("a99385",-1.,3.28,0,.81,1.69,.86)
   for y in [3.93,4.72,4.98]: box("ab9689",-1.,y,0,.932,.13,.98)
   for z in [-.225,.225]:
    box(TERRA,-1.,5.09,z,.34,.36,.34)
    box(IRON,-1.,5.45,z,.247,.01,.247)
  "academy":
   for i in 8:
    box(BRASS,0,3.51,1.634,.057,.32 if i%2==0 else .2,.042,0.,i*PI*.25)
   # Brass-framed oriel on the clear roof pitch.
   dormer(-1.,3.18,0.,-1,COPPER)

func window(x,y,z,side):
 box(IRON,x,y,z,.48,.91,.105)
 box(LIGHT,x,y+.075,z+side*.057,.324,.74,.032)
 box(OAK,x,y+.02,z+side*.091,.045,.86,.047)
 box(OAK,x,y+.51,z+side*.09,.437,.056,.05)
 box(STONE,x,y-.08,z+side*.085,.61,.112,.252)

func dormer(x,y,z,side,tile):
 box(OAK,x,y-.62,z,.93,1.31,.83)
 for s in [-1,1]:
  box(OAK,x,y+.75,z+s*.153,.54,.12,.98,PI*.5,s*.65)
 var face=x+side*.48
 box(LIGHT,face,y+.087,z,.052,.506,.592)
 box(BRASS,face+side*.039,y+.059,z,.052,.58,.053)
 box(IRON,face+side*.039,y+.36,z,.044,.05,.666)
 box(CAP,face,y,z,.24,.09,.95)
 for s in [-1,1]:
  box(tile,x,y+.81,z+s*.261,.83,.108,1.25,PI*.5,s*.65)
 box(BRASS,x,y+1.062,z,1.31,.083,.109)

func keep():
 for s in [-1,1]:
  for z in [-1.54,.33]: dormer(1.286*s,9.46,z,s,SLATE)
  for y in [1.13,3.64]:
   window(.49*s,y,-2.59,-1)
   box(IRON,2.67*s,y,0,.107,1.26,.56)
   box(LIGHT,2.73*s,y+.09,0,.044,1.05,.41)
   box(OAK,2.76*s,y,0,.045,1.21,.061)
   box(OAK,2.76*s,y+.68,0,.049,.068,.52)
   box(STONE,2.72*s,y-.102,0,.314,.121,.723)
  # Gate lanterns on projecting wrought brackets.
  box(IRON,.81*s,3.24,2.79,.085,.082,.49)
  box(IRON,.81*s,2.82,2.99,.264,.46,.248)
  box(LIGHT,.81*s,2.887,2.99,.278,.314,.26)
  box(BRASS,.81*s,3.196,2.99,.33,.068,.308)
 box(SLATE,0,11.72,-.59,.334,.131,4.65)
 for i in 12: box(BRASS,0,11.714,-.59+(i-5.5)*.38,.35,.155,.047)
