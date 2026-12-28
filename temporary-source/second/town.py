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
        for s in [-1,1]:
            beam(iron,(x,y+h+.06,Z+.16*side),(x+s*(w/2+.23),y-h*.46/w,Z+.16*side),.16,.23)
    for s in [-1,1]:
        length=hypot(h,w/2)
        count=ceil(length/.39)
        for i in range(count):
            t=i/count
            a=atan2(h,w/2)
            box(c if i%3 else '484545',x+s*(t*w/2+.12),y+(1-t)*h-.10,z,length/count+.46/count,.12,d+.36,(0,0,-s*a))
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
        box(stone,x,4.26,.61,.75,.8,.78)
        box('ab9689',x,5.06,.61,.85,.12,.92)
        box(stone,x,3.15,.86,.33,.66,.46)
    for x in [-2.,2.]:
        box('a99385',x,0,1.,.74,3.41,.78)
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
    for j in range(15):
        a=(j-7)*pi/15
        box(trim if j==7 else stone,1.063*sin(a),2.19+1.063*cos(a),2.68,.207,.39,.51,(0,0,-a))
    for j in range(-2,3):
        box(stone,j*.58,5.81,2.52,.38,.56,.42)
        box('ab9689',j*.58,5.16,2.64,.23,.42,.29)
    for i in [-1,0,1]: lancet(i*.52,3.67,2.58,.32,1.29,i==0)
    for i in range(3): box('ab9689',0,.082*i,3.07-i*.135,2.49,.084,1.05-.23*i)
    flag(0,11.71,-.58)
