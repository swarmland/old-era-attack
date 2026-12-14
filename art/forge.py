import json
import os
import random
from math import atan2, ceil, copysign, cos, hypot, pi, sin, sqrt, tau

import bpy
from mathutils import Euler, Vector

random.seed(12)
bpy.ops.wm.read_factory_settings(use_empty=True)
root=os.path.dirname(os.path.realpath(__file__))
kit={}
stone='e5cc9f'; trim='fff0c6'; dark='30344b'; wood='864734'; gold='ffb733'; team='team'; steel='8ea5b6'
def part(c,x,y,z,r,h,t=None,n=8,d=None,rot=(0,0,0)):
    t=r if t is None else t
    base=len(v)
    for a,b in [(r,0),(t,h)]:
        for i in range(n):
            ang=(i+.5)*tau/n
            p=Vector((a*cos(ang),b,a*sin(ang)*(d/r if d else 1)))
            p.rotate(Euler(rot))
            v.append(tuple(round(q,4) for q in p+Vector((x,y,z))))
    for i in range(n):
        j=(i+1)%n
        face(c,[base+i,base+n+i,base+n+j,base+j])
    face(c,list(range(base,base+n)))
    face(c,list(reversed(range(base+n,base+2*n))))
def face(c,ids):
    f.append(ids); cols.append(c)
def box(c,x,y,z,w,h,d,rot=(0,0,0)):
    part(c,x,y,z,w/sqrt(2),h,n=4,d=d/sqrt(2),rot=rot)
navy='1e2a40'; brass='bc743a'; leather='623a31'; ivory='ffe6a4'; slate='46526a'
def orb(c,x,y,z,r,h,d=None,n=8):
    d=d or r
    loft(c,[(x,y+h*sin(a),z,max(.03,cos(a))*r,max(.03,cos(a))*d) for a in [-pi/2,-.91,-.47,0,.47,.91,pi/2]],n)
def flag(x,y,z):
    part(brass,x,y,z,.055,1.93)
    part(gold,x,y+1.88,z,.14,.42,.016)
    for i in range(12):
        a=i/12
        for c,b,h in [(team,0,.87),(gold,0,.055),(gold,.87,.055)]:
            box(c,x+.08+i*.15,y+.83+b-.15*sin(a*5)-.24*a,.15*sin(a*6)+z,.16,h,.048)
    box(gold,x+.65,y+.9,z+.20,.36,.36,.065,(0,0,.785))
def spire(x,y,z,r):
    # Stagger tapered shingles on a swept roof. Each lower lip overhangs
    # the next course and casts a narrow shadow.
    seeded=random.Random(492)
    rows=round(10*r**.65)
    def radius(t): return r*(.083+1.35*(1.-t)**1.29)
    for j in range(rows):
        t=j/rows
        r0=radius(t)
        r1=radius((j+1)/rows)
        y0=y+2.28*r*t
        y1=y+2.28*r*(j+1)/rows
        count=max(8,int(tau*r0/.275))
        angle=tau/count
        for i in range(count):
            a=angle*(i+.48*(j%2))
            edge=y0+seeded.uniform(-.012,.012)
            tint=seeded.choice(['304654','3b5261','425866','344959','3c5463'])
            idx=len(v)
            for rad,height in [(r0-.004,edge-.03),(r0+.052,edge),(r1+.009,y1)]:
                for b in (a,a+angle):
                    v.append((round(x+rad*sin(b),4),round(height,4),round(z+rad*cos(b),4)))
            face('182d39',[idx,idx+1,idx+3,idx+2])
            face(tint,[idx+2,idx+3,idx+5,idx+4])
    part(brass,x,y-.06,z,r*1.465,.08,r*1.434,24)
    part(navy,x,y-.145,z,r*1.40,.085,r*1.457,24)
    part(gold,x,y+2.25*r,z,.132*r,.075,.111*r,14)
    part(brass,x,y+2.28*r,z,.112*r,.48*r,.013,12)
    orb(gold,x,y+2.58*r,z,.071*r,.071*r)

def pennant(x,y,z,angle,length,width):
    base=len(v)
    for j in range(12):
        for u in [-1,-.86,-.77,-.51,0,.51,.77,.86,1]:
            off=.033*cos(u*8+j*.39)+.076*sin(j*.47)*j/11
            X=width*u
            height=y-j*length/11-.18*(1-abs(u))*(j/11)**5
            v.append((round(x+X*cos(angle)+off*sin(angle),4),round(height,4),round(z-X*sin(angle)+off*cos(angle),4)))
        if j:
            for i in range(8):
                idx=base+(j-1)*9+i
                c=gold if i in [1,6] or j==10 or (i in [3,4] and j in [3,4]) else team
                face(c,[idx,idx+9,idx+10,idx+1])
    box(brass,x,y,z,width*2.62,.065,.085,(0,angle,0))

def dressed(c,x,y,z,w,h,d,cut=.045,taper=0.,yaw=0.):
    """Chamfered masonry, timbers and cast ingots with a smaller upper course."""
    r=min(cut,w*.21,d*.21,h*.37)
    for j,(lift,inset) in enumerate([(0,r*.53),(r,0),(h-r,taper),(h,taper+r*.76)]):
        a=w*.5-inset; b=d*.5-inset
        base=len(v)
        for u,t in [(a-r,b),(a,b-r),(a,-b+r),(a-r,-b),(-a+r,-b),(-a,-b+r),(-a,b-r),(-a+r,b)]:
            v.append((round(x+u*cos(yaw)+t*sin(yaw),4),round(y+lift,4),round(z+t*cos(yaw)-u*sin(yaw),4)))
        if j:
            for i in range(8):
                p=base+i; q=base+(i+1)%8
                face(c,[p-8,q-8,q,p])
        else: face(c,list(reversed(range(base,base+8))))
    face(c,list(range(base,base+8)))

def arch(x,y,z,r,depth,thick,count):
    # Individual wedge stones meet on radial joints.
    for j in range(count):
        base=len(v)
        for dz in [-depth/2,depth/2]:
            for i,distance in [(0,r),(0,r+thick),(1,r+thick),(1,r)]:
                a=pi*(j+(.98 if i else .02))/count
                v.append((round(x+distance*cos(a),4),round(y+distance*sin(a),4),round(z+dz,4)))
        c=trim if j==count//2 else ('d2c2ac' if j%2 else stone)
        for panel in [[3,2,1,0],[4,5,6,7],[0,1,5,4],[1,2,6,5],[2,3,7,6],[3,0,4,7]]:
            face(c,[base+i for i in panel])

def tower(x,z,r,h):
    part('a99385',x,0,z,r*1.13,h,r,12)
    for j in range(8):
        part(random.choice(['c3afa0','d2c2ac','dfcbb2']),x,h*j/8+.018,z,r*1.02,h/8-.025,n=12)
    for y,s,a,c in [(0,1.25,.34,slate),(.34,1.19,.17,stone),(.55,1.11,.1,brass),(h*.47,1.08,.13,trim),(h-.65,1.1,.16,steel),(h-.26,1.22,.25,stone),(h,1.26,.1,brass)]:
        part(c,x,y,z,r*s,a,n=12)
    for i in range(12):
        b=i*pi/6
        def trim_at(c,y,dist,w,l,d,b=b):
            box(c,x+dist*r*sin(b),y,z+dist*r*cos(b),w,l,d,(0,b,0))
        trim_at('ab9689',h-.58,1.04,.21,.35,.18)
        if i%2:
            trim_at(stone,.16,1.019,.21*r,h-.54,.19)
            trim_at('ab9689',.16,1.115,.32*r,h*.31,.28)
            trim_at(trim,h*.31+.16,1.117,.35*r,.109,.31)
            trim_at(stone,h-.68,1.087,.32*r,.36,.29)
            if i in (1,5,9):
                pennant(x+1.18*r*sin(b),h-.58,z+1.18*r*cos(b),b,h*.47,.224*r)
            continue
        for y,l in [(h*.23,h*.18),(h*.57,h*.23)]:
            trim_at(trim,y-.06,.993,.32*r,l+.15,.075)
            trim_at(navy,y,1.018,.245*r,l,.09)
            trim_at('ffbb56',y+.07,1.05,.16*r,l-.14,.043)
            trim_at(slate,y-.04,1.037,.39*r,.1,.13)
            trim_at(slate,y+.03,1.079,.026*r,l-.061,.037)
            for t in (.32,.66): trim_at(brass,y+l*t,1.073,.19*r,.03,.038)
            for side in (-1,1):
                box(trim,x+1.021*r*sin(b)+side*.086*r*cos(b),y+l-.018,z+1.021*r*cos(b)-side*.086*r*sin(b),.089*r,.237*r,.126,(0,b,-side*.43))
    spire(x,h+.23,z,r)

def loft(color,profile,n=20,folds=0):
    # Continuous rings avoid the hidden caps and hard breaks of stacked cones.
    base=len(v)
    for j,(x,y,z,r,d) in enumerate(profile):
        for i in range(n):
            a=tau*(i+.5)/n
            w=1.+folds*(sin(9*a+1.2*y)+.48*sin(14*a-y))
            v.append((round(x+r*w*cos(a),4),round(y,4),round(z+d*w*sin(a),4)))
        if j:
            s=base+(j-1)*n
            for i in range(n):
                l=(i+1)%n
                face(color if isinstance(color,str) else color[j-1],[s+i,s+n+i,s+n+l,s+l])
    face(color if isinstance(color,str) else color[0],list(range(base,base+n)))
    face(color if isinstance(color,str) else color[-1],list(reversed(range(len(v)-n,len(v)))))

def mantle(x,y,z,hero,mage):
    start=len(f)
    sections=32 if hero else 12
    rows=[0,.024,.05,.083,.102,.17,.29,.44,.61,.76,.88,.96,1.] if hero else [0,.04,.54,1.]
    for j,t in enumerate(rows):
        for i in range(sections+1):
            u=i/sections*2-1
            hem=(.085 if mage else .22)+.095*u*u+.029*cos(u*13)+.044*sin(u*5)
            width=.65-.32*t+.12*t**6-.17*t**17
            fold=(.047*sin(5*pi*u+t)+.024*cos(9*pi*u-.6*t))*(1.-.55*t)
            depth=.318+.37*(1-t)**1.6-.264*u*u+fold+.031*sin(t*pi)+.042*sin(3*u+8*t)
            h=hem+(1.247-hem)*t
            v.append((round(x+width*u,4),round(y+h,4),round(z-depth,4)))
            if not i or not j: continue
            a=len(v)-1
            c=team if not mage or abs(u)>.76 else "30404a"
            if j==1 or (hero and (j==4 or i in (1,sections))): c=brass
            elif hero and (j==2 or i in (2,sections-1)): c=navy
            elif hero and j==3 and i%2==1: c=gold
            face(c,[a-sections-2,a-1,a,a-sections-1])
    if hero: joints.update({i:3 for i in range(start,len(f))})

def surcoat(x,y,z,mage,role):
    """Front and rear pleats open over the forward leg, narrowing at the hip."""
    rows=([(.082,.491),(.096,.489),(.132,.476),(.149,.471),(.205,.456),(.32,.419),(.44,.397),(.53,.358),(.64,.331),(.712,.302)]
          if mage else [(.412,.374),(.427,.377),(.468,.362),(.557,.341),(.627,.324),(.72,.298)])
    if role=="shooter": rows=[(.482,.369),(.496,.372),(.524,.362),(.569,.341),(.628,.324),(.72,.298)]
    sections=48 if mage else 32
    for j,(h,r) in enumerate(rows):
        t=(h-rows[0][0])/(rows[-1][0]-rows[0][0])
        for i in range(sections):
            a=tau*i/sections
            pleat=sin(a*8.+1.6*t)+.46*cos(a*12.-t)
            width=r*(1.+.053*pleat)
            hem=(.028*sin(3*a+.8)+.015*cos(7*a)+.024*cos(a))*(1-t)**2
            if role=="shooter": hem+=(.062*sin(a)-.038*cos(a*2))*(1.-t)**2
            dz=-.095*cos(a)*(1-t)+.036*sin(a*3+t)*(1-t)
            v.append((x+width*cos(a),y+h+hem,z+width*.84*sin(a)+dz))
            if j and i==sections-1:
                start=len(v)-sections*2
                for q in range(sections):
                    b=start+q
                    c=start+(q+1)%sections
                    face(brass if j==1 else navy if j==2 else {"king":"741f29","warrior":"757471"}.get(role,team),[b,b+sections,c+sections,c])

