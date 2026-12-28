from pathlib import Path
p=Path('arcana.gd')
s=p.read_text()
a=s.index(' # Give the crest')
b=s.index(' var ridge=',a)
s=s[:a]+s[b:]
s=s.replace(' return clampf(HEIGHT*(1.-fall)', ''' # Recess the softer beds within the outer skirt. Preserve both
 # the summit cap and the radial limit used by the collapse spell.
 var r=d.length()/RANGE
 var notch=.5+.24*sin(1.14*ridge+.27*crosscut)+.26*sin(.97*crosscut+.24*ridge)
 var wear=.067*smoothstep(.44,.94,r)*notch*notch*notch*clampf(.65-.42*rock,0.,1.)
 var q=minf(1.,r+wear)
 var fall=(q-.15)/.82
 if q<.30: fall=q*q/.492
 elif q>.94: fall=1.-(1.-q)*(1.-q)/.0984
 return clampf(HEIGHT*(1.-fall)''')
p.write_text(s)
p=Path('summit_profile.gdshaderinc')
s=p.read_text()
a=s.index(' // Give the crest')
b=s.index(' if(s<=0.',a)
s=s[:a]+s[b:]
a=s.index(' float fall=')
b=s.index(' float ridge=',a)
s=s[:a]+s[b:]
s=s.replace(' return clamp(height*(1.-fall)', ''' float r=length(d)/radius;
 float notch=.5+.24*sin(1.14*ridge+.27*crosscut)+.26*sin(.97*crosscut+.24*ridge);
 float wear=.067*smoothstep(.44,.94,r)*notch*notch*notch*clamp(.65-.42*rock,0.,1.);
 float q=min(1.,r+wear);
 float fall=(q-.15)/.82;
 if(q<.30) fall=q*q/.492;
 else if(q>.94) fall=1.-(1.-q)*(1.-q)/.0984;
 return clamp(height*(1.-fall)''')
p.write_text(s)
