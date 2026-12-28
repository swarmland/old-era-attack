s=open('.tmp/old/hud.gd').read()
s=s.replace('func _draw():','''func frame(x,y,w,h):
 var rect=Rect2(x,y,w,h)
 draw_rect(rect.grow(2),Color("07132099"))
 draw_rect(rect,Color("091824ea"))
 draw_rect(rect,Color("b19b6888"),false,1)
 for dx in [0,w]:
  for dy in [0,h]: diamond(x+dx,y+dy,2,GOLD)

func sigil(p,index,c):
 draw_circle(p,24,Color("0b1723"))
 draw_arc(p,22,0,TAU,48,c.darkened(.4),1.6,true)
 draw_arc(p,19,0,TAU,48,c.darkened(.63),1,true)
 draw_set_transform(p)
 match index:
  0,4:
   draw_arc(Vector2(-1,-1),13,.4,4.36,24,c,4,true)
   draw_line(Vector2(-8,8),Vector2(11,-11),c,3,true)
  1,7,13:
   for i in [-9,0]:
    draw_polyline(PackedVector2Array([Vector2(i,-10),Vector2(i+10,0),Vector2(i,10)]),c,4,true)
  2,15:
   draw_polyline(PackedVector2Array([Vector2(0,-12),Vector2(10,-8),Vector2(8,4),Vector2(0,12),Vector2(-8,4),Vector2(-10,-8),Vector2(0,-12)]),c,2.5,true)
   diamond(0,0,5,c)
  3,5,9:
   for j in 8:
    var dir=Vector2.from_angle(j*PI/4.)
    draw_line(dir*7,dir*(15 if j%2==0 else 11),c,2.5,true)
   diamond(0,0,5,c)
  6:
   draw_arc(Vector2.ZERO,9,0,TAU,32,c,2,true)
   for j in 4:
    var dir=Vector2.from_angle(j*PI/2.)
    draw_line(dir*4,dir*15,c,2,true)
  8:
   box(-3,-12,6,24,c)
   box(-12,-3,24,6,c)
  10,12:
   for i in 3:
    draw_colored_polygon(PackedVector2Array([Vector2(-7-i*2,i*6-3),Vector2(0,-13+i*5),Vector2(7+i*2,i*6-3)]),c)
   box(-2,8,4,6,c)
  11:
   for j in 3: box(-12+9*j,-7 if j!=1 else -13,6,17 if j!=1 else 23,c)
  14:
   draw_polyline(PackedVector2Array([Vector2(-12,-2),Vector2(0,-12),Vector2(12,-2)]),c,3,true)
   box(-8,-2,16,12,c)
   box(-2,2,4,8,INK)
 draw_set_transform(Vector2.ZERO)

func _draw():''')
for a in ['map_at.x-4,20,226,126','mid-332,16,664,65','18,19,236,64','18,96,278,398','18,92,259,128','mid-496,bottom-136,992,122']:
 s=s.replace('box('+a+',INK)','frame('+a+')')
s=s.replace('  var w = 65','''  if b.id>=8 and b.hp==b.cap and b.k!="guard": continue
  if b.id<8 and b.t==a.t and r in [1,2] and b.p.distance_to(a.p)<3: continue
  var w = 65''')
s=s.replace('  if b.id<8:\n   var text','''  if b.id==a.id:
   var center=cam.unproject_position(game.world.pos(a.p,.06))
   draw_arc(center,27,.2,PI-.2,28,GOLD,2,true)
   diamond(center.x,center.y+27,4,GOLD)
  if b.id<8:
   var text''')
s=s.replace('   box(0,0,size.x*.21,bottom,INK)\n   box(size.x*.79,0,size.x*.21,bottom,INK)','''   var rad=bottom*.405
   draw_arc(size*.5,rad+size.x*.5,0,TAU,180,Color("06101bdd"),size.x,true)
   draw_arc(size*.5,rad,0,TAU,180,GOLD,2,true)
   for j in 4:
    var v=Vector2.from_angle(j*PI*.5)
    draw_line(size*.5+v*42,size*.5+v*rad,INK,1.5,true)
    for k in 5:
     var h=size*.5+v*(62+k*30)
     draw_line(h-v.orthogonal()*6,h+v.orthogonal()*6,INK,2)''')
a=s.index('  box(x,bottom-120')
b=s.index(' label(mid,bottom-29',a)
s=s[:a]+'''  var hue=[Color("5ce0be"),Color("ff9b53"),Color("6cceff"),Color("eab4ff")][j]
  var ready=a.cd[j]<=0
  var accent=hue if ready else FAINT
  box(x,bottom-125,144,69,accent.darkened(.8))
  box(x,bottom-57,144*(1.-a.cd[j]/sim.TIMES[r][j]),2,accent)
  sigil(Vector2(x+29,bottom-91),r*4+j,accent)
  label(x+57,bottom-98,["Q","E","F","R"][j],16,accent,bold)
  label(x+57,bottom-73,(sim.ALTERNATE if a.alt and r in [0,2] else sim.SKILLS)[r][j],15,IVORY if ready else FAINT)
  if not ready: label(x+96,bottom-98,"%.1f"%a.cd[j],16,GOLD)
''' +s[b:]
s=s.replace('  label(x+149,43','  label(x+149,43').replace(' label(mid,56,',' diamond(mid,48,40,Color("304052"))\n diamond(mid,48,38,INK)\n label(mid,56,')
open('hud.gd','w').write(s)
