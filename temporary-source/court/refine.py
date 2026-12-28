from pathlib import Path
p=Path('art/forge.py')
s=p.read_text().replace('    if role not in (\'king\',\'wizard\',\'villager\'):',"""    if role in ('archer','scout'):
        portrait(x,y,z,'villager',race,False)
        loft([navy,team,team,navy],[(x,y+h,z+off,r,d) for h,off,r,d in [
            (1.51,0,.289,.285),(1.558,0,.31,.349),(1.685,-.044,.291,.276),
            (1.818,-.141,.164,.151),(1.841,-.315,.008,.019)]],16,.032)
        return
    if role not in ('king','wizard','villager'):""")
a=s.index('        loft([navy,slate,\'15202a')
b=s.index('    skin=[',a)
s=s[:a]+'''        loft([navy,slate,slate,'10151b','10151b',c,'576473',slate,slate,steel],
             [(x,y+h,z+o,r,d) for h,r,d,o in [
              (1.176,.171,.185,0),(1.228,.211,.215,.036),(1.332,.238,.279,.034),
              (1.391,.248,.273,.021),(1.453,.259,.262,.013),(1.478,.264,.272,.011),
              (1.499,.282,.301,.01),(1.561,.267,.272,-.015),(1.678,.227,.235,-.022),
              (1.738,.146,.149,-.023),(1.762,.049,.056,-.026)]],24 if hero else 12)
        for side in (-1,1):
            sweep(c,[(x+side*a,y+b,z+d,r) for a,b,d,r in [
                (0,1.424,.299,.023),(.113,1.455,.268,.027),(.234,1.48,.151,.019),(.274,1.491,0,.013)]])
            sweep(slate,[(x+side*a,y+b,z+d,r) for a,b,d,r in [
                (.141,1.215,.184,.022),(.198,1.316,.181,.044),(.23,1.447,.135,.043),(.261,1.507,.051,.024)]])
            if hero:
                for j in range(3):
                    orb(brass,x+side*.205,y+1.325+.05*j,z+.207,.015,.016,.014,5)
                for j in range(4):
                    a=side*(.045+.034*j)
                    sweep('0c1117',[(x+a,y+1.28,z+.294-.97*a*a,.009),(x+a,y+1.37,z+.311-2.27*a*a,.01)],5)
            if role=='guard':
                sweep([brass,gold,ivory],[(x+side*a,y+b,z+d,r) for a,b,d,r in [
                   (.221,1.45,0,.062),(.301,1.54,-.017,.085),(.37,1.704,-.083,.056),(.373,1.932,-.19,.002)]])
        sweep(c,[(x,y+h,z+d,r) for h,d,r in [
            (1.246,.26,.008),(1.342,.317,.021),(1.435,.296,.038),(1.504,.301,.032),
            (1.664,.223,.026),(1.757,.072,.018),(1.756,-.108,.008)]])
        return
''' +s[b:]
s=s.replace('        X=i*.165+x','        X=i*.165+x\n        leg_start=len(v)')
s=s.replace("        if k not in ['cavalry','scout']:\n            joints",'''        if k not in ['cavalry','scout']:
            # Ease the feet apart below the hip, retaining the knee seam.
            for j in range(leg_start,len(v)):
                u,h,d=v[j]
                t=min(1.,max(0.,(.61-h+y)*2.1))
                twist=.157*i*t
                v[j]=(round(X+(u-X)*cos(twist)+(d-z)*sin(twist)+i*t*.048,4),h,
                      round(z+(d-z)*cos(twist)-(u-X)*sin(twist)-t*i*.108,4))
            joints''')
s=s.replace('        part(leather,X,y+.143,z,.119,.028,n=12)','''        part(leather,X,y+.143,z,.119,.028,n=12)
        loft([navy,leather,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
            (.004,.119,.149,.258),(.025,.119,.148,.26),(.071,.124,.145,.244),(.094,.147,.114,.186)]],14)
        if articulated:
            for h in [.197,.261]:
                part('402827',X,y+h,z,.139,.024,n=12,d=.154)
                box(brass,X+i*.067,y+h,z+.134,.046,.024,.012)''')
