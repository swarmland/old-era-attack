s=open('.tmp/old/forge.py').read()
s=s[:s.index('def flag')]+open('.tmp/details').read()+s[s.index("for k in 'palace"):]
s=s.replace('siege treant','siege treant maple peak').replace('v=[];f=[];cols=[]','v=[];f=[];cols=[];legs={}')
s=s.replace('flag(0,9,0)','''flag(0,9.5,0)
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
            box(wood,(j-4)*.19,0,2.41,.17,1.78+sqrt(.75-(j-4)**2*.035),.135)''')
s=s.replace('box(wood,0,0,2.34,1.65,2.45,.2)','box(navy,0,0,2.34,1.7,2.31,.2)').replace('0,2.46,.06,2.4','0,2.48,.046,2.18')
s=s.replace("elif k in ['tree','treant']:","""elif k in ['tree','maple']: oak(k=='maple')
    elif k=='peak':
        for j in range(11):
            x,z=random.uniform(-.64,.64),random.uniform(-.64,.64)
            h=2.7-1.7*hypot(x,z)
            part(random.choice(['525673','505e71','70768a']),x,0,z,.65,h*.8,.19,6)
            part('d5dcdf',x,h*.8,z,.204,h*.27,.045,6)
    elif k=='treant':""")
s=s.replace('*t.vertices]', '*t.vertices,legs.get(t.polygon_index,0)]')
open('art/forge.py','w').write(s)
