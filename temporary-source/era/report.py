import re
from statistics import median
from pathlib import Path
import sys
def load(path):
    lines = path.read_text()
    assert 'ERROR:' not in lines and 'Program linking failed' not in lines, path
    rows = {}
    for key in ['Wizard','Army']:
        s = lines.split(key+' frame mean ')[1].split('Old Era Attack')[0]
        ms = [float(x) for x in re.findall(r'([.0-9]+) ms', s)]
        draws,triangles = re.search(r'Median draws ([.0-9]+) primitives ([.0-9]+)',s).groups()
        tier,switches,mem = re.search(r'Tier (\d+) switches (\d+) VRAM MB ([.0-9]+)',s).groups()
        state = re.search(r'State (\d+)',s).group(1)
        assert int(switches)==0 and int(tier)==(3 if 'ultra' in path.name else 0),path
        rows[key] = [*ms[:3],float(draws),float(triangles),float(mem),state,*ms[6:]]
    return rows
base=Path(__file__).parent
stages=sys.argv[1:] or ['before','after']
for mode in ['fixed','pan','muster']:
    for key in ['Wizard','Army']:
        if mode=='muster' and key=='Wizard': continue
        states=set()
        for tier in ['ultra','potato']:
            for stage in stages:
                samples = [load(p)[key] for p in (base/stage).glob(f'{mode}-{tier}*.log')]
                assert len(samples)==(1 if mode=='muster' else 3)
                states.update(s[6] for s in samples)
                row = [median(x) for x in zip(*samples) if isinstance(x[0],float)]
                print(f'{mode:7} {key:7} {tier:6} {stage:8}', ' '.join(f'{x:.2f}' for x in row[:3]), *(round(x) for x in row[3:6]), ' '.join(f'{x:.2f}' for x in row[6:]))
        assert len(states)==1,(mode,key,states)
