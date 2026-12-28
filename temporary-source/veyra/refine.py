from pathlib import Path
p=Path('art/forge.py')
s=p.read_text().replace("belly='cb8651'; ","")
i=s.index('    # A low, weight')
s=s[:i]+Path('.tmp/veyra/fuse').read_text().replace('v[first: ]','v[first:]')+s[i:]
i=s.index('    sweep(hide,spine,24)')
j=s.index('    for i,(x,y,z,r)',i)
l=s.index('    # Interlocked',j)
m=s.index('    for s in [-1,1]:',l)
n=s.index('            sweep(hide,[(s*.86',m)
o=s.index('            barb(ridge,(s*x,.93',n)
q=s.index('            for i in range(4):',o)
r=s.index('            for j in [-1,0,1]:',q)
t=s.index('        for j in range(6):',r)
s=s[:i]+'''    cut=len(f)
    sweep(hide,spine,24)
    for s in [-1,1]:
        # Pectoralis, haunches and the tendon down to the hock.
        orb(hide,s*.64,1.87,.92,.839,.948,.985,16)
        orb(hide,s*.958,1.45,-1.51,.84,.95,1.05,16)
        sweep(hide,[(s*1.02,1.82,.35,.37),(s*.766,2.79,.98,.356),(s*.55,3.71,1.43,.18),(s*.42,4.,1.6,.12)])
        for fore in (False,True):
            z=1. if fore else -1.59
            x=1.69 if fore else 1.52
'''+s[n:o]+'''            for j in [-1,0,1]:
                orb(hide,s*x+j*.274,.197,z+.72,.185,.181,.363)
    fuse(0,hide,.072,9700)
'''+s[j:l]+s[m:n].replace("            scale('702b25',(s*x,y,z),(.32,0,-s*.25),(0,.325,-.06),(s*.13,0,.19))","").replace('            z=1.39+.16*sin(i*.9)\n','').replace('            if i>3:', '            if i>3:')+s[o:q]+s[r:t].replace('                orb(red,toe,.197,z+.72,.185,.181,.363)\n','')+s[t:]
s=s.replace('    sweep(red,[(0,4.31','    first=len(v)\n    cut=len(f)\n    sweep(red,[(0,4.31').replace("    sweep('35111b',",'''    for s in [-1,1]:
        orb(red,s*.679,4.279,2.37,.329,.347,.53,16)
        sweep(red,[(s*.29,4.41,3.29,.155),(s*.75,4.686,2.76,.203),(s*.81,4.73,2.33,.242),(s*.69,4.69,1.976,.226)])
        orb(red,s*.31,4.376,3.668,.239,.128,.226,16)
    fuse(first,red,.037,3800)
    sweep('35111b',''')
s=s.replace('s*.745,4.468,2.886,.185,.095,.163','s*.756,4.458,2.886,.171,.084,.143').replace('s*.845,4.465,3.012,.034,.099,.037','s*.851,4.46,3.004,.019,.076,.017')
s=s.replace('s*.31,4.391,3.782,.178,.079,.163','s*.31,4.431,3.782,.138,.069,.142').replace('s*.32,4.425,3.825,.119,.062,.112','s*.32,4.473,3.825,.086,.044,.092')
s=s.replace('x,4.051,z,.092','x,4.036,z,.069').replace('3.984-l*.46,z-.008,.057','3.981-l*.46,z-.008,.038').replace('x*.912,4.-l,z-.082','x*.879,4.-l,z-.104').replace('.244,.425,.189,.135,.15,.175,.316,.16','.198,.39,.162,.101,.128,.147,.235,.123').replace('-.145,-.054),.079','-.121,-.054),.062')
s=s.replace('s*.697,4.54-i*.211,2.28','s*.697,4.54-i*.193,2.28').replace('1.31-.138*i),.878-.349*i,-1.42+.12*i','1.08-.142*i),.758-.279*i,-1.69+.12*i').replace('-.183','-.183')
s=s.replace('t**4\n                    q.z','t**4\n                    q.y+=t**8*(.12*sin(u*4*pi)**4+.188*sin(u*7*pi)**12)*sin(pi*u)\n                    q.z').replace('for i in range(11):\n                    u=i/10','for i in range(25):\n                    u=i/24').replace('ids=[a-12,a-11,a,a-1]', 'ids=[a-26,a-25,a,a-1]').replace('if i in (1,10) else','if i in (1,24) else')
p.write_text(s)
