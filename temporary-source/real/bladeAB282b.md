# Mounted sword drill: A vs B

**Winner: A, by a narrow margin.** A's blade stays visible and follows a believable downward arc. In B, the blade can't be seen at 83 and 242 ms.

| | Pose authenticity | Continuity | Photo realism |
|---|---|---|---|
| **A** | 5 | 4 | 6 |
| **B** | 5 | 3 | 6 |

Both builds share the same problems. The rider's hips, legs and stirrups never move, so there's no weight shift or seat drive in either. The lighting and materials match, which is why the realism scores are equal.

**What to look for in each pair**

- **Idle:** The two frames are pixel-identical, so the baseline is clean.
- **Start (0 ms):** A doesn't change at all. B's horse head jumps up with ears pricked while the rider stays frozen. That's a pop at t=0, and it's a regression in B.
- **Wind (33 ms):** Both jump a long way from idle in one sample. A brings the sword up compactly beside the face. B lifts it high behind the right shoulder with the elbow raised, which is the more believable chamber. But B's blade tip moves about 170 px in 33 ms, so its jump is the bigger one.
- **Contact (83 ms):** A's blade is level just above the horse's withers and reins. It reads as a cut, but it clears the horse's neck only barely. B's torso twists away toward the shield and the blade disappears, probably hidden behind or clipping into the neck or shield. This is B's main regression.
- **Follow (242 ms):** A's blade drops along the horse's shoulder with the hand at the reins, a plausible follow-through. B looks almost the same as its contact frame: the blade is still missing and the torso still twisted, so the motion seems to stall.
- **Recover (542 ms):** Both return exactly to idle with no settling, overshoot or breath. In B the horse's head falls from raised to its idle height, adding a second pop.

**Fix priority:** For B, keep the blade visible and clear of the horse's neck and shield between 83 and 242 ms. For both builds, add an in-between before 33 ms and let the pelvis and stirrups take some of the swing's weight.
