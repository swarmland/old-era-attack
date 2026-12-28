import bpy, random, json, os
from math import *
from mathutils import Vector, Euler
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
    for a,b in [(-1,-.55),(-.55,0),(0,.62),(.62,1)]:
        w=max(.04,sqrt(1-a*a))*r
        part(c,x,y+h*a,z,w,(b-a)*h,max(.04,sqrt(1-b*b))*r,n,d*w/r)
def flag(x,y,z):
    part(brass,x,y,z,.055,1.93)
    part(gold,x,y+1.88,z,.14,.42,.016)
    for i in range(12):
        a=i/12
        for c,b,h in [(team,0,.87),(gold,0,.055),(gold,.87,.055)]:
            box(c,x+.08+i*.15,y+.83+b-.15*sin(a*5)-.24*a,.15*sin(a*6)+z,.16,h,.048)
    box(gold,x+.65,y+.9,z+.20,.36,.36,.065,(0,0,.785))
def tower(x,z,r,h):
    part('a99385',x,0,z,r*1.13,h,r,12)
    for j in range(8):
        part(random.choice(['c3afa0','d2c2ac','dfcbb2']),x,h*j/8+.018,z,r*1.02,h/8-.025,n=12)
    for y,s,a,c in [(0,1.25,.34,slate),(.34,1.19,.17,stone),(.55,1.11,.1,brass),(h*.47,1.08,.13,trim),(h-.65,1.1,.16,steel),(h-.26,1.22,.25,stone),(h,1.26,.1,brass)]:
        part(c,x,y,z,r*s,a,n=12)
    for i in range(12):
        b=i*pi/6
        def trim_at(c,y,dist,w,l,d):
            box(c,x+dist*r*sin(b),y,z+dist*r*cos(b),w,l,d,(0,b,0))
        trim_at('ab9689',h-.58,1.04,.21,.35,.18)
        if i%2: continue
        for y,l in [(h*.23,h*.18),(h*.57,h*.23)]:
            trim_at(trim,y-.06,.993,.32*r,l+.15,.075)
            trim_at(navy,y,1.018,.245*r,l,.09)
            trim_at('ffbb56',y+.07,1.05,.11*r,l-.14,.043)
            trim_at(slate,y-.04,1.037,.39*r,.1,.13)
    part(navy,x,h+.1,z,r*1.45,.15,r*1.4,12)
    for j in range(6):
        w=r*(1.39-j*.214)
        y=h+.25+r*j*.32
        part(team,x,y,z,w,r*.34,w-r*.27,12)
        part(gold if j in [0,5] else '214052',x,y,z,w+.025,.066,w-.036,12)
    part(brass,x,h+r*1.92+.2,z,.18,.64,.018)
    orb(gold,x,h+r*1.92+.34,z,.13,.13)
