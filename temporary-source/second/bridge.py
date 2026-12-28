def river_bridge():
    # Narrow wrought railings leave the walking surface and ability cues clear.
    rng=random.Random(792)
    box('a99385',0,-.62,0,9.06,.62,5.62)
    for j in range(15):
        for i in range(7):
            x=(j-7)*.60
            z=(i-3)*.738
            box(rng.choice(['ab9689','a99385','c3afa0']),x,-.045,z,.594,.096+rng.uniform(-.004,.004),.73)
    for side in [-1,1]:
        z=side*2.67
        for j in range(11):
            x=(j-5)*.82
            box('ab9689',x,-.1,z,.81,.34,.43)
            box('d2c2ac',x,.24,z,.81,.079,.489)
        for i in range(-2,3):
            x=i*2.17
            end=abs(i)==2
            for y,w,h,c in [(.0,.68,.39,'ab9689'),(.39,.61,.095,stone),(.485,.484,.5,'a99385'),(.985,.573,.078,stone),(1.063,.645,.085,'ab9689')]:
                box(c,x,y,z,w,h,w)
            if end:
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
                box(iron,x+1.085,y,z,1.72,.057,.093)
            for j in range(8):
                X=x+.352+j*.21
                box(iron,X,.31,z,.033,.65,.045)
                for s in [-1,1]:
                    beam(iron,(X,.71,z),(X+s*.105,.90,z),.023)
