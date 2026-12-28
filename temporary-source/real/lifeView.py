from pathlib import Path as P
states={'clean':'Unmarked road','impact':'Fire · 1.64 s','cool':'Cooling · 7.24 s','recovery':'Recovery · 20.04 s','expired':'Clear · 24.04 s','frost':'Frost · 24.52 s'}
s=P('stances.html').read_text().split('<main>')[0].replace('Hillside stance','Road recovery')
s+='<style>.frames{display:grid;grid-template-columns:repeat(auto-fit,minmax(min(28rem,100%),1fr));gap:1.25rem} .frames img{display:block;position:static;width:100%;height:auto;margin:.6rem 0 1rem}</style><main><header>Old Era Attack <a href="pavingHitReview.html">Road impacts</a><a href="index.html">All scenes</a></header><h1>Road recovery</h1><p>A fixed command view from the same scripted run. The crater fills before the char fades. Frost follows expiry. Open any frame at its original resolution.</p><div class="frames">'
for key,title in states.items():
 src='life295/'+key+'.png'
 s+=f'<a href="{src}">{title}<img src="{src}" alt="{title}"></a>'
P('recovery295.html').write_text(s+'</div><footer><a href="life295.log">Capture log</a><a href="results.md">All ratings</a></footer></main></html>')