def garments(x,y,z,mage,hero,role):
    if hero:
        surcoat(x,y,z,mage,role)
    elif mage:
        profile=[(.054,.54),(.079,.535),(.126,.516),(.143,.51),(.325,.458),(.51,.388),(.705,.345),(.834,.314)]
        loft([brass,navy,gold,team,team,team,team],[(x,y+h,z,r,r*.85) for h,r in profile],48,.069)
    else:
        loft([brass,team,team],[(x,y+h,z,r,r*.79) for h,r in [(.421,.39),(.45,.397),(.62,.34),(.746,.30)]],24 if hero else 12,.035)
    if hero:
        coat={"king":"741f29","shooter":"30404a","warrior":"75818a","wizard":team}[role]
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
        if role in ("warrior","king"):
            for i in range(3):
                base=len(v)
                h=.795+i*.053
                r=.323+.019*i
                loft([brass,coat,coat],[(x,y+h+a,z+.014,r*w,(.248+i*.016)*w)
                     for a,w in [(0,1.),(.008,1.004),(.021,1.),(.074,.977)]],24)
                for j in range(base,len(v)):
                    u,b,d=v[j]
                    v[j]=(u,b+.046*abs(u-x)/r-.028*max(0,d-z),d)
    else:
        loft(([team,navy,team,team,team] if mage else [slate,navy,slate,slate,slate]),[(x,y+h,z+offset,r,d) for h,r,d,offset in [
            (.602,.311,.23,0),(.76,.29,.225,0),(.866,.31,.25,.015),(1.02,.378,.278,.022),(1.128,.394,.24,.01),(1.24,.226,.19,0)]],20 if hero else 10)
        for i in range(0 if mage else 3):
            part('576473',x,y+.812+i*.057,z+.018,.325+.022*i,.049,.311+i*.021,14,.256+i*.017)
    part(leather,x,y+.683,z,.34,.124,.326,16,.282)
    for h in [.685,.785]: part(brass,x,y+h,z,.345,.015,.341,16,.287)
    box(gold,x,y+.688,z+.289,.155,.108,.029)
    box(leather,x,y+.704,z+.305,.103,.074,.016)
    if hero:
        for i in [-1,1]:
            for j in range(3):
                a=i*(.47+j*.27)
                orb(brass,x+.34*sin(a),y+.745,z+.285*cos(a),.022,.019,n=5)
        loft([leather,leather,"845035",leather],[(x-.302,y+h,z+.137,w,d) for h,w,d in [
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
            v[j]=(u,h-dip-(u-x)**2*.29,d)
    cloak_start=len(v)
    mantle(x,y,z,hero,mage)
    if role=="shooter":
        for j in range(cloak_start,len(v)):
            u,b,d=v[j]
            v[j]=(u,y+.53+(b-y-.22)*.7+.074*(u-x),z+(d-z)*.82)
    if not hero: loft([navy,team,team,brass,team],[(x,y+h,z,d,d*.89) for h,d in [(1.10,.393),(1.125,.426),(1.199,.36),(1.216,.319),(1.23,.313),(1.26,.26)]],12,.037)

def cowl(x,y,z,scout=False,race=0):
    # Open horseshoe sections wrap the head. The front edge projects
    # over the brow, returning to the collar on each side of the jaw.
    profile=[
        (1.126,.46,.368,.035,.40),(1.173,.448,.39,.025,.47),
        (1.234,.393,.353,.028,.61),(1.327,.331,.347,.015,.73),
        (1.411,.323,.346,.002,.83),(1.521,.318,.361,.018,.86),
        (1.604,.307,.371,.03,.72),(1.66,.293,.387,.045,.51),
        (1.702,.268,.391,.058,.21),(1.731,.247,.37,.053,0),
        (1.776,.201,.295,.018,0),(1.819,.128,.194,-.03,0),
        (1.843,.042,.077,-.066,0),(1.85,.002,.002,-.085,0)]
    if scout:
        # Low peaked hood with a lineage-specific lining visible at the brow.
        profile=[(h-max(0,h-1.42)*.32,r,d+.036,offset,gap*.85) for h,r,d,offset,gap in profile]
        if race==1:
            # Elven hoods gather into a swept point behind the crown.
            profile=[(h+.125*t*t,r,d,off-.31*t*t,gap)
                     for h,r,d,off,gap in profile for t in [max(0,(h-1.559)*6.5)]]
        if race==2:
            # Broad shearling rim around the dwarf's hood.
            for side in [-1,1]:
                sweep("a47b53",[(x+side*u,y+h,z+d,r) for u,h,d,r in [
                    (.301,1.224,.252,.028),(.267,1.384,.263,.046),(.245,1.494,.303,.044),
                    (.185,1.565,.392,.042),(.072,1.61,.457,.049),(0,1.614,.461,.041)]])
    n=40
    for j,(h,r,d,offset,gap) in enumerate(profile):
        for i in range(n+1):
            a=gap+(tau-2*gap)*i/n
            creases=.025*sin(a*7+h*9)+.014*cos(a*11-h*4)
            fade=1.-max(0.,(h-1.38)/.47)
            radius=r+creases*fade
            depth=d+(.018*sin(a*9+h*14)-.066*cos(a))*fade
            lip=(.03 if i in (1,n-1) and gap else 0)
            v.append(tuple(round(q,4) for q in (x+(radius+lip)*sin(a),y+h+.018*fade*sin(3*a),z+offset+(depth+lip)*cos(a))))
            if i and j:
                q=len(v)-1
                c='30404a'
                if gap or j==9:
                    if i in (1,n): c=brass
                    if i in (2,n-1): c=navy
                face(c,[q-n-2,q-1,q,q-n-1])
    # Bias-cut, overlapping wool wraps. Lower the front between the clasps.
    for layer in range(3):
        n=52
        for j in range(6):
            t=j/5
            for i in range(n):
                a=tau*i/n
                h=1.013+layer*.081+.137*t-.136*max(0,cos(a))+.049*sin(a+layer*1.9)+.02*sin(a*3)
                w=.522-.056*layer-.059*t+.039*sin(t*pi)+.013*sin(a*9+layer)
                v.append((round(x+sin(a)*w,4),round(y+h,4),round(z+cos(a)*w*.834,4)))
            if j:
                for i in range(n):
                    q=len(v)-n+i
                    k=len(v)-n+(i+1)%n
                    face(brass if j==1 and layer==0 else ['30404a','474441','393c3d'][layer],[q-n,k-n,k,q])
    for s in [-1,1]:
        orb(brass,s*.374,1.106,.245,.054,.061,.032)
        orb('25474c',s*.374,1.106,.267,.037,.043,.026)

def diadem(x,y,z):
    # Scalloped gold filigree over a fitted velvet cap.
    loft('47212a',[(x,y+h,z,r,r) for h,r in [(1.58,.251),(1.719,.257),(1.838,.211),(1.89,.073)]],32,.021)
    loft([brass,gold,'7e4923',brass,gold],[(x,y+h,z,r,r) for h,r in [
        (1.568,.263),(1.593,.286),(1.615,.286),(1.695,.269),(1.714,.283),(1.739,.274)]],40)
    for j in range(10):
        a=tau*j/10
        dx,dz=sin(a),cos(a)
        h=.172 if j%2==0 else .086
        for u in range(11):
            t=u/10
            b=a+(t-.5)*tau/10
            peak=(1-abs(2*t-1))**2.2
            for r,lift in [(.265,0),(.279+peak*.029,h*peak+.022)]:
                v.append((x+r*sin(b),y+1.71+lift,z+r*cos(b)))
            if u:
                p=len(v)-1
                face(gold,[p-3,p-1,p,p-2])
        # Solid ribs keep the tips connected even when seen edge-on.
        loft(brass,[(x+r*dx,y+level,z+r*dz,width,width) for r,level,width in [
            (.274,1.687,.029),(.298,1.735+h*.56,.021),(.306,1.717+h,.013)]],8)
        orb(gold,x+.306*dx,y+1.716+h,z+.306*dz,.023,.028,n=8)
        orb(gold,x+.283*dx,y+1.653,z+.283*dz,.053,.073,n=10)
        orb('185670' if j%2==0 else '741c2f',x+.302*dx,y+1.654,z+.302*dz,.043,.052,n=10)
        orb(trim,x+.339*dx,y+1.674,z+.339*dz,.009,.01,n=6)
        orb(gold,x+.276*sin(a+.314),y+1.65,z+.276*cos(a+.314),.016,.016,n=7)

def court_face(x,y,z,skin,hair,race,king,masked=False):
    # Continuous orbital sockets, cheeks, nose and lips share a single skin.
    # Height, half-width, depth, forward shift, bridge height, bridge width.
    profile=[
        (1.207,.038,.074,.107,0,.04),(1.225,.084,.135,.074,0,.04),
        (1.25,.123,.167,.059,0,.04),(1.28,.153,.176,.041,0,.04),
        (1.303,.164,.184,.039,.012,.064),(1.31,.166,.188,.039,.015,.058),
        (1.319,.169,.186,.039,.016,.062),(1.345,.177,.186,.038,.013,.036),
        (1.363,.184,.189,.037,.033,.039),(1.378,.19,.19,.037,.058,.041),
        (1.395,.198,.194,.034,.056,.034),(1.423,.204,.201,.031,.039,.03),
        (1.444,.207,.201,.028,.036,.028),(1.46,.209,.199,.025,.028,.028),
        (1.478,.21,.203,.025,.02,.036),(1.499,.214,.215,.024,.006,.04),
        (1.518,.217,.217,.022,0,.04),(1.561,.216,.215,.014,0,.04),
        (1.659,.194,.186,.009,0,.04),(1.73,.132,.124,0,0,.04)]
    start=len(v)
    if masked: profile=profile[8:-2]
    loft(skin,[(x,y+h,z+offset,r,d) for h,r,d,offset,_,_ in profile],64)
    for i in range(start,len(v)):
        u,h,d=v[i]
        if d<z+.08: continue
        _,_,_,_,nose,w=profile[(i-start)//64]
        a=abs(u-x)
        if race in (0,2): w*=1.27
        socket=max(0,1-((a-.08)/.078)**2)*max(0,1-((h-y-1.46)/.044)**2)
        cheek=max(0,1-((a-.119)/.092)**2)*max(0,1-((h-y-1.407)/.073)**2)
        v[i]=(u,h,d+nose/(1+(a/w)**3)-.014*socket+.019*cheek)
    # Catchlights sit just in front of the recessed orbital surface.
    if current not in ('scout','archer','villager'):
        for side in [-1,1]:
            orb('f8eccd',x+side*.08-.007,y+1.466,z+.205,.005,.004,.004,6)
    if masked:
        loft([navy,leather,'576473','576473',brass],[(x,y+h,z+o,r,d) for h,o,r,d in [
            (1.18,.035,.143,.192),(1.23,.05,.182,.222),(1.285,.062,.201,.238),
            (1.362,.054,.211,.262),(1.411,.042,.218,.242),(1.418,.042,.218,.24)]],32)
        for a in range(-4,5):
            sweep(navy,[(x+a*.032,y+h,z+d-.0028*a*a,.007) for h,d in [
                (1.274+.004*abs(a),.298),(1.36,.316),(1.391,.3)]],5)
        return
    def lock(c,sections,n=12):
        loft(c,[(x+dx,y+h,z+dz,w,d) for dx,h,dz,w,d in sections],n)
    def strand(c,sections,n=10):
        # Tapered arcs running from the bridge of the nose towards the ears.
        base=len(v)
        for j,(dx,h,dz,r,d) in enumerate(sections):
            for i in range(n):
                a=tau*i/n
                v.append((x+dx,y+h+r*cos(a),z+dz+d*sin(a)))
                if j:
                    p=base+j*n+i
                    q=base+j*n+(i+1)%n
                    face(c,[p-n,q-n,q,p] if dx>0 else [p,q,q-n,p-n])
    if race==1:
        # Swept fringe leaves the brow jewel visible.
        lock(hair,[(0,1.59,-.04,.221,.205),(0,1.646,-.019,.218,.222),
                   (0,1.705,-.024,.179,.183),(-.016,1.751,-.023,.097,.099),(-.034,1.765,-.024,.01,.008)],24)
        for side in [-1,1]:
            for j in range(5):
                strand(hair,[(side*u,h-.011*j,d-.013*j,w,w*1.18) for u,h,d,w in [
                    (.018,1.691,.157,.016),(.091,1.664,.192,.038),(.163,1.621,.168,.042),
                    (.212,1.553,.111,.033),(.222,1.426-.018*j,.099,.019),(.189,1.356-.016*j,.119,.002)]])
    for s in (-1,1):
        orb(skin,x+s*.209,y+1.433,z+.015,.039,.082,.046,12)
        if race==1:
            # Three twisting locks gathered over one shoulder.
            for strand_id in range(3):
                path=[]
                for j in range(26):
                    t=j/25
                    a=t*31+strand_id*tau/3
                    path.append((x+s*(.198+.064*sin(t*pi)+.022*cos(a)),
                                 y+1.526-t*(.69+.13*s),z+.109+.311*sin(t*1.63)+.018*sin(a),.029-.015*t))
                sweep([hair,'c6a968','948776'][strand_id],path,6)
        if race==3:
            sweep(ivory,[(x+s*.074,y+1.284,z+.212,.013),(x+s*.076,y+1.311,z+.234,.015),
                         (x+s*.081,y+1.349,z+.243,.001)])
        for j in range(7):
            a=1.036+j*.322
            lock(hair,[(s*sin(a)*r,h,cos(a)*r+off,w,d) for h,r,off,w,d in [
                (1.145+.078*sin(j*2.+s),.253,-.024,.009,.012),(1.345,.219,.012,.049,.061),
                (1.51,.208,.012,.055,.065),(1.616,.184,.017,.07,.069),(1.723,.071,.011,.046,.044)]])
    if race==1:
        for side in [-1,1]:
            for j in range(8):
                sweep(hair,[(x+side*(.188+.012*j+.038*sin(t*8+j)),
                           y+1.599-(.75+.123*sin(j))*t,z+.061-.047*j+.132*sin(t*4),
                           .022*(1.-t*t)+.002) for t in [i/9 for i in range(10)]],5)
    if race not in (0,2): return
    if current not in ('scout','archer','villager'):
        for j in range(-16,17):
            u=j/16
            tip=1.019+.149*u*u+.063*sin(j*2.3)+(.076 if king else 0)
            sweep(hair,[(x+.182*u+.013*sin(9*t+j),y+1.324-(1.324-tip)*t,
                        z+.273-.138*u*u+(.201-.13*u*u)*t+.014*sin(7*t+j),
                        .017*(1.-t*t)+.001) for t in [0,.22,.44,.66,.82,.94,1]],5)
    # A continuous beard under a handful of curved, overlapping locks.
    lock(hair,[(0,1.117 if king else 1.034,.419,.024,.022),(0,1.126,.363,.099,.056),(0,1.241,.209,.186,.127),
               (0,1.311,.139,.204,.137),(0,1.351,.109,.18,.1)],24)
    for j in range(-8,9):
        t=j/8
        h=1.014+.157*abs(t)**1.56+.022*sin(j*4.2)+(.081*(1.-t*t) if king else 0.)
        width=.036+.009*sin(7*j)
        lock(hair,[(.183*t+.021*sin(j),h,.442-.266*t*t,.003,.004),
                   (.164*t+.017*sin(3*j),h+.061,.418-.246*t*t,width*.7,.027),
                   (.186*t,1.283+.034*t*t,.308-.159*t*t,width,.037),
                   (.181*t,1.321+.108*t*t,.246-.14*t*t,.012,.017)],9)
    for s in [-1,1]:
        strand(hair,[(dx*s,h,dz,r,d) for dx,h,dz,r,d in [
            (0,1.363,.265,.008,.006),(.04,1.36,.273,.025,.03),(.094,1.336,.259,.031,.036),
            (.133,1.306,.244,.024,.026),(.163,1.299,.194,.009,.014),(.178,1.322,.18,.002,.002)]],12)

def portrait(x,y,z,role,race,hero):
    # Helmeted guards, uncovered faces for the court and travelling mages.
    c=brass if hero else slate
    if role=='shooter':
        court_face(x,y,z,['bd8462','cf996f','a26b4d'][race],None,race,False,True)
        return
    if role in ('archer','scout'):
        court_face(x,y,z,'bd8462','5c3724',0,False)
        loft([navy,team,team,navy],[(x,y+h,z+off,r,d) for h,off,r,d in [
            (1.51,0,.289,.285),(1.558,0,.31,.349),(1.685,-.044,.291,.276),
            (1.818,-.141,.164,.151),(1.841,-.315,.008,.019)]],16,.032)
        return
    if role not in ('king','wizard','villager'):
        loft([navy,slate,slate,'10151b','10151b',c,'576473',slate,slate,steel],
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
            if role=='guard' and current!='warden':
                sweep([brass,gold,ivory],[(x+side*a,y+b,z+d,r) for a,b,d,r in [
                   (.221,1.45,0,.062),(.301,1.54,-.017,.085),(.37,1.704,-.083,.056),(.373,1.932,-.19,.002)]])
        sweep(c,[(x,y+h,z+d,r) for h,d,r in [
            (1.246,.26,.008),(1.342,.317,.021),(1.435,.296,.038),(1.504,.301,.032),
            (1.664,.223,.026),(1.757,.072,.018),(1.756,-.108,.008)]])
        return
    skin=['bd8462','cf996f','a26b4d','79814f'][race]
    hair=['948776','a18a54','713c24','393133'][race]
    if role=="king": hair=["755242","c6a968","713c24"][race]
    court_face(x,y,z,skin,hair,race,role=='king')

def sweep(paint,path,n=8):
    """Carry a continuous cross-section around a curved trim or crest."""
    points=[Vector(p[:3]) for p in path]
    side=Vector((0,0,1))
    for j,p in enumerate(points):
        axis=(points[min(j+1,len(path)-1)]-points[max(0,j-1)]).normalized()
        if abs(side.dot(axis))>.995: side=axis.orthogonal()
        side=(side-axis*side.dot(axis)).normalized()
        across=side.cross(axis)
        base=len(v)
        for i in range(n):
            a=tau*i/n
            pos=p+path[j][3]*(cos(a)*side+sin(a)*across)
            v.append(tuple(round(c,4) for c in pos))
        if j:
            for i in range(n):
                a=base+i; b=base+(i+1)%n
                face(paint if isinstance(paint,str) else paint[j-1],[a-n,a,b,b-n])
        if j==0: face(paint if isinstance(paint,str) else paint[0],list(range(base,base+n)))
    face(paint if isinstance(paint,str) else paint[-1],list(reversed(range(base,base+n))))

def heraldry(x,y,z,race,hero,royal):
    # Domed escutcheon. All the raised linework follows the same curved field.
    styles=[
        [(0,-.48),(.16,-.36),(.304,-.18),(.36,.035),(.36,.284),(.16,.315),(0,.39)],
        [(0,-.55),(.12,-.35),(.268,-.106),(.328,.18),(.272,.32),(.123,.39),(0,.522)],
        [(0,-.395),(.205,-.37),(.362,-.184),(.384,.124),(.31,.31),(.167,.37),(0,.37)],
        [(0,-.51),(.136,-.24),(.33,-.096),(.309,.118),(.436,.393),(.172,.281),(0,.446)]]
    outline=styles[race]+[(-a,b) for a,b in styles[race][-2:0:-1]]
    mult=.83 if royal else 1.
    def pos(a,b,rise=0):
        return (x+a*mult,y+b*mult,z+rise-(.86*a*a+.27*b*b)*mult)
    count=len(outline)
    for j,(scale,rise,color) in enumerate([(1,-.095,navy),(1,0,brass),(.95,.019,gold),(.87,.017,brass),(.84,0,navy),(.76,0,team),(.73,.004,gold),(.39,0,team),(.005,0,team)]):
        start=len(v)
        for a,b in outline: v.append(tuple(round(t,4) for t in pos(a*scale,b*scale,rise)))
        if not j: face(navy,list(reversed(range(start,start+count))))
        else:
            for i in range(count):
                a=start+i; b=start+(i+1)%count
                face(color,[a-count,b-count,b,a])
    face(team,list(range(start,start+count)))
    if hero:
        for a,b in outline: orb(ivory,*pos(a*.91,b*.91,.023),.015,.015,n=5)
    # Sun, leaf, anvil and split moon.
    motifs=[[(0,.265),(.045,.076),(.188,.12),(.085,0),(.17,-.11),(.04,-.067),(0,-.29)],
            [(0,.31),(.087,.12),(.039,.017),(.18,.134),(.115,-.064),(.039,-.124),(0,-.32)],
            [(0,.076),(.215,.114),(.197,.044),(.071,-.045),(.089,-.126),(.153,-.17),(0,-.17)],
            [(0,.04),(.18,.185),(.145,.023),(.061,-.08),(.092,-.12),(.032,-.16),(0,-.29)]]
    for sign in [-1,1]:
        tip=len(v)
        v.append(pos(0,-.02,.075))
        for i,(a,b) in enumerate(motifs[race]):
            v.append(pos(sign*a,b,.019))
            if i: face(gold if sign==1 else ivory,[tip,tip+i+1,tip+i] if sign==1 else [tip,tip+i,tip+i+1])
    if hero:
        orb(brass,*pos(0,0,.065),.065,.072,.028)
        orb(['226499','1e9971','9c342b','854ee3'][race],*pos(0,0,.086),.048,.056,.023)

def tailoring(x,y,z,k):
    # Bias cut cloth panels. Rows describe centre, height, depth and half width.
    def panel(color,rows,fold,tilt):
        n=16
        for j,(u,h,d,w) in enumerate(rows):
            for i in range(n+1):
                t=i*2/n-1
                crease=fold*(sin(11*t+j*.45)+.48*sin(18*t-j*.62))
                v.append((x+u+t*w,y+h+tilt*t*w,z+d-(u+t*w)**2*.78+crease))
                if j and i:
                    q=len(v)-1
                    face(brass if i in (1,n) else color,[q-n-2,q-n-1,q,q-1])
    if k=='king':
        # Ermine falls forward from the shoulders in uneven overlapping tufts.
        rng=random.Random(91)
        for s in (-1,1):
            orb('cab496',x+s*.355,y+1.192,z-.021,.243,.123,.273,16)
            for i in range(71):
                a=i*2.4
                t=(i+.5)/71
                u=.35+.208*cos(a)*t**.5
                d=.241*sin(a)*t**.5
                h=1.302-.097*t-.22*(u-.35)
                c=rng.choice(['eee4cf','c9b49d','fff3d9','d6c6ae','ab9785'])
                if i%8==1: c='393133'
                fall=rng.uniform(.056,.157)
                sweep(c,[(x+s*(u+(.085+.21*(u-.35))*f),y+h+.03-fall*f*f,z+d*(1+.45*f),r)
                         for f,r in [(0,.031),(.48,.05),(.83,.028),(1.16,.002)]],6)
            orb(brass,x+s*.292,y+1.127,z+.27,.068,.067,.027,12)
            orb(team,x+s*.292,y+1.127,z+.289,.043,.045,.024,10)
        panel('741f29',[(.01,.262,.395,.151),(.024,.391,.393,.154),(.009,.524,.355,.139),(0,.691,.295,.121)],.012,.13)
    elif k=='shooter':
        panel(leather,[(-.26,.741,.322,.054),(-.193,.836,.343,.055),(-.054,.955,.354,.055),
                       (.083,1.064,.341,.054),(.227,1.153,.291,.057),(.317,1.219,.176,.054)],.003,-.81)
        for i in range(7):
            u=-.213+.061*i
            sweep(brass if i in (2,4) else '845035',[(x+u+t,y+.913+.815*u-t*.83,z+.355-u*u,.011)
                  for t in [-.053,.053]],6)
    elif k=='wizard':
        loft([brass,leather,leather,leather,brass],[(x,y+h,z+.024,r,d) for h,r,d in [
            (.737,.326,.266),(.758,.332,.265),(.838,.329,.272),(.888,.351,.291),(.93,.375,.303),(.946,.374,.303)]],32)
        for s in (-1,1):
            for j in range(4):
                sweep('d9b47b',[(x+s*.064,y+.793+j*.031,z+.292+j*.01,.006),
                                  (x-s*.064,y+.828+j*.031,z+.302+j*.01,.006)],5)
            sweep(brass,[(x+s*u,y+h,z+d,r) for u,h,d,r in [
                (.301,1.185,.184,.018),(.235,1.113,.234,.014),(.134,1.037,.298,.013),(0,.962,.324,.01)]])
        panel(team,[(-.178,.082,.531,.201),(-.146,.176,.52,.211),(-.107,.29,.485,.222),
                    (-.05,.444,.427,.222),(.04,.546,.38,.204),(.135,.674,.318,.148)],.022,.42)
    else:
        for j in range(2):
            panel(leather,[(-.338,.74+.05*j,.226,.012),(-.191,.712+.05*j,.309,.012),
                           (0,.68+.05*j,.339,.012),(.167,.635+.05*j,.314,.012),(.329,.579+.05*j,.256,.012)],.002,2.1)
        for s in (-1,1):
            sweep(brass,[(x+s*u,y+h,z+d,.009) for u,h,d in [
                (.32,1.161,.137),(.255,1.102,.213),(.158,1.041,.274),(0,.955,.316)]])


def finery(x,y,z,k,race):
    if k in ("wizard","warrior","king","shooter"):
        tailoring(x,y,z,k)
        return
    # Open surcoat panels framing the belt, with a rolled hem over the thighs.
    mage=k=='wizard'
    bottom=.125 if mage else (.34 if k in ('king','warrior') else .437)
    for s in (-1,1):
        for j,(h,width,depth) in enumerate([(bottom,.198,.47 if mage else .317), (bottom+.021,.202,.464 if mage else .32),
                (.471,.178,.36 if mage else .309),(.636,.134,.266),(.687,.13,.248)]):
            for i,t in enumerate([0,.13,.85,.93,1]):
                v.append((x+s*(.009+t*width),y+h+(.068*t*t if j<2 else 0),z+depth+.019-.041*t*t+.009*sin(t*7)))
                if j and i:
                    a=len(v)-1
                    ids=[a-6,a-5,a,a-1]
                    face(brass if j==1 or i==4 else (navy if i==3 else team),ids if s>0 else ids[::-1])

def regalia(x,y,z,k,race):
    # Swept feathers and curved horns share the skull and shoulder anchors.
    if race==1:
        for s in (-1,1):
            for j in range(3):
                size=.34-j*.065 if k!='shooter' else .214-j*.046
                loft(['418960','94f4ac','e6ffbd'],[(x+s*(.176+dx),y+1.53+size*t,z+.034-.084*j-.24*t*t,w,d)
                     for dx,t,w,d in [(0,0,.048,.064),(.054,.39,.079,.082),(.112+.069*j,.72,.055,.053),(.161+.097*j,1.,.003,.006)]],10)
            if k in ('king','wizard'):
                sweep('cf996f',[(x+s*.2,y+1.415,z,.04),(x+s*.26,y+1.483,z-.03,.051),(x+s*.341,y+1.566,z-.127,.003)])
        orb(gold,x,y+1.574,z+.247,.072,.11,.044)
        orb('69e6a6',x,y+1.575,z+.274,.051,.077,.035)
    elif race==2:
        loft([brass,slate,gold,navy,slate],[(x,y+h,z,r,r*.99) for h,r in [
             (1.523,.249),(1.557,.297),(1.634,.292),(1.662,.295),(1.739,.218),(1.806,.042)]],16)
        for s in [-1,1]:
            for j in range(3):
                a=.54*j
                orb(gold,x+s*.29*sin(a),y+1.593,z+.289*cos(a),.029,.039,n=6)
            if k in ('wizard','king'):
                for j in range(3):
                    h=.94-.12*j
                    loft('713c24',[(x+s*r,y+b,z+d,w,w) for b,d,r,w in [
                        (h,.451,.105,.008),(h+.098,.43,.096,.047),(1.24,.30,.124,.052),(1.354,.155,.147,.032)]],9)
                    part(gold,x+s*.101,y+h+.072,z+.435,.053,.049,n=10)
    elif race==3:
        for s in (-1,1):
            sweep([brass,ivory,'e5be89',ivory,trim],[(x+s*a,y+b,z+c,r) for a,b,c,r in [
                (.18,1.567,0,.128),(.291,1.57,0,.135),(.425,1.614,-.02,.109),
                (.514,1.726,-.084,.077),(.55,1.881,-.204,.042),(.533,1.958,-.327,.003)]],12)
        loft(['563486','362840','563486'],[(x,y+h,z,r,r) for h,r in [
              (1.53,.253),(1.595,.282),(1.689,.272),(1.78,.036)]],16)
        orb('bc85ef',x,y+1.592,z+.276,.056,.096,.035)
    elif k=='warrior':
        for j in range(11):
            sweep('802c26' if j%2 else '531c20',[(x+(j-5)*.017+.036*sin(j+5*d),y+h-.012*abs(j-5)+.033*sin(j*3+d*6),z+d,r) for h,d,r in [
                (1.596,.047,.026),(1.755,.071,.036),(1.865,-.085,.043),(1.9,-.217,.042),(1.87,-.322,.037),
                (1.762,-.427,.031),(1.552,-.491,.026),(1.431,-.545,.018),(1.307+.104*sin(j),-.605-.013*j,.002)]])
    if k=='king':
        diadem(x,y,z)
        if race==1:
            for side in [-1,1]:
                for j in range(4):
                    sweep(repousse,[(x+side*r,y+h-j*.041,z+.09-j*.082,w)
                         for r,h,w in [(.14,1.63,.026),(.21,1.81,.031),(.374+j*.044,2.05,.002)]])
        elif race==2:
            for j in range(8):
                a=tau*j/8
                box(repousse,x+.281*sin(a),y+1.612,z+.281*cos(a),.16,.195,.056,(0,a,0))

def sleeve(x,y,z,k,lineage,hero,s):
    mage=k=='wizard'
    ranged=k=='shooter'
    X=x+.394*s
    worker=k=='villager'
    elbow=(X+s*.053,y+.889,z+.006)
    hand=(x+s*.416,y+.862,z+.36)
    if worker: hand=(X,y+.675,z+.122)
    if ranged: hand=(x+.244,y+.963,z+.296) if s==1 else (x+.092,y+1.017,z+.762)
    if k=='archer' and s<0: hand=(X,y+.971,z+.588)
    if mage and s<0: hand=(X,y+.755,z+.206)
    if hero:
        # Offset elbows from the waist and vary the two wrist elevations.
        elbow=(X+s*(.086 if not mage else .036),y+.886,z-.072)
        if ranged:
            elbow=(X+s*.095,y+.892,z+.042 if s<0 else z-.059)
        elif mage:
            hand=(X+s*.023,y+.683,z+.104) if s<0 else (X+.063,y+.932,z+.336)
        elif s>0: hand=(X+.085,y+(.788 if k=='king' else .83),z+.353)
    if k in ('scout','cavalry') and s<0: hand=(x-.209,y+.84,z+.475)
    sleeve_color='a08865' if worker else (team if mage else slate)
    if hero:
        sleeve_color={"warrior":"757471","king":"741f29","shooter":"30404a","wizard":team}[k]
        if mage:
            # A hanging bell sleeve folds down from the forearm.
            u,b,d=hand
            loft([brass,team,team,team,team],[(u-s*.028,y+h,d-o,r,r*.83) for h,o,r in [
                (b-y-.355,.09,.169),(b-y-.337,.09,.168),(b-y-.22,.078,.151),
                (b-y-.108,.06,.129),(b-y+.018,.055,.106),(b-y+.058,.067,.075)]],24,.092)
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
        for j in (range(2 if k!="warrior" else 0,3) if hero else range(2)):
            h=1.003+j*.077
            radius=(.168+.013*j)*(.87 if ranged or mage else 1.)*(1.13 if lineage==2 else 1.)
            if hero:
                radius*=.87 if j<2 else .98
                if k=="warrior": sleeve_color="75818a"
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
        if hero:
            for a in [-.67,0,.67]:
                orb(gold,X+.122*sin(a),y+1.168-.034*sin(a)*s,z+radius*1.04*cos(a),.015,.015,n=5)
            if lineage in (1,3) and k=="warrior":
                for j in range(3):
                    sweep(['418960' if lineage==1 else '563486', '94f4ac' if lineage==1 else 'ad72de'],
                          [(X+s*a,y+b,z+d-j*.138,r) for a,b,d,r in [
                            (.048,1.155,.118,.071),(.148,1.213,.059,.053),(.229+j*.026,1.321-.044*j,-.014,.002)]])
    a,b,c=hand
    if not hero: orb(leather,a,b,c,.096,.093,.096,10)
    if hero:
        orb(leather,a,b,c,.08,.083,.077,14)
        for j in range(4):
            orb('754739',a+s*(.031-.005*j),b+.048-.032*j,c+.051-.005*j,.058-.003*j,.018,.042,10)
        orb('96604a',a-s*.058,b+.061,c+.033,.046,.041,.069,7)
    return hand

def focus_staff(x,y,z,race):
    jewel=['36c5cc','53b56d','e87126','ab36ed'][race]
    core=['a8fff5','ceff8b','ffd77e','f4aaff'][race]
    loft([brass,wood,brass,leather,brass,wood,brass,gold],[(x,y+h,z,r,r) for h,r in [
         (.014,.022),(.107,.048),(.665,.034),(.692,.051),(.997,.051),(1.023,.042),(1.68,.04),(1.733,.068),(1.794,.041)]],12)
    # Each school has a different silhouette and an emissive heart.
    if current=='tidecaller':
        orb('a8fff5',x,y+1.961,z,.159,.163,.159,20)
        for j in range(8):
            a=tau*j/8
            sweep(repousse,[(x+sin(a+t)*r,y+h,z+cos(a+t)*r,w) for t,h,r,w in [
                (0,1.664,.041,.036),(.5,1.863,.176,.024),(1,2.027,.185,.013),(1.3,2.136,.096,.003)]])
        return
    if race==1:
        for j in range(2):
            sweep(repousse,[(x+(.235-.065*j)*cos(a),y+1.941+(.235-.065*j)*sin(a),z+.076*j*sin(a),.013)
                 for a in [tau*i/32 for i in range(33)]],6)
        orb('a8fff5',x,y+1.941,z,.092,.104,.092,16)
        for side in [-1,1]:
            for j in range(3):
                u=x+side*(.132+.042*j)
                sweep(brass,[(u,y+1.79,z,.006),(u,y+1.493+.068*j,z,.005)],5)
                orb(ivory,u,y+1.493+.068*j,z,.019,.035)
        return
    if race==2:
        for j in range(6):
            a=tau*j/6
            sweep([runes,plate,repousse],[(x+r*cos(a),y+h+.077*cos(3*a),z+r*sin(a),w)
                for r,h,w in [(0,1.739,.066),(.109,1.81,.082),(.178,2.008,.061),(.201,2.047,.029)]],5)
    if race==0:
        for j in range(2):
            sweep('564733',[(x+.203*cos(a),y+1.947+.211*sin(a),z+.047*sin(a*5+j*pi),.018)
                 for a in [tau*i/40 for i in range(41)]],7)
        for j in range(17):
            a=tau*j/17
            orb(leaves,x+.219*cos(a),y+1.947+.23*sin(a),z+.033*cos(j),.041,.062,.026,6)
            if j%3==0: orb(ivory,x+.214*cos(a),y+1.947+.21*sin(a),z+.066,.03,.035,.021)
    if race==3:
        for j in range(4):
            sweep(plate,[(x+r*cos(t+j*pi/2),y+1.51+.083*t,z+r*sin(t+j*pi/2),.023)
                  for t,r in [(i*.44,.062+.011*i) for i in range(16)]],7)
    for s in [-1,1]:
        sweep([brass,gold,brass,gold],[(x+s*a,y+h,z+d,r) for a,h,d,r in [
            (0,1.718,0,.055),(.126,1.829,0,.036),(.184,1.962,-.019,.027),(.142,2.106,-.045,.021),(.076,2.19,-.068,.003)]])
    loft([jewel,core,core],[(x,y+h,z,r,r) for h,r in [(1.785,.007),(1.945,.112),(2.004,.099),(2.163,.004)]],6)

def equipment(x,y,z,k,race,hero,hands):
    if k=='villager': return
    first=len(f)
    a,b,c=hands[1]
    if k=='wizard': focus_staff(a,y,c,race)
    elif k=='shooter':
        # A single fantasy prop held across the body, matching the cyan inlay in first person.
        start=len(v)
        for h,r,col in [(-.3,.105,leather),(-.168,.096,slate),(.013,.086,team),(.425,.062,navy),(.66,.046,steel),(.856,.037,brass),(.93,.042,navy)]:
            part(col,0,.115,h,r,.28 if h<.42 else .196,n=12,rot=(pi/2,0,0))
        for h in [-.174,.068,.38,.64,.89,1.067]:
            part(brass,0,.115,h,.105 if h<.42 else .071,.035,n=12,rot=(pi/2,0,0))
        for s in [-1,1]:
            sweep('77ffdf',[(s*.094,.124,.119,.014),(s*.094,.124,.378,.014)])
        orb('5fded6',0,.115,1.109,.039,.039,.018)
        loft(navy,[(0,h,d,.07,.081) for h,d in [(-.106,-.034),(.023,0),(.117,.04)]],8)
        for j in range(start,len(v)):
            u,h,d=v[j]
            v[j]=(round(a+u*.95-.31*d,4),round(b+h,4),round(c+.95*d+.31*u,4))
    elif k=='archer':
        a,b,c=hands[-1]
        for s in [-1,1]:
            sweep([leather,wood,wood,brass],[(a,b+s*h,c+d,r) for h,d,r in [
                (0,0,.04),(.17,.03,.032),(.41,-.028,.027),(.615,-.205,.014),(.697,-.188,.009)]])
            sweep('c9b593',[(a,b,c-.271,.006),(a,b+s*.69,c-.188,.006)],5)
        sweep(leather,[(x+.221,y+.725,z-.273,.123),(x+.381,y+1.347,z-.321,.119)])
        for j in range(4):
            sweep([wood,team],[(x+.313+j*.047,y+1.32,z-.326,.014),(x+.334+j*.05,y+1.484,z-.33,.014),(x+.364+j*.054,y+1.589,z-.329,.032)],5)
    else:
        part(leather,a,b-.177,c,.043,.31,n=10)
        orb(brass,a,b-.178,c,.067,.066)
        for s in (-1,1):
            sweep(gold,[(a,b+.131,c,.047),(a+s*.129,b+.147,c,.032),(a+s*.247,b+.119,c,.014)],6)
        loft([steel,steel,'bccada'],[(a,h,c,r,d) for h,r,d in [
            (b+.136,.075,.037),(b+.241,.091,.044),(y+1.7,.049,.029),(y+1.937,.002,.003)]],6)
        if hero: orb(team,a,b+.14,c+.04,.052,.069,.032)
        if hero: joints.update({j:2 for j in range(first,len(f))})
        first=len(f)
        if k in ('scout','cavalry'):
            for s in (-1,1):
                sweep(leather,[(x-.209,y+.84,z+.475,.021),(x+s*.35,y+.74,z+1.041,.022),
                       (x+s*.36,y+.842,z+1.597,.018),(x+s*.27,y+.854,z+2.299,.02)],6)
            return
        shield_start=len(v)
        heraldry(x-.427,y+.831,z+.555,race,hero,k=='king')
        if hero:
            for j in range(shield_start,len(v)):
                u,b,d=v[j]
                scale=.69 if k=="king" else .83
                v[j]=(x-.427+scale*(u-x+.427),y+.831+scale*(b-y-.831),d)
        if hero: joints.update({j:-2 for j in range(first,len(f))})
        return
    if hero: joints.update({j:2 for j in range(first,len(f))})


# Pigments double as fabric IDs in the game and as fallback colors in Blender.
castle,sun,alpine,harness,leaves,lunar,runes,waves,velvet,ermine,damask,linen,plate,repousse,hide,mail=(
    '154251 f3ddb4 504541 503a32 354325 1f324f 784933 273f59 772530 e0d4bc 235562 364863 787573 cc9756 70432e 585558'.split())

def vestments(x,y,z,k,race):
    # Open overgown. Cut each panel on the bias, flaring below the belt.
    mage=k=='wizard'
    king=k=='king'
    scout=k in ('shooter','archer','scout')
    cloth={'wizard':[leaves,lunar,runes,waves], 'warrior':[castle,sun,alpine,harness],
           'king':[velvet,damask,runes],'shooter':[linen,leaves,alpine]}.get(k,[hide if k=='villager' else castle])[race]
    border=repousse if k in ('wizard','king','warrior','guard') else hide
    if current=='tidecaller': cloth=waves
    long=mage or king
    for side in [-1,1]:
        count=23
        hem=.085 if mage else (.17 if king else (.377 if scout else .306))
        for row,t in enumerate([0,.05,.24,.49,.71,.89,.96,.977,1]):
            for j in range(count):
                u=j/(count-1)
                a=.025+u*2.44+t*(.19+.16*side+.12*sin(4*u))
                fold=.023*sin(18*a+3*t)+.012*sin(31*a-t)+.009*cos(43*a+5*t)
                r=.346+.173*t+fold+(.12*t if mage else 0)
                d=.305+.106*t+fold+(.102*t if long else 0)
                h=.694-t*(.694-hem)+t*t*(.066*cos(5*u+side)+.021*sin(19*u))
                v.append((x+side*r*sin(a),y+h,z+d*cos(a)))
                if row and j:
                    q=len(v)-1
                    poly=[q-count-1,q-1,q,q-count]
                    color=border if j in (1,count-1) or row==7 else cloth
                    face(color,poly if side>0 else poly[::-1])
        # Cascading shoulder cape, three overlapping scalloped courses.
        if k=='villager': continue
        layers=3 if k in ('warrior','king','guard','soldier','cavalry') else 2
        outer=ermine if king else (plate if k in ('soldier','cavalry','guard') else cloth)
        for layer in range(layers):
            for row,t in enumerate([0,.22,.5,.76,.91,.965,1]):
                for j in range(25):
                    a=.12+j*3.05/24
                    lift=sin(a)
                    reach=.245+.399*t-.029*layer+.017*sin(13*a+t)
                    d=.178+.152*t-.012*layer+.017*sin(15*a+2*t)
                    h=1.296-.246*t*t+.06*lift-.045*layer*t-.064*cos(a)*t
                    h+=.013*cos(12*a)*t*t+.032*side*t
                    v.append((x+side*reach*lift,y+h,z+d*cos(a)))
                    if row and j:
                        q=len(v)-1
                        poly=[q-1,q,q-25,q-26]
                        color=border if row==6 else (outer if layer==0 else (mail if scout else plate))
                        face(color,poly if side>0 else poly[::-1])
        # Cloak pins and slack curb chain.
        orb(repousse,x+side*.254,y+1.149,z+.302,.068,.069,.031,12)
        orb(team,x+side*.254,y+1.151,z+.327,.039,.044,.021,10)
        for j in range(10):
            t=j/10
            orb(repousse,x+side*.249*t,y+1.039+.108*t*t,z+.348-.032*t*t,.016,.014,.012,6)
    # Slung belt, contrasting keeper and pouch.
    loft([brass,hide,hide,brass],[(x,y+h,z,r,d) for h,r,d in [
        (.637,.37,.318),(.645,.374,.323),(.68,.37,.319),(.712,.364,.311),(.72,.36,.304)]],32)
    loft([hide,hide,leather,hide],[(x+.294,y+h,z+.23,r,d) for h,r,d in [
        (.476,.064,.035),(.494,.103,.068),(.593,.112,.071),(.637,.105,.078),(.684,.088,.059)]],12)
    orb(brass,x+.294,y+.597,z+.31,.019,.018,.011)

def headwear(x,y,z,k,race):
    if k in ('scout','archer'):
        # Roll the hood back from the brows.
        for side in [-1,1]:
            sweep(hide,[(x+side*u,y+h,z+d,r) for u,h,d,r in [
                (.22,1.255,.115,.054),(.248,1.491,.158,.048),(.18,1.618,.181,.043),(0,1.679,.211,.041)]])
    if k=='villager':
        # Weathered felt hat and a narrow leather band.
        loft([hide,'a08865',hide,'a08865','a08865'],[(x,y+h,z,r,r*.94) for h,r in [
            (1.543,.24),(1.579,.402),(1.61,.395),(1.63,.273),(1.742,.238),(1.763,.188)]],24,.032)
    if k=='shooter' and race==1:
        for side in [-1,1]:
            sweep('cf996f',[(x+side*r,y+h,z+d,w) for r,h,d,w in [
                (.251,1.427,.064,.048),(.342,1.511,.038,.059),(.476,1.638,-.068,.003)]])
            for j in range(4):
                sweep(leaves,[(x+side*r,y+h-.032*j,z+d-.044*j,w) for r,h,d,w in [
                    (.196,1.61,.194,.021),(.316,1.675,.041,.045),(.38,1.812,-.173,.003)]])
    if k=='shooter' and race==2:
        for side in [-1,1]:
            for j in range(3):
                sweep('713c24',[(x+side*u,y+h-.033*j,z+d+.043*j,r) for u,h,d,r in [
                    (.169,1.397,.156,.043),(.223,1.281,.284,.049),(.178,1.103,.367,.033),(.201,.949,.421,.003)]])
    if k=='shooter':
        # Brass goggles sit above the eyes along the hood seam.
        for side in [-1,1]:
            for c,d,r in [(hide,.19,.096),(repousse,.217,.083),(navy,.242,.066),('77ffdf',.25,.047)]:
                orb(c,x+side*.102,y+1.642,z+d,r,r,.022,14)
            orb(ivory,x+side*.102-.018,y+1.66,z+.27,.012,.011,.006)
    if k=='guard' and current=='warden':
        for j in range(23):
            a=tau*j/23
            length=.485+.121*(j%2)
            sweep(repousse,[(x+sin(a)*r,y+1.56+cos(a)*r,z-.192,w) for r,w in [(.19,.016),(.324,.041),(length,.001)]],6)
        orb(repousse,x,y+1.447,z+.238,.204,.238,.083,16)
        for side in [-1,1]:
            orb(navy,x+side*.083,y+1.449,z+.314,.066,.018,.012)
    if current=='tidecaller':
        for j in range(-6,7):
            a=j*.233
            sweep(['228991',repousse,'a8fff5'],[(x+sin(a)*r,y+h-.16*a*a,z+cos(a)*r,w)
                 for r,h,w in [(.224,1.58,.031),(.301,1.74,.041),(.427,1.979,.021),(.48,2.055,.004)]],7)
            orb('a8fff5',x+.427*sin(a),y+1.979-.16*a*a,z+.427*cos(a),.024,.028)
        return
    if k=='warrior' and race==1:
        for side in [-1,1]:
            for j in range(6):
                sweep(repousse,[(x+side*u,y+h+.026*j,z+d-.063*j,r) for u,h,d,r in [
                    (.143,1.513,.141,.026),(.26,1.611,.093,.048),(.376,1.74,.032,.028),(.474+.021*j,1.889,-.044,.002)]],7)
    if k=='wizard' and race==1:
        for side in [-1,1]:
            sweep(repousse,[(x+side*u,y+h,z-.092,r) for u,h,r in [
                (.129,1.575,.052),(.266,1.672,.047),(.336,1.801,.032),(.328,1.954,.016),(.268,2.054,.002)]])
    if race==3:
        for side in [-1,1]:
            for j in range(6):
                sweep('393133',[(x+side*(.199+.027*j+.058*sin(5*t+j)),y+1.64-t*(.59+.036*j),
                                z+.045-.065*j+.32*t,.042*(1-t**4)+.003) for t in [i/10 for i in range(11)]],6)
    if k=='wizard' and race==2:
        for j in range(9):
            a=tau*j/9
            part(runes,x+.232*sin(a),y+1.632,z+.232*cos(a),.073,.191+.116*cos(3*a),.044,5,rot=(.18*cos(a),0,-.18*sin(a)))
    if k=='warrior' and race==2:
        for j in range(-2,3):
            for strand in range(3):
                sweep('713c24',[(x+j*.061+.019*cos(t*25+strand*tau/3),
                      y+1.297-(.476-.04*abs(j))*t,z+.282+.209*sin(t*1.6)+.015*sin(t*25+strand*tau/3),
                      .017*(1-t**5)+.002) for t in [i/17 for i in range(18)]],5)
            sweep('713c24',[(x+j*.061,y+h,z+d,r) for h,d,r in [(1.32,.246,.039),(1.16,.369,.061),(.91+.047*abs(j),.444,.033),(.807+.047*abs(j),.463,.003)]])
            part(repousse,x+j*.061,y+.91+.047*abs(j),z+.444,.042,.051)

def person(x,y,z,k,lineage=0):
    # Joint IDs: thighs ±1, shoulders ±2, cloak 3, leaves 4, shins ±5, hind legs ±6, feet ±7, head 8, rider 9.
    first_vertex=len(v)
    articulated=k in ("wizard","warrior","king","shooter")
    mage=k=='wizard'
    hands={}
    for i in [-1,1]:
        X=i*.165+x
        leg_start=len(v)
        start=len(f)
        if articulated:
            loft([navy,slate,slate,slate,navy],[(X,y+h,z+dz,r,d) for h,dz,r,d in [
                (.308,.025,.087,.102),(.366,.023,.102,.111),(.441,.003,.115,.139),
                (.519,-.009,.137,.156),(.594,-.021,.146,.17),(.693,-.029,.132,.139)]],16)
        else: loft([navy,slate,navy],[(X,y+h,z,r,r*1.09) for h,r in [(.303,.094),(.392,.143),(.59,.15),(.695,.129)]],10)
        if articulated:
            joints.update({j:i for j in range(start,len(f))})
            start=len(f)
        if articulated:
            # The sole and instep move together. The shin overlaps the ankle.
            # Heel, welt, toe cap and rising instep have separate outlines.
            loft([navy,navy,brass,leather,leather,leather,leather,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.002,.084,.122,.235),(.012,.089,.127,.243),(.019,.089,.127,.243),
                (.023,.089,.124,.237),(.037,.089,.123,.232),(.056,.082,.118,.215),
                (.067,.041,.112,.173),(.099,.006,.098,.119),(.137,-.012,.087,.105)]],20)
            for h in [.081,.109]:
                loft([leather,"845035",leather],[(X,y+h+b,z+.004,r,r*1.29) for b,r in [
                    (-.009,.089),(-.001,.106),(.005,.103),(.012,.091)]],10,.034)
            joints.update({j:7*i for j in range(start,len(f))})
            start=len(f)
            loft([leather,navy,leather,slate,slate,slate,brass,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.103,-.009,.088,.1),(.144,-.013,.086,.096),(.157,-.014,.091,.11),(.17,-.012,.089,.106),
                (.223,-.026,.107,.132),(.263,-.027,.115,.141),(.287,-.019,.116,.139),
                (.301,-.018,.119,.14),(.342,.015,.088,.117)]],16)
            for h,r in [(.168,.102),(.259,.129),(.279,.128)]:
                loft([leather,"845035",leather],[(X,y+h+b,z-.021,r*w,r*w*1.22) for b,w in [
                    (-.009,.92),(-.006,1),(.005,1),(.009,.94)]],10)
                orb(brass,X+i*r*.76,y+h,z+.071,.014,.012,.015,6)
            if k=="warrior":
                loft([brass,"75818a","75818a",brass],[(X,y+h,z+d,r,w) for h,d,r,w in [
                    (.131,.083,.043,.016),(.142,.087,.068,.023),(.218,.104,.087,.032),
                    (.279,.109,.104,.034),(.287,.108,.102,.035)]],16)
            loft([brass,slate,slate,steel,slate],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.287,.089,.063,.054),(.298,.091,.088,.063),(.334,.094,.116,.085),
                (.358,.079,.104,.092),(.375,.067,.085,.081),(.386,.061,.036,.051)]],14)
        else:
            loft([leather,leather,slate,leather,brass],[(X,y+h,z+o,r,d) for h,o,r,d in [
                (.002,.081,.145,.232),(.034,.083,.143,.233),(.089,.076,.133,.217),
                (.129,.011,.105,.119),(.281,0,.129,.15),(.309,0,.145,.161)]],12)
            part(leather,X,y+.143,z,.119,.028,n=12)
            loft([navy,leather,leather],[(X,y+h,z+off,r,d) for h,off,r,d in [
                (.004,.119,.149,.258),(.025,.119,.148,.26),(.071,.124,.145,.244),(.094,.147,.114,.186)]],14)
            orb(slate,X,y+.343,z+.055,.136,.087,.139,10)
        if k not in ['cavalry','scout']:
            # Ease the feet apart below the hip, retaining the knee seam.
            for j in range(leg_start,len(v)):
                u,h,d=v[j]
                t=min(1.,max(0.,(.61-h+y)*2.1))
                twist=.157*i*t
                if articulated:
                    u=X+(u-X)*(1.065+.064*sin(h*7))
                    t=min(1.,t*1.25)
                v[j]=(round(X+(u-X)*cos(twist)+(d-z)*sin(twist)+i*t*(.079 if articulated else .048),4),h,
                      round(z+(d-z)*cos(twist)-(u-X)*sin(twist)-t*i*.108,4))
            joints.update({j:i*(5 if articulated else 1) for j in range(start,len(f))})
        start=len(f)
        hands[i]=sleeve(x,y,z,k,lineage,articulated,i)
        if articulated: joints.update({j:2*i for j in range(start,len(f))})
    clothes_start=len(v)
    if k=='villager':
        loft(['70513b',leather,'a08865','a08865',team],[(x,y+h,z,r,r*.8) for h,r in [
            (.395,.36),(.619,.317),(.731,.335),(.965,.357),(1.125,.403),(1.233,.176)]],16,.032)
        box(brass,x,y+.646,z+.265,.112,.071,.022)
        sweep(leather,[(x-.289,y+.662,z+.16,.054),(x-.067,y+.832,z+.304,.051),(x+.226,y+1.136,z+.241,.054),(x+.289,y+1.169,z-.09,.05)])
    else:
        garments(x,y,z,mage,articulated,k)
        finery(x,y,z,k,lineage)
    vestments(x,y,z,k,lineage)
    head_start=len(v)
    head_faces=len(f)
    open_face=k=='warrior' and lineage!=0
    if open_face:
        portrait(x,y,z,'wizard',lineage,True)
    else:
        portrait(x,y,z,k,lineage,articulated)
    headwear(x,y,z,k,lineage)
    # Compress the cranium around the base of the neck.
    if k in ('archer','villager','scout'):
        for j in range(head_start,len(v)):
            u,b,d=v[j]
            v[j]=(x+.82*(u-x),b,z+.88*(d-z))
    elif not open_face and k not in ["king","wizard","shooter"]:
        for j in range(head_start,len(v)):
            X,Y,Z=v[j]
            v[j]=(round(x+(X-x)*.84,4),round(y+1.21+(Y-y-1.21)*.86,4),round(z+(Z-z)*.88,4))
    if articulated:
        if (mage and lineage==0) or k=="shooter":
            cowl(x,y,z,k=="shooter",lineage)
            if k=="shooter":
                sweep([brass,'418960','a86839'][lineage],
                      [(x+u,y+1.535-.66*u*u,z+.204-1.98*u*u,.024) for u in [-.2,-.15,-.1,-.05,0,.05,.1,.15,.2]])
                for s in [-1,1]:
                    sweep(['948776','c6a968','713c24'][lineage],[(x+s*u,y+h,z+d,r) for u,h,d,r in [
                        (.096,1.566,.178,.035),(.171,1.513,.14,.046),(.196,1.422,.108,.034),(.18,1.342,.134,.002)]])
        else: regalia(x,y,z,k,lineage)
        joints.update({j:8 for j in range(head_faces,len(f))})
    head_end=len(v)
    equipment(x,y,z,k,lineage,articulated,hands)
    # Remap the figure around hip, shoulder and neck landmarks. Mounts
    # are authored separately so the saddle and rider still meet.
    for j in range(first_vertex,len(v)):
        X,Y,Z=v[j]
        h=Y-y
        height=min(h,.59)*1.49+max(0,min(h,1.23)-.59)*.945+max(0,h-1.23)*.694
        width=.606
        depth=.616
        if articulated:
            if head_start<=j<head_end:
                # Keep crown, beard, eye line and hood together as the neck turns.
                width*=.785 if open_face or k!='warrior' else .855
                depth*=.813 if open_face or k!='warrior' else .87
                height=1.528+(h-1.23)*(.569 if open_face or k!='warrior' else .6)
                Z+=.044
            elif clothes_start<=j<head_start:
                waist=max(0.,1.-abs(h-.75)/.35)
                narrow=.19 if mage or k=='shooter' else .125
                width*=1.-narrow*waist
                depth*=1.-.8*narrow*waist
            if not head_start<=j<head_end:
                width*={"wizard":.86,"king":1.,"warrior":.96,"shooter":.89}[k]
                depth*=.92
        if articulated:
            breadth=[1.,.98,1.055,1.07][lineage]
            width*=breadth
            depth*=breadth**.6
        v[j]=tuple(round(q,4) for q in (x+(X-x)*width,y+height,z+(Z-z)*depth))

