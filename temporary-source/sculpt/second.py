from pathlib import Path
p=Path('art/forge.py')
s=Path('.tmp/sculpt/first.py').read_text()
a=s.index('    loft(([team,navy')
b=s.index('    part(leather,x,y+.683',a)
s=s[:a]+'''    if hero:
        coat=team if mage else slate
        rows=[(.604,.321,.241,0),(.719,.301,.21,0),(.8,.298,.221,.008),
              (.857,.314,.231,.015),(.94,.346,.246,.023),(1.018,.385,.263,.026),
              (1.062,.395,.253,.022),(1.114,.376,.224,.016),(1.165,.327,.194,.009),(1.23,.185,.145,0)]
        base=len(v)
        loft([coat,navy]+[coat]*7,[(x,y+h,z+o,r,d) for h,r,d,o in rows],32)
        for j in range(base,len(v)):
            u,h,d=v[j]
            # Breastbone and the curved undercut over the lower ribs.
            front=max(0.,d-z)/.29
            chest=max(0.,1.-abs(h-y-1.04)/.197)
            relief=.023*cos((u-x)*14.) if not mage else .014*sin(23*(u-x)+8*(h-y))
            v[j]=(u,h-.036*front*chest,d+front*chest*relief)
        if not mage:
            for i in range(3):
                base=len(v)
                h=.795+i*.053
                r=.323+.019*i
                loft([brass,slate,slate],[(x,y+h+a,z+.014,r*w,(.248+i*.016)*w)
                     for a,w in [(0,1.),(.008,1.004),(.021,1.),(.074,.977)]],24)
                for j in range(base,len(v)):
                    u,b,d=v[j]
                    v[j]=(u,b+.046*abs(u-x)/r-.028*max(0,d-z),d)
    else:
'''+''.join('    '+line for line in s[a:b].splitlines(True))+s[b:]
s=s.replace('(.602,.311,.23,0)', '(.602,.311,.23,0)')
s=s.replace('        if not mage:\n            for i in range(3):','        if not mage:\n            for i in range(3):')
s=s.replace('    if not hero: loft([navy,team,team,brass,team]', '    else: loft([navy,team,team,brass,team]').replace(']],24 if hero else 12,.037)',']],12,.037)')
s=s.replace('    orb(\'5c3026\',x,y+1.339,z+.241,.078,.014,.022,12)','''    # Sculpt the lower lip and taper the mouth toward the cheek.
    for side in (-1,1):
        for tint,dy in [('93584a',.007),('63392f',0.),('af705c',-.009)]:
            strand(tint,[(side*u,1.343+dy+curve,d,r,r*.85) for u,curve,d,r in [
                (0,0,.245,.006),(.018,.002,.245,.008),(.047,.001,.239,.007),(.068,-.003,.221,.002)]])
    if race==1:
        # Swept fringe leaves the brow jewel visible.
        lock(hair,[(0,1.59,-.04,.221,.205),(0,1.646,-.019,.218,.222),
                   (0,1.705,-.024,.179,.183),(-.016,1.751,-.023,.097,.099),(-.034,1.765,-.024,.01,.008)],24)
        for side in [-1,1]:
            for j in range(5):
                strand(hair,[(side*u,h-.011*j,d-.013*j,w,w*1.18) for u,h,d,w in [
                    (.018,1.691,.157,.016),(.091,1.664,.192,.038),(.163,1.621,.168,.042),
                    (.212,1.553,.111,.033),(.222,1.426-.018*j,.099,.019),(.189,1.356-.016*j,.119,.002)]])''')
s=s.replace('1.217,.094,.126,.078','1.213,.049,.081,.103').replace('1.259,.139,.167,.055','1.235,.109,.144,.066),(1.27,.149,.174,.052')
s=s.replace('1.339,z+.241','1.339,z+.241')
s=s.replace('(.032,0,.226,.009),(.061,.017,.227,.009),(.095,.019,.223,.01),(.13,.011,.197,.015)','(.032,0,.226,.008),(.061,.015,.227,.009),(.095,.016,.223,.01),(.13,.008,.197,.013)')
s=s.replace('(.016,1.495,.238,.007,.006),(.053,1.493,.236,.015,.014),(.105,1.503,.215,.016,.014)','(.024,1.493,.239,.005,.005),(.053,1.491,.237,.012,.013),(.105,1.502,.215,.013,.014)')
s=s.replace('1.177+.047*sin(j*2.),.226,-.032','1.145+.078*sin(j*2.+s),.253,-.024')
s=s.replace('(.044,1.169,.121,.084),(.139,1.243,.065,.071),(.246+j*.038,1.381-.044*j,-.014,.002)','(.048,1.155,.118,.071),(.148,1.213,.059,.053),(.229+j*.026,1.321-.044*j,-.014,.002)')
s=s.replace('height=1.534+(h-1.23)*(.545 if k in (\'wizard\',\'king\') else .587)','height=1.528+(h-1.23)*(.569 if k in (\'wizard\',\'king\') else .6)')
s=s.replace('    if hero:\n        surcoat(x,y,z,mage)','    if hero:\n        surcoat(x,y,z,mage)')
p.write_text(s)
