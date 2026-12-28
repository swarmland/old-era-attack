from pathlib import Path
p=Path('art/forge.py')
s=p.read_text()
s=s[:s.index("    elif k=='siege':")]+"""    elif k=='siege': royal_cart()
"""+s[s.index("    elif k in ['cavalry','scout']:"):]
s=s.replace('def river_bridge():',"""def royal_cart():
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

def river_bridge():""")
p.write_text(s)
