extends MeshInstance3D

# One surface per accessory, in hand space. UV.x outside the crest selects metal.
var surface=SurfaceTool.new()

func vertex(p,uv):
 surface.set_uv(uv)
 surface.add_vertex(p)

func band(a,b,c,d,uv):
 for point in [a,b,c,a,c,d]: vertex(point,uv)

func lathe(center,profile,uv):
 for i in 20:
  var u=Vector3(cos(i*TAU/20),0,sin(i*TAU/20))
  var v=u.rotated(Vector3.UP,-TAU/20)
  for j in range(1,profile.size()):
   var a=center+Vector3.UP*profile[j-1].x
   var b=center+Vector3.UP*profile[j].x
   band(a+u*profile[j-1].y,a+v*profile[j-1].y,b+v*profile[j].y,b+u*profile[j].y,uv)

func build(world,team,crest,role,lineage=0):
 if role in ["wizard","tidecaller"]:
  var relics=world.view_model.relics
  mesh=relics.model("tide-staff")
  if mesh:
   material_override=relics.finish("tide-staff",0,world.view_model.COLORS[0])
   surface=null
   return
 if role=="shooter":
  mesh=world.view_model.carried[0]
  surface=null
  var finish=ShaderMaterial.new()
  finish.shader=preload("res://render/shaders/arc_carried.gdshader")
  finish.set_shader_parameter("lineage",lineage)
  finish.set_shader_parameter("rune",world.view_model.COLORS[lineage])
  material_override=finish
  return
 surface.begin(Mesh.PRIMITIVE_TRIANGLES)
 var gold=Vector2(2,0)
 var iron=Vector2(3,0)
 var leather=Vector2(4,0)
 if role=="villager":
  # A carpenter's mallet. One shared surface, drawn only while building.
  lathe(Vector3.ZERO,[Vector2(-.16,.001),Vector2(-.15,.029),Vector2(.31,.026)],leather)
  for end in [-1,1]:
   var mid=Vector3.UP*.29
   for i in 10:
    var a=Vector3.UP.rotated(Vector3.BACK,TAU*i/10.)*.086
    var b=a.rotated(Vector3.BACK,TAU/10.)
    var far=mid+Vector3.BACK*.13*end
    band(mid+a,mid+b,far+b,far+a,Vector2(7.,0.))
    for p in [far,far+a,far+b]: vertex(p,Vector2(7.,0.))
    var band_start=mid+Vector3.BACK*.081*end
    var band_end=mid+Vector3.BACK*.099*end
    band(band_start+a*1.04,band_start+b*1.04,band_end+b*1.04,band_end+a*1.04,iron)
 elif role in ["wizard","archon","geomancer","stormbinder","tidecaller"]:
  lathe(Vector3.ZERO,[Vector2(-1.,.014),Vector2(-.95,.026),Vector2(.56,.019),Vector2(.69,.041)],leather)
  for h in [-.97,-.22,.16,.51,.63]:
   lathe(Vector3.UP*h,[Vector2(-.034,.021),Vector2(-.012,.038),Vector2(.011,.036),Vector2(.024,.021)],gold)
  # Twist the archon's filigree, square the geomancer's cage and branch the sage's crown.
  var count={"archon":3,"geomancer":4,"stormbinder":6}.get(role,5)
  for i in count:
   var radial=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/count)
   var tangent=radial.cross(Vector3.UP)
   for j in 14:
    var t=j/14.
    var u=(j+1)/14.
    var a=Vector3.UP*(.65+.38*t)+radial*(.03+.104*sin(PI*t))
    var b=Vector3.UP*(.65+.38*u)+radial*(.03+.104*sin(PI*u))
    if role=="archon":
     a=a.rotated(Vector3.UP,t*2.6)
     b=b.rotated(Vector3.UP,u*2.6)
    elif role=="geomancer":
     a=Vector3.UP*(.65+.38*t)+radial*(.034+.124*(1.-abs(2.*t-1.)))
     b=Vector3.UP*(.65+.38*u)+radial*(.034+.124*(1.-abs(2.*u-1.)))
    elif role=="stormbinder":
     a+=radial*t*t*.136+Vector3.UP*t*.078
     b+=radial*u*u*.136+Vector3.UP*u*.078
    if j in [2,7,12]:
     lathe(a,[Vector2(-.026,.002),Vector2(0,.025),Vector2(.026,.002)],iron if j==7 else gold)
    for side in [-1,1]:
     band(a+tangent*.036*(1.-t)*side,b+tangent*.036*(1.-u)*side,b+radial*.028,a+radial*.028,gold)
  lathe(Vector3.UP*.84,[Vector2(-.146,0),Vector2(-.04,.079),Vector2(.02,.083),Vector2(.14,0)],Vector2(5,0))
 elif role=="archer":
  for side in [-1,1]:
   for j in 25:
    var t=j/25.
    var u=(j+1)/25.
    var a=Vector3(0,t*.77*side,-.25*t*t+.045*sin(8*t))
    var b=Vector3(0,u*.77*side,-.25*u*u+.045*sin(8*u))
    for k in 8:
     var r=Vector3.RIGHT.rotated(Vector3.UP,k*PI/4)
     var v=r.rotated(Vector3.UP,PI/4)
     band(a+r*(.024-.014*t),a+v*(.024-.014*t),b+v*(.024-.014*u),b+r*(.024-.014*u),gold if j%9==0 else leather)
  lathe(Vector3(0,0,-.205),[Vector2(-.77,.001),Vector2(.77,.001)],iron)
 elif crest:
  lathe(Vector3.ZERO,[Vector2(-.104,.017),Vector2(.104,.017)],leather)
  for side in [-1,1]:
   for i in 8:
    var a=Vector3.UP.rotated(Vector3.BACK,i*PI/4)*.017
    var b=a.rotated(Vector3.BACK,PI/4)
    var start=Vector3.UP*.094*side
    var end=start+Vector3.BACK*.172
    band(start+a,start+b,end+b,end+a,iron)
  var rows=[Vector2(.386,.0001),Vector2(.366,.148),Vector2(.34,.296),Vector2(.24,.309),Vector2(.06,.298),
   Vector2(-.105,.266),Vector2(-.236,.206),Vector2(-.362,.117),Vector2(-.47,.001)]
  var previous=[]
  for row in rows:
   var ring=[]
   for i in 41:
    var x=(i/20.-1.)*row.y
    var p=Vector3(x,row.x,.184-.98*x*x)
    ring.append(p)
    if previous and i>0:
     var depth=Vector3.BACK*.027
     band(previous[i-1]-depth,ring[i-1]-depth,p-depth,previous[i]-depth,Vector2(7,0))
     for q in [previous[i-1],previous[i],p,previous[i-1],p,ring[i-1]]:
      vertex(q,Vector2(.5+q.x/.62,(.31-q.y)/.618))
   previous=ring
  for side in [-1,1]:
   for j in range(1,rows.size()):
    var a=rows[j-1]
    var b=rows[j]
    var ra=Vector3(side*a.y,a.x,.184-.98*a.y*a.y)
    var rb=Vector3(side*b.y,b.x,.184-.98*b.y*b.y)
    var inner_a=Vector3(ra.x*.921,ra.y*.921,.202-.98*pow(ra.x*.921,2))
    var inner_b=Vector3(rb.x*.921,rb.y*.921,.202-.98*pow(rb.x*.921,2))
    band(ra,rb,inner_b,inner_a,gold)
    band(inner_a,inner_b,inner_b-Vector3.BACK*.038,inner_a-Vector3.BACK*.038,iron)
    band(ra,rb,rb-Vector3.BACK*.037,ra-Vector3.BACK*.037,iron)
    var lining_a=ra-Vector3.BACK*.037
    var lining_b=rb-Vector3.BACK*.037
    band(lining_a,lining_b,inner_b-Vector3.BACK*.053,inner_a-Vector3.BACK*.053,iron)
    var center=ra.lerp(inner_a,.61)
    lathe(center,[Vector2(-.01,0),Vector2(0,.011),Vector2(.01,0)],gold)
 else:
  lathe(Vector3.ZERO,[Vector2(-.151,0),Vector2(-.124,.043),Vector2(-.095,.024),Vector2(-.083,.02)],gold)
  lathe(Vector3.ZERO,[Vector2(-.093,.022),Vector2(.115,.021)],leather)
  lathe(Vector3.ZERO,[Vector2(.085,.023),Vector2(.116,.035),Vector2(.151,.031),Vector2(.18,.008)],gold)
  for side in [-1,1]:
   for j in 14:
    var a=j*.011
    var b=a+.011
    var p=Vector3(a*side,.126-a*a*1.53,0)
    var q=Vector3(b*side,.126-b*b*1.53,0)
    for k in 8:
     var u=Vector3.UP.rotated(Vector3.RIGHT,k*TAU/8)
     var v=u.rotated(Vector3.RIGHT,TAU/8)
     band(p+u*(.026-.09*a),q+u*(.026-.09*b),q+v*(.026-.09*b),p+v*(.026-.09*a),gold)
   var profile=[Vector2(.134,.046),Vector2(.211,.049),Vector2(.842,.024),Vector2(1.02,0)]
   if role=="reaver":
    profile=[Vector2(.134,.037),Vector2(.32,.058),Vector2(.78,.072),Vector2(.89,.009)]
   if role in ["warden","stonewarden"]:
    profile=[Vector2(.134,.053),Vector2(.21,.064),Vector2(.65,.067),Vector2(.79,0)]
   if role in ["sun_knight","king"]:
    profile=[Vector2(.134,.04),Vector2(.285,.033),Vector2(.38,.046),Vector2(1.04,0)]
   for j in range(1,profile.size()):
    var a=profile[j-1]
    var b=profile[j]
    for face in [-1,1]:
     var line=Vector3(0,0,.011*face)
     var edge_a=Vector3(a.y*side,a.x,0)
     var edge_b=Vector3(b.y*side,b.x,0)
     var mid_a=Vector3(0,a.x,0)+line
     var mid_b=Vector3(0,b.x,0)+line
     for k in 4:
      var levels=[0.,.16,.25,.79,1.]
      var color=[iron,gold if role!="soldier" else iron,Vector2(6.,0.),iron][k]
      var bevel=line*.31 if k==3 else Vector3.ZERO
      band(mid_a.lerp(edge_a,levels[k])+bevel,mid_a.lerp(edge_a,levels[k+1]),mid_b.lerp(edge_b,levels[k+1]),mid_b.lerp(edge_b,levels[k])+bevel,color)
 surface.generate_normals()
 surface.index()
 mesh=surface.commit()
 surface=null
 var mat=ShaderMaterial.new()
 mat.shader=preload("res://render/shaders/regalia.gdshader")
 if crest:
  if not world.lion_texture: world.lion_texture=world.Surfaces.read("res://art/champions/sea_lion.png")
  mat.set_shader_parameter("lion",world.lion_texture)
 mat.set_shader_parameter("stone",Color({"archon":"66ffc4","stormbinder":"bd7aff","geomancer":"ff733c"}.get(role,"57dafa")))
 mat.set_shader_parameter("ember",team==1)
 material_override=mat
