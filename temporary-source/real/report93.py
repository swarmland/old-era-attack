from pathlib import Path
from update_score import score
gem='5 / 5.5 / 6.5'
cla='5.5 / 6 / 5'
vals=['7 / 6','4 / 4','5 / 5','5 / 6','Unrated','7.5 / 7','7 / 5','6.5 / 7','7.5 / 7','7 / 8']
intro="""Round 93 remains below the target. Across eight scenes Gemini and Claude scored first person 5 / 5.5, hero follow 5.5 / 6 and overhead 6.5 / 5. Both rated grounding 4 and hit feedback 5. Both preferred the new summit in every view in a separate blind comparison. Their scores for visible footing on the hill were unchanged.

[Staged Gemini](p93a.md) · [Staged Claude](p93b.md) · [Summit comparison](summit.html) · [All ten objectives](#all-ten-objectives) · [Movement audio](#movement-audio-across-all-three-views) · [Encounter comparison](cross.html)"""
s=score(Path('through83.md').read_text(),93,'Summit shading and stance',gem,cla,vals)
s=s[:s.index('Round 83 remains below')]+intro+'\n\n'+Path('summit93.md').read_text()+'\n'+s[s.index('## Five captures'):]
s=s.replace('8.5 / 7 in round 83.','8 / 6 in round 93.').replace('2,181 checks. Graphics had 615','2,209 checks. Graphics had 637').replace('motion 222','motion 228').replace('768 comparison','784 comparison').replace('contacts83.log','contacts93.log').replace('contacts83.gd','contacts93.gd').replace('pass83.log','pass93.log').replace('through78.md','through83.md').replace('The native test skins the boot and hoof vertices on the GPU model using the bone transforms and vertex weights on the CPU.', 'The native test reconstructs the animated boot and hoof surfaces from the mesh, bone transforms and vertex weights.')
Path('results.md').write_text(s)
