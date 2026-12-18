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

# Inset the horizontal faces of the quarried deck while preserving the
# original outer span for end-to-end placement. Each block has two top
# triangles sharing a diagonal. The side faces keep the old vertices.
static func wear_bridge(source):
 var vertices=source[0]
 var triangles=source[1]
 var occlusion=source[2]
 var tops={}
 for face in triangles:
  var a=int(face[1])
  var h=vertices[a][1]
  if h<.047 or h>.056: continue
  if vertices[int(face[2])][1]!=h or vertices[int(face[3])][1]!=h: continue
  if not tops.has(a): tops[a]=[]
  tops[a].append(face)
 for key in tops:
  var pair=tops[key]
  if pair.size()!=2 or pair[0][3]!=pair[1][2]: continue
  var corners=[key,int(pair[0][2]),int(pair[0][3]),int(pair[1][3])]
  var mid=Vector2.ZERO
  for idx in corners: mid+=Vector2(vertices[idx][0],vertices[idx][2])*.25
  var first=vertices.size()
  for idx in corners:
   var v=vertices[idx].duplicate()
   var direction=(mid-Vector2(v[0],v[2])).sign()
   var wear=.016+.009*sin(idx*2.71)
   vertices[idx]=[v[0],v[1]-wear,v[2]]
   vertices.append([v[0]+direction.x*wear,v[1],v[2]+direction.y*wear])
   occlusion.append(occlusion[idx]*.74)
   occlusion[idx]=minf(255.,occlusion[idx]+82.)
  for j in 4:
   var k=(j+1)%4
   triangles.append([pair[0][0],corners[j],corners[k],first+k,0])
   triangles.append([pair[0][0],corners[j],first+k,first+j,0])
  for j in 2:
   pair[j][1]=first
   pair[j][2]=first+j+1
   pair[j][3]=first+j+2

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
  # Clear the cross rails with the entire pennant and both ends
  # of its rod. Shared vertices must only move once.
  var hanging={}
  for f in faces:
   if f[0] not in ["team","ffb733",BRASS]: continue
   for j in [1,2,3]:
    var index=int(f[j])
    var v=points[index]
    if absf(v[0])>1.89 and v[1]<2.32: hanging[index]=true
  for index in hanging:
   var v=points[index].duplicate()
   v[0]+=signf(v[0])*.126
   points[index]=v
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

