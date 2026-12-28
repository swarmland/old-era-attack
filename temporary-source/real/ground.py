from pathlib import Path
import re
r=Path('yard.html').read_text().replace('Building a hall','Crossing the summit').replace('roof157.html','yard.html').replace('Follow the roof to completion','Construction')
r=re.sub('<p>Drag.*</p>', '<p>Drag to compare the same sixteen troops across two slopes. The crest and bank use different hill positions. The hero camera responds to the terrain. All six frames per build use fixed troop positions.</p>',r)
r=re.sub('<select.*</select>', '<select id="version" aria-label="Trial"><option selected value="167">Original and revised summit</option><option value="166">Continuous paving · Rejected</option><option value="159">Eased grade</option><option value="160">Leg rotation · Rejected</option><option value="161">Balance and broken paving</option><option value="162">Road bed</option></select>',r)
r=r.replace('early">18% · First lift','crest">Crest').replace('mid">51% · Rafters','bank">Bank').replace("phase='early'","phase='bank'")
r=re.sub(r'150:\[149,150,150\].*?\}\)', '159:[158,159,159],160:[159,160,159],161:[159,161,161],162:[161,162,161],166:[158,166,158],167:[158,167,167]})',r)
r=r.replace('yardreview','gcheck').replace("'yard'+","'grade'+")
Path('ground.html').write_text(r)
t=Path('testyard.cjs').read_text().replace('yard.html','ground.html').replace('150,151,152,153,154,155','159,160,161,162,166')
t=t.replace('size!==36','size!==42')
t=t[:t.index(" await p.goto('file://'+__dirname+'/roof156.html')")]+t[t.index(' for(let w of'):];Path('testground.cjs').write_text(t)
