from pathlib import Path
import sys
n=sys.argv[1]
g=Path('bootviews.html').read_text().replace('Crossing the summit','Rock and footing').replace('The same boots are easier to inspect in the <a href="boots.html">close-ups</a>.','Drag to compare the rock grain, breaks in the turf and shadows under the hooves.').replace('201">Adjusted foot placement</option><option value="198">Weight shift','217">Rock and shadows</option><option value="216">Rock projection').replace('198:[195,198,198],201:[195,201,195]','216:[215,216,215],217:[215,217,217]')
Path('ridge.html').write_text(g)
t=Path('testboots.cjs').read_text()
Path('testridge.cjs').write_text((t[:t.index(' await p.goto')]+t[t.index(" await p.goto('file://'+__dirname+'/bootviews"):]).replace('bootviews','ridge').replace('[198,201]','[216,217]'))
v=Path('verify215.py').read_text()
x=Path('verify202.py').read_text().split('for n,a,b in [(197')[0].replace('(198,198,195),(201,195,201)','(216,215,216),(217,217,215)')
Path('verifyridge.py').write_text(x+v[v.index('logs='):v.index("assert len(events('remote'")].replace('final215','final'+n).replace('211,214,215','215,216,217'))
r=Path('report215.py').read_text().replace('215',n).replace('211','215').replace('209','211').replace('Command view burn detail','Swift pistol').replace('coals.html','swift.html').replace('[Swift pistol](swift.html)','[Rock and footing](ridge.html)').replace('swift.html">Swift pistol</a>','ridge.html">Rock and footing</a>').replace('Original pistol</option><option value="pass214">Earlier glove','Original summit').replace("==='first'","==='battle'").replace("==='after'","==='first'")
Path('reportridge.py').write_text(r)
