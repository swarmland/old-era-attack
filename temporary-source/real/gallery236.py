from pathlib import Path
g=Path('ridge.html').read_text().replace('Rock and footing','Mounted troops on slopes').replace('hit218.html">Combat','ridge.html">Rock and footing')
g=g[:g.index('<p>')]+'''<p>The same 16 troops on the crest, on the bank and 0.72 seconds into a march. Choose a camera and drag the divider. The earlier build is on the left. The march uses the game's walking routine with scripted destinations.</p>
'''+g[g.index('<div class="controls">'):]
g=g[:g.index('<option')]+'''<option selected value="236">Hero clearance</option><option value="235">Stride and prints</option><option value="232">Stance and shadows</option>'''+g[g.index('</select>'):]
g=g.replace('Bank</button>','Bank</button><button value="march">March</button>').replace(":'first';",":'hero';")
g=g.replace('216:[215,216,215],217:[215,217,217],218:[215,218,215]','232:[230,232,230],235:[230,235,235],236:[230,236,230]').replace("'gcheck'","'slopeAB'").replace("'grade'","'incline'")
g=g.replace('Both saw the same six views per version.','They compared all three crest views, hero on the bank and first person and hero during the march.')
Path('incline.html').write_text(g)
s=Path('testridge.cjs').read_text().replace('ridge.html','incline.html').replace('216,217,218','232,235').replace('!==24','!==36')
s=s[:s.index(" }))")+5]+s[s.index(" await p.goto('file://'+__dirname+'/index"):]
Path('testincline.cjs').write_text(s)
