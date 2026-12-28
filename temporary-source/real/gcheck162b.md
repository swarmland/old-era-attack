I viewed only the 12 PNGs. **I couldn't see any difference between A and B in 11 of the 12 pairs.** The only one I noticed is hero/bank: in B the near mound has brighter, blotchy patches of lit stone, where A's is smoother tan. So each camera gets the same score for both builds.

| Camera | Weight/grounding | Terrain | Realism | Preference |
|---|---|---|---|---|
| First person | A 6 / B 6 | A 5 / B 5 | A 5 / B 5 | Tie |
| Hero follow | A 5 / B 5 | A 6 / B 6 | A 5 / B 5 | Tie (B's patches don't change the score) |
| Overhead | A 3 / B 3 | A 4 / B 4 | A 5 / B 5 | Tie |

**First person**
- Crest: the troops' feet step down the slope plausibly. But the rock texture is smeared into streaks at lower right, and the troops cast no shadows where they touch the rock.
- Bank: the soldiers stand on a smooth, bald dome against the sky. The mountain backdrop is soft and low-detail.
- Occlusion: the pistol hides the lower-right of both shots. The top row of troops is cut off at the top of the frame (crest), and soldiers hide most of the horses.

**Hero follow**
- Crest: the 4×4 grid reads well. Horses and soldiers cast shadows on the rock, and the rock outcrops look believable.
- Bank: the formation is squashed together. The orange, white and bay horses overlap each other and the hero. A foot soldier on the left stands right on the edge of the mound.
- Occlusion: in bank, horses hide several soldiers and the red-haired hero. In crest, the hero blocks the middle column.

**Overhead command**
- Crest: the grid is clear, with short shadows. But the cobbled wall runs straight into the mound and stops abruptly.
- Bank: all 16 units collapse into one cluster that looks stretched upward into streaks, near the rock pile. The bigger dome has stretched, ring-shaped rock texture and covers part of the wall and road.
- Occlusion: in bank, the troops hide each other completely, so you can't count them.

**Two most important improvements**
1. **Fix the formation at the bank position.** Keep the grid spacing, place each unit on the ground separately so models don't overlap, and add shadows where feet and hooves touch the ground. The worst cases are the overhead and hero-follow bank shots.
2. **Fix the terrain on steep slopes.** Stop the texture smearing on the mound (triplanar mapping is one fix), break up the smooth dome shape, and blend the mound into the wall and road instead of having it cut through them.
