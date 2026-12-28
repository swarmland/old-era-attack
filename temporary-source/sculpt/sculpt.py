from pathlib import Path
p=Path('art/forge.py')
s=Path('.tmp/sculpt/original/forge.py').read_text()
s=s.replace('def garments(x,y,z,mage,hero):','''def surcoat(x,y,z,mage):
    """Front and rear pleats open over the forward leg, narrowing at the hip."""
    rows=([(.082,.491),(.096,.489),(.132,.476),(.149,.471),(.205,.456),(.32,.419),(.44,.397),(.53,.358),(.64,.331),(.712,.302)]
          if mage else [(.412,.374),(.427,.377),(.468,.362),(.557,.341),(.627,.324),(.72,.298)])
    sections=48 if mage else 32
    for j,(h,r) in enumerate(rows):
        t=(h-rows[0][0])/(rows[-1][0]-rows[0][0])
        for i in range(sections):
            a=tau*i/sections
            pleat=sin(a*8.+1.6*t)+.46*cos(a*12.-t)
            width=r*(1.+.053*pleat)
            hem=(.028*sin(3*a+.8)+.015*cos(7*a)+.024*cos(a))*(1-t)**2
            dz=-.095*cos(a)*(1-t)+.036*sin(a*3+t)*(1-t)
            v.append((x+width*cos(a),y+h+hem,z+width*.84*sin(a)+dz))
            if j and i==sections-1:
                start=len(v)-sections*2
                for q in range(sections):
                    b=start+q
                    c=start+(q+1)%sections
                    face(brass if j==1 else navy if j==2 else team,[b,b+sections,c+sections,c])

def garments(x,y,z,mage,hero):''')
s=s.replace('    if mage:\n        profile=[(.054','    if hero:\n        surcoat(x,y,z,mage)\n    elif mage:\n        profile=[(.054')
s=s.replace('        box(leather,x-.296,y+.594,z+.134,.136,.193,.124,rot=(0,-.42,0))','''        loft([leather,leather,"845035",leather],[(x-.302,y+h,z+.137,w,d) for h,w,d in [
            (.583,.047,.039),(.61,.081,.073),(.707,.084,.071),(.735,.086,.074),(.777,.059,.052)]],12)
        orb(brass,x-.312,y+.704,z+.208,.016,.016,.009)
        # Trapezius and collar dip at the sternum and wrap around the neck.
        loft(navy,[(x,y+h,z+off,r,r*.87) for h,off,r in [
            (1.126,0,.246),(1.204,0,.172),(1.275,.026,.125),(1.396,.051,.117)]],20)
        base=len(v)
        loft([navy,team,team,brass,team,navy],[(x,y+h,z,r,d) for h,r,d in [
            (1.114,.406,.26),(1.131,.408,.261),(1.176,.372,.243),(1.213,.311,.206),
            (1.225,.305,.199),(1.256,.226,.17),(1.281,.16,.149)]],32,.021)
        for j in range(base,len(v)):
            u,h,d=v[j]
            dip=max(0.,(d-z)*.47)*(1.-min(1.,abs(u-x)*2.45))**2
            v[j]=(u,h-dip-(u-x)**2*.29,d)''')
s=s.replace('    loft([navy,team,team,brass,team],[(x,y+h,z,d,d*.89)', '    if not hero: loft([navy,team,team,brass,team],[(x,y+h,z,d,d*.89)')
s=s.replace('    if k in (\'scout\',\'cavalry\') and s<0: hand=', '''    if hero:
        # Offset elbows from the waist and vary the two wrist elevations.
        elbow=(X+s*(.086 if not mage else .036),y+.886,z-.072)
        if ranged:
            elbow=(X+s*.095,y+.892,z+.042 if s<0 else z-.059)
        elif mage:
            hand=(X+s*.023,y+.683,z+.104) if s<0 else (X+.063,y+.932,z+.336)
        elif s>0: hand=(X+.085,y+(.788 if k=='king' else .83),z+.353)
    if k in ('scout','cavalry') and s<0: hand=''')
