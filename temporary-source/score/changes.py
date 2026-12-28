p='music/compose.py'
s=open(p).read().replace('60,42,46,49,52,69,45,47,61','60,42,46,49,52,"reed",45,47,61').replace('REED: (-9,36),','').replace('WIRE:30, PIPE:4','WIRE:19, PIPE:4, REED:-10').replace('PIZZ: (37,62)','PIZZ: (23,62)').replace('HARP: (-34,73)','HARP: (-29,70)').replace('STRINGS: (23,49)','STRINGS: (15,49)').replace('CHOIR: (17,40)','CHOIR: (13,40)').replace('BRASS: (20,40)','BRASS: (20,33)')
s=s.replace('    "sea": [PIPE,HARP,PIPE,CELLO,PIPE,HARP, CELLO,PIPE,HARP,PIPE,CELLO,PIPE]', '    "sea": [REED,HARP,PIPE,CELLO,REED,HARP, CELLO,PIPE,HARP,REED,CELLO,PIPE]')
s=s.replace('    "den": [CELLO,REED,HORN,CELLO,REED,HORN, CELLO,LUTE,REED,HORN,CELLO,HORN]', '    "den": [CELLO,REED,HORN,CELLO,REED,HORN, CELLO,LUTE,REED,HORN,CELLO,HORN]')
s=s.replace('strength = 82 if i in (0,3) else 73','''strength = 82 if i in (0,3) else 73
        if bar%8 in (3,7) and i>=3:
            strength-=7
        if lead==WIRE:
            strength-=6''')
s=s.replace('note(lead,i,length+2.3,pitch,strength+13)','''note(lead,i,length+2.3,pitch,strength+13)''')
s=s.replace('note(48 if lead==STRINGS else lead,i,length-breath,pitch,strength)','''# A short upper neighbour leads back to the main note.
            if lead==PIPE and length>=3 and bar%4==1 and i==0:
                step=1 if key.lower() in "ea" and bar//16!=3 else 2
                note(PIPE,i,.29,pitch+step,strength-13)
                note(PIPE,i+.23,length-breath-.23,pitch,strength)
            else:
                note(48 if lead==STRINGS else lead,i,length-breath,pitch,strength)''')
s=s.replace('    if name=="den":','''    if name=="crown" and bar<8:
        # The horn answers the first four notes of the title on the lute.
        if bar in (1,3,5,7):
            note(HORN,0,2.8,third,61)
            note(HORN,3,2.7,fifth,56)
        if bar in (0,4):
            note(WIRE,5,5,root+24,46)
    if name=="den":''')
s=s.replace('if bar%4 in (1,2):','''if bar%8==7:
            note(CHOIR,3,2.8,root+12,46)
        if bar%4 in (1,2):''')
s=s.replace('note(WIRE,4,5,root+12,49)','''note(WIRE,4,5,root+12,49)
        if lead==HARP and bar%4 in (1,3):
            note(REED,1,2.8,fifth+12,58)
            note(REED,4,1.9,third+12,49)''')
s=s.replace('if lead!=LUTE:\n            note(LUTE,0','''if lead!=LUTE:
            note(LUTE,0''')
s=s.replace('    if wide and name in ("crown","vale") and lead!=CELLO:', '''    # A quiet answer beneath the end of the mainland phrases.
    if name=="vale" and lead!=PIPE and bar%8 in (6,7):
        note(PIPE,0,2.98,fifth+12,60)
        note(PIPE,3,2.35,third+12,54)
    if wide and name in ("crown","vale") and lead!=CELLO:''')
s=s.replace('for i in (2,5): note("seeds",i,.36,60,38)','''if bar%4!=3:
            note("seeds",2,.42,60,37)
            if bar%2: note("seeds",5,.33,60,32)''').replace('note("dum",0,3,41,56)','note("dum",0,3,41,62)').replace('note("tak",3,2,54,45)','note("tak",3,2,54,48)')
s=s.replace('note(TIMPANI,0,1.9,bass,86)','note(TIMPANI,0,1.9,bass,78)').replace('note("dum",0,3,38,81)','note("dum",0,3,38,87)')
s=s.replace('for i in (1,2,4,5): note("seeds",i,.42,60,56)','''for i in (1,2,4,5) if bar%2 else (2,5): note("seeds",i,.42,60,50)
    if bar%4==3:
        note(TIMPANI,0,2.5,bass,79)
        note(TIMPANI,4,1.3,bass+7,72)''')
s=s.replace('    orchestra=[]','    orchestra=[]\n    releases={}')
s=s.replace('            orchestra.append((frame,part,pitch,strength,pan,gain))\n            orchestra.append((frame+duration,part,pitch,0,pan,gain))','''            # A repeated harp key must release before its next attack.
            previous=releases.get((part,pitch))
            if previous and previous[0]>=frame:
                previous[0]=frame-1
            release=[frame+duration,part,pitch,0,pan,gain]
            releases[part,pitch]=release
            orchestra.append([frame,part,pitch,strength,pan,gain])
            orchestra.append(release)''')
open(p,'w').write(s)
