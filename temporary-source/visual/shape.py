from pathlib import Path
p=Path("arc.gd")
s=p.read_text().replace('const DARK="223346"','const DARK="293340"').replace('const INK="0f141b"','const INK="161b22"').replace('const ENAMEL="125372"','const ENAMEL="164465"').replace('const FINISH={','const FINISH={"44534c":3,"70428f":3,"387591":3,"85b5be":10,')
s=s.replace('func shell(center,profile,dye,roundness=0):','''# Cut back both end faces to leave a narrow bevel for grazing highlights.
func eased(row,amount,inset):
 return [row[0]+amount,row[1]-inset,row[2]-inset,row[3]]

func shell(center,profile,dye,roundness=0):
 var start=profile[0]
 var end=profile[-1]
 var cut=minf(.0038,minf(start[1],start[2])*.09)
 cut=minf(cut,minf(end[1],end[2])*.09)
 cut=minf(cut,minf(start[0]-profile[1][0],profile[-2][0]-end[0])*.24)
 if cut>.00091 and dye not in [LENS,RUNE,LEATHER,EMBER,PRISM]:
  profile=[eased(start,0.,cut),eased(start,-cut,0.)]+profile.slice(1,-1)+[eased(end,cut,0.),eased(end,0.,cut)]''')
s=s.replace('for z in [.1,-.115]: trim(0,-.16,z,.17,.148,.028,BRASS,24)','''for z in [.105,-.116]: trim(0,-.16,z,.17,.148,.027,BRASS,32)
  for i in 16:
   var rib=Vector2.from_angle(TAU*i/16)
   trim(.163*rib.x,-.16+.142*rib.y,.079,.006,.005,.194,DARK,8)
  for step in [[.108,.125,INK],[.112,.116,panel],[.116,.064,BRASS],[.12,.057,DARK],[.124,.029,RUNE]]:
   trim(0,-.16,step[0],step[1],step[1]*.9,.006,step[2],32)''')
s=s.replace(' if index==8:\n  for side', ''' if index==7:
  for side in [-1,1]:
   for i in 3:
    var z=-.13+i*.082
    shell(Vector3(side*.093,.064,z),[[.035,.012,.009,0],[.0,.017,.048,.007],[-.05,.006,.011,.063]],BRASS)
    trim(side*.093,.084,z+.017,.018,.012,.041,RUNE,12)
 if index==8:
  for side''')
s=s.replace('if long:\n  var barrel=', '''if long:
  if index==8:
   for i in 8:
    var spike=Vector2.from_angle(TAU*i/8)*.094
    trim(spike.x,.181+spike.y,.218,.012,.012,.078,PRISM,6)
  var barrel=''')
s=s.replace(' if held: return',''' # The inlaid ribbons follow the curved shoulder of the painted housing.
 for side in [-1,1]:
  for i in 6:
   var z=.12-.049*i
   trim(side*.077,.085,z,.007,.007,.008,BRASS,10)
  shell(Vector3(side*.079,0,0),[[.398,.004,.016,-.055],[.288,.009,.037,-.032],[.222,.01,.042,-.011]],LEATHER)
  shell(Vector3(side*.081,0,0),[[.398,.004,.004,-.038],[.288,.009,.004,.005],[.222,.01,.004,.031]],BRASS)
 if held: return''')
s=s.replace('  shell(origin,[[-.068', '''  # Embossed seams on the bracer plates.
  for j in range(3,11):
   var edge=Vector2.from_angle(TAU*(j+.5)/20)
   var emboss=origin+Vector3(edge.x*(r-.001),edge.y*(r-.001)+.013,-.017)
   shell(emboss,[[0,.002,.002,0],[-.04,.001,.001,.028]],EDGE,6)
  shell(origin,[[-.068''')
s=s.replace(' trim(-.093,.025,-.351,.032,.034,.012,BRASS,16)',''' trim(-.093,.025,-.351,.032,.034,.012,BRASS,16)
 # Raised leather piping and articulated plates across the glove.
 for i in 3:
  var origin=Vector3(-.129+i*.007,-.027+.012*i,-.254-.036*i)
  shell(origin,[[0,.009,.014,0],[-.012,.01,.02,.01],[-.03,.005,.012,.018]],DARK,12)
  trim(origin.x-.008,origin.y+.016,origin.z-.005,.003,.004,.018,BRASS,8)''')
