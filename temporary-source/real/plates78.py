from pathlib import Path
s=Path('.tmp/real/land77.gd').read_text()
a=s.index(' var corners=[Vector2(-1.,-.36)')
b=s.index('  base.append(center+d',a)
s=s[:a]+''' # Split a bed along two intersecting joints. Offset the opposing
 # ends independently so adjacent exposures do not share a silhouette.
 var top=PackedVector3Array()
 var base=PackedVector3Array()
 var tone=rangef(.16,.91)
 var slope=rangef(-.35,.35)
 var count=rng.randi_range(5,8)
 var skew=rangef(-.38,.38)
 var twist=rangef(0.,TAU)
 for i in count:
  var a=twist+(i+rangef(-.23,.23))*TAU/count
  var q=Vector2(cos(a),sin(a))
  q/=maxf(absf(q.x),absf(q.y))*.47+.53
  q.x+=skew*q.y
  var d=(along*q.x*width+across*q.y*depth)*rangef(.84,1.13)
''' +s[b:]
s=s.replace('top.append(center+d*rangef(.57,.76)+Vector3.UP*rise*(.86+slope*q.x-.18*q.y))','top.append(center+d*rangef(.52,.74)+Vector3.UP*rise*(rangef(.70,.98)+slope*q.x-.18*q.y))')
s=s.replace(' for i in 6:\n  var j=(i+1)%6\n  s.set_color(Color(tone,.2,.1))',' for i in count:\n  var j=(i+1)%count\n  s.set_color(Color(tone,0.,.36))').replace('s.set_color(Color(tone,.2,.9))','s.set_color(Color(tone,0.,.94))').replace('if i>0 and i<5:', 'if i>0 and i<count-1:')
s=s.replace('  var z=(i-6)*1.42','  var z=(i-6)*1.42+rangef(-.34,.34)').replace('var w=rangef(.56,1.54)','var w=rangef(.43,1.41)').replace('var depth=rangef(.44,.85)','var depth=rangef(.32,.73)').replace('outcrop(s,center,axis,w,depth,rangef(.092,.177))','outcrop(s,center,axis,w,depth,rangef(.088,.155))')
Path('landscape.gd').write_text(s)
s=Path('.tmp/real/summit77.txt').read_text().replace('float shelf=smoothstep(.24,.79,COLOR.b);','float shelf=smoothstep(.39,.79,COLOR.b);')
s=s.replace('vec3 bedrock=granite*mix(vec3(.56,.49,.44),vec3(1.06,1.025,.94),shelf);','''// Weather the chipped edges and let the underlying grain cross
   // continuously from the shoulder onto the exposed stone.
   float edge=smoothstep(.026,.12,chip_height+.11*(grit-.5)+.14*(rubble-.5));
   vec3 bedrock=granite*mix(vec3(.73,.67,.58),vec3(.99,.985,.96),shelf);
   bedrock*=.81+.31*grit+.16*bed;
   bedrock=mix(sediment*.84,bedrock,.32+.68*edge);''')
s=s.replace('skin=mix(bedrock,moss,growth*(.2+.38*buried));','skin=mix(bedrock,moss,growth*(.25+.39*(1.-edge)));')
Path('summit.gdshader').write_text(s)