def person(x,y,z,k,lineage=0):
    mage=k=='wizard'
    royal=k in ['king','warrior','wizard']
    plate=gold if royal else steel
    for i in [-1,1]:
        X=i*.165+x
        start=len(f)
        part(navy,X,y+.15,z,.128,.51,.15)
        part(leather,X,y+.055,z,.145,.29,.13)
        part(brass,X,y+.31,z,.143,.062)
        orb(slate,X,y+.106,z+.065,.15,.105,.215)
        part(plate,X,y+.355,z,.12,.079)
        if k not in ['cavalry','scout']:
            legs.update({j:i for j in range(start,len(f))})
        X=x+.395*i
        part(leather,X,y+.76,z+.036,.112,.38,.129)
        orb(plate,X,y+1.106,z,.208,.175,.242)
        part(navy,X,y+1.02,z,.224,.067,.213)
        part(brass,X,y+.83,z+.035,.14,.074)
        orb(leather,X,y+.8,z+.155,.117,.138)
    part(team,x,y+(.09 if mage else .48),z,.43,.68 if mage else .3,.31,10,.35)
    part(brass,x,y+(.105 if mage else .48),z,.435,.045,.426,10,.353)
    part(slate,x,y+.71,z,.295,.48,.408,10,.224)
    part(leather,x,y+.69,z,.35,.135,.35,10,.29)
    box(gold,x,y+.698,z+.29,.167,.119,.035)
    for i in range(3):
        part(steel if not mage else team,x,y+.85+i*.087,z,.362+i*.018,.068,.34+i*.018,8,.286)
    # Cloak with gilded binding and an embroidered diamond.
    for j in range(9):
        a=(j-4)*.105
        l=1.03-.23*abs(a)
        Z=z-.415+.36*a*a+.026*cos(34*a)
        box(gold if j in [0,8] else team,x+a,y+1.22-l,Z,.11,l,.069,(.14,0,0))
        box(brass,x+a,y+1.22-l,Z,.11,.052,.08)
    for size,c,dz in [(.35,gold,-.4),(.254,navy,-.42),(.133,ivory,-.44)]:
        box(c,x,y+.81-size*.706,z+dz,size,size,.046,(.14,0,.785))
    part(team,x,y+1.14,z,.43,.131,.32,10,.39)
    part(gold,x,y+1.23,z,.371,.042,.36,10,.327)
    orb(navy,x,y+1.47,z,.263,.278,.26,10)
    part(plate,x,y+1.52,z,.3,.139,.252,10)
    orb(slate,x,y+1.65,z,.256,.126)
    for i in [-1,1]:
        box('93fff6',x+i*.093,y+1.44,z+.245,.112,.04,.043,(0,0,.13*i))
        part(plate,x+i*.218,y+1.29,z+.115,.086,.244,.1)
    if k=='king':
        part(gold,x,y+1.57,z,.33,.19,.363)
        for i in range(8): part(gold,x+.31*cos(i*tau/8),y+1.74,z+.31*sin(i*tau/8),.109,.268,.01)
    if mage:
        if lineage==1:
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
            part(navy,x,y+1.565,z,.562,.071,.58,12)
            part(gold,x,y+1.621,z,.589,.036,.572,12)
            part(team,x,y+1.65,z,.405,.42,.2,12)
            part(leather,x,y+1.67,z,.398,.127,.339,12)
            part(gold,x,y+1.78,z,.351,.038,.335,12)
            part(team,x,y+2.04,z,.212,.38,.012,10,rot=(-.49,0,0))
        X=x+.519
        part(wood,X,y,z+.23,.049,1.95)
        for h in [.13,.78,1.63,1.83]: part(gold,X,y+h,z+.23,.077,.082)
        for i in [-1,1]:
            part(brass,X,y+1.85,z+.23,.067,.44,.02,6,rot=(0,0,.55*i))
        part(['36c5cc','53b56d','e87126','ab36ed'][lineage],X,y+1.93,z+.23,.015,.215,.143,5)
        part(['a8fff5','ceff8b','ffd77e','f4aaff'][lineage],X,y+2.145,z+.23,.143,.279,.005,5)
    elif k in ['archer','shooter']:
        for c,w,l,h in [(navy,.164,1.24,.93),(brass,.169,.5,.97),('77ffdf',.077,1.06,1.084)]:
            box(c,x+.33,y+h,z+.56,w,.126,l)
    elif k!='villager':
        if lineage==1:
            # Paired leaf fans, with a sunstone over the brow.
            for side in (-1,1):
                for j in range(3):
                    part(['418960','94f4ac','daffd3'][j],side*.19,1.56,-.09*j,.101,.65-j*.075,.004,5,rot=(-.35,0,-side*(.45+j*.28)))
            orb('adff96',0,1.64,.264,.098,.16,.06)
        elif lineage==2:
            for side in (-1,1):
                part('b6542c',side*.42,1.04,0,.285,.27,.253,6)
                part('ff9534',side*.42,1.29,0,.26,.08,.22,6)
            for j in range(-2,3):
                part('b9592a' if j%2 else 'fc963d',j*.087,.73+abs(j)*.09,.31,.022,.64-abs(j)*.09,.1,6)
            part('533d4b',0,1.62,0,.34,.21,.22,8)
            part('ff9534',0,1.8,0,.26,.09,.17,8)
        elif lineage==3:
            for side in (-1,1):
                part(ivory,side*.215,1.58,0,.14,.38,.092,7,rot=(0,0,-side*1.12))
                part(trim,side*.55,1.745,0,.096,.44,.006,7,rot=(-.21,0,-side*.23))
                for j in range(3):
                    part('ba74f1',side*.49,1.12,.18*j-.18,.116,.42,.006,5,rot=(0,0,-side*.71))
        elif k=='warrior':
            for j in range(8):
                orb(team,x,y+1.78+.2*sin(j*.51),z+.13-j*.09,.073,.155-j*.008,.105)
        part(steel,x+.5,y+.86,z+.254,.114,.84,.088,4)
        part(trim,x+.5,y+1.7,z+.254,.088,.24,.005,4)
        box(gold,x+.5,y+.85,z+.25,.47,.082,.14)
        for c,w,Z in [(brass,.43,.35),(team,.364,.392),(gold,.19,.424),(navy,.125,.451)]:
            part(c,x-.44,y+.87,z+Z,w,.08,n=8,rot=(pi/2,0,0))