s=s.replace(' trim(0,.014,.08,.059,.059,.4,WINE)', ''' shell(Vector3.ZERO,[[.134,.042,.013,.074],[.076,.051,.018,.076],[-.282,.044,.012,.069],[-.36,.03,.006,.057]],WINE)
 for side in [-1,1]:
  trim(side*.036,.089,.119,.003,.003,.412,BRASS,8)
  trim(side*.058,.005,-.008,.007,.041,.286,WINE)
  for y in [-.033,.043]: trim(side*.065,y,-.009,.002,.002,.271,BRASS,8)
  for i in 6: trim(side*.062,.0,.15-i*.021,.004,.037,.007,DARK)
 for mark in [[.163,.049,DARK],[.167,.042,BRASS],[.17,.038,INK],[.173,.027,WINE],[.176,.014,EDGE],[.179,.009,RUNE]]:
  trim(0,.008,mark[0],mark[1],mark[1],.007,mark[2],12)''')
s=s.replace('trim(0,.01,.12-i*.03,.064,.069,.01,BRASS)','trim(0,.092,.114-i*.03,.016,.003,.009,BRASS)').replace(' trim(0,-.195,.27,.098,.087,.05,BRASS,16)',''' shell(Vector3(-.054,0,0),[[.225,.024,.023,-.14],[.162,.039,.041,-.074],[.067,.032,.035,-.048],[.014,.009,.016,-.046]],LEATHER,20)
 for i in 3:
  trim(-.077,-.071,.164-i*.024,.021,.029,.019,DARK,12)
 trim(0,-.195,.27,.098,.087,.05,BRASS,24)
 trim(0,-.206,.292,.095,.085,.022,DARK,24)''')
s=s.replace(' for ring in [[.14', ''' for j in 12:
  var d=Vector2.from_angle(TAU*(j+.5)/12)
  var mount=Vector3(.07*d.x,.086*d.y,.089)
  shell(mount,[[.043,.003,.004,-.036*d.y],[.016,.009,.01,-.017*d.y],[-.014,.002,.004,0]],BRASS,8)
 for ring in [[.14''')
s=s.replace('  trim(x-.02,y,.053,.024,.019,.008,BRASS,10)','''  trim(x-.02,y,.053,.024,.019,.008,BRASS,10)
  for k in 3:
   trim(x-.025,y+.001,.105-k*.012,.006,.015,.005,LEATHER,10)
 shell(Vector3(.078,0,0),[[.183,.026,.029,-.133],[.148,.037,.038,-.088],[.106,.039,.04,-.045],[.074,.021,.028,-.021]],LEATHER,18)
 trim(.089,-.056,.126,.032,.033,.024,DARK,16)
 trim(.089,-.056,.117,.034,.035,.005,BRASS,16)''')
s=s.replace('func _ready():\n paint.shader=preload("res://arc.gdshader")\n for index in FPS.NAMES.size():\n  surf=SurfaceTool.new()\n  surf.begin(Mesh.PRIMITIVE_TRIANGLES)\n  if index==4: sidearm()\n  elif index in FPS.Gear.BOMBS: orb(index==3,index==6)\n  else: gun(index in [1,8],false,index)\n  surf.index()','''func geometry(index):
 surf=SurfaceTool.new()
 surf.begin(Mesh.PRIMITIVE_TRIANGLES)
 if index==4: sidearm()
 elif index in FPS.Gear.BOMBS: orb(index==3,index==6)
 else: gun(index in [1,8],false,index)
 surf.index()
 return surf.commit_to_arrays()

func _ready():
 paint.shader=preload("res://arc.gdshader")
 for index in FPS.NAMES.size():''').replace('  prop.mesh=surf.commit()', '''  prop.mesh=ArrayMesh.new()
  prop.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,geometry(index))''')
p.write_text(s)
