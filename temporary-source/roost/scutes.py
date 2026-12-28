from pathlib import Path
s=Path('.tmp/roost/bones-model.py').read_text()
a=s.index('def wyrm(')
b=s.index('def farm()',a)
u=s[a:b]
for old,new in [
('2.24+side*.119,2.17-.85*side','2.16+side*.074,2.14-.84*side'),
('2.27,-2.43-.45*side','2.77,-2.47-.44*side'),
('s*1.886,1.48,z+1.21,.56','s*2.047,1.431,z+1.264,.537'),
('s*2.1,1.12,z+.54,.386','s*2.36,1.19,z+.54,.418'),
('s*2.265,.606,z-.227,.245','s*2.722,.68,z-.216,.284'),
('s*2.46,1.92,z-.81','s*2.56,1.95,z-.536'),
('s*2.477,1.466,z-.656,.425','s*2.518,1.466,z-.449,.47'),
('s*2.682,1.441,z-.616,.177','s*2.727,1.441,z-.436,.214'),
('s*x,.534,z+.011,.271','s*x,.534,z+.011,.309'),
('s*x,.353,z+.31,.204','s*x,.353,z+.31,.255'),
('s*x,.194,z+.446,.432,.195,.487','s*x,.194,z+.446,.516,.221,.492'),
('toe=s*x+j*.286','toe=s*x+j*.392'),
('toe=s*x+j*.35','toe=s*x+j*.483'),
('s*x+.21*j,.179,z+.51,.17','s*x+.276*j,.179,z+.51,.192'),
('toe,.233,z+.757-.091*abs(j),.173','toe,.248,z+.757-.091*abs(j),.195'),
('toe+.066*j,.143,z+length,.139','toe+.092*j,.143,z+length,.143'),
('toe+.099*j,.07,end+.29,.037','toe+.129*j,.075,end+.348,.043'),
('toe+.117*j,.016,end+.33,.005','toe+.156*j,.006,end+.413,.005'),
('s*(x+(2.46-x)*u),.492+1.42*u,z+.072-u*.968','s*(x+(2.56-x)*u),.492+1.42*u,z+.072-u*.614'),
('axis=Vector((s*cos(.57*k),.8*sin(.57*k),.6*sin(.57*k)))','axis=Vector((s*cos(.72*k),.31*sin(.72*k),.95*sin(.72*k)))'),
('.137+.053*u,.167,.064,.027','.137+.061*u,.139,.082,.031'),
('for i in range(4,10):','for i in range(4,10,2):'),
('for i in range(9):\n            y=2.33','for i in range(1,9,2):\n            y=2.33'),
('for i in range(21):\n                    u=i/20','for i in range(15):\n                    u=i/14'),
('a-22,a-21','a-16,a-15'),('i in (1,20)','i in (1,14)'),
('2.22,1.3,-3.7','1.93,1.54,-3.42'),('2.34,1.19,-3.04','2.087,1.47,-2.846'),('2.32,1.24,-2.37','2.146,1.51,-2.38'),
('2.36,1.33,-8.92','1.74,1.31,-9.43'),('2.54,2.88,-7.1','2.1,3.16,-7.35'),
('1.38-.29*j','1.55-.29*j'),('2.19,6.04,-1.27','2.19,6.43,-1.044'),
('1.54,3.23,1.32','1.46,3.108,1.28'),
('(.196 if not j else .133)','(.151 if not j else .095)'),
('.356*(1.-t)**.82','.293*(1.-t)**.82'),('4.81+1.12*t+.177*sin(t*tau)','4.81+.972*t+.191*sin(t*tau)'),
('2.142-2.18*t','2.142-2.35*t'),
('s*.344','s*.344') if 's*.344' in u else ('.54,.345,.389,.281','.41,.313,.347,.249'),
('[-1.2,-.82,-.865,-.573]','[-.995,-.754,-.731,-.516]'),
('s*.079,-.104-.046*cos(j*3.),-.154','s*.063,-.089-.031*cos(j*3.),-.154'),
('for j in range(6):\n            z=2.63','for j in range(0,6,2):\n            z=2.63')]:
 assert old in u,old
 u=u.replace(old,new)
i=u.index('    for i,(x,y,z,r) in enumerate(spine')
u=u[:i]+'''        # Scapular armor turns from the side of the throat over the withers.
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
''' +u[i:]
u=u.replace('            for j in [-1,0,1]:\n                toe=s*x+j*.483','''            for i in range(6):
                h=.234+.098*i
                for j in range(3):
                    angle=.938*(j-1)
                    ray=Vector((sin(angle),.46,cos(angle))).normalized()
                    center=Vector((s*x,h,z+.376-.084*i))
                    plate(torso,'624033',center+ray*.91,-ray,.174,.133,.062,.031)
            for j in [-1,0,1]:
                toe=s*x+j*.483''')
Path('art/forge.py').write_text(s[:a]+u+s[b:])
