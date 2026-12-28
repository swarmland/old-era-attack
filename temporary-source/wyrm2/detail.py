from pathlib import Path
s=Path('.tmp/wyrm2/copper.py').read_text()
i=s.index('        # Scalloped upper lip')
j=s.index('        for i in range(8):',i)
lip=s[i:j].replace("'53282a'","red").replace('3.978,4.049,.092','4.022,4.001,.117').replace('3.981,4.018,.097','4.012,3.97,.115').replace('3.982,3.917,.104','4.013,3.89,.118')
s=s[:i]+s[j:]
s=s.replace('    fuse(first,cut,red,.023,5700)',lip+'''    fuse(first,cut,red,.022,6530)''')
i=s.index('    for j in range(cut,len(f)):',s.index('    # Carve oval'))
j=s.index('    face_skin=surface',i)
s=s[:i]+s[j:]
s=s.replace('        # Thick rear edge', '        # Thick rear edge')
s=s.replace('        # Recess the eye','        # Recess the eye').replace('2.827,.22,.131,.195,20','2.827,.211,.112,.18,14')
s=s.replace('[.092,.236,.099,.061,.072,.112,.134,.072]','[.147,.277,.122,.095,.107,.136,.178,.087]').replace('3.852+.014*j','3.794+.014*j').replace('x=s*(.102+.17*j)','x=s*(.088+.173*j)')
s=s.replace('        # The keratin cutting edge','        # The keratin cutting edge')
s=s.replace('    jawline=len(v)','''    # The corners of the mouth stretch with the jaw. Each row carries
    # a continuous weight from the hard palate to the mobile mandible.
    for s in [-1,1]:
        for row in range(7):
            t=row/6
            for j in range(9):
                u=j/8
                z=2.34+.89*u-.131*sin(t*pi)*u
                x=.526+.116*sin(pi*u)-.079*u-.107*t-.038*sin(t*pi)
                y=4.124-.091*u-t*(.38-.119*u)
                v.append((s*x,y,z))
                if j and row:
                    a=len(v)-1
                    ids=[a-10,a-9,a,a-1]
                    face('772938',ids if s==1 else ids[::-1])
    jawline=len(v)''')
s=s.replace('if i>=jawline: y+=.075*t','if i>=jawline: y+=.064*t')
s=s.replace('        sweep(hide,[sided(p) for p in [(1.,2.48,0,.573)','        sweep(hide,[sided(p) for p in [(.67,2.32,.03,.579),(1.,2.48,0,.573)')
s=s.replace('(.843', '(.843')
s=s.replace('        for j in range(6):\n            barb(ridge,(s*1.05,2.48,.48-.39*j),(s*.61,.48,-.55),.221)\n            scale(red,(s*1.37,2.15,.39-.39*j),(0,0,-s*.29),(0,.55,.21),(s*.21,0,0))','''        # Root spines into the shoulder surface so the tips remain free.
        for j in range(6):
            z=.48-.39*j
            hit=torso.ray_cast(Vector((s*.88,4.,z)),Vector((0,-1,0)))[0]
            if hit is None: continue
            barb(ridge,(hit.x,hit.y-.119,z),(s*.52,.484,-.55),.206)''')
Path('art/forge.py').write_text(s)