s=s.replace('            X+=copysign(.28*min(1.,(1.46-Y)*2.8),X)\n            Z+=.258*(1.45-Y)','''            t=min(1.,(1.46-Y)*2.8)
            X+=copysign(.314*t,X)
            Z+=.292*t-.31*max(0.,1.139-Y)
            Y+=.14*t''')
s=s.replace('    start=len(v)\n    person(0,.682,-.06,k)','''    for s in (-1,1):
        sweep(leather,[(s*.28,1.526,-.07,.047),(s*.416,1.231,.218,.026),
                       (s*.468,.906,.187,.019),(s*.468,.81,.164,.018),(s*.327,.81,.164,.018)])
        orb('cfba99',s*.177,1.898,1.24,.012,.009,.011)
        sweep(chestnut,[(s*.149,1.871,1.285,.019),(s*.162,1.922,1.221,.035),(s*.153,1.914,1.157,.022)])
        sweep(leather,[(s*.16,1.64,1.446,.021),(s*.165,1.76,1.317,.023),(s*.183,1.862,1.155,.022),(s*.13,1.989,1.02,.018)])
        if k=='cavalry':
            sweep([slate,team,team,slate],[(s*a,h,d,r) for a,h,d,r in [
                (.07,1.217,1.036,.13),(.236,1.236,.934,.117),(.314,1.207,.757,.118),(.358,1.232,.55,.092),(.339,1.392,.268,.061)]])
            orb(brass,s*.292,1.21,.891,.062,.069,.051)
    if k=='cavalry':
        orb(brass,0,1.207,1.123,.103,.142,.054)
        orb(team,0,1.211,1.153,.082,.116,.046)
        sweep(steel,[(0,1.709,1.498,.018),(0,1.812,1.43,.059),(0,1.986,1.304,.098),(0,2.051,1.149,.068)])
    start=len(v)
    person(0,.682,-.06,k)''')
s=s.replace('    if race==1:\n        for s','    if race==1:\n        for s')
s=s.replace('    # Domed escutcheon.', '    # Domed escutcheon.')
s=s.replace('    for i in range(3 if not mage else 0):\n        part(team if mage else \'576473\',','    for i in range(0 if mage else 3):\n        part(\'576473\',')
s=s.replace('    """Bake short-range sky occlusion once per vertex for static geometry."""','    """Bake local occlusion in the rest pose, with shorter rays for cloth and armor."""')
s=s.replace('    box(brass,0,1.679,.784,.591,.591,.155,(0,0,.785))\n    box(team,0,1.773,.878,.453,.453,.095,(0,0,.785))\n    box(\'ffe965\',0,1.921,.938,.234,.234,.07,(0,0,.785))','''    for side in (-1,1):
        for j in range(4):
            rock(rng,side*(.884+j*.164),.576-.018*j,.125,.343+.097*sin(j),'565c64',.735)
        for j in range(3):
            sweep(['4d555b','626567',brass],[(side*a,b-j*.148,d,.063) for a,b,d in [
                (.138,2.38,.853),(.39,2.435,.746),(.596,2.54,.539),(.807,2.64,.305)]])
        sweep('ffe965',[(side*a,b,c,r) for a,b,c,r in [
            (.112,2.088,.972,.023),(.339,2.24,.851,.016),(.432,2.196,.794,.022),(.527,2.386,.716,.008)]])
    for color,depth,radius in [(brass,.792,.347),(team,.863,.292),('4d555b',.92,.213)]:
        part(color,0,2.058,depth,radius,.077,n=12,rot=(pi/2,0,0))
    loft(['ff9534','ffe965','ffe965'],[(0,h,1.013,r,r*.51) for h,r in [
        (1.863,.005),(2.006,.135),(2.128,.129),(2.261,.004)]],6)''')
p.write_text(s)
