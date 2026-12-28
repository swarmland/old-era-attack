from pathlib import Path
s=Path('.tmp/real/land76.gd').read_text()
a=s.index('func summit_fragments():')
s=s[:a]+'''# Flat, fractured plates follow the bedrock. The downward bevel breaks
# the rim into steps without a vertical wall across a planting foot.
func outcrop(s,center,along,width,depth,rise):
 var across=along.cross(Vector3.UP)
 var corners=[Vector2(-1.,-.36),Vector2(-.47,-.92),Vector2(.61,-.83),
  Vector2(1.,-.08),Vector2(.69,.81),Vector2(-.6,1.)]
 var top=PackedVector3Array()
 var base=PackedVector3Array()
 var tone=rangef(.16,.91)
 var slope=rangef(-.35,.35)
 for q in corners:
  var d=(along*q.x*width+across*q.y*depth)*rangef(.89,1.09)
  base.append(center+d-Vector3.UP*.038)
  top.append(center+d*rangef(.57,.76)+Vector3.UP*rise*(.86+slope*q.x-.18*q.y))
 for i in 6:
  var j=(i+1)%6
  s.set_color(Color(tone,.2,.1))
  for v in [top[i],base[i],base[j],top[i],base[j],top[j]]: s.add_vertex(v)
  s.set_color(Color(tone,.2,.9))
  if i>0 and i<5:
   for v in [top[0],top[i],top[j]]: s.add_vertex(v)

''' +s[a:]
s=s.replace('   stone(s,p,width,width*1.36,width*rangef(.24,.51),a)','''   var height=width*rangef(.24,.51)
   stone(s,p,width,width*1.36,height,a,false,j>0)
 # Strata run across the hill rather than tracing its circular outline.
 # Each bed ends at a different place and sheds chips down its exposed edge.
 var along=Vector3(.87,0.,.493).normalized()
 var across=along.cross(Vector3.UP)
 for i in 13:
  var drift=rangef(-1.34,1.34)
  var z=(i-6)*1.42
  for j in 9:
   var x=(j-4)*2.06+drift+rangef(-.49,.49)
   var center=along*x+across*(z+rangef(-.46,.46))
   var distance=center.length()
   if distance<2.6 or distance>9.55 or rng.randf()<.22: continue
   var axis=along.rotated(Vector3.UP,rangef(-.29,.29))
   var w=rangef(.56,1.54)
   var depth=rangef(.44,.85)
   outcrop(s,center,axis,w,depth,rangef(.092,.177))
   var chip=center+across*(depth*.84)+axis*rangef(-.47,.47)
   outcrop(s,chip,axis,w*.49,depth*.44,rangef(.036,.084))''')
Path('landscape.gd').write_text(s)
s=Path('.tmp/real/summit76.txt').read_text().replace(' if(fragmented) slope_normal=normalize(NORMAL+.47*slope_normal);',''' // The displacement adds the terrain gradient to both tangent axes.
 // Transform normals by its inverse transpose, including upright faces.
 if(fragmented) slope_normal=normalize(NORMAL+vec3(gradient.x,0.,gradient.y)*NORMAL.y);''')
s=s.replace('  ALBEDO=mix(skin,sediment,buried*.96);','''  if(COLOR.g<.25 && abs(COLOR.r-COLOR.g)>.001){
   float shelf=smoothstep(.24,.79,COLOR.b);
   vec3 bedrock=granite*mix(vec3(.56,.49,.44),vec3(1.06,1.025,.94),shelf);
   bedrock*=.72+.49*COLOR.r;
   skin=mix(bedrock,moss,growth*(.2+.38*buried));
   buried=1.-smoothstep(-.014,.068,chip_height+.041*(grit-.5));
  }
  ALBEDO=mix(skin,sediment,buried*.96);''').replace('COLOR.g<.25 && abs(COLOR.r-COLOR.g)>.001','abs(COLOR.g-COLOR.b)>.05')
Path('summit.gdshader').write_text(s)
