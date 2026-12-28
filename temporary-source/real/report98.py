from pathlib import Path
from update_score import score
s=score(Path('through95.md').read_text(),98,'Visible falls and spell framing','5.5 / 6 / 7','5.5 / 6 / 6',['7 / 7','5 / 4','5 / 5','7 / 6','Unrated','7 / 7.5','6 / 6','7.5 / 7','8 / 7','7.5 / 7.5'])
intro="""The broad review remains below 8. Gemini and Claude gave first person 5.5 / 5.5, hero follow 6 / 6 and overhead 7 / 6. Both scored hit feedback 5 in the eight scenes. The hill is a static placement test. The orders scene shows a staged hit. A separate encounter tests actual simulated movement, falls and the response to a spell.

[Gemini](p98a.md) · [Claude](p98b.md) · [All ten objectives](#all-ten-objectives) · [Movement audio](#movement-audio-across-all-three-views) · [Simulated encounter](cross.html)

"""
s=s[:s.index('The eight-scene review remains')]+intro+Path('contact97.md').read_text()+'\n'+Path('contact99.md').read_text()+'\n'+s[s.index('## Follow camera and movement'):]
s=s.replace('8 / 7 in round 95.','8 / 7 in round 98.').replace('2,227 checks','2,253 checks').replace('motion 241','motion 252').replace('King UI 50','King UI 59').replace('map 169','map 175').replace('800 comparison','816 comparison').replace('contacts96.log','contacts100.log').replace('contacts96.gd','contacts100.gd').replace('pass96.log) and','pass98.log) and').replace('through93.md','through95.md')
Path('results.md').write_text(s)
