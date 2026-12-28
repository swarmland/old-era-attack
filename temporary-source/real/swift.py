from pathlib import Path
import re
g=Path('coals.html').read_text().replace("Command view burn detail","Swift pistol").replace('href="spell186.html">Original sequence','href="../../art/armory/references/swift-pistol.png">Art reference')
g=re.sub('<p>Drag the divider.*?</p>', '<p>Drag across the pistol to compare the same pose. The old model is on the left and the revised one on the right. The art reference is a generated concept. Every comparison below uses the game renderer.</p>',g)
g=re.sub('<div class="controls">.*?</div>', '''<div class="controls"><nav id="views"><button value="shade">Bridge</button><button value="sun">Open field</button><button value="turn">Side light</button><button value="aim">Aim</button><button value="reload">Reload</button><button value="fire">Firing</button></nav>
<select aria-label="Comparison" id="build"><option selected value="215">Final vs original</option><option value="214">First glove revision</option><option value="213">Lighting and grain vs initial model</option><option value="212">Initial model vs original</option></select></div>''',g,flags=re.S)
g=g.replace(" :'army';"," :'turn';").replace('value="50"','value="75"')
g=g[:g.index("let scene=")]+"""el('build').onchange=render;
function render(){
 const n=+el('build').value,left=n===213?212:211,right=n,a=[213,215].includes(n)?right:left,b=a===left?right:left;
 el('left').textContent='Before · '+left;
 el('right').textContent='Revised · '+right;
 el('note').textContent='The reviewers saw A ('+a+') and B ('+b+') without the version numbers. The pose is staged. These stills do not assess motion.';
 for(let id of ['a','b'])el(id).href='handcheck'+n+id+'.md';
 buttons.forEach(btn=>btn.setAttribute('aria-pressed',btn.value===view));
 el('before').src=el('left').href='hand'+left+'/'+view+'.png';
 el('after').src=el('right').href='hand'+right+'/'+view+'.png';
 slide()
}
"""+g[g.index("buttons.forEach(btn=>btn.onclick"):]
Path('swift.html').write_text(g)
t=Path('testboots.cjs').read_text().replace('boots.html','swift.html').replace('[197,198,199,202]','[212,213,214,215]').replace('set.size!==24','set.size!==30')
t=t[:t.index(" await p.goto('file://'+__dirname+'/bootviews.html')")]+t[t.index(" await p.goto('file://'+__dirname+'/index.html')"):].replace('bootviews.html','swift.html')
Path('testswift.cjs').write_text(t)
