from pathlib import Path
p=Path('art/forge.py')
s=Path('.tmp/realism/original/forge.py').read_text()
def replace(a,b):
 global s
 assert a in s,a
 s=s.replace(a,b,1)
def section(a,b,c):
 i=s.index(a)
 replace(s[i:s.index(b,i)],c)
section('def court_face','    def lock(','''def court_face(x,y,z,skin,hair,race,king,masked=False):
    # Continuous orbital sockets, cheeks, nose and lips share a single skin.
    # Height, half-width, depth, forward shift, bridge height, bridge width.
    profile=[
        (1.207,.038,.074,.107,0,.04),(1.225,.084,.135,.074,0,.04),
        (1.25,.123,.167,.059,0,.04),(1.28,.153,.176,.041,0,.04),
        (1.303,.164,.184,.039,.012,.064),(1.31,.166,.188,.039,.015,.058),
        (1.319,.169,.186,.039,.016,.062),(1.345,.177,.186,.038,.01,.043),
        (1.363,.184,.189,.037,.043,.045),(1.378,.19,.19,.037,.076,.046),
        (1.395,.198,.194,.034,.064,.038),(1.423,.204,.201,.031,.039,.03),
        (1.444,.207,.201,.028,.036,.028),(1.46,.209,.199,.025,.028,.028),
        (1.478,.21,.203,.025,.02,.036),(1.499,.214,.215,.024,.006,.04),
        (1.518,.217,.217,.022,0,.04),(1.561,.216,.215,.014,0,.04),
        (1.659,.194,.186,.009,0,.04),(1.73,.132,.124,0,0,.04)]
    start=len(v)
    loft(skin,[(x,y+h,z+offset,r,d) for h,r,d,offset,_,_ in profile],64)
    for i in range(start,len(v)):
        u,h,d=v[i]
        if d<z+.08: continue
        _,_,_,_,nose,w=profile[(i-start)//64]
        a=abs(u-x)
        if race in (0,2): w*=1.27
        socket=max(0,1-((a-.08)/.078)**2)*max(0,1-((h-y-1.46)/.044)**2)
        cheek=max(0,1-((a-.119)/.092)**2)*max(0,1-((h-y-1.407)/.073)**2)
        v[i]=(u,h,d+nose/(1+(a/w)**3)-.014*socket+.019*cheek)
    if masked:
        loft([navy,leather,'576473','576473',brass],[(x,y+h,z+o,r,d) for h,o,r,d in [
            (1.18,.035,.143,.192),(1.23,.05,.182,.222),(1.285,.062,.201,.238),
            (1.362,.054,.211,.262),(1.411,.042,.218,.242),(1.418,.042,.218,.24)]],32)
        for a in range(-4,5):
            sweep(navy,[(x+a*.032,y+h,z+d-.0028*a*a,.007) for h,d in [
                (1.274+.004*abs(a),.298),(1.36,.316),(1.391,.3)]],5)
        return
''')
section('    lock(skin,','    if race==1:', '')
section("        orb(skin,x+s*.031","        for j in range(7):",'''        orb(skin,x+s*.209,y+1.433,z+.015,.039,.082,.046,12)
        if race==1:
            # Three twisting locks gathered over one shoulder.
            for strand_id in range(3):
                path=[]
                for j in range(26):
                    t=j/25
                    a=t*31+strand_id*tau/3
                    path.append((x+s*(.198+.064*sin(t*pi)+.022*cos(a)),
                                 y+1.526-t*(.69+.13*s),z+.109+.311*sin(t*1.63)+.018*sin(a),.029-.015*t))
                sweep([hair,'c6a968','948776'][strand_id],path,6)
        if race==3:
            sweep(ivory,[(x+s*.074,y+1.284,z+.212,.013),(x+s*.076,y+1.311,z+.234,.015),
                         (x+s*.081,y+1.349,z+.243,.001)])
''')
replace("    if role in ('archer','scout'):",'''    if role=='shooter':
        court_face(x,y,z,['bd8462','cf996f','a26b4d'][race],None,race,False,True)
        return
    if role in ('archer','scout'):''')
replace('if k not in ["king","wizard"]:', 'if k not in ["king","wizard","shooter"]:')
replace('if mage and lineage==0: cowl','if (mage and lineage==0) or k=="shooter": cowl')
replace("if k in ('wizard','king') else .855","if k!='warrior' else .855")
replace("if k in ('wizard','king') else .87","if k!='warrior' else .87")
replace("if k in ('wizard','king') else .6","if k!='warrior' else .6")
replace('def surcoat(x,y,z,mage):','def surcoat(x,y,z,mage,role):')
replace('else navy if j==2 else team','else navy if j==2 else {"king":"741f29","warrior":"757471"}.get(role,team)')
replace('def garments(x,y,z,mage,hero):','def garments(x,y,z,mage,hero,role):')
replace('surcoat(x,y,z,mage)','surcoat(x,y,z,mage,role)')
replace('garments(x,y,z,mage,articulated)','garments(x,y,z,mage,articulated,k)')
replace('coat=team if mage else slate','coat={"king":"741f29","shooter":"30404a","warrior":"75818a","wizard":team}[role]')
replace('        if not mage:\n            for i in range(3):','        if role in ("warrior","king"):\n            for i in range(3):')
replace('loft([brass,slate,slate],[(x,y+h+a','loft([brass,coat,coat],[(x,y+h+a')
replace('    # Open surcoat panels','''    if k in ("wizard","warrior","king","shooter"):
        tailoring(x,y,z,k)
        return
    # Open surcoat panels''')
section('        if simple: continue','def regalia','\n')
replace("    simple=k in ('soldier','archer','guard','villager','cavalry','scout')\n",'')
replace('def finery',Path('.tmp/realism/details').read_text()+'\ndef finery')
replace('    if hero:\n        # Deltoid','''    if hero:
        sleeve_color={"warrior":"757471","king":"741f29","shooter":"30404a","wizard":team}[k]
        if mage:
            # A hanging bell sleeve folds down from the forearm.
            u,b,d=hand
            loft([brass,team,team,team,team],[(u-s*.028,y+h,d-o,r,r*.83) for h,o,r in [
                (b-y-.355,.09,.169),(b-y-.337,.09,.168),(b-y-.22,.078,.151),
                (b-y-.108,.06,.129),(b-y+.018,.055,.106),(b-y+.058,.067,.075)]],24,.092)
        # Deltoid''')
replace('        for j in range(3 if hero else 2):','''        for j in (range(2 if k!="warrior" else 0,3) if hero else range(2)):''')
replace('                radius*=.87 if j<2 else .98','''                radius*=.87 if j<2 else .98
                if k=="warrior": sleeve_color="75818a"''')
replace('if lineage in (1,3):','if lineage in (1,3) and k=="warrior":')
replace('        heraldry(x-.427','        shield_start=len(v)\n        heraldry(x-.427')
replace('        if hero: joints.update({j:-2','''        if hero:
            for j in range(shield_start,len(v)):
                u,b,d=v[j]
                scale=.69 if k=="king" else .83
                v[j]=(x-.427+scale*(u-x+.427),y+.831+scale*(b-y-.831),d)
        if hero: joints.update({j:-2''')
replace('            elif clothes_start<=j<head_start:', '''            elif clothes_start<=j<head_start:''')
replace('                depth*=1.-.8*narrow*waist','''                depth*=1.-.8*narrow*waist
            if not head_start<=j<head_end:
                width*={"wizard":.86,"king":1.,"warrior":.96,"shooter":.89}[k]
                depth*=.92''')
p.write_text(s)
