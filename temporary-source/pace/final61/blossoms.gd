extends RefCounted

# Pigment gradients double as soft self-shadowing on the two-sided foliage.
# Geometry is appended to existing patches so the grass budget also controls it.
static func strip(surf,root,w,top,tip_width,base,tip):
 var points=[root-w,root+w,top+tip_width,top-tip_width]
 for i in [0,1,2,0,2,3]:
  surf.set_color(tip if i>1 else base)
  surf.add_vertex(points[i])

static func reed(surf,root,d,w,tip):
 var bend=root+tip*.63-d*.073
 var knee=root+tip*.88+d*.016
 var lit=Color("849f47")
 strip(surf,root,w*.018,bend,w*.034,Color("183c32"),Color("597233"))
 strip(surf,bend,w*.034,knee,w*.021,Color("597233"),lit)
 surf.set_color(lit)
 surf.add_vertex(knee+w*.021)
 surf.add_vertex(knee-w*.021)
 surf.set_color(Color("b7c665"))
 surf.add_vertex(root+tip*.86+d*.24)

static func rush(surf,root,stem,w,d):
 var base=root+stem
 for axis in [w,d]:
  strip(surf,root,axis*.012,base,axis*.007,Color("375035"),Color("9aa953"))
  strip(surf,base,axis*.023,base+stem*.24,axis*.026,Color("4b261c"),Color("a05a32"))
  strip(surf,base+stem*.24,axis*.026,base+stem*.27,axis*.006,Color("a05a32"),Color("e0a86c"))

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