def oak(autumn):
    part('573832',0,0,0,.444,2.94,.21,9)
    palette=['9c3d2e','ca5225','e67e2d','ffaf38','ffd16b'] if autumn else ['174c48','246552','46854e','82aa42','c0cd51']
    for j in range(8):
        a=j*tau/8
        part('674031',.19*cos(a),1.52,.19*sin(a),.184,1.61,.063,6,rot=(.64*sin(a),0,-.64*cos(a)))
        part('634132',.23*cos(a),.01,.23*sin(a),.24,.69,.04,6,rot=(1.42*sin(a),0,-1.42*cos(a)))
    for j in range(19):
        a=j*2.4
        d=1.17*(1-j/23)
        x,z=d*cos(a),d*sin(a)
        h=2.7+j*.137+random.uniform(-.32,.32)
        r=random.uniform(.78,1.18)
        orb(palette[min(4,int(j/5))],x,h,z,r,r*.87,r*.95,7)
        for i in range(3):
            b=a+i*2
            orb(random.choice(palette[min(3,1+j//6):]),x+.65*cos(b),h+.45,z+.65*sin(b),.39,.34,.375,5)
for k in 'palace stable academy armory tower tree gold water mountain wall warrior shooter wizard king soldier guard villager archer cavalry scout siege treant maple peak sun_knight stonewarden reaver archon geomancer stormbinder golem'.split():
    v=[];f=[];cols=[];legs={}
    if k=='palace':
        box(stone,0,0,0,5,3.8,4.6)
        box(trim,0,3.6,0,5.4,.45,5)
        tower(0,0,1.88,5.5)
        flag(0,9.5,0)
        part(slate,0,0,0,4.03,.21,n=12)
        for j in range(11):
            box(trim if j%2 else stone,(j-5)*.44,3.96,2.34,.27,.44,.34)
        for j in range(13):
            a=(j-6)*pi/13
            box(trim if j!=6 else gold,1.012*sin(a),1.74+1.012*cos(a),2.53,.232,.308,.345,(0,0,-a))
        for j in [-1,1]:
            box(stone,j*1.04,0,2.53,.29,1.89,.35)
            for i in range(4):
                box(trim,j*1.04,.44*i,2.53,.34,.093,.4)
            for h in [.47,1.45]:
                box(brass,j*.44,h,2.51,.77,.106,.122)
            orb(gold,j*.189,.93,2.56,.098,.098)
        for j in range(9):
            box(wood,(j-4)*.19,0,2.41,.17,1.78+sqrt(.75-(j-4)**2*.035),.135)
        for i in [-1,1]:
            for j in [-1,1]: tower(i*2.15,j*2,1,4.15)
            box(team,i*1.25,1.55,2.35,.56,2.1,.12)
            box(gold,i*1.25,1.68,2.43,.56,.19,.1)
        box(navy,0,0,2.34,1.7,2.31,.2)
        for i in range(7): box(dark,(i-3)*.23,0,2.48,.046,2.18,.06)
        box(gold,0,2.72,2.42,.64,.64,.15,(0,0,.785))
    elif k=='tower': tower(0,0,1,3.3)
    elif k in ['stable','academy','armory']:
        box(stone,0,0,0,3.8,2.35,3)
        box(wood,0,0,1.51,1.52,1.9,.1)
        part(team,0,2.32,0,3.13,1.55,.38,4,d=2.6)
        flag(0,3.8,0)
        if k=='academy': tower(1.5,0,.83,3.9)
        if k=='armory': box(dark,-1,2,0,.64,2.33,.64)
        if k=='stable': box(wood,0,1.89,1.74,3,.22,1)
    elif k in ['tree','maple']: oak(k=='maple')
    elif k=='peak':
        for j in range(11):
            x,z=random.uniform(-.64,.64),random.uniform(-.64,.64)
            h=2.7-1.7*hypot(x,z)
            part(random.choice(['525673','505e71','70768a']),x,0,z,.65,h*.8,.19,6)
            part('d5dcdf',x,h*.8,z,.204,h*.27,.045,6)
    elif k=='treant':
        part(wood,0,0,0,.43,2,.29,6)
        for j,c in enumerate(['155049','20735a','479452','91b943']):
            part(c,0,1.22+j*.87,0,1.65-j*.28,2.32,.05,7)
        if k=='treant':
            box(wood,0,1,0,3,.33,.37)
            box(gold,0,1.54,1.43,.68,.19,.14)
    elif k=='water':
        part('39d5de',0,.04,0,2,.13,n=12)
        for i in range(10): part(steel,1.85*sin(i*.63),0,1.85*cos(i*.63),.49,.43,.28,6)
    elif k in ['gold','mountain','wall']:
        for i in range(9):
            a=i*2.4; h=random.uniform(.9,2.55)*(1.6 if k!='gold' else 1)
            part(random.choice([gold,'ffe374','ed8b27'] if k=='gold' else [dark,steel,'606682']),sin(a)*i*.17,0,cos(a)*i*.17,.76,h,.17,5,rot=(.12,0,.12))
    elif k=='siege':
        box(wood,0,.34,0,1.35,.72,2.5)
        box(dark,0,.91,1,.55,.54,2)
        for i in [-1,1]:
            for j in [-1,1]: part(dark,i*.88,.5,j*.78,.5,.24,n=10,rot=(0,0,1.57))
    elif k in ['cavalry','scout']:
        box(wood,0,.66,0,.78,.69,1.95)
        box(wood,0,1.15,.9,.48,.84,.57)
        for i in [-1,1]:
            for j in [-1,1]: box(dark,i*.26,0,j*.64,.21,.82,.23)
        person(0,.86,0,k)
    elif k in ['archon','geomancer','stormbinder']:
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
    elif k in ['sun_knight','stonewarden','reaver']:
        person(0,0,0,'warrior',['warrior','sun_knight','stonewarden','reaver'].index(k))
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
    for p,c in zip(mesh.polygons,cols): p.material_index=pal.index(c)
    mesh.calc_loop_triangles()
    kit[k]=[v,[[cols[t.polygon_index],*t.vertices,legs.get(t.polygon_index,0)] for t in mesh.loop_triangles if t.area>0]]
bpy.ops.wm.save_as_mainfile(filepath=root+'/Crownfall.blend',compress=True)
json.dump(kit,open(root+'/../kit.json','w'),separators=(',',':'))
