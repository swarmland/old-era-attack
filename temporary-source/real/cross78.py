from pathlib import Path
s=Path('kicks.gd').read_text()
a=s.index(' g.pick=3')
b=s.index(' # Let deferred')
r=s[a:b].replace(' g.pick=3',''' if g.me>=0: g.reset()
 g.pick=role''').replace(' g.hud.visible=true',''' g.hud.visible=role==3
 g.pitch=-.119
 g.yaw=-PI*.5+.19''').replace(' m.u[3].p=', ''' m.u[1].p=p+Vector2(-9.,2.)
 m.u[1].goal=m.u[1].p
 m.u[3].p=''').replace('var times={0:"start",11:"windup",13:"burst",15:"reaction",18:"brace",23:"recover",32:"fight",49:"clash",79:"end"}','var times={11:"windup",15:"reaction",49:"clash"}').replace('for i in 80:', 'for i in 50:').replace('await snap(times[i])','await snap(["","first","hero","army"][role]+times[i])')
Path('cross78.gd').write_text(s[:a]+' for role in [1,2,3]:\n'+''.join(' '+line+'\n' for line in r.splitlines())+s[b:])
p=Path('capture.cjs')
s=p.read_text().replace("process.argv[2].startsWith('outcomes')?", "process.argv[2].startsWith('crossview')?'/cross78.gd':process.argv[2].startsWith('outcomes')?")
p.write_text(s)
