from pathlib import Path
p=Path('art/forge.py')
src=Path('.tmp/wyrm2/orig/forge.py').read_text()
a=src.index('def wyrm():')
b=src.index('def farm():')
s=src[a:b]
def sub(old,new):
    global s
    assert old in s,old
    s=s.replace(old,new)
def block(x,y,t):
    global s
    i=s.index(x)
    j=s.index(y,i)
    s=s[:i]+t+s[j:]
block('    spine=[','    torso=surface', '''    spine=[(-5.46,.16,-3.82,.034),(-4.85,.24,-5.12,.114),(-3.14,.29,-6.3,.2),
           (-1.28,.31,-6.48,.293),(.37,.35,-5.86,.372),(.93,.53,-4.65,.47),
           (.67,.83,-3.3,.61),(0,1.27,-2.17,.92),(0,1.47,-1.16,1.12),(0,1.58,-.14,1.24),
           (0,1.72,.56,1.27),(0,2.29,.79,.994),(0,2.96,.73,.77),
           (0,3.53,1.,.647),(0,4.02,1.52,.62),(0,4.22,2.08,.54)]
    cut=len(f)
    sweep(hide,spine,24)
    def stance(side,fore):
        return (1.93+side*.095,1.26+.45*side) if fore else (1.68,-2.02-.29*side)
    for s in [-1,1]:
        # Scapula runs from the withers down into a splayed humerus.
        orb(hide,s*.71,1.84,.74,.696,.929,.891,16)
        orb(hide,s*1.03,1.43,-1.64,.838,1.05,1.11,16)
        sweep(hide,[(s*1.09,1.81,.44,.428),(s*.705,2.62,.91,.391),(s*.48,3.53,1.18,.18),(s*.32,4.,1.63,.132)])
        for fore in (False,True):
            x,z=stance(s,fore)
            if fore:
                elbow=(s*1.79,1.17,z-1.18)
                sweep(hide,[(s*.79,2.29,.26,.59),(s*1.155,1.932,.82,.588),
                            (s*1.46,1.575,z-.57,.475),(*elbow,.326),
                            (s*1.975,1.017,z-.839,.372),(s*x,.534,z+.011,.217),
                            (s*x,.353,z+.31,.204),(s*x,.204,z+.54,.29)],18)
                sweep(hide,[(*elbow,.197),(s*2.174,1.085,z-.731,.203),(s*(x+.09),.465,z+.129,.088)])
                sweep(hide,[(s*.847,2.59,.03,.29),(s*1.276,2.245,.89,.315),(s*1.38,1.663,z-.443,.302)])
            else:
                # A powerful folded thigh, forward knee and receding ankle.
                sweep(hide,[(s*1.02,1.85,-1.87,.716),(s*1.545,1.28,z+.992,.528),
                            (s*1.725,.91,z+.4,.378),(s*1.766,.678,z-.65,.241),
                            (s*x,.29,z+.137,.199),(s*x,.203,z+.44,.297)],16)
            orb(hide,s*x,.194,z+.446,.432,.195,.487,14)
            for j in [-1,0,1]:
                toe=s*x+j*.286
                length=.985-.143*abs(j)+.047*j*s
                sweep(hide,[(s*x+.21*j,.179,z+.51,.17),(toe,.233,z+.757-.091*abs(j),.173),
                            (toe+.066*j,.143,z+length,.139)],10)
    fuse(0,cut,hide,.052,12400)
''')
sub('y=1.13+.221*i','y=.865+.245*i')
sub('width=.39+.32*sin(min(pi,i*.285+.17))','width=.278+.236*sin(min(pi,i*.285+.17))')
sub('width,.189,.084,.12','width,.191,.044,.084')
sub('base=y+r*(.94 if i<8 else .57)','base=y+r*(.91 if i<9 else .56)')
sub('back=z if i<8 else z-r*.72','back=z if i<9 else z-r*.72')
block('            z=1.19+.16*s if fore','        for j in range(6):\n            barb(ridge', '''            x,z=stance(s,fore)
            if fore:
                barb(ridge,(s*1.77,1.17,z-1.196),(s*.32,.28,-.65),.2)
                barb(horn,(s*(x-.13),.461,z+.074),(-s*.254,-.28,.251),.101)
                for j in range(4):
                    u=j/4
                    plate(torso,'4c2631',(s*3.1,.55+.57*u,z+.018-u*.91),(-s,0,0),.199,.166,.073,.03)
            for j in [-1,0,1]:
                toe=s*x+j*.35
                end=z+.985-.143*abs(j)+.047*j*s
                sweep(horn,[(toe,.135,end-.12,.127),(toe,.189,end+.023,.117),
                            (toe+.043*j,.145,end+.186,.078),(toe+.099*j,.07,end+.29,.037),
                            (toe+.117*j,.016,end+.33,.005)],9)
''')
# Narrow the brow, extend the nasal bridge and give the bite a resting seal.
sub("fuse(first,cut,red,.028,5700)","fuse(first,cut,red,.023,5700)")
sub('orb(red,s*.31,4.376,3.668,.239,.128,.226,16)', '''orb(red,s*.31,4.376,3.668,.217,.134,.274,16)
        sweep(red,[(s*.65,4.153,2.55,.204),(s*.548,4.137,2.99,.168),
                   (s*.423,4.091,3.538,.147),(s*.352,4.089,3.831,.15),(s*.133,4.091,3.946,.146)])''')
