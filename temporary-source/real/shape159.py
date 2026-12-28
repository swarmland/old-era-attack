from pathlib import Path
for shader in [False,True]:
 name='summit_profile.gdshaderinc' if shader else 'arcana.gd'
 s=Path('.tmp/real/before159/'+name).read_text()
 a=s.index(' float strata=' if shader else ' var strata=')
 b=s.index('\n}' if shader else '\n\n# Collapse',a)
 code=''' # Ease the crest and toe around a long, even grade. Avoid the
 # abrupt changes of pitch that leave one end of a mount unsupported.
 var r=d.length()/RANGE
 var fall=(r-.1)/.8
 if r<.2: fall=r*r/.32
 elif r>.8: fall=1.-(1.-r)*(1.-r)/.32
 var ridge=.87*d.x+.493*d.y
 var crosscut=-.493*d.x+.87*d.y
 var strata=sin(.59*ridge+.17*crosscut)*cos(.48*crosscut)
 var joint=smoothstep(-4.,4.,.68*d.x-.55*d.y+.48*strata)-.5
 var spine=1.-smoothstep(.4,7.4,absf(crosscut+.33*strata))
 var rock=3.35*joint+2.17*(spine-.48)+.43*strata
 return clampf(HEIGHT*(1.-fall)+s*(1.-s)*rock*smoothstep(.0,.39,s),.8*s*s,HEIGHT)'''
 if shader:
  code=code.replace(' #',' //').replace('var ','float ').replace('RANGE','radius').replace('HEIGHT','height').replace('d.length()','length(d)').replace('absf','abs').replace('clampf','clamp').replace('if r<.2:', 'if(r<.2)').replace('elif r>.8:','else if(r>.8)')
  code='\n'.join(l+(';' if '//' not in l else '') for l in code.splitlines())
  code=code.replace(' float fall=', ' if(s<=0.) return 0.;\n float fall=')
 Path(name).write_text(s[:a]+code+s[b:])