# One course of rough-faced stones bonded to the plinth. The back is
# buried inside the mortar bed, so only the face and bevels need triangles.
func footing():
 for side in 4:
  var basis=Basis(Vector3.UP,side*PI*.5)
  var span=1.98 if side%2==0 else 1.57
  var depth=1.57 if side%2==0 else 1.98
  var count=8 if side%2==0 else 6
  var left=-span
  for i in count:
   var seed=side*13+i
   var right=span if i==count-1 else lerpf(-span,span,(i+1.)/count)+.085*sin(seed*2.14)
   var start=points.size()
   var tint=["ab9689","c3afa0","a99385","d2c2ac"][seed%4]
   for layer in 2:
    for j in 4:
     var bevel=.024+.014*sin(seed*4.+j*2.7)
     var inset=.004+layer*bevel
     var x=left+inset if j in [0,3] else right-inset
     var y=-.026 if j<2 else .294-inset
     var z=depth-.012+layer*(.054+.016*cos(seed*1.31)+.007*sin(j+seed))
     var v=basis*Vector3(x,y,z)
     # Positive U below the cloth range identifies hand-cut faces.
     points.append([v.x,v.y,v.z,Vector2(.25,0.)])
     shade.append(112 if layer==0 else (85 if j<2 else 16))
   for q in [[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]:
    faces.append([tint,start+q[0],start+q[1],start+q[2],0])
    faces.append([tint,start+q[0],start+q[2],start+q[3],0])
   left=right

func hall(key):
 # Dressed plinth and a deep, framed double door with straps and bosses.
 box("a99385",0,0,0,3.96,.3,3.14)
 footing()
 # Embed a course inside the solid plinth. The construction vertex
 # shader raises this ring to close the cut walls as the mason works.
 var bed=points.size()
 for side in [-1.,1.]:
  box("a99385",0.,.11,side*1.38,3.84,.095,.29)
  box("a99385",side*1.78,.11,0.,.29,.095,2.47)
 for i in range(bed,points.size()): points[i].append(Vector2(.35,0.))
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

# Each lift adds a boarded working platform and diagonally braced timber
# bays. One mesh per stage shared by every active site.
# Hewn oak with eased edges. Local board coordinates keep the grain
# running along each member, including the diagonal braces and ladder.
func timber(a:Vector3,b:Vector3,width:float,depth:float):
 var axis=a.direction_to(b)
 var across=axis.cross(Vector3.BACK if absf(axis.z)<.9 else Vector3.UP).normalized()
 var normal=axis.cross(across)
 var start=points.size()
 var tone=["967153","a27d5d","856447","ad8867","88694c"][int(start/16)%5]
 var shift=fposmod(start*.173,1.)
 for end in 2:
  var origin=b if end else a
  for i in 8:
   var q=Vector2.from_angle((i+.5)*PI/4.)/.92388
   var pos=origin+.5*(across*q.x*width+normal*q.y*depth)
   var uv=Vector2(-.5+.39*q.x, -1.-shift-end*a.distance_to(b))
   points.append([pos.x,pos.y,pos.z,uv])
   shade.append(33+int(44.*maxf(-q.y,0.)))
 for i in 8:
  var u=start+i
  var v=start+(i+1)%8
  faces.append([tone,u,v,v+8,0])
  faces.append([tone,u,v+8,u+8,0])
 # End cuts need their own two-dimensional coordinates. Reusing
 # the side vertices collapses every face of a cut onto a line.
 var cut=points.size()
 for i in 16:
  var v=points[start+i]
  var q=Vector2.from_angle((i+.5)*PI/4.)/.92388
  points.append([v[0],v[1],v[2],Vector2(.24,-2.)+.19*q])
  shade.append(shade[start+i])
 for i in range(1,7):
  faces.append([tone,cut,cut+i+1,cut+i,0])
  faces.append([tone,cut+8,cut+8+i,cut+9+i,0])

func scaffold(lifts,staging=false,roof_fit=Vector4.ZERO):
 # Store a first delivery of cut stone and rough boards on the hall
 # plinth. Other buildings have different floor heights.
 if staging:
  for row in 3:
   for j in 3-row:
    for col in 2:
     box("a99385",.69+.23*col,.382+.16*row,-.68+j*.39,.216,.157,.38,.048*sin(row*2.+j))
  for j in 5:
   var z=.31+j*.143
   timber(Vector3(-.94,.43,z),Vector3(.37+.11*sin(5.*j),.43,z+.028*cos(j)),.09,.125)
  for j in 3:
   box("d2c2ac",-.93+.32*j,.383,-.66+.38*sin(j),.23,.158,.32,j*.4)

 # Crosswise sleepers support the timber clear of the damp soil.
 for z in [-1.46,-.32]:
  box(OAK,-2.54,-.015,z,.69,.119,.105)
  for side in [-1.,1.]:
   box(OAK,-2.54+side*.277,.06,z,.055,.19,.078)
 # Offcuts and staged masonry are consumed as each lift goes up.
 for i in range(5 if staging else 4-lifts):
  for j in 3:
   var x=-2.39-.154*j
   var base=Vector3(x,.169+.13*i,-.87+.067*sin(i+j))
   timber(base-Vector3.BACK*.94,base+Vector3.BACK*(.86+.16*cos(i-j)),.13,.139)
 for i in range(4-lifts):
  for j in range(4-i):
   box("a99385",2.44,i*.198,(j-1.5)*.42,.39,.196,.404,.052*sin(j+i))
 for x in [-2.,0.,2.]:
  for z in [-2.,2.]:
   var foot=Vector3(x,0.,z)
   timber(foot,foot+Vector3.UP*(lifts*1.44+.57+.07*sin(x+z)),.128,.127)
   # Set each post on a cap over a wider course sunk into the earth.
   var twist=.076*sin(x*3.1+z*1.3)
   box(OAK,x,-.045,z,.67,.113,.35,twist)
   box("a99385",x,.06,z,.414,.078,.302,-twist)
   box("a99385",x,.136,z,.273,.066,.245,twist)
 for level in lifts:
  var y=(level+1)*1.44
  for side in [-1.,1.]:
   var z=2.*side
   var board=Vector3(0.,y-.07,z+side*.11)
   timber(board-Vector3.RIGHT*2.28,board+Vector3.RIGHT*2.21,.13,.123)
   timber(Vector3(-2.15,y+.41,z),Vector3(2.12,y+.41,z),.071,.074)
   for plank in 3:
    var edge=Vector3(0.,y+.032,z+side*(plank-1)*.168)
    timber(edge-Vector3.RIGHT*(2.22+.08*sin(level+plank)),edge+Vector3.RIGHT*2.18,.057,.158)
   for bay in [-1.,1.]:
    var lo=Vector3(bay*1.96,y-1.37,z+.195*side)
    var hi=Vector3(bay*.036,y-.056,z+.195*side)
    if level%2==1:
     lo.x=bay*.036
     hi.x=bay*1.96
    timber(lo,hi,.113,.068)
    for joint in [lo,hi]: box(IRON,joint.x,joint.y-.022,joint.z+side*.04,.047,.044,.045)
   # A clear loading bay between the two working platforms. Join the
   # end frames above head height instead of crossing the builder's arms.
   var x_edge=side*2.
   if level==0:
    for end in [-1.,1.]:
     var jamb=Vector3(x_edge,0.,end*1.51)
     timber(jamb,jamb+Vector3.UP*2.17,.102,.112)
     timber(jamb+Vector3.UP*(y-.12),Vector3(x_edge,y-.12,end*2.18),.106,.109)
     timber(jamb+Vector3.UP*.77,Vector3(x_edge,1.29,end*2.),.089,.09)
     box(OAK,x_edge,-.036,jamb.z,.52,.104,.31)
     box("a99385",x_edge,.062,jamb.z,.31,.128,.29)
     for wrap in 3:
      box("bc9367",x_edge,y-.175+.032*wrap,jamb.z,.146,.027,.167,.064*wrap)
    timber(Vector3(x_edge,2.09,-2.08),Vector3(x_edge,2.09,2.08),.12,.113)
   else:
    timber(Vector3(x_edge,y-.12,-2.18),Vector3(x_edge,y-.12,2.18),.106,.109)
   for x in [-2.,0.,2.]:
    for loop in 4: box("bc9367",x,y+.075+loop*.027,z,.15,.023,.154)
 # The upper floor is framed before the roofer closes the gable.
 if lifts==2:
  var roof_start=points.size()
  # Span the rafter pairs. The two outer trusses and the middle one
  # support the ridge above the open loft while the roof goes on.
  for z in [-1.46,1.46]:
   timber(Vector3(-1.8,2.22,z),Vector3(1.8,2.22,z),.18,.17)
   for side in [-1.,1.]:
    var foot=Vector3(side*1.64,.0,z)
    timber(foot,foot+Vector3.UP*2.24,.14,.15)
    timber(foot+Vector3.UP*1.57,Vector3(side*1.05,2.2,z),.1,.105)
  timber(Vector3(0.,4.079,-1.69),Vector3(0.,4.079,1.66),.17,.19)
  for side in [-1.,1.]:
   # The long wall plates bridge between the end frames, beneath
   # the tie beams. Keep the edge visible over the stone course.
   timber(Vector3(side*1.855,2.246,-1.59),Vector3(side*1.855,2.246,1.59),.245,.176)
  for i in 5:
   var z=(i-2)*.73
   if i%2==0:
    timber(Vector3(0.,2.39,z),Vector3(0.,4.04,z),.123,.134)
    for side in [-1.,1.]:
     timber(Vector3(0.,2.52,z),Vector3(side*.98,3.2,z),.094,.108)
   timber(Vector3(-1.942,2.39,z),Vector3(1.942,2.39,z),.12,.13)
   for side in [-1.,1.]:
    timber(Vector3(1.9*side,2.33,z),Vector3(0.,4.14,z),.115,.127)
   if i%2==0:
    timber(Vector3(-.875,3.28,z+.079),Vector3(.875,3.28,z+.079),.102,.068)
    for side in [-1.,1.]: box(OAK,side*.794,3.259,z+.115,.039,.041,.022)
  # A partly boarded loft gives the roofer a platform on the ties.
  # Leave the ladder side open so the joists remain visible.
  for i in 7:
   var x=-1.57+i*.233
   var edge=1.56+.067*sin(i*3.7)
   timber(Vector3(x,2.481,-1.54),Vector3(x,2.481,edge),.224,.055)
  # Scale the yard to clear porches and dormers, but leave the
  # rafters in hall space under the shared pitch of the tiled roof.
  if roof_fit!=Vector4.ZERO:
   for i in range(roof_start,points.size()):
    var v=points[i]
    v[0]=(v[0]-roof_fit.x)/roof_fit.z
    v[2]=(v[2]-roof_fit.y)/roof_fit.w
 # Trestles carry a partly trimmed beam alongside the material stack.
 if lifts<=2:
  # Put the bench on the far half, clear of the loading bay.
  for x in [.04,.94]:
   for side in [-1.,1.]:
    timber(Vector3(x,.035,2.55+side*.28),Vector3(x,.67,2.55+side*.06),.081,.081)
   box(OAK,x,.59,2.55,.11,.094,.56)
  box("b18759",.45,.68,2.55,1.86,.124,.19)
  for i in 14:
   var angle=i*2.4
   box("b99161",.43+.73*sin(angle),.015,2.64+.55*cos(i*1.42),.15+.063*cos(angle),.022,.046,angle)
 # Mixing box, mortar, and a few loose blocks at the loading bay.
 # Keep these low and to one side of the working stance.
 if lifts<=2:
  for side in [-1.,1.]:
   box(OAK,-2.59+side*.19,.022,1.49,.049,.26,.83)
   box("864734",-2.59,.022,1.49+side*.39,.34,.26,.051)
  box("a99385",-2.59,.01,1.49,.34,.163,.73)
  for i in 8:
   var x=-2.63+.077*cos(2.71*i)
   box("d2c2ac",x,.151,1.17+.086*i,.186,.055+.046*sin(i),.124,.31*cos(i))
  for i in 9:
   var angle=i*2.4
   var r=.12+.08*i
   box("a99385",-2.68+r*.47*sin(angle),-.021,.66+r*.49*cos(angle),.08+.053*sin(i),.059+.042*cos(angle),.114,angle)
 # Access at the side keeps the entrance clear.
 var height=lifts*1.44+.39
 for x in [1.12,1.57]: timber(Vector3(x,0.,2.94),Vector3(x,height,2.32),.064,.082)
 for x in [1.12,1.57]:
  box(OAK,x,-.021,2.94,.21,.081,.24)
  timber(Vector3(x,height-.36,2.37),Vector3(x,height-.36,2.08),.071,.073)
  for wrap in 3: box("bc9367",x,height-.39+.026*wrap,2.371,.096,.022,.114)
 for i in range(1,int(height/.295)):
  var y=i*.295
  var z=2.94-.62*y/height
  timber(Vector3(1.09,y,z),Vector3(1.6,y,z),.054,.064)
 return [points,faces,shade]

# Scaffold coordinates have posts two units from the centre. The
# tool marks use this same fit, including asymmetric eaves and porches.
static func scaffold_fit(bounds:AABB)->Vector4:
 var c=bounds.get_center()
 return Vector4(c.x,c.z,(bounds.size.x+.6)/4.,(bounds.size.z+.6)/4.)

static func construction(node,project,kit,detail):
 var progress=project.progress
 var footprint=.69 if project.blueprint=="settlement" else 1.
 var bounds=node.mesh.get_aabb()
 var course=0.
 node.scale=Vector3.ONE*footprint
 if progress<.99:
  if not node.material_override:
   var works=ShaderMaterial.new()
   works.shader=preload("res://render/shaders/construction.gdshader")
   var source=node.mesh.surface_get_material(0)
   for key in ["noise_map","blocks_diff","blocks_nor_gl","planks_diff","planks_nor_gl","cliff_diff","cliff_nor_gl"]:
    works.set_shader_parameter(key,source.get_shader_parameter(key))
   node.material_override=works
  node.material_override.set_shader_parameter("laying",project.blueprint in HALLS and progress<.49)
  var built=lerpf(.32,bounds.end.y,progress)
  if project.blueprint in HALLS:
   # Every hall shares the same eaves, regardless of chimney or
   # tower height. The fifteenth course supports the wall plates.
   built=lerpf(.32,2.175,minf(1.,progress/.49))
   if progress>.57: built=lerpf(2.175,bounds.end.y,(progress-.57)/.43)
  course=snappedf(built,.145)
  node.material_override.set_shader_parameter("course",course)
 else: node.material_override=null
 if project.blueprint=="rampart": node.scale*=Vector3(.61,1.,1.4)
 var timber=node.get_node_or_null("Scaffold")
 var active=detail>0 and progress<.94
 if not active:
  if timber: timber.visible=false
  return
 if not timber:
  timber=MeshInstance3D.new()
  timber.name="Scaffold"
  timber.visibility_range_end=126.
  node.add_child(timber)
 var max_lifts=clampi(roundi(bounds.size.y/1.85),1,3)
 var lifts=mini(max_lifts,1+int(progress*3.5))
 # The trusses on the second lift need walls high enough to take
 # their weight. Leave the first platform in use until then.
 if project.blueprint in HALLS:
  if progress<.49: lifts=1
  # The third platform has no exposed trusses. Keep the second
  # until the roof reaches its ridge, including the uneven cut line.
  elif course<4.35: lifts=mini(lifts,2)
 var staging=project.blueprint in HALLS and lifts==1
 var stage="scaffold_site0" if staging else "scaffold"+str(lifts)+"0"
 if lifts==2 and project.blueprint in HALLS: stage="scaffold_"+project.blueprint+"0"
 timber.mesh=kit[stage]
 timber.visible=true
 timber.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if detail>=2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 # Keep posts vertical and constant in height as the building rises.
 var fit=scaffold_fit(bounds)
 timber.position=Vector3(fit.x,0.,fit.y)
 timber.scale=Vector3(fit.z,1.,fit.w)