def oak(autumn,backdrop=False,old=False):
    # Model a branching scaffold. Joint 4 marks leaf sprays with per-corner UVs.
    rng=random.Random(31+int(autumn)*753+int(backdrop)*34+int(old)*233)
    R=rng.uniform
    up=Vector((0,1,0))
    bark=['493930','604b39','534338','483831','534134']
    leaves=['913f1e','b35520','c16a23','d48b32','d39b43'] if autumn else ['304831','485c32','566930','677540','828842']
    def radial(a): return Vector((cos(a),0,sin(a)))
    def limb(a,b,r,t,n=6):
        axis=(b-a).normalized()
        i=axis.orthogonal().normalized()
        j=i.cross(axis)
        s=len(v)
        for origin,width in [(a,r),(b,t)]:
            for k in range(n):
                angle=tau*k/n
                p=origin+(i*cos(angle)+j*sin(angle))*width*R(.91,1.09)
                v.append(tuple(round(c,4) for c in p))
        for k in range(n):
            l=(k+1)%n
            face(rng.choice(bark),[s+k,s+n+k,s+n+l,s+l])
    def spray(p,d,w,hue):
        d=d.normalized()
        across=d.orthogonal().normalized()
        across=(across*cos(w*38)+across.cross(d)*sin(w*38))*w*.58
        s=len(v)
        for q in [p-across*.66,p+across*.66,p+across+d*w,p-across+d*w]:
            v.append(tuple(round(c,4) for c in q))
        joints[len(f)]=4
        face(hue,[s,s+1,s+2,s+3])
    trunk=[Vector((0,-.09,0)),Vector((.06,.42,.01)),Vector((-.07,1.52,-.05)),Vector((.12,2.45,-.1)),Vector((.03,3.5,.15)),Vector((-.15,4.7,.18)),Vector((.2,5.65,.08))]
    radii=[.54,.34,.263,.207,.154,.095,.025]
    loft(bark[2],[(p.x,p.y,p.z,r,r*.94) for p,r in zip(trunk,radii,strict=True)],14,.092)
    if not backdrop:
        for i in range(9):
            d=radial(2.4*i)
            limb(trunk[1]+d*.12,d*R(.72,1.13)-up*.075,.2,.055)
    count=12 if backdrop else (24 if old else 18)
    for i in range(count):
        t=i/(count-1)
        a=i*2.4+R(-.35,.35)
        d=radial(a)
        h=1.62+t*3.42
        origin=trunk[1] if h<1.52 else trunk[2].lerp(trunk[3],(h-1.52)/.93)
        if h>2.45: origin=trunk[3].lerp(trunk[4],(h-2.45)/1.05)
        if h>3.5: origin=trunk[4].lerp(trunk[5],(h-3.5)/1.2)
        reach=(1.56-.95*t*t)*R(.63,1.29)
        if old: reach*=1.23+.243*sin(3.*a+.52)
        elif not backdrop: reach*=.84+.15*cos(2.*a)
        elbow=origin+d*reach*.49+up*R(.38,.77)
        end=origin+d*reach+up*R(.61,1.14)
        limb(origin,elbow,.135-.07*t,.08-.035*t)
        limb(elbow,end,.091-.04*t,.024)
        forks=3 if backdrop else 6
        for j in range(forks):
            ray=radial(a+j*2.4)
            base=elbow.lerp(end,R(.27,1.))
            tip=base+ray*R(.29,.74)+up*(R(-.33,.41) if old else R(.09,.89))
            if not backdrop: limb(base,tip,.043,.009,4)
            for l in range(4 if backdrop else 6):
                axis=radial(l*2.4+j)+ray*.46+up*(R(-1.6,.44) if old else R(-.8,1.3))
                color=leaves[max(0,min(4,int((tip.y-2)*.81+R(-1.25,1.4))))]
                spray(tip-axis*.16,axis,R(.84,1.34) if backdrop else R(.47,.89),color)

