from pathlib import Path as P
exec(P('shadePages.py').read_text().split("page('shade'")[0])
page('balance366','Cavalry on a cross slope','Drag across a scene to see the change in the horses’ bearing and the infantry stride. Both reviewers saw the crest in each trial, plus the bank in 363 and the march in 366.',[(366,'Slope and stride'),(363,'Uphill turn')],[('crest','Crest'),('bank','Bank'),('march','March')],'363 turns resting horses uphill. 366 also accounts for a downhill approach. The hips move over the planted foot during the march. Only the active trial and the original are compared. <a href="through362.md">Previous scorecard</a>.','shadeAB','incline','left=362,a=right===363?right:left')
p=P('balance366.html')
p.write_text(p.read_text().replace("el('note').textContent='The reviewers saw A ('+a+') and B ('+b+').';", """el('note').textContent=(phase==='crest'||phase===(right===363?'bank':'march'))?'The reviewers saw A ('+a+') and B ('+b+').':'Additional test view outside the blind comparison.';"""))
P('testBalance.cjs').write_text(P('testShade.cjs').read_text().replace("['shade',54],['ward',30],['index',64]","['balance366',27]"))
