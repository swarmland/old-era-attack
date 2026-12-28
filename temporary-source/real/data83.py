from pathlib import Path
gem='5 / 6 / 6'
cla='5.5 / 6 / 6'
ui='8.5 / 7'
vals=['7 / 6','5 / 5','6 / 4','6 / 6','Unrated','8 / 7','7 / 4','7 / 6.5','8 / 7','8 / 7']
intro="""Round 83 remains below the target. In the eight staged scenes, first person scored 5 / 5.5, hero follow 6 / 6 and overhead 6 / 6. Both reviewers rated grounding 5, pointing to the summit. Gemini rated construction, commands and match ending 8. Claude gave each 7. The [audio checks](#movement-audio-across-all-three-views) are separate from visual ratings.

[Staged review by Gemini](p83a.md) · [Staged review by Claude](p83b.md) · [All ten objectives](#all-ten-objectives) · [Encounter comparison](cross.html)"""
rows=Path('rows83.md').read_text()
