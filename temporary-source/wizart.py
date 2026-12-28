p='art/forge.py'
s=open(p).read().replace("stonewarden reaver'.split()","stonewarden reaver archon geomancer stormbinder golem'.split()")
i=s.index('        part(navy,x,y+1.565')
j=s.index('        X=x+.519',i)
s=s[:i]+'''        if lineage==1:
            # Crescent crown and a pair of swept leaf mantles.
            for side in [-1,1]:
                for j in range(3):
                    part(['418960','94f4ac','edffcc'][j],side*.17,1.56,-.11*j,.122,.71-j*.06,.002,6,rot=(-.24,0,-side*(.34+j*.29)))
                    part('54b582',side*.28,1.03,-.2*j,.11,.6-j*.065,.01,6,rot=(-.55,0,-side*.9))
            orb('ceff8b',0,1.77,.1,.125,.25,.12)
        elif lineage==2:
            part(navy,0,1.61,0,.385,.245,.31,8)
            part(gold,0,1.82,0,.36,.07,.32,8)
            part(team,0,1.89,0,.32,.22,.105,8)
            for i in range(-2,3):
                part('d67b37',i*.082,.64+abs(i)*.13,.32,.018,.72-abs(i)*.13,.094,6)
                part(gold,i*.082,.85+abs(i)*.11,.32,.063,.064,.069,6)
            for side in [-1,1]:
                box(slate,side*.44,.98,0,.43,.38,.55)
                box(gold,side*.44,1.33,0,.46,.064,.59)
        elif lineage==3:
            part('563486',0,1.56,0,.38,.42,.19,7)
            for side in [-1,1]:
                part(ivory,side*.215,1.6,0,.14,.39,.087,7,rot=(0,0,-side*1.07))
                part(trim,side*.55,1.78,0,.092,.44,.006,7,rot=(-.21,0,side*.34))
                part(trim,side*.15,1.21,.27,.056,.206,.006,6,rot=(.12,0,-side*.26))
                for j in range(3):
                    part('c27af7',side*.36,1.12,-.18*j,.12,.59,.003,5,rot=(-.43,0,-side*(.6+.27*j)))
            orb('edb1ff',0,1.72,.28,.091,.162,.084)
        else:
'''+''.join('    '+line for line in s[i:j].splitlines(True))+s[j:]
s=s.replace("part('36c5cc',X", "part(['36c5cc','53b56d','e87126','ab36ed'][lineage],X").replace("part('a8fff5',X","part(['a8fff5','ceff8b','ffd77e','f4aaff'][lineage],X")
s=s.replace("    elif k in ['sun_knight','stonewarden','reaver']:", """    elif k in ['archon','geomancer','stormbinder']:
        person(0,0,0,'wizard',['wizard','archon','geomancer','stormbinder'].index(k))
    elif k=='golem':
        for side in [-1,1]:
            box(slate,.35*side,0,0,.61,.94,.68)
            box(dark,side*.96,1.02,0,.64,1.24,.85)
            box(steel,side*.96,2.17,0,.85,.64,.98)
            box(team,side*.96,1.3,0,.68,.17,.89)
        part(slate,0,.8,0,.63,1.72,.93,6)
        part(team,0,1.45,0,.832,.15,.85,6)
        part(dark,0,2.5,0,.55,.77,.42,6)
        for i in [-1,1]: box('ffe965',.18*i,2.91,.43,.23,.093,.12)
        box(gold,0,1.72,.74,.5,.5,.12,rot=(0,0,.785))
    elif k in ['sun_knight','stonewarden','reaver']:""")
open(p,'w').write(s)
