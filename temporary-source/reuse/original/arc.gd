extends Node3D
# Crystal and brass focus held in the first-person view.
var gems=[]
var core
func piece(mesh,p,col,light=false):
 var obj=MeshInstance3D.new()
 obj.mesh=mesh
 obj.position=p
 var m=StandardMaterial3D.new()
 m.albedo_color=Color(col)
 m.roughness=.42
 if light: m.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
 obj.material_override=m
 obj.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(obj)
 return obj

func band(p,r1,r2,l,c,lit=false):
 var mesh=CylinderMesh.new()
 mesh.radial_segments=10
 mesh.rings=1
 mesh.bottom_radius=r1
 mesh.top_radius=r2
 mesh.height=l
 var o=piece(mesh,p,c,lit)
 o.rotation.x=-PI*.5
 return o

func detail(p,s,c,lit=false):
 var mesh=BoxMesh.new()
 mesh.size=s
 return piece(mesh,p,c,lit)

func _ready():
 const GOLD="d59043"
 const LIGHT="86fff8"
 const DARK="182032"
 const TRIM="ffd47c"
 band(Vector3(0,-.07,.32),.14,.111,.37,"603743")
 band(Vector3(0,-.055,.25),.138,.13,.06,GOLD)
 band(Vector3(0,0,.035),.145,.093,.5,DARK)
 band(Vector3(0,0,-.3),.093,.077,.31,"175365")
 for i in 6:
  var z=.235-i*.134
  var r=.151-i*.013
  band(Vector3(0,0,z),r,r-.01,.041,GOLD)
  band(Vector3(0,0,z+.017),r+.002,r,.012,TRIM)
 for i in [-1,1]:
  var x=.084*i
  detail(Vector3(x,.058,-.087),Vector3(.033,.055,.54),"205165").rotation.y=i*.084
  detail(Vector3(x,.089,-.087),Vector3(.018,.013,.53),GOLD).rotation.y=i*.084
  for j in 5:
   band(Vector3(x,.071,-.31+j*.096),.02,.02,.024,LIGHT,true)
  var talon=band(Vector3(.062*i,.159,-.25),.029,.002,.21,TRIM)
  talon.rotation=Vector3(-.38,0,-.18*i)
  detail(Vector3(x,-.012,.12),Vector3(.095,.17,.155),"216572").rotation.z=-.33*i
  for j in 4:
   detail(Vector3(.115*i,.041,.04+j*.047),Vector3(.062,.045,.035),GOLD).rotation.z=-.41*i
 core=band(Vector3(0,.182,-.27),.046,0,.12,LIGHT,true)
 core.rotation.x=0
 for i in 3:
  var jewel=detail(Vector3(0,.15,.18-i*.119),Vector3(.055,.023,.055),LIGHT,true)
  jewel.rotation.y=PI/4
  gems.append(jewel)

func _process(_dt):
 var time=Time.get_ticks_msec()*.002
 core.rotation.y=time
 core.position.y=.191+.014*sin(time*2)
 for i in gems.size(): gems[i].position.y=.151-.012*i+.005*sin(time+i)

var lineage=-1
var ornaments=[]
const COLORS=[Color("ffe696"),Color("79ffc2"),Color("ff9451")]
func style(a,clock):
 if lineage!=a.lineage:
  lineage=a.lineage
  if ornaments.is_empty():
   # Each lineage has a different ornament silhouette in the first-person view.
   for j in 3:
    var group=Node3D.new()
    add_child(group)
    ornaments.append(group)
   var halo=TorusMesh.new()
   halo.inner_radius=.086
   halo.outer_radius=.1
   var n=piece(halo,Vector3(0,.195,-.269),"ffbf50")
   n.rotation.x=1.05
   n.reparent(ornaments[0],false)
   for side in [-1,1]:
    for j in 3:
     var leaf=band(Vector3(side*(.092+.022*j),.128,-.26+.098*j),.041,.001,.215,"63d6a2")
     leaf.rotation=Vector3(-.82,0,-side*.56)
     leaf.reparent(ornaments[1],false)
     var plate=detail(Vector3(side*.103,.096,-.25+.135*j),Vector3(.063,.079,.105),"bd6639")
     plate.rotation.z=side*-.39
     plate.reparent(ornaments[2],false)
  for j in 3: ornaments[j].visible=j==lineage
  scale=[Vector3.ONE,Vector3(.89,1.,1.07),Vector3(1.17,1.,.96)][lineage]
  core.material_override.albedo_color=COLORS[lineage]
 for j in 3:
  var jewel=gems[j]
  jewel.visible=j<preload("res://.tmp/reuse/original/shooter.gd").threshold(a)
  jewel.material_override.albedo_color=COLORS[lineage] if j<a.charge or a.proc_until>clock else Color("406077")
