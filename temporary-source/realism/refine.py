from pathlib import Path
p=Path("art/forge.py")
s=p.read_text()
def edit(a,b):
 global s
 assert a in s
 s=s.replace(a,b,1)
edit("def cowl(x,y,z):","def cowl(x,y,z,scout=False):")
edit("    n=40\n    for j,(h,r,d,offset,gap)",'''    if scout:
        # Low peaked hood with a lineage-specific lining visible at the brow.
        profile=[(h-max(0,h-1.42)*.32,r,d+.036,offset,gap*.85) for h,r,d,offset,gap in profile]
    n=40
    for j,(h,r,d,offset,gap)''')
edit('k=="shooter": cowl(x,y,z)','''k=="shooter":
            cowl(x,y,z,k=="shooter")
            if k=="shooter":
                sweep([brass,'418960','a86839'][lineage],
                      [(x+u,y+1.535-.66*u*u,z+.204-1.98*u*u,.024) for u in [-.2,-.15,-.1,-.05,0,.05,.1,.15,.2]])
                for s in [-1,1]:
                    sweep(['948776','c6a968','713c24'][lineage],[(x+s*u,y+h,z+d,r) for u,h,d,r in [
                        (.096,1.566,.178,.035),(.171,1.513,.14,.046),(.196,1.422,.108,.034),(.18,1.342,.134,.002)]])''')
edit('    sections=48 if mage else 32','''    if role=="shooter": rows=[(.482,.369),(.496,.372),(.524,.362),(.569,.341),(.628,.324),(.72,.298)]
    sections=48 if mage else 32''')
edit('            dz=-.095','''            if role=="shooter": hem+=(.062*sin(a)-.038*cos(a*2))*(1.-t)**2
            dz=-.095''')
edit('    mantle(x,y,z,hero,mage)','''    cloak_start=len(v)
    mantle(x,y,z,hero,mage)
    if role=="shooter":
        for j in range(cloak_start,len(v)):
            u,b,d=v[j]
            v[j]=(u,y+.53+(b-y-.22)*.7+.074*(u-x),z+(d-z)*.82)''')
edit('            for i in range(78):','            for i in range(98):')
edit('t=(i+.5)/78','t=(i+.5)/98')
edit('                sweep(c,[(x+s*(u+.099*f),y+h+.03-.159*f*f,z+d*(1+.31*f),r)','''                fall=rng.uniform(.056,.157)
                sweep(c,[(x+s*(u+(.085+.21*(u-.35))*f),y+h+.03-fall*f*f,z+d*(1+.45*f),r)''')
edit('        for j in range(7):\n            sweep(team', '''        for j in range(15):
            sweep(team''')
edit('x+(j-3)*.021,y+h-.019*abs(j-3),z+d,r','x+(j-7)*.013+.036*sin(j+5*d),y+h-.012*abs(j-7)+.033*sin(j*3+d*6),z+d,r')
edit('(1.856,-.085,.043),(1.87,-.28,.042),\n                (1.765,-.484,.028),(1.533,-.605-.023*j,.002)','''(1.865,-.085,.043),(1.9,-.217,.042),(1.87,-.322,.037),
                (1.762,-.427,.031),(1.552,-.491,.026),(1.431,-.545,.018),(1.307+.104*sin(j),-.605-.013*j,.002)''')
edit('            loft([navy,leather,leather,leather,leather],','''            # Heel, welt, toe cap and rising instep have separate outlines.
            loft([navy,navy,brass,leather,leather,leather,leather,leather],''')
edit('(.002,.089,.119,.233),(.02,.088,.121,.234),(.042,.089,.116,.219),\n                (.063,.078,.109,.209),(.096,.033,.096,.154),(.149,-.012,.087,.105)','''(.002,.084,.122,.235),(.012,.089,.127,.243),(.019,.089,.127,.243),
                (.023,.089,.124,.237),(.037,.089,.123,.232),(.056,.082,.118,.215),
                (.067,.041,.112,.173),(.099,.006,.098,.119),(.137,-.012,.087,.105)''')
edit('            joints.update({j:7*i', '''            for h in [.081,.099,.116]:
                loft([leather,"845035",leather],[(X,y+h+b,z+.004,r,r*1.29) for b,r in [
                    (-.009,.089),(-.001,.106),(.005,.103),(.012,.091)]],16,.034)
            joints.update({j:7*i''')
edit('            loft([brass,slate,slate,steel,slate]', '''            for h,r in [(.168,.102),(.259,.129),(.279,.128)]:
                loft([leather,"845035",leather],[(X,y+h+b,z-.021,r*w,r*w*1.22) for b,w in [
                    (-.009,.92),(-.006,1),(.005,1),(.009,.94)]],16)
                orb(brass,X+i*r*.76,y+h,z+.071,.014,.012,.015,6)
            if k=="warrior":
                loft([brass,"75818a","75818a",brass],[(X,y+h,z+d,r,w) for h,d,r,w in [
                    (.131,.083,.043,.016),(.142,.087,.068,.023),(.218,.104,.087,.032),
                    (.279,.109,.104,.034),(.287,.108,.102,.035)]],16)
            loft([brass,slate,slate,steel,slate]''')
edit('                v[j]=(round(X+(u-X)*cos(twist)', '''                if articulated:
                    u=X+(u-X)*(1.065+.064*sin(h*7))
                    t=min(1.,t*1.25)
                v[j]=(round(X+(u-X)*cos(twist)''')
edit('i*t*.048','i*t*(.079 if articulated else .048)')
edit('            panel(leather,[(-.338,.74+.05*j,.226,.031)','            panel(leather,[(-.338,.74+.05*j,.226,.012)')
edit('(-.191,.712+.05*j,.309,.031),\n                           (0,.68+.05*j,.339,.031),(.167,.635+.05*j,.314,.031),(.329,.579+.05*j,.256,.031)],.002,2.1)','''(-.191,.712+.05*j,.309,.012),
                           (0,.68+.05*j,.339,.012),(.167,.635+.05*j,.314,.012),(.329,.579+.05*j,.256,.012)],.002,2.1)''')
p.write_text(s)
