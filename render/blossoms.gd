extends RefCounted

# Pigment gradients double as soft self-shadowing on the two-sided foliage.
# Geometry is appended to existing patches so the grass budget also controls it.
static func strip(surf,root,w,top,tip_width,base,tip):
 var points=[root-w,root+w,top+tip_width,top-tip_width]
 for i in [0,1,2,0,2,3]:
  surf.set_color(tip if i>1 else base)
  surf.add_vertex(points[i])

static func reed(surf,root,d,w,tip):
 # Taper and twist a ribbon around the midrib. Tall reeds arch farther
 # toward the water, while younger leaves stay upright.
 var phase=root.x*8.31+root.z*3.45
 var vigor=.5+.5*sin(phase)
 var green=Color("688148").lerp(Color("aeb555"),vigor)
 var high=tip.y
 var reach=tip.y*(.33+.21*vigor)
 var start=root
 var width=w*.008
 var color=Color("405138")
 for j in range(1,6):
  var t=j*.2
  var bend=reach*t*t*(.72+.38*t)
  var end=root+d*bend+Vector3.UP*high*(t*1.56-.69*t*t*t)
  var blade=w.rotated(Vector3.UP,.61*t*sin(phase))*(.008+.013*sin(t*PI))*(1.-t*t*t*t)
  var light=green.lerp(Color("d4b36e"),smoothstep(.71,1.,t)*vigor)
  if j<5: strip(surf,start,width,end,blade,color,light)
  else:
   surf.set_color(color)
   surf.add_vertex(start-width)
   surf.add_vertex(start+width)
   surf.set_color(light)
   surf.add_vertex(end)
  start=end
  width=blade
  color=light

static func rush(surf,root,stem,w,d):
 var base=root+stem
 for axis in [w,d]: strip(surf,root,axis*.009,base,axis*.005,Color("455834"),Color("a5ad61"))
 # Rounded cylindrical seed heads read in silhouette from either bank.
 var axis=stem.normalized()
 var radii=[.004,.019,.017,.005]
 var heights=[-.009,.014,.155,.173]
 for j in 7:
  var a=TAU*j/7.
  var b=TAU*(j+1)/7.
  var l=w*cos(a)+d*sin(a)
  var r=w*cos(b)+d*sin(b)
  var lit=.5+.5*l.dot(Vector3(-.77,0,.64))
  var pigment=Color("532d1f").lerp(Color("ac693c"),lit)
  for k in 3:
   var start=base+axis*heights[k]
   var end=base+axis*heights[k+1]
   var low=(l+r)*radii[k]*.5
   var high=(l+r)*radii[k+1]*.5
   strip(surf,start+low,(r-l)*radii[k]*.5,end+high,(r-l)*radii[k+1]*.5,pigment,pigment.lightened(.23 if k==2 else .04))

static func flower(surf,p,radius,hue,tilt):
 for i in 6:
  var a=i*TAU/6.+tilt
  var dir=Vector3(cos(a),.26+.16*sin(tilt+a),sin(a))
  var wing=Vector3(-dir.z,0,dir.x)*radius
  if radius<.06:
   surf.set_color(Color("ffb52b"))
   surf.add_vertex(p)
   surf.set_color(hue)
   surf.add_vertex(p+dir*radius+wing*.38)
   surf.add_vertex(p+dir*radius-wing*.38)
   continue
  var mid=p+dir*radius*.63
  strip(surf,p,wing*.11,mid,wing*.39,hue.darkened(.36),hue)
  strip(surf,mid,wing*.39,p+dir*radius+Vector3.UP*.012,wing*.18,hue,hue.lightened(.25))
  surf.set_color(Color("ffbd3c"))
  surf.add_vertex(p+Vector3.UP*radius*.28)
  for turn in [a,a+TAU/6.]:
   surf.add_vertex(p+Vector3(cos(turn),.12,sin(turn))*radius*.28)

static func spikes(surf,p,d,scale):
 var stem=Vector3.UP*.59*scale+d*.12
 var w=Vector3(-d.z,0,d.x)
 strip(surf,p,w*.012,p+stem,w*.005,Color("204729"),Color("96a95d"))
 for j in 8:
  var ray=d.rotated(Vector3.UP,j*2.4)
  var across=Vector3(-ray.z,0,ray.x)
  var start=p+stem*(.49+.067*j)
  var end=start+(ray+Vector3.UP*.54)*(.071-.004*j)
  var color=Color("70529f").lerp(Color("e4baff"),j*.103)
  for axis in [across,Vector3.UP]:
   strip(surf,start,axis*.009,end,axis*.034,color.darkened(.34),color)
