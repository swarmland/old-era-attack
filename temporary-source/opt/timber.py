from pathlib import Path
p=Path('architecture.gd')
s=p.read_text()
i=s.index('func scaffold(')
j=s.index('static func construction',i)
s=s[:i]+'''# Hewn oak with eased edges. Local board coordinates keep the grain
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
 for i in range(1,7):
  faces.append([OAK,start,start+i+1,start+i,0])
  faces.append([OAK,start+8,start+8+i,start+9+i,0])

func scaffold(lifts):
 for x in [-2.,0.,2.]:
  for z in [-2.,2.]:
   var foot=Vector3(x,0.,z)
   timber(foot,foot+Vector3.UP*(lifts*1.44+.57+.07*sin(x+z)),.128,.127)
   box("a99385",x,0.,z,.32,.135,.3)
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
   timber(Vector3(side*2.,y-.12,-2.18),Vector3(side*2.,y-.12,2.18),.106,.109)
   for x in [-2.,0.,2.]:
    for loop in 4: box("bc9367",x,y+.075+loop*.027,z,.15,.023,.154)
 # Access at the side keeps the entrance clear.
 var height=lifts*1.44+.39
 for x in [1.12,1.57]: timber(Vector3(x,0.,2.94),Vector3(x,height,2.32),.064,.082)
 for i in range(1,int(height/.295)):
  var y=i*.295
  var z=2.94-.62*y/height
  timber(Vector3(1.09,y,z),Vector3(1.6,y,z),.054,.064)
 return [points,faces,shade]

'''+s[j:]
s=s.replace('   works.set_shader_parameter("noise_map",node.mesh.surface_get_material(0).get_shader_parameter("noise_map"))','''   var source=node.mesh.surface_get_material(0)
   for key in ["noise_map","blocks_diff","blocks_nor_gl","planks_diff","planks_nor_gl"]:
    works.set_shader_parameter(key,source.get_shader_parameter(key))''').replace('  timber.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF','  timber.visibility_range_end=126.').replace(' timber.visible=true',' timber.visible=true\n timber.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if detail>=2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF')
p.write_text(s)
p=Path('world.gd')
s=p.read_text().replace(' if k=="wall": return 0.',' if k.begins_with("scaffold") and key not in ["353534","a99385"]: return .6\n if k=="wall": return 0.').replace('if k in Architecture.HALLS or k=="palace":','if k in Architecture.HALLS or k=="palace" or k.begins_with("scaffold"):')
p.write_text(s)
