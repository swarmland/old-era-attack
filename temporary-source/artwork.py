def river_bridge():
    # Raised edges frame a low, open deck so spell circles stay above it.
    timber=['945138','aa6341','b57950','93573b','c08051']
    for i in range(-10,11):
        x=i*.43
        box(timber[(i*7)%5],x,-.1,0,.418,.16,5.56)
        for side in (-1,1):
            z=side*2.38
            part(slate,x,.06,z,.051,.012,n=6)
            for j in range(2):
                box('79472f',x+.097*(j*2-1),.061,side*(.35+sin(i*7+j)*.64),.012,.003,.42+.35*cos(i+j))
    for side in (-1,1):
        z=side*2.67
        box('483238',0,.025,z,9.18,.18,.23)
        box(brass,0,.205,z,9.18,.036,.17)
        for i in range(-2,3):
            x=i*2.17
            end=abs(i)==2
            h=1.15 if end else .79
            part(slate,x,0,z,.37,.23,.32,8)
            part(leather,x,.21,z,.24,h-.21,.21,8)
            for y in (.27,h-.22,h-.15):
                part(brass if y!=h-.15 else gold,x,y,z,.257,.058,n=8)
            part(navy,x,h-.07,z,.29,.13,.24,8)
            if end:
                part('ffea85',x,h,z,.195,.48,.235,6)
                for j in range(6):
                    a=tau*j/6+pi/6
                    part(navy,x+.202*cos(a),h,z+.202*sin(a),.021,.49,n=5)
                part(brass,x,h+.47,z,.338,.055,.34,6)
                part('255368',x,h+.52,z,.36,.23,.09,6)
                part(gold,x,h+.74,z,.09,.21,.009,6)
            else:
                part('286176',x,h+.05,z,.236,.21,.033,8)
                orb(gold,x,h+.25,z,.071,.072)
            if i==2: continue
            for j in range(10):
                def height(t): return .68-.275*sin(t*pi)+(.24*(1-t) if i==-2 else .24*t if i==1 else 0)
                a,b=height(j/10),height((j+1)/10)
                part('ce9460',x+j*.217,a,z,.037,hypot(.217,b-a)+.014,n=5,rot=(0,0,-atan2(.217,b-a)))
            # Small woven pennants under the ropes.
            for j in (2,5,8):
                X=x+j*.217
                y=height(j/10)
                for c,w,H,offset in [(gold,.139,.276,0),('236173',.114,.232,.009)]:
                    part(c,X,y,z+side*offset,w,H,.006,4,d=.02,rot=(0,0,pi))

def outcrop(ore):
    # Separate random stream keeps other kit assets deterministic.
    rng=random.Random(853 if ore else 172)
    for j in range(13):
        a=j*2.4
        x,z=cos(a)*j*.112,sin(a)*j*.112
        r=.66-j*.026
        h=(1.62 if ore else 2.83)*(1-j*.058)*rng.uniform(.76,1.21)
        lean=rng.uniform(-.21,.21)
        base=rng.choice(['39455c','475569','586479','64647b'])
        part(base,x,0,z,r,h,r*.77,6,rot=(lean,0,-lean))
        part('9fa49f' if j%2 else '82929c',x+h*sin(lean),h*.93,z+h*sin(lean),r*.79,h*.17,r*.37,6,rot=(lean,0,-lean))
    for j in range(17):
        a=j*2.4
        x,z=cos(a)*1.32,sin(a)*1.32
        orb('797676' if j%3 else '4e5865',x,.09,z,.21,.24,.28,5)
    for j in range(12 if ore else 5):
        a=j*2.4
        d=.62+.47*sin(j*5)
        x,z=d*cos(a),d*sin(a)
        h=(1.26 if ore else 2.37)-d*.45+.32*sin(j)
        w=.24 if ore else .127
        tilt=(.51*sin(a),0,-.51*cos(a))
        part('ed9429' if ore else '7c9aa8',x,h*.54,z,w,.7,w*.86,5,rot=tilt)
        part('ffda54' if ore else 'b9d9de',x,h*.54,z,w*.87,.83,.14,5,rot=tilt)
        part('fff2ac' if ore else 'dce6df',x+.4*cos(a),h*.54+.716,z+.4*sin(a),.145,.24,.005,5,rot=tilt)

