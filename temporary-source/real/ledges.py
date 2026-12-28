from pathlib import Path
for f in ['arcana_art.gd','summit_profile.gdshaderinc']:
 p=Path(f)
 s=p.read_text()
 i=s.index(' var shelf=' if f.endswith('.gd') else ' float shelf=')
 j=s.index('\n',s.index(' return max',i))
 body=""" // A tilted joint splits the ridge into unequal shoulders. Flat benches
 // give way to short scarps, with no displacement at the rim or apex.
 float joint=smoothstep(-1.35,1.35,.68*d.x-.55*d.y+1.48*strata)-.5;
 float ledge=smoothstep(.32,.55,s+.14*strata+.035*fold);
 float bench=smoothstep(.62,.82,s-.18*joint+.085*fold);
 float rock=2.66*joint+1.64*strata+.46*fold+2.13*(ledge+bench-2.*s);
 return clamp(height*s*s+s*(1.-s)*rock*smoothstep(.0,.26,s),.8*s*s,height);"""
 if f.endswith('.gd'):
  body=body.replace('//','#').replace('float ','var ').replace(';','').replace('clamp(','clampf(').replace('height','A.HEIGHT')
 p.write_text(s[:i]+body+s[j:])
p=Path('test_graphics.gd')
s=p.read_text().replace(' var bounded=true\n for j in 36:', ''' var bounded=true
 var shoulder_min=INF
 var shoulder_max=-INF
 for j in 36:
  var shoulder=slope.height(Vector2.from_angle(TAU*j/36.)*radius*.66)
  shoulder_min=minf(shoulder_min,shoulder)
  shoulder_max=maxf(shoulder_max,shoulder)''').replace(' check(bounded and slope.height',' check(shoulder_max-shoulder_min>1.2,"Opposing shoulders break the circular summit silhouette")\n check(bounded and slope.height')
p.write_text(s)