# Local +Z faces the river. The town modules sit outside the playable apron.
iron='353534'
lime='cabda3'
oak_beam='544038'
tile='534f4a'
def beam(c,a,b,w,d=None):
    start=len(v)
    delta=Vector(b)-Vector(a)
    box(c,*a,w,delta.length,d or w)
    rotation=Vector((0,1,0)).rotation_difference(delta.normalized())
    for i in range(start,len(v)):
        v[i]=tuple(round(t,4) for t in Vector(a)+rotation@(Vector(v[i])-Vector(a)))

def gable(x,y,z,w,h,d,c):
    # The bargeboards and ridgeline project past the plaster gable end.
    for side in [-1,1]:
        base=len(v)
        Z=z+side*d/2
        v.extend([(x-w/2,y,Z),(x+w/2,y,Z),(x,y+h,Z)])
        face(lime,[base,base+1,base+2][::side])
        beam(oak_beam,(x,y,Z),(x,y+h,Z),.14)
        for i in [-1,1]:
            beam(oak_beam,(x+i*w*.294,y,Z),(x+i*w*.294,y+h*.41,Z),.117)
            beam(oak_beam,(x,y+.13,Z),(x+i*w*.31,y+h*.37,Z),.105)
        box(oak_beam,x,y+h*.374,Z,w*.64,.125,.164)
        box(iron,x,y+h*.465,Z,.46,.586,.189)
        box(brass,x,y+h*.46,Z,.049,.614,.203)
        for s in [-1,1]:
            beam(iron,(x,y+h+.06,Z+.16*side),(x+s*(w/2+.23),y-h*.46/w,Z+.16*side),.16,.23)
    for s in [-1,1]:
        length=hypot(h,w/2)
        count=ceil(length/.39)
        for i in range(count):
            t=i/count
            a=atan2(h,w/2)
            box(c,x+s*(t*w/2+.12),y+(1-t)*h-.10,z,length/count+.46/count,.12,d+.36,(0,0,-s*a))
    box(iron,x,y+h-.02,z,.24,.21,d+.55)

