**A vs B review: first-person and follow views look the same in both; only command view differs**

Scores are realism / which-unit-was-hit / reaction physics, out of 10.

**First person (firstreaction/firstfall)**
- A: 7 / 4 / 3
- B: 7 / 4 / 3
- Tie. I can't see any difference between the two revisions.
- Detail: in firstfall, the lion-shield soldier is still upright in front of the fire. No one is visibly falling.
- Occlusion: the gun, the robed wizard and the king cover about 40% of the frame.
- Clipping: the wizard's boot pokes out sideways through his robe in firstfall, and his staff head runs off the top edge.
- It matters to play: the first-person player can't tell who was hit.

**Follow (heroreaction/herofall)**
- A: 7 / 6 / 5
- B: 7 / 6 / 5
- Tie. The frames look identical.
- Detail: the rearing horse over the scorched ground in heroreaction is believable.
- Clipping: in herofall, the cross-tabard soldiers on the right blend into the fire and the horse. The far-right soldier is leaning into the horse's flank.
- No difference between A and B that affects play.

**Command (armyreaction/armyfall)**
- A: 6 / 4 / 3
- B: 6 / 5 / 3
- Detail: A shows two health bars stacked over the blast unit. B shows one bar, which turns orange in armyfall, so B is clearer about who was hit.
- B also drops the bar over the unit to the right of the blast. That's a small loss of information, but B's cleaner hit cue is the bigger gain.
- Physics: the units are too small to see any fall posture, so I can't score this above 3.

**Command HUD issues (both revisions)**
- Health bars are about 15 px wide and float loosely, so it's unclear which unit each belongs to.
- The dashed move path and the cyan selection rings run straight through the blast.
- The panel says "3 Soldiers – Marching" during combat.
- The objective "Send workers to a rich site 0/2" and the 00:00 timer stay on screen during the fight.
- Gold jumps from 156 to 165 between frames, which pulls attention away from the hit.
- A floating yellow marker near the top centre has no label.
- A unit is cut off at the bottom-left edge.

**Two priority improvements**
1. **Make the fall frame show an actual fall.** The struck unit should be clearly knocked down: a separate body on the ground, not blending into the fire or clipping into the horse. In first person, move the wizard and king aside (or fade them out) so the hit unit isn't hidden.
2. **Mark the struck unit clearly in command view.** Keep one health bar per unit, attached to it, and add a hit flash or outline. Hide the dashed path and selection rings inside the blast, and show the combat state instead of "Marching" and the unrelated objective.
