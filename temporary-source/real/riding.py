from pathlib import Path
import re
r=Path('ground.html').read_text()
r=r.replace('Crossing the summit','Horse stance').replace('yard.html','ground.html').replace('Construction','Summit trials')
r=re.sub('<p>Drag.*</p>','<p>Compare a single rider with the original leg motion on the left and revised pose on the right. Only the mount pose code changes within each pair. The wider camera in trial 177 makes the feet easier to inspect. These are diagnostic views, separate from the gameplay scores.</p>',r)
r=re.sub('<nav id="views">.*?</nav>','<nav id="views"><button value="level">Level</button><button value="climb">Climb</button><button value="descent">Descent</button><button value="cross">Cross slope</button></nav>',r)
r=re.sub('<select.*</select>', '<select id="version" aria-label="Trial"><option selected value="177">Reduced knee bend</option><option value="176">Downhill step</option><option value="175">First trial</option></select>',r)
r=re.sub('<nav id="times">.*?</nav>','',r)
r=r.replace(":'hero';",":'climb';").replace("phase='bank'", "phase=''").replace('gcheck','sidecheck').replace('same six views','same four views')
r=re.sub('const \\[left,right,a\\].*?;', 'const [left,right,a]=({175:[169,175,175],176:[169,176,169],177:[169,177,177]})[n];',r)
r=r.replace("'grade'+","(n>=177?'profile':'side')+")
Path('stance.html').write_text(r)
t=Path('testground.cjs').read_text().replace('ground.html','stance.html').replace("for(let t of document.querySelectorAll('#times button')){","{").replace(" t.click()","").replace("159,160,161,162,166,167","175,176,177").replace("size!==42","size!==20")
Path('teststance.cjs').write_text(t)