def lancet(x,y,z,w,h,lit=False):
    box(iron,x,y,z,w+.12,h,.12)
    box('ffbb56' if lit else '273033',x,y+.075,z+.07,w-.045,h-.15,.035)
    for dx in [-.5,0,.5]:
        box(oak_beam,x+w*dx,y,z+.096,.068,h,.075)
    box(iron,x,y+h*.62,z+.1,w,.073,.08)
    box('ab9689',x,y-.076,z+.05,w+.31,.1,.29)

def house(tall):
    w,d=4.6,5.8
    floors=3 if tall else 2
    box('a99385',0,-2,0,w,4.66,d)
    for level in range(floors):
        y=level*2.59
        W=w+.22*level
        D=d+.27*level
        if level: box(lime,0,y,0,W,2.62,D)
        box(oak_beam,0,y+2.36,0,W+.19,.24,D+.22)
        for s in [-1,1]:
            Z=s*D/2
            for i in [-1,0,1]:
                X=i*W*.326
                if i==0 and not level:
                    box(oak_beam,0,0,Z,1.12,2.12,.15)
                else:
                    start=len(v)
                    lancet(X,y+.86,Z,.74,1.21,(i+level+int(tall))%4==0)
                    if s<0:
                        for j in range(start,len(v)):
                            a,b,c=v[j]; v[j]=(-a,b,2*Z-c)
            for i in range(4):
                box(oak_beam,W*(i/3-.5),y,Z,.155,2.5,.16)
                box(oak_beam,s*W*.5,y,D*(i/3-.5),.16,2.52,.16)
            if level:
                for i in [-1,1]:
                    beam(oak_beam,(i*W*.5,y+.11,Z),(i*W*.19,y+2.42,Z),.115)
                    beam(oak_beam,(s*W*.5,y,-i*D*.5),(s*W*.5,y+2.4,-i*.92),.14)
    gable(0,floors*2.59,0,W,3.46 if tall else 2.78,D,'68524a' if tall else '824a36')
    box('a99385',1.41,y+3.13,-1.56,.73,3.37,.84)
    box(iron,1.41,y+6.44,-1.56,.84,.19,.96)

def curtain():
    box('ab9689',0,-2.,0,6.,6.15,1.55)
    for y,w,h,c in [(0,2.13,.68,'a99385'),(.68,1.94,.24,stone),(3.46,1.86,.24,stone),(3.79,2.04,.49,'d2c2ac')]:
        box(c,0,y,0,6.,h,w)
    for i in range(5):
        x=(i-2)*1.2
        dressed(stone,x,4.26,.61,.79,.772,.78,.066,.042)
        dressed('ab9689',x,5.021,.61,.85,.16,.92,.041,.048)
        dressed(stone,x,3.15,.86,.33,.66,.46)
        if i<4: arch(x+.6,3.19,.824,.435,.243,.126,7)
    for x in [-2.,2.]:
        dressed('a99385',x,0,1.,.74,3.41,.78,.058)
        dressed(stone,x,-.11,1.,1.03,1.52,1.17,.081,.128)
        dressed(stone,x,3.37,1.,.873,.19,.878,.04)
        box(iron,x,1.89,1.396,.116,.87,.036)

def belfry():
    box('a99385',0,-4,0,4.5,17,4.5)
    for y in [6.,10.3,12.98,13.33]:
        box(stone,0,y,0,4.97,.24,4.97)
    for a in range(4):
        turn=a*pi/2
        for i in [-1,0,1]:
            x=i*1.17
            box(iron,2.26*sin(turn)+x*cos(turn),10.8,2.26*cos(turn)-x*sin(turn),.68,1.94,.08,(0,turn,0))
        x,z=2.17*cos(turn)-2.17*sin(turn),2.17*sin(turn)+2.17*cos(turn)
        box(stone,x,-1,z,.62,15.5,.62)
        part(tile,x,14.5,z,.64,2.74,.018,4)
    part(tile,0,13.54,0,3.9,3.21,2.01,4)
    part('ab9689',0,16.72,0,1.86,1.76,n=8)
    part(tile,0,18.4,0,2.26,7.83,.043,8)
    orb(brass,0,26.14,0,.22,.22)

def keep():
    # Gatehouse, high hall, corner bartizans and a recessed timber gateway.
    for y,w,d,h,c in [(0,5.69,5.46,.48,'ab9689'),(.47,5.28,5.12,5.08,'d2c2ac'),(5.54,5.6,5.47,.29,stone)]:
        box(c,0,y,0,w,h,d)
    box('a99385',0,5.81,-.59,4.28,2.63,3.87)
    for j in range(-2,3):
        lancet(.805*j,6.13,1.37,.43,1.73,j%3==0)
    gable(0,8.44,-.59,4.39,3.24,3.96,'304654')
    for s in [-1,1]:
        for t in [-1,1]:
            tower(s*2.11,t*1.97,.99,5.9 if t==1 else (8.8 if s==1 else 7.32))
        for j in range(3):
            box(stone,s*2.64,5.81,(j-1)*.86,.39,.57,.51)
        pennant(s*1.17,5.31,2.79,0,1.82,.32)
        for j in range(7):
            box('ab9689' if j%2 else stone,s*1.068,.31*j+.24,2.69,.37,.295,.48)
        for y in [.63,1.74]:
            box(iron,s*.47,y,2.695,.79,.087,.089)
            for dx in [-.28,.28]: orb(brass,s*.47+dx,y+.043,2.752,.034,.034)
        orb(brass,s*.123,1.13,2.75,.073,.083)
    for j in range(14):
        x=(j-6.5)*.128
        box(oak_beam if j%3 else wood,x,.23,2.598,.122,1.84+sqrt(.83-x*x),.135)
    arch(0,2.18,2.699,.887,.48,.346,17)
    arch(0,2.18,2.653,1.225,.359,.106,19)
    for sign in (-1,1):
        for x in [.922,1.207]:
            part(stone,sign*x,.19,2.933,.071,1.945,n=10)
            for y in [.21,2.061]: part(trim,sign*x,y,2.933,.109,.111,n=10)
        dressed('ab9689',sign*1.07,2.116,2.71,.617,.133,.71,.025)
        for y in [.41,1.92]:
            beam(iron,(.14*sign,y,2.68),(.79*sign,y,2.68),.059)
    for j in range(5):
        arch((j-2)*.805,7.816,1.433,.225,.255,.112,7)
    for j in range(-2,3):
        box(stone,j*.58,5.81,2.52,.38,.56,.42)
        box('ab9689',j*.58,5.16,2.64,.23,.42,.29)
    for i in [-1,0,1]: lancet(i*.52,3.67,2.58,.32,1.29,i==0)
    for i in range(3): dressed('ab9689',0,.082*i,3.07-i*.135,2.49,.084,1.05-.23*i,.016)
    flag(0,11.71,-.58)

def royal_cart():
    # Layer the trim over individual oak boards. Keep the wheels open
    # so the ground and spokes stay visible in the first-person view.
    oak=['80523a','996142','724432','af7753']
    for j in range(9):
        box(oak[j%4],0,.42,(j-4)*.263,1.38,.17,.252)
    for side in [-1,1]:
        x=side*.635
        for j in range(4):
            box(oak[(j+2)%4],x,.59+.133*j,0,.1,.125,2.37)
        box(iron,x,1.12,0,.15,.07,2.46)
        for z in [-1.13,0,1.13]:
            box(iron,x,.363,z,.143,.756,.117)
            for y in [.48,1.045]:
                part(brass,x+side*.07,y,z,.035,.026,n=6,rot=(0,0,-side*pi/2))
        box(team,x+side*.08,.603,0,.028,.54,.42)
        box(gold,x+side*.08,.598,0,.03,.04,.42)
        for z in [-.76,.76]:
            xw=side*.855
            def rim(a,r,dx=0,xw=xw,z=z):
                return (xw+dx,.52+cos(a)*r,z+sin(a)*r)
            for i in range(16):
                a=i*tau/16
                b=a+tau/16
                beam(iron,rim(a,.488),rim(b,.488),.054,.16)
                beam(oak[i%4],rim(a,.43),rim(b,.43),.078,.135)
                if i%2==0:
                    beam(oak[1],rim(a,.08),rim(a,.42),.063)
            for c,r,w in [(iron,.149,.216),(brass,.103,.25),(slate,.065,.266)]:
                part(c,xw-w/2,.52,z,r,w,n=12,rot=(0,0,-pi/2))
    for z in [-1.12,1.12]:
        for j in range(3):
            box(oak[j],0,.59+j*.17,z,1.19,.16,.11)
        box(iron,0,1.1,z,1.29,.07,.12)
    for z,c,r,h in [(-1.12,leather,.32,2.93),(-1.,brass,.343,.09),(-.4,iron,.34,.15),
                    (.59,iron,.346,.16),(1.42,brass,.355,.1),(1.66,slate,.366,.22),(1.88,brass,.29,.052)]:
        part(c,0,1.227,z,r,h,n=12,rot=(pi/2,0,0))

def river_bridge():
    # Narrow wrought railings leave the walking surface and ability cues clear.
    rng=random.Random(792)
    box('a99385',0,-.62,0,9.06,.62,5.62)
    # Lay broken courses of quarried stone, including half blocks at the
    # ends. The 9.06 m slab below defines the exact pitch of repeated spans.
    for i in range(11):
        left=-4.53
        z=(i-5)*.454
        while left<4.529:
            length=rng.uniform(.45,.99)
            if 4.53-left<length+.31: length=4.53-left
            box(rng.choice(['ab9689','a99385','c3afa0']),left+length*.5,-.045,z,
                length-.009,.096+rng.uniform(-.003,.003),.447)
            left+=length
    for side in [-1,1]:
        z=side*2.67
        for j in range(11):
            x=(j-5)*.82
            box('ab9689',x,-.1,z,.81,.34,.43)
            box('d2c2ac',x,.24,z,.81,.079,.489)
        for i in range(-2,3):
            x=i*2.09
            lit=abs(i)==1
            for y,w,h,c in [(.0,.68,.39,'ab9689'),(.39,.61,.095,stone),(.485,.484,.5,'a99385'),(.985,.573,.078,stone),(1.063,.645,.085,'ab9689')]:
                box(c,x,y,z,w,h,w)
            if lit:
                part(iron,x,1.14,z,.254,.114,.123,12)
                part(iron,x,1.248,z,.096,.24,n=10)
                part(iron,x,1.445,z,.086,.182,.292,8)
                part(brass,x,1.61,z,.28,.038,n=8)
                part('ffea85',x,1.65,z,.201,.501,.246,8)
                for j in range(8):
                    a=(j+.5)*tau/8
                    beam(iron,(x+.209*cos(a),1.64,z+.209*sin(a)),(x+.262*cos(a),2.17,z+.262*sin(a)),.028)
                part(iron,x,2.15,z,.329,.06,n=8)
                part(iron,x,2.21,z,.34,.291,.071,8)
                orb(brass,x,2.53,z,.063,.076)
            else: part('a99385',x,1.144,z,.403,.121,.11,4)
            if i==2: continue
            for y in [.395,.896,.969]:
                box(iron,x+1.045,y,z,1.64,.057,.093)
            for j in range(8):
                X=x+.34+j*.201
                box(iron,X,.31,z,.033,.65,.045)
                for s in [-1,1]:
                    beam(iron,(X,.71,z),(X+s*.105,.90,z),.023)

def rock(rng,x,z,r,height,c,y=-.055):
    # Follow the same fracture planes through successive weathered rings.
    facets=rng.randrange(6,10)
    phase=rng.random()*tau
    points=[(phase+i*tau/facets,rng.uniform(.81,1.17)) for i in range(facets)]
    skew=rng.uniform(-.42,.42)
    bevel=rng.uniform(.19,.36)
    base=len(v)
    for j,(dy,w) in enumerate([(0,.89),(.19,1.08),(.65,.94),(1-bevel*.4,.79),(1,.44)]):
        for a,width in points:
            radius=r*width*w*rng.uniform(.89,1.1)
            h=y+height*(dy+min(.18,dy)*(.57*sin(a)+rng.uniform(-.25,.25)))
            v.append((round(x+cos(a)*radius+skew*dy*r,4),round(h,4),round(z+.87*sin(a)*radius,4)))
        if j:
            origin=base+(j-1)*facets
            for i in range(facets):
                n=(i+1)%facets
                face(c,[origin+i,origin+i+facets,origin+n+facets,origin+n])
    face(c,list(reversed(range(len(v)-facets,len(v)))))

def outcrop(ore):
    rng=random.Random(853 if ore else 172)
    for j in range(18):
        a=j*2.4
        d=1.2*(j/18)**.71
        x,z=cos(a)*d,sin(a)*d
        r=.75-.021*j
        h=(1.72 if ore else 3.14)*(1-j*.046)*rng.uniform(.77,1.14)
        rock(rng,x,z,r,h,rng.choice(['4d504d','656962','696865','777470','525961','766960']))
        if ore and j%3:
            for i in range(3):
                rock(rng,x+cos(a+i)*r*.66,z+sin(a+i)*r*.66,r*rng.uniform(.21,.49),h*.29,rng.choice(['ed9429','ffda54','bc743a']),h*.62)
    for j in range(32):
        a=j*2.4
        d=rng.uniform(1.36,1.64)
        r=rng.uniform(.08,.29)
        rock(rng,cos(a)*d,sin(a)*d,r,r*rng.uniform(.66,1.66),'797676' if j%3 else '4e5865')

def fuse(first,cut,material,voxel,budget):
    # Weld overlapping organic volumes in Blender, then smooth away the
    # voxel grid before simplifying. Keep hard keratin out of this pass.
    mesh=bpy.data.meshes.new("muscle")
    mesh.from_pydata(v[first:],[],[[idx-first for idx in poly] for poly in f[cut:]])
    obj=bpy.data.objects.new("muscle",mesh)
    bpy.context.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    mesh.remesh_voxel_size=voxel
    bpy.ops.object.voxel_remesh()
    smooth=obj.modifiers.new("Muscle transitions",'SMOOTH')
    smooth.factor=.91
    smooth.iterations=7
    reduce=obj.modifiers.new("Silhouette",'DECIMATE')
    reduce.ratio=min(1.,budget/(2*len(obj.data.polygons)))
    evaluated=obj.evaluated_get(bpy.context.evaluated_depsgraph_get()).data
    del v[first:]
    del f[cut:]
    del cols[cut:]
    v.extend(tuple(round(c,4) for c in pt.co) for pt in evaluated.vertices)
    for poly in evaluated.polygons:
        face(material,[first+i for i in poly.vertices])
    bpy.data.objects.remove(obj,do_unlink=True)
    if not mesh.users: bpy.data.meshes.remove(mesh)

