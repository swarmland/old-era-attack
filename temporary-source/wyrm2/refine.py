from pathlib import Path
s=Path('.tmp/wyrm2/iron.py').read_text()
def sub(old,new):
    global s
    assert old in s,old
    s=s.replace(old,new,1)
sub('(0,1.58,-.14,1.24)', '(0,1.48,-.14,1.09)')
sub('(0,1.72,.56,1.27),(0,2.29,.79,.994),(0,2.96,.73,.77)', '(0,1.62,.51,1.136),(0,2.29,.72,.901),(0,2.96,.61,.742)')
sub('s*.71,1.84,.74,.696,.929,.891','s*.646,1.937,.611,.57,.804,.714')
sub('s*.79,2.29,.26,.59),(s*1.155,1.932,.82,.588','s*.79,2.29,.26,.504),(s*1.155,1.902,.66,.512')
sub('s*1.276,2.245,.89,.315','s*1.168,2.245,.817,.226')
sub('    torso=surface(cut)','''    # Narrow the sternum and sculpt the crease where the forearm folds
    # back against the ribcage. Leave feet and shoulder pivots untouched.
    for i,(x,y,z) in enumerate(v):
        u=min(1.,max(0.,(z-.1)*1.3))*max(0.,1.-((y-1.59)/1.22)**2)
        fold=max(0.,1.-((abs(x)-.96+.31*(y-1.8))/.21)**2)
        v[i]=(x*(1.-.09*u),y,z-u*(.172*fold+.145*abs(x)))
    torso=surface(cut)''')
sub('width=.278+.236*sin','width=.33+.252*sin')
sub('    # Upper skull and articulated', '''    # The loose skin under the jaw breaks up the transition to the neck.
    for side in [-1,1]:
        for i in range(9):
            y=2.33+i*.174
            t=i/8
            z=1.24+.49*t*t
            root=torso.ray_cast(Vector((side*2.,y,z)),Vector((-side,0,0)))[0]
            if root is None: continue
            r=.062+.036*sin(t*pi)
            sweep('482731',[(*root,r),(root.x+side*.097,y-.069,z-.069,r*.91),
                             (root.x+side*.22,y-.171,z-.202,r*.473),
                             (root.x+side*.319,y-.21,z-.346,.005)],6)
    # Upper skull and articulated''')
sub('    face_skin=surface(cut)','''    # Carve oval nares into the continuous nasal bridge. The inner
    # alar surface has its own pigment, with a raised outer rim.
    for i in range(first,len(v)):
        x,y,z=v[i]
        if y<4.282 or z<3.49: continue
        dx=abs(x)-.314
        dz=z-3.751
        r=hypot((dx+.18*dz)/.096,dz/.158)
        inset=max(0.,1.-r*r)
        lip=max(0.,1.-((r-1.08)/.61)**2)
        v[i]=(x,y+.048*lip-.123*inset,z-.032*inset)
    for j in range(cut,len(f)):
        pts=[v[i] for i in f[j]]
        x,y,z=[sum(a)/len(a) for a in zip(*pts,strict=True)]
        if y>4.284 and hypot((abs(x)-.314+.18*(z-3.751))/.096,(z-3.751)/.158)<.86:
            cols[j]='180e15'
    face_skin=surface(cut)''')
sub("""        orb('682333',s*.31,4.418,3.782,.133,.077,.177,12)
        orb('180e15',s*.323,4.469,3.825,.073,.031,.112,12)""",'''        # Thick rear edge of the nostril tapers towards the tip.
        sweep('6e3326',[(s*.212,4.416,3.742,.018),(s*.246,4.493,3.633,.034),
                        (s*.358,4.497,3.596,.042),(s*.431,4.441,3.704,.031),
                        (s*.394,4.386,3.867,.006)],8)''')
sub('s*.693','s*.693') if 's*.693' in s else None
sub('    jawline=len(v)', '''    # Broken rows of small spikes behind the orbital ridge.
    for s in (-1,1):
        for i in range(6):
            z=2.71-.168*i
            y=4.83+.107*sin(i*.59)
            hit=face_skin.ray_cast(Vector((s*1.8,y,z)),Vector((-s,0,0)))[0]
            if hit is None: continue
            r=.086+.034*cos(i*1.96)
            barb(ridge,(hit.x-.032*s,y,z),(s*.169,.163+.12*sin(i*3.7),-.461),r)
    jawline=len(v)''')
sub('    attach(start,9)','''    for s in [-1,1]:
        # The keratin cutting edge nests inside the upper lip.
        sweep('542531',[(s*.521,3.894,2.751,.123),(s*.51,3.836,3.021,.104),
                         (s*.423,3.81,3.38,.096),(s*.364,3.804,3.693,.093),
                         (s*.221,3.806,3.911,.084),(0,3.837,3.986,.078)],9)
        for j in range(6):
            z=2.63+.191*j
            barb(ridge,(s*(.506-.027*j),3.703,z),(s*.119,-.19-.079*cos(j*3.),-.228),.069)
    attach(start,9)''')
sub('wrist=Vector((3.71,6.68,.12))','wrist=Vector((3.71,6.27,.12))')
sub('1.,2.48,0,.498),(1.76,3.,-.681,.395','1.,2.48,0,.573),(1.76,3.,-.681,.456')
sub('q.y+=.612*sin(pi*u)*t**4','q.y+=(.76-.081*j)*sin(pi*u)*t**4')
sub('q.z+=sin(pi*u)*(.49+.049*sin(7*pi*u))*sin(t*pi)','''# Slack falls into pleats between the wing fingers.
                    q.z+=sin(pi*u)*(.46+.064*sin(7*pi*u+t*2.1)+.019*cos(15*pi*u))*sin(t*pi)
                    q.z+=.043*sin(t*15.+u*4.)*sin(pi*u)*t''')
Path('art/forge.py').write_text(s)
