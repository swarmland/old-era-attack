extends SceneTree
const RANGE=11.
const HEIGHT=5.5
static func height328(d:Vector2) -> float:
 var s=1.-d.length_squared()/(RANGE*RANGE)
 if s<=0.: return 0.
 # Give the crest a broad cap and ease into the meadow over the
 # last 6% of the radius. The straight grade joins both quadratics.
 var r=d.length()/RANGE
 var fall=(r-.15)/.82
 if r<.30: fall=r*r/.492
 elif r>.94: fall=1.-(1.-r)*(1.-r)/.0984
 var ridge=.87*d.x+.493*d.y
 var crosscut=-.493*d.x+.87*d.y
 var strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut)
 var joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5
 var spine=1.-smoothstep(.4,7.4,absf(crosscut+.33*strata))
 var rock=3.35*joint+2.17*(spine-.48)+.43*strata
 return clampf(HEIGHT*(1.-fall)+1.476*r*r*(1.-fall)*rock,.8*s*s,HEIGHT)

static func height329(d:Vector2) -> float:
 var s=1.-d.length_squared()/(RANGE*RANGE)
 if s<=0.: return 0.
 var ridge=.87*d.x+.493*d.y
 var crosscut=-.493*d.x+.87*d.y
 var strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut)
 var joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5
 var spine=1.-smoothstep(.4,7.4,absf(crosscut+.33*strata))
 var rock=3.35*joint+2.17*(spine-.48)+.43*strata
 # Recess the softer beds within the outer skirt. Preserve both
 # the summit cap and the radial limit used by the collapse spell.
 var r=d.length()/RANGE
 var notch=.5+.24*sin(1.14*ridge+.27*crosscut)+.26*sin(.97*crosscut+.24*ridge)
 var wear=.067*smoothstep(.44,.94,r)*notch*notch*notch*clampf(.65-.42*rock,0.,1.)
 var q=minf(1.,r+wear)
 var fall=(q-.15)/.82
 if q<.30: fall=q*q/.492
 elif q>.94: fall=1.-(1.-q)*(1.-q)/.0984
 return clampf(HEIGHT*(1.-fall)+1.476*r*r*(1.-fall)*rock,.8*s*s,HEIGHT)


func _initialize():
 var rng=RandomNumberGenerator.new()
 rng.seed=63902
 var points=PackedVector2Array()
 for i in 65536:
  points.append(Vector2.from_angle(rng.randf()*TAU)*sqrt(rng.randf())*RANGE)
 var a=[]
 var b=[]
 for i in 16:
  for j in 2:
   var before=Time.get_ticks_usec()
   var total=0.
   if (i+j)%2==0:
    for p in points: total+=height328(p)
    if i>=3: a.append(Time.get_ticks_usec()-before)
   else:
    for p in points: total+=height329(p)
    if i>=3: b.append(Time.get_ticks_usec()-before)
 a.sort()
 b.sort()
 print("Time for 65536 samples (us), sorted, 328 ",a)
 print("Time for 65536 samples (us), sorted, 329 ",b)
 print("Medians us ",a[6]," ",b[6]," ratio ",float(b[6])/a[6])
 quit()