def elder():
    # A twisted hollow trunk with root feet and living branches. Crown
    # sprays use the same UV convention as the harvestable oaks.
    rng=random.Random(3812)
    trunk='674936'
    def limb(points,c=trunk):
        loft(c,[(x,y,z,r,r*.93) for x,y,z,r in points],12,.068)
    limb([(0,.83,0,.325),(-.06,1.22,.01,.49),(.047,1.74,.015,.395),(0,2.36,0,.742),
          (.04,2.67,.024,.565),(0,3.25,.084,.406),(-.13,3.56,-.04,.19)])
    for s in (-1,1):
        limb([(s*.566,-.063,0,.32),(s*.51,.19,.063,.265),(s*.456,.456,.006,.182),
              (s*.408,.73,.161,.233),(s*.308,.93,.022,.244),(s*.241,1.38,.018,.286)])
        for i in range(6):
            a=i*1.047
            limb([(s*.56+.47*cos(a),-.048,.14+.48*sin(a),.059),
                  (s*.53+.272*cos(a),.155,.124+.293*sin(a),.116),(s*.49,.398,.03,.153)])
        limb([(1.18*s,1.17,.565,.224),(1.27*s,1.47,.327,.18),(1.37*s,1.744,.146,.255),
              (1.21*s,1.963,-.072,.172),(s*.926,2.32,0,.289),(s*.847,2.56,0,.341),(s*.51,2.77,0,.213)])
        # Root flares rise from each hip and wrap around the heartwood.
        for j in range(3):
            limb([(s*(.17+.13*j),.825,.156,.052),(s*(.22+.091*j),1.25,.314-.05*j,.093),
                  (s*(.205+.066*j),1.688,.278-.061*j,.097),(s*(.26+.132*j),2.12,.51-.158*j,.154),
                  (s*(.54+.12*j),2.471,.271-.09*j,.199),(s*.85,2.61,.045,.078)])
        limb([(.31*s,2.43,.039,.246),(.68*s,3.11,-.051,.142),(.94*s,3.5,.05,.108),
              (1.28*s,3.79,.104,.074),(1.35*s,4.25,.199,.018)])
    fuse(0,0,trunk,.039,6300)
    # Deep brows, curving tendrils, forked antlers and bracket fungi.
    for s in (-1,1):
        for j in range(4):
            u=(j-1.5)*.139
            limb([(s*(1.026+u),.747+.077*abs(j-1),.608+.025*j,.022),(s*(1.13+u),.926,.756-.017*j,.059),
                  (s*(1.18+u),1.144,.617,.076),(s*(1.19+.66*u),1.33,.456,.101)])
        limb([(s*.837,.998,.721,.043),(s*.934,1.194,.648,.101),(s*1.188,1.342,.394,.139)])
        orb('30231b',s*.173,2.984,.507,.16,.087,.054,12)
        orb('ffe965',s*.165,2.984,.55,.086,.039,.036,12)
        limb([(s*.035,2.978,.581,.042),(s*.132,3.063,.523,.092),
              (s*.303,3.145,.397,.118),(s*.423,3.371,.256,.071),(s*.472,3.699,.214,.009)])
        for j in range(5):
            off=.063*j
            h=2.069+.118*j+.087*sin(4*j+s)
            limb([(s*(.13+off+.063*sin(j)),h,.864-off*.68,.006),
                  (s*(.081+off),h+.144,.884-off*.75,.037),
                  (s*(.036+off),2.689,.664-off*.455,.055),
                  (s*(.071+off),2.875,.532-off*.422,.074),
                  (s*(.062+off),2.969,.447-off*.38,.045)])
        for j in range(3):
            a=1.58+j*.103
            orb('b58042',s*(1.46-.035*j),a,.213,.156-j*.027,.042,.181-j*.027,10)
        for j in range(2):
            part(team,1.25*s,1.322+.071*j,.418-.049*j,.217,.063,.21,14,rot=(-.55,0,.12*s))
        for j in range(3):
            limb([(s*(.717+.12*j),3.207+.13*j,-.04,.101),
                  (s*(1.086+.17*j),3.45+.16*j,.168,.067),
                  (s*(1.044+.24*j),3.79+.183*j,.101,.012)])
        limb([(s*.044,1.405,.436,.026),(s*.157,1.62,.467,.064),(s*.149,1.869,.512,.066),
              (s*.238,2.07,.591,.051),(s*.426,2.31,.529,.01)])
    limb([(0,2.761,.682,.059),(0,2.805,.613,.096),(0,2.982,.5,.057),(0,3.221,.433,.026)])
    orb(team,0,1.736,.432,.149,.246,.081,12)
    orb('ffe965',0,1.74,.507,.056,.138,.042,12)
    # Forked living crown standing proud of the foliage.
    for side in [-1,1]:
        limb([(side*r,h,d,w) for r,h,d,w in [(.224,3.048,.41,.118),(.612,3.53,.65,.107),
              (1.14,3.857,.74,.093),(1.614,4.331,.64,.054),(1.77,4.96,.53,.006)]])
        for j in range(4):
            a=.616+j*.29
            h=3.56+j*.218
            limb([(side*a,h,.68,.073),(side*(a-.115),h+.364,.754,.046),
                  (side*(a+.046),h+.734+.127*sin(j),.673,.005)])
            for t in range(3):
                orb('ffe965',side*(a-.057*t),h+.117*t,.754,.033,.039,.032,5)
    # Young shoots on the shoulder ridges, elbows, and backs of the hands.
    for j in range(33):
        a=2.4*j
        w=rng.uniform(.26,1.36)
        p=Vector((cos(a)*w,4.23-.41*w+rng.uniform(-.354,.61),sin(a)*w-.36))
        if j<23:
            limb([(0,2.74,-.12,.159),(.65*p.x,3.51,.65*p.z,.095),(*p,.037)])
        else:
            pos=[(.826,2.58,.04),(1.07,2.32,-.03),(1.41,1.81,.08),(1.184,1.25,.495),(.62,2.69,.189)]
            p=Vector(pos[(j-23)//2])
            if j%2: p.x*=-1
        for k in range(11):
            b=k*2.4
            d=Vector((cos(b),rng.uniform(-.73,1.03),sin(b))).normalized()
            cross=d.cross(Vector((0,1,0))).normalized()
            cross.rotate(Euler((.91*sin(j+k),.31*cos(k),.27)))
            w=rng.uniform(.46,.85)
            if j>=23:
                w*=.81 if p.y>2 else .48
                d.y+=.27
            start=len(v)
            for t,u in [(0,-1),(0,1),(1,1),(1,-1)]:
                q=p+d*w*t+cross*u*w*.48
                v.append(tuple(round(r,4) for r in q))
            joints[len(f)]=4
            face(rng.choice(['448141','829648','8f9538','587b36']),list(range(start,start+4)))

def titan():
    rng=random.Random(112)
    for side in [-1,1]:
        for j,(x,y,z,r,h) in enumerate([(.412,-.04,.08,.45,.58),(.37,.38,0,.355,.71),
                      (.93,1.94,0,.568,.94),(1.107,1.39,.13,.35,.81),
                      (1.18,.77,.315,.449,.79)]):
            rock(rng,x*side,z,r,h,'696966' if j%2 else '4d555b',y)
        part(team,side*1.16,1.395,.231,.399,.158,.403,9)
        for j in range(3):
            part('bc743a',side*(.83+j*.17),2.51,0,.138,.73-.116*j,.01,5,rot=(0,0,-side*(.23+.23*j)))
        for j in range(12):
            a=tau*j/12
            rock(rng,side*(1.041+.413*sin(a)),.344*cos(a),.168,.32+.44*rng.random(),'39393e',2.416-.23*sin(a))
        for j in range(5):
            rock(rng,side*(.119+j*.073),.542-.05*j,.103,.37+.23*rng.random(),'35353a',2.298+.07*j)
    rock(rng,0,0,.63,1.16,'626567',.715)
    rock(rng,0,0,.89,1.07,'565c64',1.534)
    part(team,0,1.346,0,.661,.143,.715,9)
    rock(rng,0,.13,.493,.806,'626365',2.37)
    for s in [-1,1]:
        orb('ffe965',.167*s,2.81,.555,.111,.043,.056)
        box('646262',.165*s,2.841,.52,.368,.127,.231,(0,s*.18,s*.21))
    for side in (-1,1):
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
        (1.863,.005),(2.006,.135),(2.128,.129),(2.261,.004)]],6)

def mount(k):
    chestnut='714132' if k=='scout' else '49332d'
    mane='2d2525'
    orb(chestnut,0,1.139,0,.368,.401,.875,16)
    for s in (-1,1):
        orb(chestnut,0,1.16,s*.577,.368,.413,.424,12)
    loft(chestnut,[(0,h,z,r,d) for h,z,r,d in [
        (1.12,.635,.292,.31),(1.45,.776,.253,.324),(1.68,.891,.19,.291),(1.92,.991,.156,.237)]],14)
    orb(chestnut,0,1.858,1.11,.183,.208,.292,14)
    loft([mane,chestnut,chestnut,leather,chestnut],[(0,h,z,r,d) for h,z,r,d in [
        (1.49,1.43,.099,.072),(1.54,1.421,.145,.138),(1.60,1.412,.146,.142),
        (1.647,1.395,.148,.139),(1.694,1.36,.152,.149),(1.921,1.157,.171,.188)]],12)
    for side in (-1,1):
        part(chestnut,.102*side,1.982,1.03,.068,.227,.008,8,rot=(.17,0,-side*.28))
        orb('16151b',.155*side,1.89,1.213,.038,.03,.04)
        orb(mane,.098*side,1.568,1.519,.029,.024,.025)
        box(leather,.17*side,1.58,1.42,.032,.492,.032,rot=(-.83,0,0))
        for end in [-1,1]:
            start=len(f)
            X=.202*side
            Z=.628*end
            loft(chestnut,[(X,h,Z+offset,r,d) for h,offset,r,d in [
                (.087,.064,.076,.079),(.166,.009,.06,.065),(.209,-.022,.072,.085),
                (.265,-.025,.052,.058),(.454,-.049,.049,.055),(.536,-.065,.063,.089),
                (.584,-.067,.079,.101),(.649,-.036,.067,.087),(.791,.026,.095,.113),
                (.912,.059,.131,.153),(1.112,.033,.162,.211),(1.246,0,.124,.158)]],14)
            orb(chestnut,X,1.091,Z+.068,.172,.291,.214,12)
            loft(mane,[(X,h,Z+d,w,w*1.31) for h,d,w in [
                (.006,.076,.108),(.022,.079,.11),(.049,.068,.103),(.129,.027,.075)]],14)

            joints.update({j:side*(1 if end==1 else 6) for j in range(start,len(f))})
    for j in range(5):
        sweep(mane,[(.031*(j-2),h,d-.019*j,r) for h,d,r in [
            (1.46,.407,.06),(1.674,.565,.065),(1.96,.79,.072),(2.053,1.012,.059),(1.964,1.236,.007)]])
        sweep(mane,[(.038*(j-2),h,d-.017*j,r) for h,d,r in [
            (1.397,-.802,.077),(1.252,-1.036,.081),(.827,-1.087,.089),(.513,-1.178,.061),(.274+.043*j,-1.351,.003)]])
    for s in [-1,1]:
        sweep(leather,[(s*.327,1.382,.95,.025),(s*.221,1.735,1.112,.028),(s*.146,1.92,1.033,.026)])
        orb(brass,s*.211,1.738,1.12,.043,.046,.045)
        for j in range(4):
            sweep(team,[(s*.36,1.419,.23-j*.167,.104),(s*.379,1.108,.23-j*.167,.097),(s*.374,.928,.23-j*.167,.017)])
        sweep(brass,[(s*.395,.954,.333,.026),(s*.441,.911,-.109,.025),(s*.391,.965,-.393,.026)])
    orb(team,0,1.36,-.144,.422,.208,.518,14)
    orb(leather,0,1.492,-.114,.351,.132,.368)
    for s in (-1,1):
        sweep(leather,[(s*.28,1.526,-.07,.047),(s*.416,1.231,.218,.026),
                       (s*.468,.906,.187,.019),(s*.468,.81,.164,.018),(s*.327,.81,.164,.018)])
        orb('cfba99',s*.177,1.898,1.24,.012,.009,.011)
        sweep(chestnut,[(s*.149,1.871,1.285,.019),(s*.162,1.922,1.221,.035),(s*.153,1.914,1.157,.022)])
        sweep(leather,[(s*.16,1.64,1.446,.021),(s*.165,1.76,1.317,.023),(s*.183,1.862,1.155,.022),(s*.13,1.989,1.02,.018)])
        if k=='cavalry':
            sweep([slate,team,team,slate],[(s*a,h,d,r) for a,h,d,r in [
                (.07,1.217,1.036,.13),(.236,1.236,.934,.117),(.314,1.207,.757,.118),(.358,1.232,.55,.092),(.339,1.392,.268,.061)]])
            orb(brass,s*.292,1.21,.891,.062,.069,.051)
        # Shoulder cloth follows the curve of the barrel.
        for row in range(9):
            t=row/8
            for j in range(23):
                u=j/22
                h=1.46-.59*t-.122*sin(pi*u)*t+.068*cos(2*pi*u)
                w=.28+.14*sin(t*2.1)+.012*cos(31*u+3*t)
                v.append((s*w,h,.376-.979*u-.07*t))
                if row and j:
                    q=len(v)-1
                    ids=[q-24,q-23,q,q-1]
                    face(repousse if row==8 or j in (1,22) else (castle if k=='cavalry' else hide),ids if s<0 else ids[::-1])
    if k=='cavalry':
        orb(brass,0,1.207,1.123,.103,.142,.054)
        orb(team,0,1.211,1.153,.082,.116,.046)
        sweep(steel,[(0,1.709,1.498,.018),(0,1.812,1.43,.059),(0,1.986,1.304,.098),(0,2.051,1.149,.068)])
    # Layer the mane down the crest and vary the length of each lock.
    for j in range(23):
        t=j/22
        for side in [-1,1]:
            sweep(mane,[(side*r,1.517+.59*t-h,.425+.525*t+d,.004+.033*w)
                  for r,h,d,w in [(0,0,0,.7),(.097,.014,-.078,1),(.197,.156,-.047,.86),
                       (.227,.348+.086*sin(j*4),.026,.02)]],6)
    for j in range(13):
        sweep(mane,[(.085*sin(j+2*t),1.41-t,-.851-.31*t-.16*sin(2*t),.044*(1.-t*.8))
               for t in [0,.297,.55,.758,.887+.143*sin(3*j)]],6)
    start=len(v)
    rider_start=len(f)
    person(0,.682,-.06,k)
    joints.update({j:9 for j in range(rider_start,len(f))})
    for j in range(start,len(v)):
        X,Y,Z=v[j]
        if Y<1.45:
            t=min(1.,(1.46-Y)*2.8)
            X+=copysign(.314*t,X)
            Z+=.292*t-.31*max(0.,1.139-Y)
            Y+=.14*t
        v[j]=(round(X,4),Y,round(Z,4))