a=s.index('    sweep([sleeve_color,sleeve_color,navy]')
b=s.index('        if hero:\n            for a in [-.67',a)
s=s[:a]+'''    if hero:
        # Deltoid, upper arm, elbow and tapered cuff follow the joint axis.
        top=Vector((X,y+1.143,z))
        sweep([sleeve_color]*4+[navy,leather],
              [(*top.lerp(Vector(elbow),t),r) for t,r in [(0,.117),(.32,.123),(.54,.11),(.73,.119),(.91,.087),(.96,.091),(1,.09)]],14)
        orb(navy,*elbow,.093,.083,.092,12)
        sweep([leather,brass,slate,slate,slate,brass,leather],
              [(*Vector(elbow).lerp(Vector(hand),t),r) for t,r in [
                  (0,.082),(.125,.102),(.17,.103),(.3,.111),(.56,.093),(.774,.074),(.812,.077),(1.,.061)]],14)
    else:
        sweep([sleeve_color,sleeve_color,navy],[(X,y+1.145,z,.114),(X,y+.997,z,.125),(*elbow,.116),
              (*Vector(elbow).lerp(Vector(hand),.22),.112)],10)
        sweep([leather,brass,leather if worker else slate,brass,leather],
              [(*Vector(elbow).lerp(Vector(hand),t),r) for t,r in [(0,.094),(.21,.124),(.28,.125),(.72,.09),(.78,.095),(1,.076)]],10)
    if not worker:
        for j in range(3 if hero else 2):
            h=1.003+j*.077
            radius=(.168+.013*j)*(.87 if ranged or mage else 1.)*(1.13 if lineage==2 else 1.)
            if hero:
                radius*=.87 if j<2 else .98
                start=len(v)
                loft([brass,sleeve_color,sleeve_color,sleeve_color,sleeve_color],
                     [(X+s*(.069-.035*j),y+h+a,z,radius*r,radius*r*1.09) for a,r in [
                         (-.036,1),(-.021,1.012),(.012,.965),(.056,.79),(.088,.49),(.1,.136)]],20)
                for q in range(start,len(v)):
                    u,b,d=v[q]
                    v[q]=(u,b-(u-X)*s*.279+.015*sin((d-z)*9.),d)
            else:
                loft([navy,sleeve_color,sleeve_color],[(X+s*(.045-.022*j),y+h+a,z,radius*r,radius*r*1.14)
                     for a,r in [(-.046,1),(-.023,1.01),(.058,.85),(.106,.32)]],9)
''' +s[b:]
s=s.replace('X+.167*sin(a),y+1.147,z+.204*cos(a),.018,.018','X+.122*sin(a),y+1.168-.034*sin(a)*s,z+radius*1.04*cos(a),.015,.015')
s=s.replace('    orb(leather,a,b,c,.096,.093,.096,10)\n    if hero:', '''    if not hero: orb(leather,a,b,c,.096,.093,.096,10)
    if hero:
        orb(leather,a,b,c,.08,.083,.077,14)''')
s=s.replace('a+s*.04,b+.049-.033*j,c+.054,.066,.021,.058,6','a+s*(.031-.005*j),b+.048-.032*j,c+.051-.005*j,.058-.003*j,.018,.042,10')
s=s.replace('    hands={}\n    for i', '    hands={}\n    for i')
s=s.replace('        loft([navy,slate,navy],[(X,y+h,z,r,r*1.09)', '''        if articulated:
            loft([navy,slate,slate,slate,navy],[(X,y+h,z+dz,r,d) for h,dz,r,d in [
                (.308,.025,.087,.102),(.366,.023,.102,.111),(.441,.003,.115,.139),
                (.519,-.009,.137,.156),(.594,-.021,.146,.17),(.693,-.029,.132,.139)]],16)
        else: loft([navy,slate,navy],[(X,y+h,z,r,r*1.09)''')
a=s.index('        loft([leather,leather,slate,leather,brass]')
b=s.index('        if k not in [\'cavalry\'',a)
orig=s[a:b]
s=s[:a]+'''        if articulated:
            # The sole and instep move together. The shin overlaps the ankle.
            loft([navy,leather,leather,leather,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.002,.089,.119,.233),(.02,.088,.121,.234),(.042,.089,.116,.219),
                (.063,.078,.109,.209),(.096,.033,.096,.154),(.149,-.012,.087,.105)]],20)
            joints.update({j:7*i for j in range(start,len(f))})
            start=len(f)
            loft([leather,navy,leather,slate,slate,slate,brass,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.103,-.009,.088,.1),(.144,-.013,.086,.096),(.157,-.014,.091,.11),(.17,-.012,.089,.106),
                (.223,-.026,.107,.132),(.263,-.027,.115,.141),(.287,-.019,.116,.139),
                (.301,-.018,.119,.14),(.342,.015,.088,.117)]],16)
            loft([brass,slate,slate,steel,slate],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.287,.089,.063,.054),(.298,.091,.088,.063),(.334,.094,.116,.085),
                (.358,.079,.104,.092),(.375,.067,.085,.081),(.386,.061,.036,.051)]],14)
        else:
''' + ''.join('    '+line for line in orig.splitlines(True) if 'boot_trim' not in line) + s[b:]
a=s.index('            if articulated:\n                # The two shells')
b=s.index('            orb(slate,X,y+.343',a)
s=s[:a]+s[b:]
a=s.index('            if articulated:\n                # Lower three')
b=s.index('        start=len(f)',a)
s=s[:a]+s[b:]
s=s.replace('    equipment(x,y,z,k,lineage,articulated,hands)','''    head_end=len(v)
    equipment(x,y,z,k,lineage,articulated,hands)''')
s=s.replace('        v[j]=tuple(round(q,4) for q in (x+(X-x)*.606,y+height,z+(Z-z)*.616))','''        width=.606
        depth=.616
        if articulated:
            if head_start<=j<head_end:
                # Keep crown, beard, eye line and hood together as the neck turns.
                width*=.785 if k in ('wizard','king') else .855
                depth*=.813 if k in ('wizard','king') else .87
                height=1.534+(h-1.23)*(.545 if k in ('wizard','king') else .587)
                Z+=.044
            elif j<head_start:
                waist=max(0.,1.-abs(h-.75)/.35)
                narrow=.19 if mage or k=='shooter' else .125
                width*=1.-narrow*waist
                depth*=1.-.8*narrow*waist
        v[j]=tuple(round(q,4) for q in (x+(X-x)*width,y+height,z+(Z-z)*depth))''')
# Do not distort hand contact where held props meet the wrists.
s=s.replace('    hands={}\n    for i','    hands={}\n    for i').replace('    if k==\'villager\':\n        loft','    clothes_start=len(v)\n    if k==\'villager\':\n        loft').replace('elif j<head_start:', 'elif clothes_start<=j<head_start:')
p.write_text(s)
