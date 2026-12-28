**Pair Scores (Weight/Contact | Photographic Realism | Choice)**

1. **firstcrest** — Weight A:6, B:6; Realism A:6, B:6; **Tie**
   Infantry boots and horse hooves share identical rock/grass contact and soft shadows. Only idle shield/torso poses (rightmost soldier, third rider) and grass sway differ.

2. **herocrest** — Weight A:5, B:5; Realism A:6, B:6; **Tie**
   Left blue horses pitch rigidly (~30°) to the steep slope with backward-tilted riders and slightly pony-small scale versus infantry; right red horses sit flatter. Only shield angles vary.

3. **armycrest** — Weight A:7, B:7; Realism A:7, B:7; **Tie**
   Overhead legibility is strong in both: red/blue colors, center hero, and crisp shadows separate cleanly from the rocky mound, though the stone wall meets the dirt abruptly.

4. **herobank** — Weight A:6, B:6; Realism A:7, B:7; **Tie**
   Foreground boots and blue horse hooves anchor cleanly on dirt with clear shadows, while right red horses perch stiffly on rock. Only idle shield rotations differ.

5. **firstmarch** — Weight A:3, B:3; Realism A:5, B:5; **Tie**
   The rightmost soldier visibly floats above the dirt crest with distant mountains beneath his boots, and shield arms hold stiffly horizontal; only minor pauldron lighting and foliage shift.

6. **heromarch** — Weight A:5, B:5; Realism A:6, B:6; **Tie**
   Open-dirt hoof shadows read well, but the front chestnut horse clips into the center hero and the lead horse presses into the boulder; only stride-frame offsets differ.

**Regression:** Neither build regresses or visibly improves beyond normal pose-frame, lighting, and vegetation fluctuations.

**Top Two Changes:**
1. **Fix crest grounding and collisions:** Stop convex-ridge floating (`firstmarch`), strengthen boot/hoof contact shadows on rock, and separate cavalry from the hero and boulders (`heromarch`).
2. **Improve horse slope posture and scale:** Blend steep horse pitch with leg IK, keep riders upright, and slightly enlarge horses relative to infantry.
