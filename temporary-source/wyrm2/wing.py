from pathlib import Path
s=Path('.tmp/wyrm2/bite.py').read_text()
s=s.replace('        for ids in [(0,1,8)', '''        # Adjacent rays can hit different limbs. Reject plates spanning
        # the gap from an elbow to the ribs instead of bridging open air.
        depths=[Vector(q).dot(ray) for q in v[base:]]
        if max(depths)-min(depths)>1.88*max(width,height):
            del v[base:]
            return
        for ids in [(0,1,8)''')
s=s.replace('    for i,(x,y,z,r) in enumerate(spine[1:-1]):','''    for i,(x,y,z,r) in enumerate(spine[1:-1]):''')
s=s.replace('            if i>3: barb(ridge,(s*(x-.1),y,1.09),(s*.52,.16,-.88),.192)','''            if i>3:
                # The neck quills grow back from the sides of the nape.
                pt=torso.ray_cast(Vector((s*2.,y,.8+.084*(i-4))),Vector((-s,0,0)))[0]
                if pt is not None:
                    barb(ridge,(pt.x*.85,y,pt.z),(s*(.31+.057*sin(i)),.138+.098*cos(i),-.68-.25*sin(i*2.)),.143)''').replace('            x=.99-.054*i+.14*sin(i*.53)\n\n','')
s=s.replace('        for i in range(10):\n            y=1.46+i*.285\n            if i>3:', '        for i in range(4,10):\n            y=1.46+i*.285')
i=s.index('                # The neck quills')
j=s.index('        for fore in (False,True)',i)
s=s[:i]+''.join(line[4:] for line in s[i:j].splitlines(True))+s[j:]
s=s.replace('s*[.693,.498,.541,.38][i],.474-.223*i,[-1.91,-1.48,-1.397,-.919][i]','s*[.693,.436,.513,.328][i],.556-.311*i,[-1.793,-1.31,-1.386,-.866][i]')
s=s.replace('        for i in range(3):\n            barb(red,(s*.764','''        # A fan of pleated skin attaches the cheek quills to the skull.
        for j in range(4):
            for i in range(8):
                t=i/7
                length=(1.28,1.015,1.084,.722)[j]
                x=.758+.068*sin(t*pi)+(.53-.093*j)*t
                y=4.54-j*.193+(.45-.27*j)*t-.082*sin(t*pi)
                v.append((s*x,y,2.28-length*t))
                if j and i:
                    a=len(v)-1
                    ids=[a-9,a-8,a,a-1]
                    face('592732',ids if s>0 else ids[::-1])
        for i in range(3):
            barb(red,(s*.764''')
s=s.replace('        sweep(hide,[sided(p) for p in [(.67,2.32,.03,.579),(1.,2.48,0,.573),(1.76,3.,-.681,.456),(*elbow,.325),\n                                          (3.396,5.246,-1.39,.261),(*wrist,.208)]],14)','''        # Build the humerus and folded forearm on the very same path
        # as the leading edge. Extra rings preserve the turning elbow.
        arm=[(*wrist,.208),(3.56,5.82,-.43,.194),(3.37,5.24,-1.07,.222),
             (3.08,4.54,-1.63,.293),(2.774,3.99,-1.886,.307),(2.61,3.61,-2.013,.289),
             (*elbow,.312),(2.322,3.249,-1.784,.306),(2.046,3.128,-1.247,.387),
             (1.76,3.,-.681,.475),(1.37,2.686,-.234,.505),(1.,2.48,0,.522),(.63,2.279,.036,.471)]
        sweep(hide,[sided(p) for p in arm],12)
        for i in (2,4,6,8):
            x,y,z,r=arm[i]
            barb(ridge,(s*(x+r*.4),y,z),(s*.282,.37,-.324),r*.42)''')
s=s.replace('        arm=[wrist,Vector((3.396,5.246,-1.39)),elbow,Vector((1.76,3.,-.681)),Vector((1.,2.48,0))]\n        for row in range(11):\n            t=row/10\n            index=min(3,int(t*4))\n            front=arm[index].lerp(arm[index+1],t*4-index)','''        for row,point in enumerate(arm):
            t=row/(len(arm)-1)
            front=Vector(point[:3])''')
s=s.replace('            for row in range(11):\n                t=row/10\n                for i in range(25):\n                    u=i/24','''            for row in range(13):
                t=row/12
                for i in range(21):
                    u=i/20''').replace('ids=[a-26,a-25,a,a-1]','ids=[a-22,a-21,a,a-1]').replace("if row==10 else ('802237' if i in (1,24)", "if row==12 else ('802237' if i in (1,20)").replace('digit(j,i/10),(.196 if not j else .133)*(1.-i*.081))) for i in range(11)],9','digit(j,i/12),(.196 if not j else .133)*(1.-i*.067))) for i in range(13)],7')
Path('art/forge.py').write_text(s)
