from pathlib import Path
p=Path("landscape.gd")
s=p.read_text().replace('Vector3(106,3.2,60)','Vector3(212,3.2,122)').replace('in 155:', 'in 310:').replace('i>103','i>207').replace('rangef(-53,53)','rangef(-106,106)').replace('rangef(29.8,34)','rangef(60.8,65)').replace('rangef(53.4,56)','rangef(106.4,110)').replace('rangef(-29,29)','rangef(-60,60)').replace('absf(p.x)>53','absf(p.x)>106').replace('side*54.6','side*107.6').replace('59.5+7.2','112.5+7.2').replace('73.9*side','126.9*side').replace('(58+80*t)','(135+72*t)').replace('(37+80*t)','(84+75*t)').replace('rangef(-29.,29.)','rangef(-60.,60.)').replace('rangef(-52.,52.)','rangef(-105.,105.)').replace('rangef(-29.5,29.5)','rangef(-60.,60.)').replace('rangef(-28.,28.)','rangef(-59.,59.)').replace('rangef(-50.,50.)','rangef(-102.,102.)').replace('rangef(-53,48)','rangef(-104,104)').replace('/53.,absf(ray.y)/30.', '/106.,absf(ray.y)/61.').replace('rangef(-30.,30.)','rangef(-66.,66.)').replace('p.x)-41','p.x)-86').replace('p.x)<41.','p.x)<88.').replace('p.x)<35.', 'p.x)<69.').replace('in 6800:', 'in 19200:').replace('in 14200:', 'in 20600:').replace('in 290:', 'in 640:').replace('in 180:', 'in 330:').replace('in 46:', 'in 95:').replace('in 216:', 'in 400:')
s=s.replace(' outer_wards(scenery)',''' outer_wards(scenery)
 # The open centre of the front curtain is occupied by the gate tower.
 for side in [-1,1]:
  for z in [-6,6]:
   add_scenery(scenery,"curtain2",Vector3(74*side,-.2,z),Vector3.ONE,-side*PI*.5)
  for z in [-6,0,6]:
   add_scenery(scenery,"curtain2",Vector3(98*side,-.2,z),Vector3.ONE,side*PI*.5)
  for x in [77,83,89,95]:
   for z in [-9,9]:
    add_scenery(scenery,"curtain2",Vector3(x*side,-.2,z),Vector3.ONE,PI if z<0 else 0.)''')
p.write_text(s)
p=Path("world.gd")
s=p.read_text().replace('Image.create(108,62','Image.create(216,124').replace('Vector2(108,62)','Vector2(216,124)').replace('int(b.p.x)+54-w,int(b.p.y)+31+j','int(b.p.x)+108-w,int(b.p.y)+62+j').replace('   if b.job==-2:', '''   if b.has("gate"): node.scale*=Vector3(1.76,1.14,1.76)
   if b.has("royal"): node.scale*=1.36
   if b.job==-2:''')
p.write_text(s)
p=Path("meadow.gdshader")
s=p.read_text().replace('vec2(41.,0.)','vec2(86.,0.)').replace('q.x-41.','q.x-88.').replace('9.,35.,q.x','9.,69.,q.x').replace('31.,35.,q.x','65.,69.,q.x').replace('27.,34.,q.x','61.,68.,q.x')
p.write_text(s)
p=Path("daylight.gdshader")
p.write_text(p.read_text().replace('abs(wp.z)>29.8','abs(wp.z)>60.8'))
p=Path("tactical_map.gd")
s=p.read_text().replace('const EXTENT=Vector2(108,62)','const EXTENT=Vale.EXTENT').replace('Vector2(x,y)/8.','Vector2(x,y)/4.').replace('53.-p.x,30.-p.y','106.-p.x,61.-p.y').replace('p.x<38.', 'p.x<85.').replace('p.x-41.','p.x-86.').replace('p.x<41:', 'p.x<88:').replace('p.x<33 ', 'p.x<67 ').replace(' scale=3.0',' scale=1.5').replace('/108.,(s.y-234.)/62.', '/EXTENT.x,(s.y-234.)/EXTENT.y').replace('Vector2(108*scale+292,62*scale+130)','Vector2(EXTENT.x*scale+292,EXTENT.y*scale+130)').replace('var s=1.52 if expanded else 1.', 'var s=1.16 if expanded else .72')
s=s.replace('   img.set_pixel(x,y,','''   if (absf(p.y-9.)<.57 and absf(p.x-86.)<=12.) or (absf(p.x-98.)<.57 and p.y<=9.) or (absf(p.x-74.)<.57 and p.y<=9. and p.y>=3.): c=Color("e8d2ae")
   img.set_pixel(x,y,''')
s=s.replace('   ring(p,10.5*s,GOLD,1.9)','''   ring(p,10.5*s,GOLD,1.9)
   if b.claim_end>sim.clock: ring(p,13*s,hud.TEAMS[b.owner],2.)''')
p.write_text(s)
p=Path("game.gd")
s=p.read_text().replace('Vector3(-22.4+','Vector3(-69.4+').replace('Vector3(-38,3.3,-5)','Vector3(-85,3.3,-5)').replace('  if e.keycode==KEY_G:', '  if e.keycode==KEY_J:\n   issue(sim.Fort.REINFORCE,Vector2.ZERO)\n   return\n  if e.keycode==KEY_G:')
p.write_text(s)
p=Path("render_review.gd")
s=p.read_text().replace('Vector2(-29.,0)','Vector2(-62.,0)').replace('Vector2(-35.,0)','Vector2(-79.,0)').replace(' await shot("city"',' await shot("court",2,Vector2(-78.,0),-.26,PI*.5)\n await shot("city"')
p.write_text(s)
