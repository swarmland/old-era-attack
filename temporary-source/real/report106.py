from pathlib import Path
import re
titles=['Camera and perspective','Weight and grounding','Hit feedback','Terrain and water','Spatial audio and footfalls','Construction','Impact marks','Atmosphere and lighting','Commands','Match ending']
a=[7,4,5,6,'Unknown',6,6,7,8,7]
b=[6,5,5,6,'Unknown',7,6,7,7,7]
issues=['Foreground scale','Hoof contact on slopes','Small reactions from overhead','Cliff texture and abrupt grass edge','Listen separately. Claude scored visible steps 4.','Soil around the foundation','Faint tracks','Haze and foreground light','Small resource text','Static backdrop']
rows=list(zip(titles,a,b,issues))
s=Path('index.html').read_text()
s=s[:s.index('<h2>Independent ratings')] + '''<h2>Independent ratings · Round 105</h2><p>The eight staged scenes use fixed positions. To see the movement changes in action, compare <a href="ranks.html">squad formations</a> and the <a href="cross.html?trial=105">road encounter</a>. First person, hero follow and overhead scored 5, 5.5 and 6.5 for Gemini and 5, 6 and 5 for Claude. Audio was checked separately.</p>
''' +s[s.index('<table><thead>'):]
s=s[:s.index('<tbody>')+7]+''.join('<tr>'+''.join(f'<td>{col}</td>' for col in row)+'</tr>' for row in rows)+s[s.index('</tbody>'):]
Path('index.html').write_text(s.replace('p100a.md','p105a.md').replace('p100b.md','p105b.md'))
summary=Path('intro106.md').read_text()+'''
At arrival the closest two unit centres were 0.66 m apart in the original and 2.30 m apart with the open flanks. Seven original pairs were closer than 1.65 m. No pair was that close at any of the three sample times in the final run. The nearest unit finished 2.65 m from the mage. These are sampled distances, not continuous collision tests.

'''+Path('read106.md').read_text()+'''
## All ten objectives

[Gemini review](p105a.md) · [Claude review](p105b.md) · [Staged scenes](index.html) · [Audio tests](final106/sound.log) · [Movement and stereo checks](#movement-audio-across-all-three-views)

The eight-scene test uses fixed troop positions. It includes the shadow changes in 105. The subsequent open flanks only apply to group orders with mounted units or siege engines. The scene comparisons use the same light and camera settings across versions, with some variation in animated detail.

| World realism | Gemini | Claude |
|---|---|---|
| First person | 5 | 5 |
| Hero follow | 5.5 | 6 |
| Command | 6.5 | 5 |

| Objective | Gemini | Claude | Remaining issue |
|---|---|---|---|
'''+''.join('| '+' | '.join(map(str,row))+' |\n' for row in rows)+'''
## Road encounter

[Compare cameras](cross.html?trial=105) · [Gemini](crosscheck105a.md) · [Claude](crosscheck105b.md) · [Simulation](crossview105.log)

The three infantry received a march order. Health at 0.55, 0.75 and 2.45 seconds matched the previous run for each camera. In the command trial the guard had 2.05 health at impact and was down by 2.45 seconds. The other two trials had the guard down at impact. The cameras do not all run the same hero under player control.

'''+Path('encounter105.md').read_text()+'''
## Test coverage

The headless native run passed 2,535 checks across 15 suites, including [motion](final106/motion.log), [render logic](final106/graphics.log), [command UI](final106/king_ui.log) and 73 sound checks. Native logs include a macOS certificate warning. Headless WebGL reported unsupported sample playback and a worker allocator warning on shutdown after the movement captures. The local gallery test decoded all 54 squad images and checked the slider, plus 848 image loads across the eight scenes. The image checks cannot rate motion smoothness or the quality of the audio mix.

## Earlier measurements

'''
old=Path('through100.md').read_text()
Path('results.md').write_text(summary+old[old.index('## Taking cover'):].replace('## All ten objectives','## Historical scores through round 100'))
