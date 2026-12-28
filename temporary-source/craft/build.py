from pathlib import Path
work=Path('.tmp/craft')
s=(work/'forge.py').read_text()
s=s[:s.index('def farm():')]+(work/'crops').read_text()+s[s.index('def grain():'):]
s=s[:s.index('        for j in range(4):',s.index('def hoard()'))]+(work/'loot').read_text()+s[s.index('def crags():'):]
s=s[:s.index("    elif k=='wall':")]+"""    elif k=='wall': stone_wall()
"""+s[s.index("    elif k=='siege':"):]
s=s.replace('def tower(',(work/'forms').read_text()+'def tower(')
s=s.replace('def crags():',(work/'ao').read_text()+'def crags():')
s=s.replace('    kit[k]=[v,triangles]',"""    kit[k]=[v,triangles]
    if k in ('palace','tower','curtain','stable','academy','armory','farm','hoard','bridge','wall',
             'mountain','gold','water','cottage','guildhall','belfry'):
        kit[k].append(shelter())""")
s=s.replace('        box(stone,x,4.26,.61,.75,.8,.78)','        dressed(stone,x,4.26,.61,.79,.772,.78,.066,.042)').replace("        box('ab9689',x,5.06,.61,.85,.12,.92)","        dressed('ab9689',x,5.021,.61,.85,.16,.92,.041,.048)").replace('        box(stone,x,3.15,.86,.33,.66,.46)','''        dressed(stone,x,3.15,.86,.33,.66,.46)
        if i<4: arch(x+.6,3.19,.824,.435,.243,.126,7)''').replace("        box('a99385',x,0,1.,.74,3.41,.78)","""        dressed('a99385',x,0,1.,.74,3.41,.78,.058)
        dressed(stone,x,-.11,1.,1.03,1.52,1.17,.081,.128)
        dressed(stone,x,3.37,1.,.873,.19,.878,.04)""")
s=s.replace('    for j in range(15):\n        a=(j-7)*pi/15\n        box(trim if j==7 else stone,1.063*sin(a),2.19+1.063*cos(a),2.68,.207,.39,.51,(0,0,-a))','''    arch(0,2.18,2.699,.887,.48,.346,17)
    arch(0,2.18,2.653,1.225,.359,.106,19)
    for sign in (-1,1):
        for x in [.922,1.207]:
            part(stone,sign*x,.19,2.933,.071,1.945,n=10)
            for y in [.21,2.061]: part(trim,sign*x,y,2.933,.109,.111,n=10)
        dressed('ab9689',sign*1.07,2.116,2.71,.617,.133,.71,.025)
        for y in [.41,1.92]:
            beam(iron,(.14*sign,y,2.68),(.79*sign,y,2.68),.059)
    for j in range(5):
        arch((j-2)*.805,7.816,1.433,.225,.255,.112,7)''')
s=s.replace('    for i in range(3): box(\'ab9689\',0,.082*i,3.07-i*.135,2.49,.084,1.05-.23*i)',"""    for i in range(3): dressed('ab9689',0,.082*i,3.07-i*.135,2.49,.084,1.05-.23*i,.016)""")
s=s.replace('    for j in range(45):','    for j in range(31):')
Path('art/forge.py').write_text(s)
