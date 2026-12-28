from pathlib import Path
p=Path('landscape.gd')
s=p.read_text().replace('func waysides(world):','''# The ford deck ends 4.53 m either side of the river. Bed the final
# course in the road, tapering from the deck height to the dirt.
func bridge_aprons(surface,half_span):
 var before=rng.state
 rng.seed=71353
 for side in [-1.,1.]:
  var z=-2.48
  while z<2.47:
   var next=minf(2.48,z+rangef(.24,.44))
   if next>2.28: next=2.48
   var run=rangef(.26,.51)
   var h=rangef(.052,.065)
   var edge=side*half_span
   var outer=edge+side*run
   var top=[
    Vector3(edge-side*.032,h,z+.01),Vector3(edge-side*.032,h,next-.009),
    Vector3(outer,.017,next-.024),Vector3(outer+side*rangef(-.065,.064),.012,z+.024)]
   var center=(top[0]+top[1]+top[2]+top[3])*.25
   var shade=rangef(.34,.81)
   surface.set_color(Color(shade,shade,shade))
   for j in 4:
    var a=top[j]
    var b=top[(j+1)%4]
    if side<0.:
     var tmp=a
     a=b
     b=tmp
    var c=a+(a-center)*.08
    var d=b+(b-center)*.08
    c.y=-.009
    d.y=-.009
    for point in [center,a,b,a,c,d,a,d,b]: surface.add_vertex(point)
   z=next
  for j in 84:
   var lateral=rangef(-2.65,2.65)
   var start=half_span+rangef(.32,1.15)
   var r=rangef(.019,.075)*(.71+.22*absf(lateral))
   stone(surface,Vector3(side*start,.001,lateral),r,r*.81,r*.39,j,false,true)
 rng.state=before

func waysides(world):''').replace(' s.generate_normals()\n var gravel=', ' bridge_aprons(s,world.kit.bridge2.get_aabb().size.x*.5)\n s.generate_normals()\n var gravel=')
p.write_text(s)
p=Path('meadow.gdshader')
s=p.read_text().replace('float apron=abs(q.x-2.85);','float apron=abs(q.x-4.71);').replace('land=mix(land,stone*vec3(.68,.64,.57),approach*(.37+.41*grain));','land=mix(land,mix(earth*.76,stone*.85,face),approach*(.58+.38*grain));\n land*=1.-.29*approach*(1.-smoothstep(.06,.29,apron));')
p.write_text(s)
p=Path('enamel.gdshader')
s=p.read_text().replace('    rough-=.57*polished;','''    // Dirt carried onto the first courses by passing feet and carts.
    float apron=smoothstep(3.18,4.62,abs(ground.x)+.6*(fleck-.5)+.35*(grain-.5));
    apron*=1.-smoothstep(4.62,5.16,abs(ground.x));
    apron*=1.-smoothstep(2.5,3.4,abs(ground.y));
    base*=mix(vec3(.87,.89,.92),vec3(.59,.56,.49),apron*(.65+.35*fleck));
    rough-=.57*polished;''')
p.write_text(s)
