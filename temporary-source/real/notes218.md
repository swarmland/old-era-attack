## Summit and command combat

[Summit comparison](ridge.html) · [Command combat comparison](hit218.html) · [Verification](verified218.log)

The hill height, unit collision and simulation rules stayed fixed. The first trial unrolled rock coordinates along the grade, broke up the continuous fault and let patches of turf reach higher. The second trial changed the scale and contrast and rejected contact shadows on elevated parts of the lower leg. The third restored the original projection weights and rock scale, retained slope compensation and the shadow correction, and let broken paving follow patches of rubble. The shader changes use the existing textures and draw calls.

| Trial | A | B | Gemini | Claude |
|---|---|---|---|---|
| 216 | Original | Projection | [Three ties](gcheck216a.md) | [Three ties](gcheck216b.md) |
| 217 | Stronger relief | Original | [Three ties](gcheck217a.md) | [Original in first person and command, hero tie](gcheck217b.md) |
| 218 | Original | Road transition | [Three ties](gcheck218a.md) | [Three ties](gcheck218b.md) |

The [hoof sweep](footgrid216.log) sampled 15,552 placements from −4.30 to +4.47 cm. The [boot sweep](bootends216.log) sampled 10,368 placements from −4.39 to +4.08 cm. These measure the lowest point on each sole relative to the surface. They cannot establish that a pose convincingly carries weight. The tests used the same surface and rigs throughout the three trials.

The combat revision adds a wider spark trail and glint at distant command zoom, a team edge on grouped damage and a collision check using the entire caption. The underlying burst still has the same number of particles. The [earlier](commandfight217.log) and [updated](commandfight218.log) encounters match in simulation times, tracked health and effect counts at all nine samples. Shader animation follows render time, so the background can vary. Both reviewers called it a tie and gave both versions 7 for hit feedback. The two reviewers saw the staged group hit and three simulation frames. [Gemini](contact218a.md) · [Claude](contact218b.md)

[Earlier broad reviews 216 Gemini](p216a.md) · [216 Claude](p216b.md) · [217 Gemini](p217a.md) · [217 Claude](p217b.md)

## Sound and movement in round 218

The [headless stereo clip](march218.wav) alternates boots, grass hooves, road hooves, wading and distant hooves. The near grass and road hoof samples favoured opposite ears by 5.07 dB. The stronger channel fell 15.84 dB between 3 and 12 metres on grass. [Measurements](march218.txt) · [Recording setup](march218.gd) · [Level checks](check218.py)

The [three-view stagger replay](contacts142218.log) detected no steps during stagger and three subsequent contacts per unit. These checks measure timing, pan and distance falloff. A crowded battle mix still needs a listening assessment. The web renderer ran muted and logged a page allocator warning at shutdown after saving captures.
