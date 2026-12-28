from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('arc',('const TIPS=[-.77,-1.09]','const TIPS=[-.77,-1.09,0.,0.,-.39,-.9,0.,-.65,-.98]'),('func gun(long,held=false):\n var end=TIPS[int(long)]\n var panel=WINE if long else ENAMEL','''func gun(long,held=false,index=-1):
 var end=TIPS[int(long) if index<0 else index]
 var panel={5:"44534c",7:"70428f",8:"387591"}.get(index,WINE if long else ENAMEL)
 if index==5:
  trim(0,-.16,.1,.16,.14,.25,INK,24)
  for z in [.1,-.115]: trim(0,-.16,z,.17,.148,.028,BRASS,24)
  for i in 6: trim(0,.02,-.53-i*.045,.074,.074,.021,DARK,14)
 if index==8:
  for side in [-1,1]: trim(side*.067,.04,-.35,.021,.022,.48,"69cfff",8)'''),('func orb(flash):\n var c=PRISM if flash else EMBER','''func sidearm():
 shell(Vector3.ZERO,[[.16,.055,.07,0],[.12,.062,.08,0],[-.32,.056,.072,0],[-.38,.042,.05,0]],INK)
 trim(0,.014,.08,.059,.059,.4,WINE)
 for i in 5: trim(0,.01,.12-i*.03,.064,.069,.01,BRASS)
 trim(0,.014,-.34,.051,.051,.06,BRASS,16)
 trim(0,.076,-.29,.008,.014,.024,RUNE)
 trim(0,-.13,.15,.05,.13,.12,LEATHER)
 shell(Vector3.ZERO,[[.45,.079,.07,-.29],[.16,.09,.08,-.16],[.04,.09,.08,-.13]],LEATHER,14)
 for i in 4: trim(0,-.09-.038*i,.084,.076,.021,.109,DARK,12)
 trim(0,-.195,.27,.098,.087,.05,BRASS,16)

func orb(flash,smoke=false):
 var c="85b5be" if smoke else (PRISM if flash else EMBER)'''),(' for index in 4:\n  surf=', ' for index in FPS.NAMES.size():\n  surf='),('  if index<2: gun(index==1)\n  else: orb(index==3)','''  if index==4: sidearm()
  elif index in FPS.Gear.BOMBS: orb(index==3,index==6)
  else: gun(index in [1,8],false,index)'''),(' for i in props.size(): props[i].visible=i==a.weapon',''' var progress=1.-a.drawing/FPS.DRAW_TIME
 var outgoing=progress<.43 and previous_slot>=0
 var held=previous_slot if outgoing else a.weapon
 for i in props.size(): props[i].visible=i==held'''),(' if previous_slot!=a.weapon:\n  draw=a.drawing/FPS.DRAW_TIME',' if not outgoing and previous_slot!=a.weapon:'),(' draw=lerpf(draw,a.drawing/FPS.DRAW_TIME,1.-exp(-35.*dt))\n var change=smoothstep(.0,1.,draw)',''' var change=smoothstep(0.,.43,progress) if outgoing else 1.-smoothstep(.43,1.,progress)
 var release=1.-smoothstep(0.,.16,clock-a.get("throw_at",-1.))
 var gun_equipped=not held in FPS.Gear.BOMBS'''),('if a.weapon<2 and age>=0.', 'if gun_equipped and age>=0. and a.drawing<=0.'),('if a.weapon<2 else Vector3','if gun_equipped else Vector3'),(' offset=offset.lerp(',''' if held==4: offset=Vector3(.21,-.2,-.58)
 if not gun_equipped: offset+=Vector3(-.12,.18,-.25)*release
 offset=offset.lerp('''),('TIPS[a.weapon]','TIPS[held]'))