def wyrm():
    # Local forward +Z. Sweep changing cross sections along spine and limbs.
    from mathutils.bvhtree import BVHTree

    hide='632331'; red='983328'; ridge='321f31'; horn='eed2a2'
    def surface(cut):
        return BVHTree.FromPolygons(v,f[cut:])

    # Conform overlapping rows to the remeshed skin, including the curved throat.
    def plate(tree,c,origin,ray,width,height,rise,slant=0.):
        ray=Vector(ray).normalized()
        lateral=ray.cross(Vector((0,1,0))).normalized()
        up=lateral.cross(ray)
        base=len(v)
        for x,y,h in [(0,-1,.21),(.73,-.63,.15),(1,.07,-.1),(.82,.71,-.13),
                      (0,1,-.08),(-.82,.71,-.13),(-1,.07,-.1),(-.73,-.63,.15),
                      (0,-.4,1),(0,.4,.57)]:
            pt=Vector(origin)+lateral*x*width+up*(height*y+abs(x)*slant)
            hit=tree.ray_cast(pt,ray,3.)[0]
            if hit is None:
                del v[base:]
                return
            v.append(tuple(round(a,4) for a in hit-ray*h*rise))
        # Adjacent rays can hit different limbs. Reject plates spanning
        # the gap from an elbow to the ribs instead of bridging open air.
        depths=[Vector(q).dot(ray) for q in v[base:]]
        if max(depths)-min(depths)>1.88*max(width,height):
            del v[base:]
            return
        for ids in [(0,1,8),(1,2,8),(2,9,8),(2,3,9),(3,4,9),(4,5,9),(5,6,9),(6,8,9),(6,7,8),(7,0,8)]:
            face(c,[base+i for i in ids])

    def sweep(c,points,n=10):
        centers=[Vector(p[:3]) for p in points]
        last=None
        for j,(p,data) in enumerate(zip(centers,points,strict=True)):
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
    # Overlapping keeled scutes. The pointed end tucks under the next plate.
    def scale(c,p,side,up,out):
        base=len(v)
        for x,y,z in [(0,-1,0),(.88,-.33,.32),(1,.62,0),(0,1,.1),(-1,.62,0),(-.88,-.33,.32),(0,.18,1)]:
            q=Vector(p)+Vector(side)*x+Vector(up)*y+Vector(out)*z
            v.append(tuple(round(a,4) for a in q))
        for j in range(6):
            face(c,[base+j,base+(j+1)%6,base+6])
    def barb(c,p,delta,r):
        x,y,z=p
        a,b,d=delta
        sweep(c,[(x,y,z,r),(x+a*.39,y+b*.56,z+d*.26,r*.7),(x+a*.78,y+b*.88,z+d*.64,r*.34),(x+a,y+b,z+d,.006)],9)
    def attach(start,joint):
        for j in range(start,len(f)): joints[j]=joint
    # A low, weight-bearing pelvis and a broad chest taper into an S-shaped neck.
    spine=[(-2.81,.11,-6.64,.037),(-.61,.21,-7.43,.143),(1.34,.31,-6.91,.247),
           (3.06,.495,-6.26,.426),(2.51,.564,-5.33,.559),(.93,.871,-4.23,.668),
           (.16,1.195,-3.334,.739),(0,1.53,-2.17,.93),(0,1.73,-1.16,1.09),(0,1.82,-.14,1.2),
           (0,1.93,.51,1.26),(0,2.45,.82,1.183),(0,3.02,.98,1.154),
           (0,3.57,1.365,1.069),(0,4.02,1.63,.88),(0,4.26,2.08,.636)]
    cut=len(f)
    sweep(hide,spine,24)
    def stance(side,fore):
        return (2.16+side*.074,2.14-.84*side) if fore else (2.77,-2.47-.44*side)
    for s in [-1,1]:
        # Scapula runs from the withers down into a splayed humerus.
        orb(hide,s*.952,2.271,.846,.731,.897,.889,16)
        orb(hide,s*1.01,1.68,-1.74,.836,1.026,1.12,16)
        sweep(hide,[(s*1.09,1.81,.44,.428),(s*.705,2.62,.91,.391),(s*.48,3.53,1.18,.18),(s*.32,4.,1.63,.132)])
        for fore in (False,True):
            x,z=stance(s,fore)
            if fore:
                elbow=(s*2.56,1.95,z-.536)
                sweep(hide,[(s*.79,2.49,.44,.572),(s*1.28,2.388,.98,.621),
                            (s*1.83,2.175,.6+.456*z,.487),(*elbow,.378),
                            (s*2.518,1.458,z-.449,.424),(s*x,.534,z+.011,.287),
                            (s*x,.353,z+.31,.255),(s*x,.204,z+.54,.29)],18)
                sweep(hide,[(*elbow,.197),(s*2.727,1.441,z-.436,.214),(s*(x+.09),.465,z+.129,.088)])
                sweep(hide,[(s*.847,2.59,.03,.29),(s*1.168,2.245,.817,.226),(s*1.64,2.294,.59+.391*z,.276)])
            else:
                # A powerful folded thigh, forward knee and receding ankle.
                sweep(hide,[(s*1.15,1.87,-1.87,.723),(s*2.207,1.414,z+1.497,.534),
                            (s*2.484,1.079,z+1.193,.36),(s*2.761,.559,z-.19,.231),
                            (s*x,.29,z+.137,.199),(s*x,.203,z+.44,.297)],16)
            orb(hide,s*x,.194,z+.446,.516,.221,.492,14)
            for j in [-1,0,1]:
                toe=s*x+j*.392
                length=.985-.143*abs(j)+.047*j*s
                sweep(hide,[(s*x+.276*j,.179,z+.51,.192),(toe,.248,z+.757-.091*abs(j),.195),
                            (toe+.092*j,.143,z+length,.143)],10)
    fuse(0,cut,hide,.052,12100)
    # Narrow the sternum and sculpt the crease where the forearm folds
    # back against the ribcage. Leave feet and shoulder pivots untouched.
    for i,(x,y,z) in enumerate(v):
        u=min(1.,max(0.,(z-.1)*1.3))*max(0.,1.-((y-1.59)/1.22)**2)
        fold=max(0.,1.-((abs(x)-.96+.31*(y-1.8))/.21)**2)
        v[i]=(x*(1.-.09*u),y,z-u*(.172*fold+.145*abs(x)))
    torso=surface(cut)
    for i in range(13):
        y=.865+.245*i
        width=.395+.33*sin(min(pi,i*.285+.17))
        plate(torso,'bd764c',(0,y,3.4),(0,0,-1),width,.191,.044,.084)
        for side in [-1,1]:
            for j in range(2):
                angle=side*(.69+.35*j+.062*(i%2))
                axis=Vector((sin(angle),0,cos(angle)))
                center=Vector((0,y+.072*j,.72+.06*i))
                plate(torso,'77302a' if not j else '572334',center+axis*2.55,-axis,.205,.21,.082,.032)
    for side in [-1,1]:
        # Stagger the shields across the raised shoulder and upper arm.
        for i in range(8):
            for j in range(5):
                depth=.07+j*.263+.105*(i%2)
                plate(torso,'692638',(side*3,1.71+i*.172,depth),(-side,0,0),.215,.204,.074,.055)

        # Scapular armor turns from the side of the throat over the withers.
        for i in range(10):
            for j in range(5):
                angle=.31+.255*j
                axis=Vector((side*cos(angle),sin(angle),.08))
                root=Vector((side*.911,2.186,.38+.21*i+.094*(j%2)))
                plate(torso,'78533a',root+axis*1.74,-axis,.178,.166,.115,.071)
        # Smaller keeled scales fill the cheek-to-neck transition.
        for i in range(9):
            for j in range(6):
                y=2.56+i*.184
                z=.69+.19*j+.068*(i%2)+.37*(y-2.56)
                plate(torso,'584136',(side*2.38,y,z),(-side,0,0),.155,.154,.076,.056)
        # A broken crest of overlapping keratin shields follows the
        # nape. Ray casting keeps the roots inside the fused skin.
        for i in range(12):
            y=2.35+i*.159
            z=.49+.078*i
            root=torso.ray_cast(Vector((side*2.,y,z)),Vector((-side,0,0)))[0]
            if root is None: continue
            out=Vector((side*.186,.057,-.075))
            scale('8d6241',root+out*.21,(side*.112,0,.281),(.038*side,.211,-.109),out)
        # Raised ridges over the phalanges separate the knuckles and claws.
        for fore in (False,True):
            x,z=stance(side,fore)
            for j in (-1,0,1):
                for k in range(4):
                    ray=Vector((.01,-1,-.01))
                    origin=(side*x+j*(.284+k*.051),.89,z+.531+k*.126-.071*abs(j))
                    plate(torso,'784831',origin,ray,.138,.111,.052,.046)
    for i,(x,y,z,r) in enumerate(spine[1:-1]):
        base=y+r*(.91 if i<9 else .56)
        back=z if i<9 else z-r*.72
        barb(ridge,(x,base,back),(0,.093+r*.159,-.344*r-.193),min(.31,r*.42))
    for s in [-1,1]:
        for i in range(4,10,2):
            y=1.46+i*.285
            # The neck quills grow back from the sides of the nape.
            pt=torso.ray_cast(Vector((s*2.,y,.8+.084*(i-4))),Vector((-s,0,0)))[0]
            if pt is not None:
                barb(ridge,(pt.x*.85,y,pt.z),(s*(.19+.052*sin(i)),.138+.098*cos(i),-.388-.113*sin(i*2.)),.143)
        for fore in (False,True):
            x,z=stance(s,fore)
            if fore:
                barb(ridge,(s*2.512,1.946,z-.512),(s*.278,.282,-.437),.132)
                barb(horn,(s*(x-.13),.461,z+.074),(-s*.254,-.28,.251),.101)
                # Wrap three staggered rows around the extensor side.
                for j in range(9):
                    for k in range(3):
                        u=(j+.34*(k%2))/9
                        axis=Vector((s*cos(.72*k),.31*sin(.72*k),.95*sin(.72*k)))
                        wrist=Vector((s*(x+(2.56-x)*u),.492+1.42*u,z+.072-u*.614))
                        plate(torso,'4c2631',wrist+axis*.86,-axis,.137+.061*u,.139,.082,.031)
            for i in range(6):
                h=.234+.098*i
                for j in range(3):
                    angle=.938*(j-1)
                    ray=Vector((sin(angle),.46,cos(angle))).normalized()
                    center=Vector((s*x,h,z+.376-.084*i))
                    plate(torso,'624033',center+ray*.91,-ray,.174,.133,.062,.031)
            for j in [-1,0,1]:
                toe=s*x+j*.483
                end=z+.985-.143*abs(j)+.047*j*s
                sweep(horn,[(toe,.135,end-.12,.127),(toe,.189,end+.023,.117),
                            (toe+.043*j,.145,end+.186,.078),(toe+.129*j,.075,end+.348,.043),
                            (toe+.156*j,.006,end+.413,.005)],9)
            if not fore:
                for i in range(6):
                    for j in range(4):
                        ray=Vector((s*cos(j*.498),.06,sin(j*.498)))
                        knee=Vector((s*(2.43-.066*i),1.05+.126*i,z+1.16))
                        plate(torso,'624033',knee+ray*.89,-ray,.148,.144,.066,.024)
        # Root spines into the shoulder surface so the tips remain free.
        for j in range(6):
            z=.48-.39*j
            hit=torso.ray_cast(Vector((s*.88,4.,z)),Vector((0,-1,0)))[0]
            if hit is None: continue
            barb(ridge,(hit.x,hit.y-.119,z),(s*.36,.32,-.6),.206)

    # The loose skin under the jaw breaks up the transition to the neck.
    for side in [-1,1]:
        for i in range(1,9,2):
            y=2.33+i*.174
            t=i/8
            z=1.24+.49*t*t
            root=torso.ray_cast(Vector((side*2.,y,z)),Vector((-side,0,0)))[0]
            if root is None: continue
            r=.062+.036*sin(t*pi)
            sweep('482731',[(*root,r),(root.x+side*.097,y-.069,z-.069,r*.91),
                             (root.x+side*.22,y-.171,z-.202,r*.473),
                             (root.x+side*.319,y-.21,z-.346,.005)],6)
    # Upper skull and articulated mandible use independent pivots in Godot.
    start=len(f)
    first=len(v)
    cut=len(f)
    sweep(red,[(0,4.31,1.41,.46,.55),(0,4.43,1.92,.86,.81),(0,4.42,2.39,.93,.71),
               (0,4.34,2.81,.764,.52),(0,4.26,3.22,.54,.351),
               (0,4.245,3.62,.588,.323),(0,4.189,3.95,.507,.229),(0,4.13,4.04,.33,.15)],20)
    for s in [-1,1]:
        orb(red,s*.679,4.279,2.37,.329,.347,.53,16)
        sweep(red,[(s*.29,4.41,3.29,.155),(s*.75,4.686,2.76,.203),(s*.81,4.73,2.33,.242),(s*.69,4.69,1.976,.226)])
        orb(red,s*.31,4.376,3.668,.217,.134,.274,16)
        sweep(red,[(s*.65,4.153,2.55,.204),(s*.548,4.137,2.99,.168),
                   (s*.423,4.091,3.538,.147),(s*.352,4.089,3.831,.15),(s*.133,4.091,3.946,.146)])
        # Scalloped upper lip wraps over the teeth, tapering behind the canine.
        sweep(red,[(s*.708,4.061,2.624,.128),(s*.672,4.025,2.878,.122),
                         (s*.592,3.992,3.246,.102),(s*.548,3.979,3.539,.111),
                         (s*.511,3.988,3.746,.106),(s*.394,4.013,3.89,.118),
                         (s*.244,4.012,3.97,.115),(0,4.022,4.001,.117)],10)
    fuse(first,cut,red,.022,6530)
    # Carve oval nares into the continuous nasal bridge. The inner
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
    face_skin=surface(cut)
    for i in range(6):
        for j in range(5):
            x=(j-2)*(.14+.019*i)
            plate(face_skin,'83352a',(x,5.8,3.79-.186*i+.042*(j%2)),(0,-1,-.14),.092+.01*i,.135,.034)
    # The dark palate extends into the throat, behind the hinges.
    sweep('35111b',[(0,3.89,2.08,.51,.43),(0,3.775,2.48,.503,.44),(0,3.78,2.73,.401,.345)],20)
    sweep('35111b',[(0,4.055,2.35,.66,.36),(0,3.993,2.9,.626,.143),(0,3.976,3.51,.535,.088),(0,4.02,3.93,.438,.065)],16)
    # Concave throat behind the bite. The lower rim hides inside the mobile tongue.
    sweep('ff5121',[(0,3.67,2.52,.46,.401),(0,3.626,2.738,.47,.363),
                    (0,3.596,2.811,.429,.316),(0,3.581,2.844,.319,.222)],24)
    sweep('7b3231',[(-.38,4.006,3.821,.065),(-.21,4.011,3.908,.064),(0,4.019,3.934,.065),
                     (.21,4.011,3.908,.064),(.38,4.006,3.821,.065)],12)
    for s in [-1,1]:
        sweep('7b3231',[(s*.104,4.019,3.914,.057),(s*.36,4.017,3.838,.075),
                         (s*.51,4.004,3.44,.081),(s*.621,4.015,2.96,.107),(s*.72,4.099,2.63,.104)],12)
        for i in range(6):
            plate(face_skin,'782625',(s*1.8,4.135+.018*i,3.78-.155*i),(-s,0,0),.096,.109,.049)
    for i in range(5):
        z=2.02+i*.303
        y=[5.09,5.075,4.908,4.713,4.557][i]
        scale('642126',(0,y,z),(.4-i*.042,0,0),(0,.141,-.32),(0,.16,0))
    barb(ridge,(0,5.06,2.09),(0,.369,-.87),.207)
    for s in [-1,1]:
        # Recess the eye behind the cheek bone and a heavy angular brow.
        orb('200f1b',s*.709,4.462,2.827,.211,.112,.18,14)
        # Cornea in an almond socket. Both lids follow the curved globe.
        center=Vector((s*.756,4.458,2.886))
        outward=Vector((s*.68,0,.733))
        tangent=Vector((s*.733,0,-.68))
        orb('ffaf19',*center,.155,.082,.155,18)
        for upper in (-1,1):
            path=[]
            for i in range(13):
                t=i/6-1
                pos=center+tangent*(.154*t)+outward*(.13-.083*t*t)
                pos.y+=upper*(.071 if upper>0 else .067)*(1.-t*t)+.027*t
                path.append((*pos,.039 if upper>0 else .031))
            sweep('572225',path,8)
        for j in range(5):
            plate(face_skin,'682333',(s*1.8,4.406+.073*j,2.69-.137*j),(-s,0,0),.15,.092,.06)
        sweep(ridge,[(s*.304,4.48,3.228,.086),(s*.61,4.553,3.023,.126),
                     (s*.934,4.735,2.742,.16),(s*1.15,4.894,2.32,.084),(s*1.33,5.02,1.94,.01)])
        sweep('ba5e34',[(s*.408,4.592,3.116,.042),(s*.649,4.708,2.943,.08),(s*.89,4.866,2.627,.033)])
        sweep(hide,[(s*.513,4.19,3.253,.086),(s*.757,4.256,2.91,.127),(s*.984,4.31,2.48,.204),(s*1.38,4.523,1.75,.021)])
        # Thick rear edge of the nostril tapers towards the tip.
        sweep('6e3326',[(s*.212,4.416,3.742,.018),(s*.246,4.493,3.633,.034),
                        (s*.358,4.497,3.596,.042),(s*.431,4.441,3.704,.031),
                        (s*.394,4.386,3.867,.006)],8)
        for i in range(8):
            z=3.74-.132*i
            plate(face_skin,'71322a',(s*1.82,4.212+.013*sin(i),z),(-s,0,0),.083,.122,.034,.01)
        barb(ridge,(s*.454,4.41,3.55),(s*.112,.156,-.31),.102)
        for j in range(8):
            x=s*(.402+.036*j+(.114 if j==1 else 0))
            z=3.835-.155*j
            l=[.137,.391,.122,.095,.107,.136,.178,.087][j]
            sweep('f1d5a1',[(x,4.036,z,.068),(x,3.952,z,.056),(x*.986,3.938-l*.42,z-.009,.038),
                             (x*.957,3.931-l*.8,z-.034,.018),(x*.934,3.931-l,z-.066,.002)],8)
        for j in [0,1]:
            x=s*(.088+.173*j)
            sweep('f1d5a1',[(x,4.005,3.911,.066),(x*.966,3.914,3.932,.054),
                             (x*.92,3.842+.012*s,3.914,.03),(x*.89,3.794+.014*j,3.881,.003)],8)
        # A pair of long growth-ringed horns, flanked by shorter backward tines.
        curve=[]
        for i in range(37):
            t=i/36
            radius=.293*(1.-t)**.82*(1.+.043*sin(23*pi*t+.4*s))+.007
            curve.append((s*(.545+.953*t+.213*sin(t*pi)),4.81+.972*t+.191*sin(t*tau)+.074*t*s,
                          2.142-2.35*t,radius))
        sweep('ac7648',curve,14)
        for i in range(4):
            barb(ridge,(s*.697,4.54-i*.193,2.28),(s*[.41,.313,.347,.249][i],.386-.219*i,[-.995,-.754,-.731,-.516][i]),.218-i*.018)
        # A fan of pleated skin attaches the cheek quills to the skull.
        for j in range(4):
            for i in range(8):
                t=i/7
                length=(.88,.686,.671,.471)[j]
                x=.758+.068*sin(t*pi)+(.366-.065*j)*t
                y=4.54-j*.193+(.315-.19*j)*t-.082*sin(t*pi)
                v.append((s*x,y,2.28-length*t))
                if j and i:
                    a=len(v)-1
                    ids=[a-9,a-8,a,a-1]
                    face('592732',ids if s>0 else ids[::-1])
        for i in range(3):
            barb(red,(s*.764,4.421-i*.216,2.478),(s*[.344,.261,.369][i],.208-.186*i,-.99),.176)
    # Broken rows of small spikes behind the orbital ridge.
    for s in (-1,1):
        for i in range(6):
            z=2.71-.168*i
            y=4.83+.107*sin(i*.59)
            hit=face_skin.ray_cast(Vector((s*1.8,y,z)),Vector((-s,0,0)))[0]
            if hit is None: continue
            r=.086+.034*cos(i*1.96)
            barb(ridge,(hit.x-.032*s,y,z),(s*.169,.163+.12*sin(i*3.7),-.461),r)
    # The corners of the mouth stretch with the jaw. Each row carries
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
    jawline=len(v)
    attach(start,8)
    start=len(f)
    sweep(hide,[(0,4.026,2.12,.622,.36),(0,3.848,2.726,.692,.286),
                (0,3.78,3.313,.596,.223),(0,3.745,3.78,.526,.222),(0,3.761,3.969,.36,.169)],16)
    sweep('c43420',[(0,3.901,2.426,.398,.11),(0,3.903,2.813,.431,.136),(0,3.878,3.18,.365,.119),
                     (0,3.849,3.49,.267,.091),(0,3.86,3.691,.19,.081),(0,3.861,3.762,.086,.046)],24)
    for s in [-1,1]:
        sweep('c43420',[(s*.127,3.918,2.636,.203,.134),(s*.13,3.932,2.97,.174,.112),
                         (s*.109,3.904,3.24,.148,.082),(s*.077,3.884,3.593,.103,.071)],12)
    for s in [-1,1]:
        sweep('7b3231',[(s*.148,3.866,3.886,.059),(s*.329,3.851,3.747,.076),
                         (s*.421,3.855,3.21,.092),(s*.511,3.882,2.94,.098),(s*.55,3.966,2.481,.137)],12)
        for j in range(6):
            if j==1: continue  # Clearance for the upper canine.
            z=3.77-.166*j
            x=s*(.347+.036*j)
            barb('f1d5a1',(x,3.858,z),(0,.153+.026*sin(j*4),-.044),.052)
        barb(ridge,(s*.321,3.759,3.58),(s*.189,-.14,-.367),.102)
    barb(ridge,(0,3.74,3.823),(0,-.135,-.293),.166)
    for s in [-1,1]:
        # The keratin cutting edge nests inside the upper lip.
        sweep('542531',[(s*.521,3.894,2.751,.123),(s*.51,3.836,3.021,.104),
                         (s*.423,3.81,3.38,.096),(s*.364,3.804,3.693,.093),
                         (s*.221,3.806,3.911,.084),(0,3.837,3.986,.078)],9)
        for j in range(0,6,2):
            z=2.63+.191*j
            barb(ridge,(s*(.506-.027*j),3.703,z),(s*.063,-.089-.031*cos(j*3.),-.154),.069)
    attach(start,9)
    # An elongated skull, small relative to the shoulders, with a hooked
    # maxilla. Keep the hinge at the same relative depth as the cranium.
    for i in range(first,len(v)):
        x,y,z=v[i]
        t=max(0.,min(1.,(z-2.83)/1.26))
        y-=.138*t*t
        if i>=jawline: y+=.064*t
        v[i]=(.826*x,4.19+.863*(y-4.19),1.89+1.16*(z-1.89))


    # Each membrane and its supporting digits sample the same bowed curves.
    def wing(s,rest):
        start=len(f)
        def sided(p,s=s): return (s*p[0],*p[1:])
        wrist=Vector((3.71,6.27,.12))
        elbow=Vector((2.48,3.38,-1.96))
        # Build the humerus and folded forearm on the very same path
        # as the leading edge. Extra rings preserve the turning elbow.
        arm=[(*wrist,.208),(3.56,5.82,-.43,.194),(3.37,5.24,-1.07,.222),
             (3.08,4.54,-1.63,.293),(2.774,3.99,-1.886,.307),(2.61,3.61,-2.013,.289),
             (*elbow,.312),(2.322,3.249,-1.784,.306),(2.046,3.128,-1.247,.387),
             (1.76,3.,-.681,.475),(1.37,2.686,-.234,.505),(1.,2.48,0,.522),(.63,2.279,.036,.471)]
        # The resting wrist rolls toward the collarbone on the right.
        # On the left the elbow stays high, supporting an arched canopy.
        mantle=rest and s>0
        if rest:
            if mantle:
                bends=[(1.252,3.088,1.09),(1.343,3.063,.822),(1.412,2.98,.554),
                       (1.449,2.831,.271),(1.447,2.754,-.171),(1.451,2.602,-.64),
                       (1.397,2.457,-1.026),(1.327,2.427,-.85),(1.309,2.518,-.697),
                       (1.277,2.566,-.46)]
            else:
                bends=[(2.19,6.41,-.81),(2.51,5.47,-1.97),(2.6,5.07,-2.31),
                       (2.68,4.58,-2.55),(2.65,4.15,-2.61),(2.56,3.81,-2.55),
                       (2.42,3.59,-2.31),(2.25,3.39,-1.99),(2.03,3.19,-1.43),
                       (1.76,3.,-.681)]
            arm=[(*pos,arm[i][3]) for i,pos in enumerate(bends)]+arm[len(bends):]
            wrist=Vector(bends[0])
            elbow=Vector(bends[6])
        sweep(hide,[sided(p) for p in arm],12)
        for i in (2,4,6,8):
            x,y,z,r=arm[i]
            barb(ridge,(s*(x+r*.4),y,z),(s*.282,.37,-.324),r*.42)
        barb(horn,sided(wrist),(s*.113,-.326,.44) if rest else (s*.237,.568,.42),.148)
        barb(ridge,sided(elbow),(s*.263,.627,-.882),.156)
        ends=[(9.17,3.27,-3.72),(7.52,1.91,-4.87),(5.75,1.26,-5.48),
              (3.61,.74,-4.93),(1.08,1.61,-1.999)]
        if mantle:
            ends=[(2.39,1.697,-3.42),(2.422,1.513,-2.846),(2.409,1.429,-2.24),
                  (2.196,1.35,-1.72),(1.12,1.69,-1.52)]
        elif rest:
            ends=[(1.74,1.12,-9.49),(2.1,2.57,-7.38),(2.48,2.685,-5.14),
                  (1.94,1.63,-3.74),(1.08,1.61,-1.999)]
        def digit(j,t):
            q=wrist.lerp(Vector(ends[j]),t)
            if mantle:
                q+=Vector((.66-.061*j,.441-.269*j,-.086))*sin(pi*t)
            elif rest:
                q+=Vector((.53,1.392-.27*j,-.36))*sin(pi*t)
            else:
                q+=Vector((.281,.661 if not j else .354,.246))*sin(pi*t)
            return q
        for j in range(5):
            sweep(ridge,[sided((*digit(j,i/12),(.127 if not j else .081)*(1.-i*.067))) for i in range(13)],7)
            barb(horn,sided(ends[j]),(s*.112,-.26,-.122),.064)
            if not j: continue
            for row in range(13):
                t=row/12
                for i in range(15):
                    u=i/14
                    q=digit(j-1,t).lerp(digit(j,t),u)
                    q.y+=(.13 if mantle else .76-.081*j)*sin(pi*u)*t**4
                    q.y+=t**8*(.061*sin(u*(j+2)*pi)**4+.149*sin(u*(j+1)*pi+s)**14)*sin(pi*u)
                    # Slack falls into pleats between the wing fingers.
                    q.z+=sin(pi*u)*(.46+.064*sin(7*pi*u+t*2.1)+.019*cos(15*pi*u))*sin(t*pi)
                    q.z+=.043*sin(t*15.+u*4.)*sin(pi*u)*t
                    if mantle:
                        q.x-=.089*sin(pi*u)*sin(pi*t)
                        q.y-=.066*sin(pi*u)*t
                    v.append(tuple(round(c,4) for c in sided(q)))
                    if row and i:
                        a=len(v)-1
                        ids=[a-16,a-15,a,a-1]
                        face('572036' if row==12 else ('802237' if i in (1,14) else 'bd3930'),ids if s==1 else ids[::-1])
        # The inner sail folds back into the armpit behind the humerus.
        for row,point in enumerate(arm):
            t=row/(len(arm)-1)
            front=Vector(point[:3])
            for i in range(7):
                u=i/6
                q=front.lerp(digit(4,t),u)
                q.z-=.185*sin(pi*u)*t
                v.append(tuple(round(c,4) for c in sided(q)))
                if row and i:
                    a=len(v)-1
                    ids=[a-8,a-7,a,a-1]
                    face('802237',ids if s==1 else ids[::-1])
        attach(start,s*7)

    # Generate both poses with identical topology. Only the wing suffix
    # needs to travel with the exported kit.
    base=len(v)
    cut=len(f)
    for side in (-1,1): wing(side,True)
    folded=v[base:]
    del v[base:],f[cut:],cols[cut:]
    for side in (-1,1): wing(side,False)
    assert len(folded)==len(v)-base
    return base,folded

