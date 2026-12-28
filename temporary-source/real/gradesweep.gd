extends SceneTree
const A=preload("res://arcana.gd")
func _initialize():
 var angles=[]
 var steep=0
 var rough=[]
 var spread=[]
 for i in 180:
  var ray=Vector2.from_angle(TAU*i/180.)
  spread.append(A.surface_height(ray*A.RANGE*.66))
  for j in 100:
   var p=ray*A.RANGE*sqrt((j+.5)/100.)
   var front=A.surface_height(p+Vector2.RIGHT*.63)
   var back=A.surface_height(p-Vector2.RIGHT*.63)
   var left=A.surface_height(p+Vector2.UP*.63)
   var right=A.surface_height(p-Vector2.UP*.63)
   var tilt=rad_to_deg(atan(Vector2(front-back,left-right).length()/1.26))
   var center=A.surface_height(p)
   rough.append(maxf(absf((front+back)*.5-center),absf((left+right)*.5-center)))
   angles.append(tilt)
   if tilt>36.67: steep+=1
 angles.sort()
 rough.sort()
 print("Samples ",angles.size()," grade p50/p90/max ",angles[9000]," ",angles[16200]," ",angles.back()," over pitch limit ",steep," shoulder range ",spread.max()-spread.min()," chord error p95/max ",rough[17100]," ",rough.back())
 quit()
