from pathlib import Path
import sys,re
n=int(sys.argv[1])
g=Path('incline.html').read_text().replace('Mounted troops on slopes','Water and shoreline').replace('ridge.html">Rock and footing','incline.html">Mounted troops')
g=g[:g.index('<p>')]+'''<p>Compare the same river bend, ford and spring. Select the camera, then drag the divider. Round 236 is on the left. The early reflection trial temporarily lost the reeds and lilies. The later builds restore them.</p>
'''+g[g.index('<div class="controls">'):]
versions={238:'Bed and reflections',239:'Ford foam and water plants',240:'Ripple and shore detail',241:'Sky and depth',242:'Flow and wet stone',243:'River reflections'}
g=g[:g.index('<option')]+''.join(f'<option value="{v}">{versions[v]}</option>' for v in range(n,237,-1))+g[g.index('</select>'):]
g=g.replace('crest','bend').replace('bank','ford').replace('march','pool').replace('Crest','Bend').replace('Bank','Ford').replace('March','Spring').replace(":'hero';",":'first';")
g=g[:g.index(' const [left,right,a]')]+''' const left=236,right=Number(n),a=right%2?right:left;
'''+g[g.index(' const b=a===left?'):]
g=g[:g.index(' They compared')]+''' Each review compares six of the nine scenes.';\n'''+g[g.index(' times.forEach(btn=>btn.setAttribute'):]
g=g.replace("'slopeAB'+n","(n==='238'?'brookAB':'fordAB')+n").replace("'incline'+","'brook'+")
Path('brook.html').write_text(g)
s=Path('testincline.cjs').read_text().replace('incline.html','brook.html').replace('[232,235,236]',str(list(range(238,n+1)))).replace('!==36','!=='+str((n-236)*9))
Path('testbrook.cjs').write_text(s)