sub('barb(ridge,(0,5.06,2.09),(0,.89,-.93),.26)','barb(ridge,(0,5.06,2.09),(0,.369,-.87),.207)')
sub("orb('ffaf19',*center,.163,.099,.163,28)","orb('ffaf19',*center,.155,.082,.155,18)")
sub('range(17):\n                t=i/8-1','range(13):\n                t=i/6-1')
sub('(.178*t)+outward*(.136-.095*t*t)','(.154*t)+outward*(.13-.083*t*t)')
sub('(.084 if upper>0 else .076)','(.071 if upper>0 else .067)')
sub("sweep('572225',path,10)","sweep('572225',path,8)")
sub("orb('682333',s*.31,4.418,3.782,.126,.068,.153,20)","orb('682333',s*.31,4.418,3.782,.133,.077,.177,12)")
sub("orb('180e15',s*.32,4.462,3.825,.075,.033,.092,20)","orb('180e15',s*.323,4.469,3.825,.073,.031,.112,12)")
sub("barb(ridge,(s*.454,4.41,3.55),(s*.175,.235,-.32),.114)", """# Scalloped upper lip wraps over the teeth, tapering behind the canine.
        sweep('53282a',[(s*.708,4.061,2.624,.128),(s*.672,4.025,2.878,.122),
                         (s*.592,3.992,3.246,.102),(s*.548,3.979,3.539,.111),
                         (s*.511,3.988,3.746,.106),(s*.394,3.982,3.917,.104),
                         (s*.244,3.981,4.018,.097),(0,3.978,4.049,.092)],10)
        for i in range(8):
            z=3.74-.132*i
            plate(face_skin,'71322a',(s*1.82,4.212+.013*sin(i),z),(-s,0,0),.083,.122,.034,.01)
        barb(ridge,(s*.454,4.41,3.55),(s*.112,.156,-.31),.102)""")
sub('[.178,.305,.148,.101,.128,.147,.203,.123]','[.092,.236,.099,.061,.072,.112,.134,.072]')
sub('(x*.934,3.931-l,z-.066,.002)],12)','(x*.934,3.931-l,z-.066,.002)],8)')
sub('3.805+.018*j,3.881,.003)],12)','3.852+.014*j,3.881,.003)],8)')
sub('range(51):','range(37):')
sub('t=i/50','t=i/36')
sub('s*(.545+1.21*t+.178*sin(t*pi)),4.81+1.69*t+.128*sin(t*tau)+.042*t*s','s*(.545+1.13*t+.245*sin(t*pi)),4.81+1.269*t+.18*sin(t*tau)+.074*t*s')
sub("sweep('ac7648',curve,18)","sweep('ac7648',curve,14)")
sub('s*[1.06,.736,.821,.534][i],.89-.343*i,[-1.86,-1.32,-1.43,-.926][i]', 's*[.693,.498,.541,.38][i],.474-.223*i,[-1.91,-1.48,-1.397,-.919][i]')
sub('s*.787,4.421-i*.216,2.478),(s*[.465,.319,.523][i],.342-.257*i,-.97','s*.764,4.421-i*.216,2.478),(s*[.344,.261,.369][i],.208-.186*i,-.99')
sub('    attach(start,8)','    jawline=len(v)\n    attach(start,8)')
sub('    attach(start,9)','''    attach(start,9)
    # An elongated skull, small relative to the shoulders, with a hooked
    # maxilla. Keep the hinge at the same relative depth as the cranium.
    for i in range(first,len(v)):
        x,y,z=v[i]
        t=max(0.,min(1.,(z-2.83)/1.26))
        y-=.138*t*t
        if i>=jawline: y+=.075*t
        v[i]=(.826*x,4.19+.863*(y-4.19),1.89+1.16*(z-1.89))
''')
sub('    jawline=len(v)','    jawline=len(v)')
sub('wrist=Vector((3.94,5.98,-.31))','wrist=Vector((3.71,6.68,.12))')
sub('elbow=Vector((2.58,3.59,-1.39))','elbow=Vector((2.48,3.38,-1.96))')
sub('(3.445,4.73,-1.09,.261)','(3.396,5.246,-1.39,.261)')
sub('Vector((3.445,4.73,-1.09))','Vector((3.396,5.246,-1.39))')
sub('s*.416,.854,.31','s*.237,.568,.42')
sub('[(8.42,3.26,-1.87),(7.27,1.65,-2.91),(5.56,.916,-3.58),\n              (3.34,.86,-3.59),(1.08,1.83,-1.799)]','[(9.17,3.27,-3.72),(7.52,1.91,-4.87),(5.75,1.26,-5.48),\n              (3.61,.74,-4.93),(1.08,1.61,-1.999)]')
p.write_text(src[:a]+s+src[b:])
