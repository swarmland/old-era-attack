from pathlib import Path
p=Path('arc.gd')
s=p.read_text().replace('var props=[]','''var props=[]
var carried=[]
var vertex_count=0
var grip_start=0''').replace('func triangle(a,b,c,color):','func triangle(a,b,c,color):\n vertex_count+=3').replace('func smooth_band(a,b,c,d,last_left,next_right,color):','func smooth_band(a,b,c,d,last_left,next_right,color):\n vertex_count+=6').replace('func gun(long,held=false,index=-1):\n var end=TIPS[int(long) if index<0 else index]','func gun(index):\n var long=index in [1,8]\n var end=TIPS[index]').replace(' if held: return',' grip_start=vertex_count').replace(' trim(0,-.13,.15,.05,.13,.12,LEATHER)',' trim(0,-.13,.15,.05,.13,.12,LEATHER)\n grip_start=vertex_count')
s=s.replace('var n=6 if flash else 24','var n=8 if flash else 40')
a=s.index(' shell(Vector3.ZERO,[[.29,.066')
b=s.index('func geometry(index):')
s=s[:a]+''' grip_start=vertex_count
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

''' +s[b:]
s=s.replace('func geometry(index):\n surf=', 'func geometry(index):\n vertex_count=0\n grip_start=0\n surf=').replace('else: gun(index in [1,8],false,index)','else: gun(index)')
s=s.replace('func _ready():','''# SurfaceTool indexes vertices in first-use order. Cut the mesh at the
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

func _ready():''').replace('  prop.material_override=paint','  carried.append(carried_mesh(data))\n  prop.material_override=paint')
p.write_text(s)
