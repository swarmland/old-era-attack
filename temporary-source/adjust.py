p='world.gd'
s=open(p).read().replace('energy=.62','energy=.46').replace('energy=1.22','energy=.72').replace('Color("3097aa")','Color("1b7188")').replace('Color("81ac58")','Color("689849")').replace('Color("d3af75")','Color("ba905c")').replace('Color("c9ad78")','Color("bf9a6f")').replace('["dcb77e","c59e64"]','["c59c67","b08b55"]').replace('["90b958","739e50","a7c965"]','["79a550","618d47","9ab952"]')
s=s.replace('  if not n.visible: continue','''  if not menu and me%4==2 and sim.solid(b):
   var eye = Vector2(cam.position.x,cam.position.z)
   var nearest = Geometry2D.get_closest_point_to_segment(b.p,eye,sim.u[me].p)
   if nearest.distance_to(b.p)<b.r+.45: n.visible=false
  if not n.visible: continue''')
open(p,'w').write(s)
p='game.gd'
s=open(p).read().replace(',"unreliable_ordered",2',',"reliable",2').replace('Vector3(-25+sin(elapsed*.12)*1.6,10,9)','Vector3(-23+sin(elapsed*.12)*1.1,11,10)').replace('Vector3(-38,3.4,5)','Vector3(-38,3.95,5)').replace('var pitch = -.24','var pitch = -.24').replace('else -.38','else -.26')
s=s.replace('var distance = 1.62','var distance = 1.62').replace('else 6.)','else wizard_offset())').replace('cos(yaw))*6','cos(yaw))*wizard_offset()').replace('func aim_point():','''func wizard_offset():
 return clampf(1.88/maxf(.01,-tan(pitch)),1,6)

func aim_point():''')
open(p,'w').write(s)
p='match.gd'
s=open(p).read().replace(' var center = Vector3(b.p.x,0,b.p.y)\n ','').replace(' if clock>=income:', ''' # After three minutes the exposed citadels decay, forcing a final hunt.
 if clock>=180:
  for b in u.values():
   if b.k in ["tower","palace"]: b.hp=maxf(0,b.hp-14*dt)
 if clock>=income:''').replace('if a.hp<=0: return\n if i==10:', 'if a.hp<=0: return\n if i==10:')
s=s.replace('if a.t<2 and not has(1-a.t,"palace") and not player and a.k!="king": dest=u[7-4*a.t].p','''if a.t<2 and not has(1-a.t,"palace") and not player and a.k!="king":
   dest=u[7-4*a.t].p
   if clock>270 and a.k not in BASES: speed*=1.4''')
s=s.replace('var score = d-', 'var score = d-(25 if b.k=="king" and clock>270 else 0)-')
open(p,'w').write(s)
