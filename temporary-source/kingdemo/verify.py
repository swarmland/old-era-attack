from pathlib import Path
p=Path('check.cjs')
s=p.read_text().replace("v.muted=true;await v.play();","""v.muted=true;await v.play();
const cc=v.textTracks[0];cc.mode='hidden';
""").replace("return [v.duration","if(!cc.cues || cc.cues.length!==15) throw Error('Missing captions'); return [v.duration")
p.write_text(s)
