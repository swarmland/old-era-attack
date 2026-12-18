extends RefCounted

# Local 48px silhouettes, shared steel facets and brass trim.
const STEEL=Color("8bb0cb")
const LIGHT=Color("def3fa")
const DARK=Color("395578")
const GOLD=Color("f2bc62")
const INK=Color("0b1b2c")

static func plate(h,points,color):
 h.draw_colored_polygon(PackedVector2Array(points),color)

static func draw(h,center,slot):
 h.draw_set_transform(center)
 match slot:
  0:
   plate(h,[Vector2(-14,-20),Vector2(8,-20),Vector2(5,3),Vector2(19,11),Vector2(20,16),Vector2(-15,16)],DARK)
   plate(h,[Vector2(-8,-16),Vector2(8,-16),Vector2(4,4),Vector2(-4,7)],STEEL)
   plate(h,[Vector2(6,6),Vector2(18,11),Vector2(19,14),Vector2(-1,14)],LIGHT)
   h.draw_rect(Rect2(-16,-20,26,5),GOLD)
   h.draw_line(Vector2(-14,3),Vector2(6,-2),GOLD,3)
   h.draw_rect(Rect2(-15,16,36,3),GOLD)
  1:
   h.draw_circle(Vector2(0,-1),18,STEEL)
   plate(h,[Vector2(0,-19),Vector2(15,-10),Vector2(18,0),Vector2(15,15),Vector2(6,20),Vector2(0,7)],DARK)
   plate(h,[Vector2(-18,0),Vector2(-7,7),Vector2(-6,20),Vector2(-15,15)],STEEL)
   plate(h,[Vector2(-16,-2),Vector2(0,1),Vector2(16,-2),Vector2(12,5),Vector2(0,10),Vector2(-12,5)],INK)
   h.draw_polyline(PackedVector2Array([Vector2(-19,-4),Vector2(0,0),Vector2(19,-4)]),GOLD,3,true)
   plate(h,[Vector2(0,-22),Vector2(3,0),Vector2(0,15),Vector2(-3,0)],GOLD)
   h.draw_arc(Vector2.ZERO,15,3.6,4.4,12,LIGHT,2,true)
  2:
   for side in [-1,1]:
    h.draw_set_transform(center,0,Vector2(side,1))
    plate(h,[Vector2(0,-10),Vector2(8,-19),Vector2(18,-16),Vector2(14,-5),Vector2(18,0),Vector2(13,16),Vector2(0,21)],DARK)
    plate(h,[Vector2(0,-9),Vector2(9,-17),Vector2(13,-16),Vector2(11,-5),Vector2(16,0),Vector2(0,7)],STEEL)
    h.draw_line(Vector2(0,-9),Vector2(9,-19),GOLD,3)
    h.draw_line(Vector2(0,7),Vector2(16,0),LIGHT,2)
    h.draw_line(Vector2(0,17),Vector2(13,12),GOLD,3)
  3:
   h.draw_arc(Vector2.ZERO,16,-PI,PI,40,DARK,10,true)
   for r in [12,20]: h.draw_arc(Vector2.ZERO,r,-PI,PI,40,GOLD,2,true)
   for angle in [0.,PI,PI/2]:
    h.draw_circle(Vector2.RIGHT.rotated(angle)*16,3,GOLD)
   h.draw_set_transform(center+Vector2(0,-14))
   plate(h,[Vector2(0,-10),Vector2(10,0),Vector2(0,11),Vector2(-10,0)],GOLD)
   plate(h,[Vector2(0,-7),Vector2(7,0),Vector2(0,8),Vector2(-7,0)],Color("23daca"))
   h.draw_circle(Vector2(-1,-2),2,LIGHT)
  4:
   for i in 4:
    var top=[-14,-19,-21,-17][i]
    h.draw_rect(Rect2(-13+i*7,top,6,-top),STEEL)
    h.draw_rect(Rect2(-13+i*7,top+4,6,2),DARK)
   plate(h,[Vector2(-13,-4),Vector2(14,-4),Vector2(16,3),Vector2(10,14),Vector2(-7,14),Vector2(-21,0),Vector2(-18,-6),Vector2(-13,1)],DARK)
   plate(h,[Vector2(-12,-3),Vector2(13,-3),Vector2(7,5),Vector2(0,10)],STEEL)
   h.draw_rect(Rect2(-11,13,24,6),GOLD)
   h.draw_line(Vector2(-12,-3),Vector2(13,-3),LIGHT,2)
 h.draw_set_transform(Vector2.ZERO)
