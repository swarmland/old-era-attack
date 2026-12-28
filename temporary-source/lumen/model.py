from pathlib import Path
s=Path('.tmp/lumen/old.gd').read_text()
s=s.replace('const DARK="182433"','const DARK="223346"').replace('const BRASS="bb7640"','const BRASS="b67435"').replace('const ENAMEL="20516a"','const ENAMEL="125372"').replace('const LEATHER="63382a"','''const LEATHER="49291f"
const WINE="672436"
const LENS="204878"
const EMBER="ff7435"
const PRISM="96ebff"
# Surface codes in UV.x let the glass, leather and metal share one draw.
const FINISH={BRASS:1,EDGE:2,ENAMEL:3,WINE:3,RUNE:4,LEATHER:5,LENS:6,EMBER:7,PRISM:8}''')
s=s.replace(' if dye==RUNE: color.a=.25',' surf.set_uv(Vector2(FINISH.get(dye,0),0))')
s=s.replace(' var panel="643846"',' var panel=WINE')
s=s.replace(' trim(0,.111,.135', ''' # Inset enamel spine and scalloped gilt frame.
 shell(Vector3.ZERO,[[.38,.037,.012,.056],[.266,.071,.015,.081],[.205,.073,.014,.102],[.125,.054,.012,.111]],panel)
 for side in [-1,1]:
  shell(Vector3(side*.063,0,0),[[.333,.002,.003,.052],[.263,.006,.006,.088],[.19,.006,.006,.115],[.14,.003,.003,.121]],BRASS)
  trim(side*.081,.079,.135,.004,.004,.325,EDGE,8)
  for z in [.195,.142,-.159,-.255]:
   trim(side*.074,.088,z,.009,.009,.012,INK,12)
  for i in 5:
   trim(side*.103,.009,.106-i*.045,.003,.016,.009,RUNE)
 # A gilded four-point seal set into the back of the housing.
 for ring in [[.218,.043,INK],[.226,.037,BRASS],[.232,.03,panel],[.237,.018,EDGE],[.24,.013,RUNE]]:
  trim(0,.054,ring[0],ring[1],ring[1]*1.31,.009,ring[2],4)
 trim(0,.111,.135''')
s=s.replace('for i in 9: trim(0,.126,.121-i*.04,.044,.006,.017,DARK)','''for i in 9:
  trim(0,.126,.121-i*.04,.044,.006,.017,DARK)
  trim(0,.133,.12-i*.04,.009,.001,.013,BRASS if i%3 else RUNE)''')
a=s.index('  trim(0,.172,.206')
b=s.index('func _ready():')
s=s[:a]+'''  var barrel=Vector3(0,.181,0)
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
 gauntlet()

func gauntlet():
 # Taper from the cuff toward four separately curled fingers.
 shell(Vector3.ZERO,[[.16,.091,.081,-.385],[-.13,.086,.092,-.218],[-.29,.096,.079,-.141],[-.46,.081,.062,-.092]],LEATHER,18)
 shell(Vector3(-.06,0,0),[[.095,.092,.09,-.37],[-.127,.089,.093,-.212],[-.206,.085,.078,-.168]],DARK,14)
 for z in [-.143,-.189]:
  trim(-.06,-.20-(z+.143)*.61,z,.094,.095,.018,BRASS,16)
 shell(Vector3(-.084,0,0),[[-.16,.041,.048,-.194],[-.226,.061,.064,-.12],[-.32,.058,.067,-.079],[-.44,.019,.043,-.08]],LEATHER,16)
 for i in 4:
  var y=-.064+.012*i
  var z=-.255-i*.045
  trim(-.094,y,z,.042,.064,.044,LEATHER,14)
  trim(-.119,y,z-.003,.024,.043,.038,DARK,10)
  trim(-.124,y+.005,z-.009,.021,.031,.02,BRASS,10)
 shell(Vector3(-.092,0,0),[[-.207,.027,.031,-.094],[-.262,.039,.045,-.023],[-.356,.029,.032,.024],[-.393,.018,.023,.033],[-.402,.003,.008,.036]],LEATHER,16)
 trim(-.093,.025,-.351,.032,.034,.012,BRASS,16)

func orb(flash):
 var c=PRISM if flash else EMBER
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
 for ring in [[.14,.044,INK],[.147,.038,BRASS],[.152,.03,DARK],[.156,.017,c]]:
  trim(0,0,ring[0],ring[1],ring[1]*1.13,.012,ring[2],n)
 shell(Vector3.ZERO,[[.29,.066,.055,-.28],[.13,.089,.076,-.197],[0,.105,.075,-.149],[-.116,.059,.043,-.142]],LEATHER,16)
 for i in 4:
  var y=-.12+i*.043
  var x=-.104+.006*absf(i-2.)
  shell(Vector3(x,y,0),[[.126,.006,.007,-.017],[.1,.029,.021,-.009],[.04,.037,.024,0],[-.031,.029,.021,0],[-.078,.009,.014,0]],LEATHER,14)
  trim(x-.018,y,.065,.023,.021,.054,DARK,10)
  trim(x-.02,y,.053,.024,.019,.008,BRASS,10)

'''+s[b:]
s=s.replace('var impulse=1.-smoothstep(.0,.16,clock-a.shot_at)','var impulse=1.-smoothstep(.0,.16,clock-a.shot_at) if a.weapon<2 and clock>=a.shot_at else 0.')
s=s.replace('Vector3(.305,-.294,-.755)','Vector3(.322,-.277,-.798)').replace('Vector3(.115,-.213,-.94)','Vector3(.035,-.221,-.957)').replace('lerpf(.204,.081,focus)','lerpf(.19,.024,focus)')
s=s.replace(' position=offset',''' var breath=sin(clock*1.85)*(.0035-.003*focus)*(1.-minf(stride,1.))
 position=offset+Vector3(0.,breath,0.)''')
s=s.replace(' paint.set_shader_parameter("rune"', ''' paint.set_shader_parameter("flare",impulse*impulse)
 paint.set_shader_parameter("charge",float(a.charge)/FPS.threshold(a))
 paint.set_shader_parameter("rune"''')
Path('arc.gd').write_text(s)
