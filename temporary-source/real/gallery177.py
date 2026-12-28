from pathlib import Path
s=Path('ground.html').read_text().replace('<option selected value="167">','''<option selected value="173">Revised crown and stance</option><option value="174">Uniform colours · Trial</option><option value="172">Directional contact shadows</option><option value="171">Loaded joints</option><option value="170">Leg solver alone</option><option value="167">''').replace('167:[158,167,167]','167:[158,167,167],170:[167,170,167],171:[167,171,171],172:[171,172,171],173:[167,173,173],174:[173,174,173]').replace('href="yard.html">Construction','href="stance.html">Horse stance')
s=s.replace('All six frames per build use fixed troop positions.', 'All six frames per build use fixed troop positions. For the later knee and hock adjustments, see Horse stance.')
Path('slopes.html').write_text(s)
s=Path('testground.cjs').read_text().replace('ground.html','slopes.html').replace('166,167]','166,167,170,171,172,173,174]').replace('size!==42','size!==72')
Path('testslopes.cjs').write_text(s)
s=Path('stance.html').read_text().replace('ground.html','slopes.html')
Path('stance.html').write_text(s)
