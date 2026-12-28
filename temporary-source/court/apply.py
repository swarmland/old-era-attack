from pathlib import Path
base=Path('.tmp/court')
p=Path('art/forge.py')
s=(base/'forge.py').read_text()
s=s[:s.index('def person(')]+(base/'detail').read_text()+'\n'+(base/'arms').read_text()+s[s.index('def person('):]
s=s.replace("    royal=k in ['king','warrior','wizard']\n    plate=gold if royal else steel","    hands={}")
s=s[:s.index('        X=x+.395*i')]+'''        hands[i]=sleeve(x,y,z,k,lineage,articulated,i)
        if articulated: joints.update({j:2*i for j in range(start,len(f))})
    if k=='villager':
        loft(['70513b',leather,'a08865','a08865',team],[(x,y+h,z,r,r*.8) for h,r in [
            (.395,.36),(.619,.317),(.731,.335),(.965,.357),(1.125,.403),(1.233,.176)]],16,.032)
        box(brass,x,y+.646,z+.265,.112,.071,.022)
        sweep(leather,[(x-.289,y+.662,z+.16,.054),(x-.067,y+.832,z+.304,.051),(x+.226,y+1.136,z+.241,.054),(x+.289,y+1.169,z-.09,.05)])
    else:
        garments(x,y,z,mage,articulated)
        finery(x,y,z,k,lineage)
'''+s[s.index('    head_start=len(v)'):]
s=s[:s.rindex("    if k=='king': diadem")]+'''    if articulated:
        if mage and lineage==0: cowl(x,y,z)
        else: regalia(x,y,z,k,lineage)
    equipment(x,y,z,k,lineage,articulated,hands)
'''+s[s.index('    # Remap the figure'):]
s=s.replace('if role=="king": hair="755242"','if role=="king": hair=["755242","c6a968","713c24"][race]')
s=s.replace('    for i in range(3):\n        part(team if mage', '    for i in range(3 if not mage else 0):\n        part(team if mage')
s=s.replace('loft([slate,navy,slate,slate,slate],','loft(([team,navy,team,team,team] if mage else [slate,navy,slate,slate,slate]),')
s=s.replace('for j in range(8):\n        orb(mane,0,1.47+j*.071,.448+.053*j,.078,.09,.133)\n        orb(mane,0,1.373-j*.12,-.924-.195*sin(j*.285),.073+j*.006,.16,.104)', '''for j in range(5):
        sweep(mane,[(.031*(j-2),h,d-.019*j,r) for h,d,r in [
            (1.46,.407,.06),(1.674,.565,.065),(1.96,.79,.072),(2.053,1.012,.059),(1.964,1.236,.007)]])
        sweep(mane,[(.038*(j-2),h,d-.017*j,r) for h,d,r in [
            (1.397,-.802,.077),(1.252,-1.036,.081),(.827,-1.087,.089),(.513,-1.178,.061),(.274+.043*j,-1.351,.003)]])
    for s in [-1,1]:
        sweep(leather,[(s*.327,1.382,.95,.025),(s*.221,1.735,1.112,.028),(s*.146,1.92,1.033,.026)])
        orb(brass,s*.211,1.738,1.12,.043,.046,.045)
        for j in range(4):
            sweep(team,[(s*.36,1.419,.23-j*.167,.104),(s*.379,1.108,.23-j*.167,.097),(s*.374,.928,.23-j*.167,.017)])
        sweep(brass,[(s*.395,.954,.333,.026),(s*.441,.911,-.109,.025),(s*.391,.965,-.393,.026)])''')
s=s.replace('grain\'.split()', 'grain king_elf king_dwarf shooter_elf shooter_dwarf\'.split()')
s=s.replace("    else: person(0,0,0,k)","""    elif k.endswith(('_elf','_dwarf')):
        role,race=k.split('_')
        person(0,0,0,role,1 if race=='elf' else 2)
    else: person(0,0,0,k)""")
s=s.replace('def shelter():','def shelter(character=False):').replace('    tree=BVHTree.FromPolygons(v,f)','    tree=BVHTree.FromPolygons(v,f)\n    radius=.142 if character else .68').replace('origin=Vector(point)+n*.014','origin=Vector(point)+n*(.004 if character else .014)').replace('tree.ray_cast(origin,ray,.68)','tree.ray_cast(origin,ray,radius)').replace('1.-distance/.68','1.-distance/radius')
s=s.replace('        kit[k].append(shelter())','        kit[k].append(shelter())\n    elif -1 in joints.values():\n        kit[k].append(shelter(True))')
p.write_text(s)
