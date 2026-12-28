from pathlib import Path as P
s=P('endPage.py').read_text().replace('value="337">Firelight','value="338">Regicide · 338</option><option value="337">Firelight').replace("The player with the most combined kills and assists appears with their record.", "A hero who lands the winning blow on the king takes priority. Otherwise the player with the most combined kills and assists appears with their record.").replace("'honors',27","'honors',36").replace("'index',24","'index',32").replace('[334,336]','[334,336,337]')
exec(s[:s.index("s=P('verifyWave.py')")])
s=P('verifyEnd.py').read_text().replace('end=337','end=338').replace('final337','final338').replace('336,337','336,337,338').replace('(337,337,334)]','(337,337,334),(338,334,338)]')
P('verifyEnd338.py').write_text(s)
s=P('reportEnd.py').read_text().replace('337','338').replace('First portrait pass</option>','First portrait pass</option><option value="pass337">Firelight</option>').replace('endNotes','endNotes338')
P('reportEnd338.py').write_text(s)
s=P('endNotes.md').read_text().replace('Final revision','Second revision').replace('courtAB337b.md)','courtAB337b.md) · [Final revision, Gemini](courtAB338a.md) · [Final revision, Claude](courtAB338b.md)').replace('Neither comparison asks the reviewers to distinguish 336 from 337 directly.', 'For 338, A was 334 and B was 338. Each trial compares against the same original.').replace('Some sword tips extend beyond the left edge.', 'Both reviewers preferred the second revision in all three final shots. Some sword tips extended beyond the left edge.').replace('## Timing and sound','''The third revision records a hero who landed the decisive strike on the king. It prefers this hero over the takedown leader, turns the siege portrait toward the viewer, changes the colour of the fire, and replaces the outlined footer with a gradient. [Attribution tests](final338/protocol.log) check both teams and a match in which another hero leads in kills. [Review of 336 by Gemini](p336a.md) · [Claude](p336b.md) · [Review of 337 by Gemini](p337a.md) · [Claude](p337b.md).

## Timing and sound''')
a,b=s.split('## Timing and sound')
P('endNotes338.md').write_text(a+'## Timing and sound'+b.replace('337','338').replace('pointer-lock and readback','readback').replace('In a louder mono listening copy','In a louder mono listening copy of the same cues from [337](march337.wav)'))