def farm():
    rng=random.Random(814)
    # Irregular ridges and shallow irrigation channels.
    for i in range(7):
        x=(i-3)*.6
        for j in range(17):
            z=-2.08+.26*j
            for dx,y in [(-.31,-.035),(-.21,.147),(0,.212),(.21,.147),(.31,-.035)]:
                v.append((x+dx+rng.uniform(-.025,.025),y+rng.uniform(-.034,.034),z+rng.uniform(-.049,.049)))
            if j:
                for a in range(len(v)-5,len(v)-1): face('79462a',[a-5,a,a+1,a-4])
        if i<6: box('326c74',x+.3,.078,0,.17,.01,4.)
    for s in [-1,1]:
        for i in [-2,0,2]:
            part(oak_beam,2.1*s,0,i,.087,rng.uniform(.85,1.04),.067,7)
        for y in [.31,.65]:
            for i in [-2,0]:
                beam(wood,(2.1*s,y,i),(2.1*s,y+rng.uniform(-.055,.055),i+2),.096,.067)
            beam(wood,(2.13*s,y,2.),(.93*s,y+.045,2.),.083,.068)
        part(oak_beam,.96*s,0,2.,.072,.85,.06,7)
    box(oak_beam,0,.09,-1.55,4.1,1.34,1.02)
    for i in range(17):
        box(wood if i%3 else '623a31',(i-8)*.24,.13,-1.,.228,1.27,.073)
    for x in [-1.97,-.42,.42,1.97]:
        dressed(oak_beam,x,.04,-.95,.13,1.42,.13,.014)
    box('422928',0,.09,-.95,.78,1.29,.12)
    pennant(0,1.34,-.831,0,.47,.245)
    gable(0,1.43,-1.55,4.15,.98,1.39,'bd6134')
    for s in [-1,1]:
        beam(oak_beam,(s*.49,.26,-.91),(s*1.91,1.29,-.91),.082)
        for y in [.32,1.31]: box(oak_beam,s*1.26,y,-.93,1.49,.083,.07)
        for i in range(9):
            box(wood,s*2.055,.11,-2.+i*.113,.051,1.32,.103)
        beam(oak_beam,(s*2.09,.15,-2.),(s*2.09,1.35,-1.),.069)
    for x,z in [(-1.62,-.56),(-1.08,-.62)]:
        loft('623a31',[(x,y,z,r,r) for y,r in [(.16,.204),(.41,.253),(.75,.208)]],14)
        for y,r in [(.21,.229),(.59,.243),(.71,.224)]: part(iron,x,y,z,r,.036,n=14)

def wheat():
    # Thin ribbon leaves with bent ears. The entire crop stays one surface.
    rng=random.Random(45)
    for i in range(7):
        for _j in range(31):
            x=(i-3)*.60+rng.uniform(-.195,.195)
            z=rng.uniform(-.67,1.95)
            if z<-.19 and x<-.8: continue
            h=rng.uniform(.49,.94)
            lean=rng.uniform(-.17,.17)
            a=rng.random()*tau
            for side in [-1,1]:
                dx,dz=side*cos(a),side*sin(a)
                start=len(v)
                for t,reach,width in [(0,0,.012),(.52,.025,.026),(.72,.14,.019),(.67,.245,.002)]:
                    for sign in [-1,1]:
                        v.append((x+lean*t+reach*dx-width*dz*sign,h*t,z+reach*dz+width*dx*sign))
                for k in [start,start+2,start+4]: face(rng.choice(['92923c','bba745','8a8436']),[k,k+1,k+3,k+2])
            beam('bba745',(x,.03,z),(x+lean,h,z),.012)
            head=rng.choice(['f8c45b','ffc340','e79824','d7ae54'])
            loft(head,[(x+lean*(1+t*1.8),h+t,z,r,r) for t,r in [(0,.013),(.057,.034),(.162,.025),(.238,.002)]],4)

def grain():
    orb('b88043',0,.04,0,.32,.38,.24)
    part('dba961',0,.31,0,.15,.19,.23,8)
    part(wood,0,.34,0,.172,.045)
    orb('ffcb4d',0,.48,0,.2,.067)

def hoard():
    rng=random.Random(24)
    for side in (-1,1):
        x,z=side*4.5,-2.2
        for dx,dz,size in [(0,0,1.6),(1.35,.27,.98),(-1.4,.55,.8)]:
            part('be691b',x+dx,-.06,z+dz,size,size*.59,.09,13)
            for _ in range(66):
                a=rng.random()*tau
                r=rng.random()*size*1.23
                y=max(.01,(size-r)*.56)
                part(rng.choice(['ffb733','ffdd67','de8c1c']),x+dx+r*cos(a),y,z+dz+r*sin(a),.14,.065,n=7,rot=(.44*sin(a),0,-.44*cos(a)))
        # Spilled stacks and a coopered, iron-bound travelling coffer.
        for j in range(3):
            for i in range(4-j):
                dressed('ffbc38',x+.33*(i+j*.5),.02+j*.143,z+1.46+rng.uniform(-.055,.055),
                        .316,.141,.547,.025,.028,rng.uniform(-.16,.16))
        x-=1.14
        z+=1.42
        dressed(oak_beam,x,.03,z,1.23,.57,.74)
        for j in range(4):
            box(wood if j%2 else '623a31',x,.064+j*.13,z+.365,1.205,.122,.065)
        for y in [.045,.531]: dressed(iron,x,y,z,1.27,.064,.836,.014)
        for j in range(13):
            a=(j+.5)*pi/13
            for dx,width,r,c in [(0,1.23,.357,wood),(-.463,.092,.386,iron),(.463,.092,.386,iron),(0,.067,.384,brass)]:
                box(c,x+dx,.573+r*sin(a),z+r*cos(a),width,.061,.095,(a-pi/2,0,0))
        for side in [-1,1]:
            part(oak_beam,x+side*.56,.586,z,.359,.049,n=24,rot=(0,0,-side*pi/2))
        for dx in (-.463,.463,0):
            box(iron,x+dx,.042,z+.405,.094,.546,.036)
            for y in [.096,.49]: orb(brass,x+dx,y,z+.433,.027,.027)
        dressed(brass,x,.342,z+.446,.188,.226,.043,.009)
        orb(iron,x,.436,z+.473,.024,.039)

def stone_wall():
    rng=random.Random(199)
    for i in range(9):
        # Preserve the old dimensions and global random sequence.
        a=i*2.4
        height=random.uniform(.9,2.55)*1.6
        random.randrange(3)
        x,z=sin(a)*i*.17,cos(a)*i*.17
        rock(rng,x,z,.67,height,rng.choice(['4d504d','656962','525961','766960']))
        for j in range(3):
            rock(rng,x+.58*sin(a+j),z+.58*cos(a+j),rng.uniform(.19,.41),rng.uniform(.28,1.21),'696865')

def shelter(character=False):
    """Bake local occlusion in the rest pose, with shorter rays for cloth and armor."""
    from mathutils.bvhtree import BVHTree
    tree=BVHTree.FromPolygons(v,f)
    radius=.142 if character else .68
    normals=[Vector() for _ in v]
    for poly in f:
        a,b,c=(Vector(v[i]) for i in poly[:3])
        normal=(b-a).cross(c-a).normalized()
        for i in poly: normals[i]+=normal
    rays=[]
    for i in range(28):
        y=1.-(i+.5)/14
        r=sqrt(1-y*y)
        rays.append(Vector((r*cos(i*2.4),y,r*sin(i*2.4))))
    result=[]
    for point,n in zip(v,normals,strict=True):
        n.normalize()
        origin=Vector(point)+n*(.004 if character else .014)
        shade=0.
        for ray in rays:
            cosine=n.dot(ray)
            if cosine<.035: continue
            distance=tree.ray_cast(origin,ray,radius)[3]
            if distance is not None: shade+=cosine*(1.-distance/radius)
        result.append(min(255,round(shade*255/7)))
    return result

def crags():
    rng=random.Random(808)
    for j in range(17):
        x=(j-8)*2.32
        rock(rng,x,0.,rng.uniform(3.,5.4),rng.uniform(8.,19.),rng.choice(['534f50','504544','655c53','423f40']))
        rock(rng,x,3.3,rng.uniform(2.,3.),rng.uniform(3.,9.),'686059')
        for _i in range(4):
            rock(rng,x+rng.uniform(-1,1),5.4,rng.uniform(.15,.51),rng.uniform(.32,1.64),'ed9429')
    for s in [-1,1]:
        for j in range(7):
            rock(rng,s*(12.8+j*.43),5.3+j*1.05,2.72,8.9-j*.96,'665853')

for k in 'palace stable academy armory tower tree gold water mountain wall warrior shooter wizard king soldier guard villager archer cavalry scout siege treant maple peak sun_knight stonewarden reaver archon geomancer stormbinder golem bridge grove autumn cottage guildhall curtain belfry coppice copper dragon crags hoard farm wheat grain king_elf king_dwarf shooter_elf shooter_dwarf warden tidecaller'.split():
    current=k
    v=[];f=[];cols=[];joints={}
    if k=='dragon': wing_start,roost=wyrm()
    elif k=='warden': person(0,0,0,'guard')
    elif k=='tidecaller': person(0,0,0,'wizard',1)
    elif k=='crags': crags()
    elif k=='hoard': hoard()
    elif k=='farm': farm()
    elif k=='wheat': wheat()
    elif k=='grain': grain()
    elif k=='palace': keep()
    elif k in ('cottage','guildhall'): house(k=='guildhall')
    elif k=='curtain': curtain()
    elif k=='belfry': belfry()
    elif k=='tower': tower(0,0,1,3.3)
    elif k in ['stable','academy','armory']:
        box(stone,0,0,0,3.8,2.35,3)
        box(wood,0,0,1.51,1.52,1.9,.1)
        gable(0,2.32,0,3.82,1.87,3.04,'304654')
        for side in [-1,1]:
            for i in range(5):
                box(wood,1.905*side,0,(i-2)*.69,.103,2.358,.116)
            for y in (.23,1.01,2.21): box(wood,1.92*side,y,0,.112,.116,3.)
            pennant(1.995*side,2.24,0,side*pi/2,1.33,.36)
            box(wood,1.18*side,0,1.52,.16,2.32,.146)
            box(navy,1.52*side,1.02,1.505,.395,.89,.054)
            box('ffbb56',1.52*side,1.06,1.548,.29,.765,.041)
            box(wood,1.52*side,1.04,1.59,.036,.81,.04)
        flag(0,4.23,0)
        if k=='academy': tower(1.5,0,.83,3.9)
        if k=='armory': box(dark,-1,2,0,.64,2.33,.64)
        if k=='stable': box(wood,0,1.89,1.74,3,.22,1)
    elif k in ['tree','maple']: oak(k=='maple')
    elif k in ('coppice','copper'): oak(k=='copper',old=True)
    elif k=='peak':
        for _j in range(11):
            x,z=random.uniform(-.64,.64),random.uniform(-.64,.64)
            h=2.7-1.7*hypot(x,z)
            part(random.choice(['525673','505e71','70768a']),x,0,z,.65,h*.8,.19,6)
            part('d5dcdf',x,h*.8,z,.204,h*.27,.045,6)
    elif k=='treant': elder()
    elif k=='water':
        part('39d5de',0,-.018,0,1.87,.058,n=32)
        rng=random.Random(74)
        for i in range(28):
            a=i*tau/28
            rock(rng,1.82*sin(a),1.82*cos(a),rng.uniform(.28,.57),rng.uniform(.22,.64),rng.choice(['746d61','67665a','576152']))
            if i%4==0:
                for _j in range(12):
                    d=a+rng.uniform(-.15,.15)
                    part('68703d',1.73*sin(d),.02,1.73*cos(d),.039,rng.uniform(.21,.69),.003,4,rot=(rng.uniform(-.55,.55),0,rng.uniform(-.57,.57)))
    elif k=='bridge': river_bridge()
    elif k in ('grove','autumn'): oak(k=='autumn',True)
    elif k in ['gold','mountain']:
        outcrop(k=='gold')
        # Keep the same seeded layout for all downstream models.
        for _i in range(9):
            random.uniform(.9,2.55)
            random.randrange(3)
    elif k=='wall': stone_wall()
    elif k=='siege': royal_cart()
    elif k in ['cavalry','scout']: mount(k)
    elif k in ['archon','geomancer','stormbinder']:
        person(0,0,0,'wizard',['wizard','archon','geomancer','stormbinder'].index(k))
    elif k=='golem': titan()
    elif k in ['sun_knight','stonewarden','reaver']:
        person(0,0,0,'warrior',['warrior','sun_knight','stonewarden','reaver'].index(k))
    elif k.endswith(('_elf','_dwarf')):
        role,race=k.split('_')
        person(0,0,0,role,1 if race=='elf' else 2)
    else: person(0,0,0,k)
    mesh=bpy.data.meshes.new(k)
    mesh.from_pydata([(x,-z,y) for x,y,z in v],[],f)
    obj=bpy.data.objects.new(k,mesh); bpy.context.collection.objects.link(obj)
    obj.location=(len(kit)%5*10,len(kit)//5*10,0)
    pal=list(dict.fromkeys(cols))
    for c in pal:
        m=bpy.data.materials.get(c) or bpy.data.materials.new(c)
        m.diffuse_color=tuple((q/255)**2.2 for q in bytes.fromhex('138fa8' if c=='team' else c))+(1,)
        mesh.materials.append(m)
    for p,c in zip(mesh.polygons,cols,strict=True): p.material_index=pal.index(c)
    mesh.calc_loop_triangles()
    triangles=[]
    for t in mesh.loop_triangles:
        if t.area<=0: continue
        idx=t.polygon_index
        joint=joints.get(idx,0)
        tri=[cols[idx],*t.vertices,joint]
        if joint==4: tri.extend(f[idx].index(i) for i in t.vertices)
        triangles.append(tri)
    kit[k]=[v,triangles]
    if k in ('palace','tower','curtain','stable','academy','armory','farm','hoard','bridge','wall',
             'mountain','gold','water','cottage','guildhall','belfry'):
        kit[k].append(shelter())
    elif k=='dragon':
        kit[k].extend([shelter(),wing_start,roost])
        obj.shape_key_add(name='Flight')
        rest=obj.shape_key_add(name='Roost')
        for index,(x,y,z) in enumerate(roost,wing_start):
            rest.data[index].co=(x,-z,y)
    elif -1 in joints.values():
        kit[k].append(shelter(True))
bpy.ops.wm.save_as_mainfile(filepath=root+'/Crownfall.blend',compress=True)
with open(root+'/../kit.json', 'w') as output:
    json.dump(kit, output, separators=(',', ':'))
