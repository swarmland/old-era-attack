from pathlib import Path
import re
g=Path("rider.html").read_text().replace("Horse stance","Group orders and damage")
g=re.sub('<p>Compare.*?</p>',"<p>Eight selected troops march past six enemies hit by one spell. This staged test fixes the starting positions and moves the two groups apart on a script. Drag across the image to compare the same moment. The score at the top tracks each keep's health.</p>",g)
g=re.sub('<nav id="views">.*?</nav>', '<nav id="views"><button value="orders">Contact</button><button value="reaction">0.20 s</button><button value="settling">0.64 s</button><button value="after">1.92 s</button></nav>',g)
g=re.sub('<option selected.*</select>','<option selected value="186">Per-unit amount and keep health</option><option value="184">Longer readout vs original</option><option value="183">Unit count vs original</option><option value="182">Discarded earth treatment</option><option value="181">First grouping vs original</option></select>',g)
g=re.sub(r'\(\{175:.*?\}\)', '({181:[180,181,181],182:[181,182,181],183:[180,183,183],184:[180,184,180],186:[184,186,186]})',g)
g=g.replace("'climb'","'orders'").replace("(n>=177?'profile':'side')","'clash'").replace("sidecheck","clashcheck").replace("four views","four moments")
Path('clashes.html').write_text(g)
Path('testclash.cjs').write_text(Path('testrider.cjs').read_text().replace('rider.html','clashes.html').replace('175,176,177,178,179','181,182,183,184,186').replace('!==28','!==24'))
