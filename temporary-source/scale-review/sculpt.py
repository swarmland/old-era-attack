from pathlib import Path
p=Path('art/forge.py')
s=Path('.tmp/scale-review/forge.py').read_text()
def sub(first,last,text):
 global s
 a=s.index(first,s.index('def wyrm():'))
 s=s[:a]+text+s[s.index(last,a):]
s=s.replace("    hide='632331'; red='983328'; ridge='321f31'; horn='eed2a2'", """    from mathutils.bvhtree import BVHTree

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
        for ids in [(0,1,8),(1,2,8),(2,9,8),(2,3,9),(3,4,9),(4,5,9),(5,6,9),(6,8,9),(6,7,8),(7,0,8)]:
            face(c,[base+i for i in ids])
""")
s=s.replace('    fuse(0,cut,hide,.072,9700)','''    fuse(0,cut,hide,.063,11500)
    torso=surface(cut)
    for i in range(13):
        y=1.13+.221*i
        width=.39+.32*sin(min(pi,i*.285+.17))
        plate(torso,'bd764c',(0,y,3.4),(0,0,-1),width,.189,.084,.12)
        for side in [-1,1]:
            for j in range(2):
                angle=side*(.69+.35*j+.062*(i%2))
                axis=Vector((sin(angle),0,cos(angle)))
                center=Vector((0,y+.072*j,.72+.06*i))
                plate(torso,'77302a' if not j else '572334',center+axis*2.55,-axis,.205,.21,.082,.032)
    for side in [-1,1]:
        for i in range(7):
            for j in range(3):
                plate(torso,'692638',(side*3,1.28+i*.188,.34+j*.28+.075*(i%2)),(-side,0,0),.185,.205,.068)
''')
s=s.replace('    fuse(first,cut,red,.037,3800)','''    fuse(first,cut,red,.028,5700)
    face_skin=surface(cut)
    for i in range(6):
        for j in range(5):
            x=(j-2)*(.14+.019*i)
            plate(face_skin,'83352a',(x,5.8,3.79-.186*i+.042*(j%2)),(0,-1,-.14),.092+.01*i,.135,.034)
    # The dark palate extends into the throat, behind the hinges.
    sweep('35111b',[(0,3.89,2.08,.51,.43),(0,3.775,2.48,.503,.44),(0,3.78,2.73,.401,.345)],20)''')
sub("    orb('ff5121'",'    for i in range(5):',"""    orb('ff5121',0,3.765,2.687,.331,.284,.138,20)
    for s in [-1,1]:
        sweep('7b3231',[(s*.104,3.999,3.922,.073),(s*.36,4.,3.851,.101),
                         (s*.51,4.004,3.44,.081),(s*.621,4.015,2.96,.107),(s*.72,4.099,2.63,.104)],12)
        for i in range(6):
            plate(face_skin,'782625',(s*1.8,4.135+.018*i,3.78-.155*i),(-s,0,0),.096,.109,.049)
""")
sub("        orb('200f1b'",'        sweep(ridge,[(s*.304',"""        orb('200f1b',s*.709,4.462,2.827,.22,.131,.195,20)
        # Cornea in an almond socket. Both lids follow the curved globe.
        center=Vector((s*.756,4.458,2.886))
        outward=Vector((s*.68,0,.733))
        tangent=Vector((s*.733,0,-.68))
        orb('ffaf19',*center,.163,.099,.163,28)
        for upper in (-1,1):
            path=[]
            for i in range(17):
                t=i/8-1
                pos=center+tangent*(.178*t)+outward*(.136-.095*t*t)
                pos.y+=upper*(.084 if upper>0 else .076)*(1.-t*t)+.027*t
                path.append((*pos,.039 if upper>0 else .031))
            sweep('572225',path,10)
        for j in range(5):
            plate(face_skin,'682333',(s*1.8,4.406+.073*j,2.69-.137*j),(-s,0,0),.15,.092,.06)
""")
s=s.replace("        orb(ridge,s*.31,4.418,3.782,.109,.045,.126,12)", """        orb('682333',s*.31,4.418,3.782,.126,.068,.153,20)""").replace("s*.32,4.44,3.825,.063,.031,.077,12","s*.32,4.462,3.825,.075,.033,.092,20")
s=s.replace("            sweep(horn,[(x,4.056,z,.066),(x*.995,3.994-l*.37,z-.003,.037),(x*.945,3.994-l,z-.063,.002)],8)", """            sweep('f1d5a1',[(x,4.036,z,.068),(x,3.952,z,.056),(x*.986,3.938-l*.42,z-.009,.038),
                             (x*.957,3.931-l*.8,z-.034,.018),(x*.934,3.931-l,z-.066,.002)],12)""")
sub('        for i in range(13):','        for i in range(4):',"""        curve=[]
        for i in range(51):
            t=i/50
            radius=.356*(1.-t)**.82*(1.+.043*sin(23*pi*t+.4*s))+.007
            curve.append((s*(.545+1.21*t+.178*sin(t*pi)),4.81+1.69*t+.128*sin(t*tau)+.042*t*s,
                          2.142-2.18*t,radius))
        sweep('ac7648',curve,18)
""")
sub("    sweep('c43420'",'        for j in range(6):',"""    sweep('c43420',[(0,3.904,2.396,.435,.121),(0,3.882,2.73,.446,.124),(0,3.856,3.16,.356,.104),
                     (0,3.813,3.59,.27,.088),(0,3.839,3.825,.096,.042)],22)
    for s in [-1,1]:
        sweep('7b3231',[(s*.148,3.866,3.886,.059),(s*.329,3.851,3.747,.076),
                         (s*.421,3.855,3.21,.092),(s*.511,3.882,2.94,.098),(s*.55,3.966,2.481,.137)],12)
""")
s=s.replace("barb(horn,(x,3.831,z),(0,.108,-.044),.043)","barb('f1d5a1',(x,3.858,z),(0,.129+.026*sin(j*4),-.044),.052)")
s=s.replace("    elif -1 in joints.values():","    elif k=='dragon': kit[k].append(shelter())\n    elif -1 in joints.values():")
p.write_text(s)
