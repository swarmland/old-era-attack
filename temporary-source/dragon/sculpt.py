def wyrm():
    # Local forward +Z. Sweep changing cross sections along spine and limbs.
    hide='81332c'; red='ad452b'; belly='c28a54'; ridge='412331'; horn='d6b07d'
    def sweep(c,points,n=10):
        centers=[Vector(p[:3]) for p in points]
        last=None
        for j,(p,data) in enumerate(zip(centers,points)):
            t=(centers[min(j+1,len(points)-1)]-centers[max(0,j-1)]).normalized()
            ref=last if last is not None else (Vector((1,0,0)) if abs(t.x)<.9 else Vector((0,0,1)))
            u=(ref-t*ref.dot(t)).normalized()
            last=u
            w=t.cross(u)
            base=len(v)
            for i in range(n):
                a=tau*i/n
                q=p+u*cos(a)*data[3]+w*sin(a)*data[-1]
                v.append(tuple(round(value,4) for value in q))
            if j==0:
                face(c,list(reversed(range(base,base+n))))
                continue
            for i in range(n):
                k=base+i; l=base+(i+1)%n
                face(c,[k-n,l-n,l,k])
        face(c,list(range(base,base+n)))
    spine=[(-1.9,.29,-5.8,.035),(-.8,.29,-5.7,.14),(.49,.34,-5.12,.23),(.9,.53,-4.1,.31),(.62,.93,-3.2,.48),(0,1.26,-2.17,.76),(0,1.57,-1.03,1.17),(0,1.85,.04,1.28),(0,2.12,.78,1.1),(0,2.69,1.18,.75),(0,3.43,1.24,.609),(0,4.06,1.52,.55),(0,4.34,2.04,.49)]
    sweep(hide,spine,20)
    for i,(x,y,z,r) in enumerate(spine[1:-1]):
        Y=y+r*.88
        sweep(ridge,[(x,Y-.1,z,r*.32),(x,Y+r*.48,z-.29,r*.18),(x,Y+r*.82,z-.78*r,.013)],7)
    for i in range(9):
        t=i/8
        orb(belly,0,1.74+t*2.46,1.43+.63*t+.11*sin(t*pi),.77-.39*t,.235,.21,12)
    sweep(red,[(0,4.3,1.54,.39,.49),(0,4.48,2.02,.79,.72),(0,4.42,2.62,.73,.54),(0,4.24,3.11,.49,.34),(0,4.23,3.61,.435,.268),(0,4.22,3.79,.32,.168)],16)
    sweep(ridge,[(0,3.99,2.22,.49,.32),(0,3.67,3.1,.45,.155),(0,3.55,3.63,.37,.13)])
    orb('f78431',0,3.87,2.97,.36,.11,.59)
    for s in [-1,1]:
        orb(ridge,s*.549,4.46,2.83,.231,.202,.205)
        orb('ffe965',s*.563,4.47,2.946,.173,.093,.137)
        orb('22151b',s*.55,4.47,3.065,.026,.093,.021)
        orb(ridge,s*.237,4.36,3.686,.081,.053,.093)
        sweep(ridge,[(s*.28,4.52,3.15,.095),(s*.65,4.72,2.76,.166),(s*.94,4.91,2.11,.014)])
        for j in range(4):
            x=s*(.34+.043*j); z=3.56-.24*j
            sweep(horn,[(x,4.07,z,.088),(x,3.89-.18*(j==1),z-.038,.005)],6)
        sweep(horn,[(s*.52,4.81,2.03,.254),(s*.83,5.18,1.65,.205),(s*1.02,5.49,1.32,.12),(s*1.07,5.98,.89,.012)])
        for i in range(3):
            sweep(red,[(s*.56,4.45-i*.233,2.28,.23),(s*1.08,4.48-i*.26,1.91,.163),(s*(1.54-.09*i),4.72-.34*i,1.28,.01)])
        for fore in (False,True):
            z=1. if fore else -1.55
            sweep(hide,[(s*.76,1.96,z,.63),(s*1.37,1.34,z+.27,.53),(s*1.56,.75,z-.22,.29),(s*1.61,.22,z+.38,.244)],12)
            orb(red,s*1.62,.236,z+.43,.42,.221,.486)
            for j in [-1,0,1]:
                x=s*1.62+j*.256
                sweep(horn,[(x,.24,z+.64,.135),(x+j*.036,.178,z+1.,.092),(x+j*.11,.031,z+1.25,.012)],7)
        for j in range(6):
            orb(red,s*(1.09+.126*sin(j*.69)),2.13,.61-.398*j,.161,.29,.325)
        # Ribbed, scalloped sails attached to an articulated shoulder.
        start=len(f)
        elbow=(2.63,3.42,-.95)
        wrist=(4.22,5.51,.19)
        def sided(p): return (s*p[0],*p[1:])
        sweep(hide,[sided(p) for p in [(1.,2.48,0,.41),(*elbow,.32),(*wrist,.194),(4.48,6.12,.33,.012)]])
        ends=[(7.49,3.16,-1.18),(6.41,1.9,-2.42),(5.07,1.24,-3.03),(3.13,1.07,-3.28),(1.13,1.81,-1.3)]
        for j,end in enumerate(ends):
            sweep(ridge,[sided(p) for p in [(*wrist,.138),(*end,.024)]],7)
            if not j: continue
            prev=Vector(ends[j-1])
            for row in range(9):
                t=row/8
                for i in range(7):
                    u=i/6
                    q=Vector(wrist).lerp(prev.lerp(Vector(end),u),t)
                    q.y+=.39*sin(pi*u)*t**4
                    q.z+=.35*sin(pi*u)*sin(t*pi)
                    v.append(tuple(round(c,4) for c in sided(q)))
                    if row and i:
                        a=len(v)-1
                        face('b65135' if i in (1,6) else ('632331' if row==8 else '8f302c'),[a-8,a-7,a,a-1])
        sweep(red,[sided(p) for p in [(*elbow,.184),(1.13,1.81,-1.3,.09)]])
        for j in range(start,len(f)): joints[j]=s*7

def crags():
    rng=random.Random(808)
    for j in range(17):
        x=(j-8)*2.32
        rock(rng,x,0.,rng.uniform(3.,5.4),rng.uniform(8.,19.),rng.choice(['534f50','504544','655c53','423f40']))
        rock(rng,x,3.3,rng.uniform(2.,3.),rng.uniform(3.,9.),'686059')
        for i in range(4):
            rock(rng,x+rng.uniform(-1,1),5.4,rng.uniform(.15,.51),rng.uniform(.32,1.64),'ed9429')
    for s in [-1,1]:
        for j in range(7):
            rock(rng,s*(12.8+j*.43),5.3+j*1.05,2.72,8.9-j*.96,'665853')
