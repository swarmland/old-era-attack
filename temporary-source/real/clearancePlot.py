from pathlib import Path as P
def samples(n):
 data=[l.split() for l in P(f'clear{n}.log').read_text().splitlines() if l.startswith('AXIS ')]
 return [min(float(d) for _,t,i,k,d in data if int(t)==j and int(k)<8) for j in range(18)]
a,b=samples(341),samples(346)
s="""<section style="padding:1em 0"><h2>Where the turn gets tight</h2><p>Each point shows the closest pair of horses in one frame. In the new march, the gap still narrows to 42 cm midway through the turn. At the end it opens to 98 cm, up from 77 cm. The measurements use projected body axes, so a visible overlap can still occur.</p><p><strong style="color:#fbc279">Earlier · 341</strong> &nbsp; <strong style="color:#6ddec5">Latest · 346</strong></p>
<svg viewBox="0 0 720 232" role="img" aria-label="Minimum separation of cavalry over 18 frames" style="display:block;width:100%;max-width:940px;background:#0b1113">"""
for y in [.25,.5,.75,1.,1.25]:
 h=200-y*140
 s+=f'<path stroke="#38454b" d="M82 {h}H690"/><text x="68" y="{h+5}" text-anchor="end" fill="#b3c2c5">{round(y*100)} cm</text>'
for data,c in [(a,'#fbc279'),(b,'#6ddec5')]:
 pts=[(82+i*35.5,200-y*140) for i,y in enumerate(data)]
 s+='<polyline stroke="'+c+'" stroke-width="2.6" fill="none" points="'+' '.join(f'{x:g},{y:g}' for x,y in pts)+'"/>'
 for i,(x,y) in enumerate(pts):
  s+=f'<circle cx="{x}" cy="{y}" r="4" fill="{c}"><title>{.04*(i+1):.2f} s · {data[i]*100:.1f} cm</title></circle>'
for i in [0,4,8,12,17]:
 s+=f'<text x="{82+i*35.5}" y="217" fill="#bccace" text-anchor="middle">{.04*(i+1):.2f} s</text>'
s+='</svg></section>'
p=P('brace.html')
t=p.read_text().split('<section')[0]+s+'<section><h2>How to read these shots</h2>'+p.read_text().split('How to read these shots</h2>')[1]
p.write_text(t)
print(a,b)
