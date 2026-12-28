from pathlib import Path
g=Path('clashes.html').read_text().split('<main>')[0].replace('Group orders and damage','Simulated encounter')
g+='''<style>article{display:grid;grid-template-columns:1fr 1fr;gap:1rem}img{position:static;pointer-events:auto}article a{text-decoration:none} @media(max-width:700px){article{grid-template-columns:1fr}}</style><main><header>Old Era Attack · Simulated encounter<a href="index.html">All scenes</a></header><h1>One spell, three viewpoints</h1><p>Three squad members receive a march order before the cast. The simulation controls movement and casualties. Each camera follows a different player, so the three runs can diverge. Open any frame at full size.</p>'''
for role,title in [('first','First person'),('hero','Hero follow'),('army','Command')]:
 g+='<h2>'+title+'</h2><article>'
 for stage,time in zip(['windup','reaction','fall','clash'],['0.55 s · Cast','0.75 s · Contact','0.95 s · Fall','2.45 s · Aftermath']):
  path='crossview186/'+role+stage+'.png'
  g+=f'<a href="{path}"><img alt="{title} {time}" src="{path}">{time}</a>'
 g+='</article>'
Path('spell186.html').write_text(g+'<footer><a href="spellcheck186a.md">Gemini</a><a href="spellcheck186b.md">Claude</a><a href="crossview186.log">Simulation log</a></footer></main></html>')
