from pathlib import Path
from update_score import score
s=score(Path('through93.md').read_text(),95,'Lower follow lens and mount variations','5 / 5.5 / 6','5 / 6 / 6',['6.5 / 6','4.5 / 4','4.5 / 3','5.5 / 5','Unrated','6 / 7','6 / 5','6.5 / 6','7.5 / 7','7.5 / 7'])
intro="""The eight-scene review remains below 8. Gemini and Claude gave first person 5 / 5, hero follow 5.5 / 6 and overhead 6 / 6. The weakest scores were hit feedback at 4.5 / 3 and visible weight at 4.5 / 4. Both reviews identify crowded troops in the overhead view. Audio remains separate.

[Gemini](p95a.md) · [Claude](p95b.md) · [All ten objectives](#all-ten-objectives) · [Movement audio](#movement-audio-across-all-three-views) · [Encounter comparison](cross.html)

## Follow camera and movement

[Compare the eight scenes](index.html) · [Blind camera review by Gemini](framecheck95a.md) · [Blind camera review by Claude](framecheck95b.md)

Reviewers received six stills in pairs. A was round 93, B was 95. The game positions stayed fixed. The closer lens goes from 44° to 38° and the angle down from 30.5° to 23.5°. The framing also moves the hero slightly lower in the image. The new shadow and pose changes are present in B.

CAMERA_VERDICT

### One step wider

The first camera test found the centre of remote inspection had drifted more than two metres from the selected point. The framing offset now fades entirely when leaving follow mode. The [motion check](zoom96/motion.log) measures a standing hero at 24.7% of the screen height, with head and feet at 44.5% and 69.2% from the top. The coverage test now targets 24–29% for the new framing, replacing the prior 14–24% range.

One wheel step out returns to 30.5°. The [input test](zoom96/map.log) measured an increase in visible ground toward the camera from 3.26 to 4.79 metres, and the horizontal distance at mid-screen from the hero to the right edge rose from 4.93 to 6.13 metres. It checks all four corner rays and visible ground bounds at 28 zoom settings. The culling region follows the camera's north-facing view and retains an 86 metre buffer behind the camera.

| Scene | Close | One wheel step out |
|---|---|---|
| Bridge | [Close](zoomframes96/hero.png) | [Wider](zoomframes96/hero_wide.png) |
| Building | [Close](zoomframes96/site.png) | [Wider](zoomframes96/site_wide.png) |
| Summit | [Close](zoomframes96/battle.png) | [Wider](zoomframes96/battle_wide.png) |

The [six-frame check](zoomframes96.log) uses a wheel event and 30 camera and world updates per scene. It follows the visual ratings. The [repeat gameplay run](pass96.log) checks culling and inspection changes before the wheel adjustment. The [per-pixel comparison](repeat96.log) lists mean absolute RGB error on a 0–255 scale and the percentage of pixels whose average channel difference exceeds 20. The frames vary with foliage, water and lighting.

### Resting horses

[Compare stances](summit.html?round=94&view=hero) · [Gemini](gradecheck94a.md) · [Claude](gradecheck94b.md)

In round 94 both reviewers called all three summit views a tie against 93. A shows 94 and B shows 93. Mounts vary which foreleg leads and turn their head and neck. Infantry and riders vary upper-body weight shifts. Ground shadows are tighter. The [motion sweep](zoom96/motion.log) covers three leads across 2,880 static hoof placements. None exceeded 5 cm of clearance or penetration. This measures placement only. Neither reviewer saw a gain in grounding.

"""
s=s[:s.index('Round 93 remains below')]+intro+s[s.index('## Summit comparison'):]
s=s.replace('8 / 6 in round 93.','8 / 7 in round 95.').replace('2,209 checks','2,227 checks').replace('motion 228','motion 241').replace('map 164','map 169').replace('784 comparison','800 comparison').replace('contacts93.log','contacts96.log').replace('contacts93.gd','contacts96.gd').replace('pass93.log) and','pass96.log) and').replace('through83.md','through93.md')
s=s.replace('CAMERA_VERDICT',Path('framing95.md').read_text().strip())
Path('results.md').write_text(s)
