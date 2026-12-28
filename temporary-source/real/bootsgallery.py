from pathlib import Path
import re
g=Path('rider.html').read_text().replace('Horse stance','Infantry stance')
g=re.sub('<p>Compare .*?</p>', '<p>Compare the same soldier on four surfaces. Check the knee above the front boot, the angle of the back and the heel touching the rock. Trial 197 crops a foot on the cross slope. Later comparisons use a wider three-quarter view. The close-ups are diagnostics. For the three gameplay views use the link above.</p>',g)
g=g.replace('href="slopes.html">Summit trials','href="bootviews.html">Three viewpoints')
g=re.sub('<option selected.*?</select>','<option selected value="198">Weight shift vs original</option><option value="199">Toe and heel placement</option><option value="202">Contact shadow experiment</option><option value="197">Initial stance</option></select>',g)
g=re.sub(r'\(\{175:.*?\}\)', '({197:[196,197,197],198:[196,198,196],199:[198,199,199],202:[199,202,199]})',g)
g=g.replace("(n>=177?'profile':'side')","(n==197?'boots':'tread')").replace("sidecheck","bootcheck")
Path('boots.html').write_text(g)
g=Path('hill195.html').read_text().replace('Summit trials','Infantry on slopes')
g=re.sub('<p>Drag to compare.*?</p>', '<p>Stationary troops in two positions around a raised summit. The original is on the left in each comparison. The same boots are easier to inspect in the <a href="boots.html">close-ups</a>.</p>',g)
g=re.sub('<option selected.*?</select>','<option selected value="201">Adjusted foot placement</option><option value="198">Weight shift</option></select>',g)
g=re.sub(r'\(\{188:.*?\}\)', '({198:[195,198,198],201:[195,201,195]})',g).replace(":'army';",":'first';").replace("phase='bank'","phase='crest'")
Path('bootviews.html').write_text(g)
t=Path('testrider.cjs').read_text().replace('rider.html','boots.html').replace('[175,176,177,178,179]','[197,198,199,202]').replace('!==28','!==24')
u=Path('testground.cjs').read_text().replace('ground.html','bootviews.html').replace('[159,160,161,162,166,167]','[198,201]').replace('!==42','!==18')
t=t[:t.index(" await p.goto('file://'+__dirname+'/index.html')")]+u[u.index(" await p.goto('file://'+__dirname+'/bootviews.html')"):]
Path("testboots.cjs").write_text(t)
