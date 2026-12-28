from pathlib import Path
p=Path('art/forge.py')
s=Path('.tmp/roost/orig/forge.py').read_text()
i=s.index('    for s in [-1,1]:',s.index('# Each membrane'))
j=s.index('def farm()',i)
wing=s[i:j].replace('    for s in [-1,1]:','    def wing(s,rest):')
wing=wing.replace('        sweep(hide,[sided(p) for p in arm],12)', '''        # The resting wrist rolls toward the collarbone on the right.
        # On the left the elbow stays high, supporting an arched canopy.
        mantle=rest and s>0
        if rest:
            if mantle:
                bends=[(1.62,3.36,1.12),(1.73,3.24,.79),(1.84,3.09,.44),
                       (1.96,2.89,.04),(2.04,2.69,-.38),(2.09,2.49,-.81),
                       (2.,2.36,-1.18),(1.8,2.43,-1.07),(1.63,2.55,-.79),
                       (1.48,2.61,-.46)]
            else:
                bends=[(2.46,5.83,-1.45),(2.51,5.47,-1.97),(2.6,5.07,-2.31),
                       (2.68,4.58,-2.55),(2.65,4.15,-2.61),(2.56,3.81,-2.55),
                       (2.42,3.59,-2.31),(2.25,3.39,-1.99),(2.03,3.19,-1.43),
                       (1.76,3.,-.681)]
            arm=[(*pos,arm[i][3]) for i,pos in enumerate(bends)]+arm[len(bends):]
            wrist=Vector(bends[0])
            elbow=Vector(bends[6])
        sweep(hide,[sided(p) for p in arm],12)''')
wing=wing.replace('barb(horn,sided(wrist),(s*.237,.568,.42),.184)','barb(horn,sided(wrist),(s*.113,-.326,.44) if rest else (s*.237,.568,.42),.148)')
wing=wing.replace('        def digit(j,t,wrist=wrist,ends=ends):','''        if mantle:
            ends=[(2.22,1.3,-3.7),(2.34,1.19,-3.04),(2.32,1.24,-2.37),
                  (2.16,1.36,-1.78),(1.12,1.69,-1.52)]
        elif rest:
            ends=[(2.96,1.52,-8.21),(2.81,2.38,-6.7),(2.48,2.29,-5.14),
                  (1.94,1.63,-3.74),(1.08,1.61,-1.999)]
        def digit(j,t):''')
wing=wing.replace('            q+=Vector((.281,.661 if not j else .354,.246))*sin(pi*t)','''            if mantle:
                q+=Vector((.59-.068*j,.45-.234*j,-.086))*sin(pi*t)
            elif rest:
                q+=Vector((.53,1.06-.22*j,-.36))*sin(pi*t)
            else:
                q+=Vector((.281,.661 if not j else .354,.246))*sin(pi*t)''')
wing=wing.replace('                    q.y+=(.76','                    q.y+=(.19 if mantle else .76').replace('q.z+=sin(pi*u)*(.46','q.z+=sin(pi*u)*(.46').replace('                    v.append(tuple(round(c,4) for c in sided(q)))','''                    if mantle:
                        q.x-=.185*sin(pi*u)*sin(pi*t)
                        q.y-=.066*sin(pi*u)*t
                    v.append(tuple(round(c,4) for c in sided(q)))''')
wing=wing.replace('(.19 if mantle else .76-.081*j)','(.13 if mantle else .76-.081*j)')
wing+='''    # Generate both poses with identical topology. Only the wing suffix
    # needs to travel with the exported kit.
    base=len(v)
    cut=len(f)
    for side in (-1,1): wing(side,True)
    folded=v[base:]
    del v[base:],f[cut:],cols[cut:]
    for side in (-1,1): wing(side,False)
    assert len(folded)==len(v)-base
    return base,folded

'''
s=s[:i]+wing+s[j:]
s=s.replace("if k=='dragon': wyrm()","if k=='dragon': wing_start,roost=wyrm()").replace("    elif k=='dragon': kit[k].append(shelter())","""    elif k=='dragon':
        kit[k].extend([shelter(),wing_start,roost])
        obj.shape_key_add(name='Flight')
        rest=obj.shape_key_add(name='Roost')
        for index,(x,y,z) in enumerate(roost,wing_start):
            rest.data[index].co=(x,-z,y)""")
p.write_text(s)
