## A vs B: staged melee duel, three cameras

**Overall:** A and B are almost pixel-identical in every view. The only difference I could see is in the first-person recoil frame, so I'm calling it a tie, with B possibly a hair ahead.

### First person (staff bearer in front, pistol in hand)
- **Load:** The two frames are identical. The attacker is stepping in with the sword raised high, and the defender holds a red lion shield.
- **Contact:** Both show the attacker squared up, his arm thrust toward the shield, and a small orange-white spark on the left edge of the shield. B's spark burst looks very slightly more star-shaped. That's barely noticeable.
- **Recoil:** In both, the pair has shifted to the right and the defender has turned his shoulders away, which reads as a flinch. Gold streak sparks are scattered between them. In B, a thin straight blade is clearly drawn from the attacker's hand to the shield, so the weapon path reads at contact distance. In A the blade is hard to make out, and the sparks look like they're floating with nothing causing them.
- **Scores:** Hit feedback A 6, B 6.5. Realism A 7, B 7. **B wins narrowly.**

### Hero follow (raised three-quarter view)
- **Load and contact:** Identical. There's a bright flash on the shield face and a thin blade line reaching it.
- **Recoil:** Both show the pair pushed right, the defender's torso twisted away, and yellow spark streaks fanning below the shield. The blade line looks the same in both.
- **Scores:** Hit feedback A 6, B 6. Realism A 7, B 7. **Tie.**

### Overhead
- At this scale both figures are about 30 pixels tall. At contact there's a faint warm speck on the defender in both. At recoil both are clustered closer together with a dark blade line between them. No sparks are readable in either.
- **Scores:** Hit feedback A 3, B 3. Realism A 7, B 7. **Tie.**

### Shared issues (in both, so not regressions)
- The sparks are small and few, so they read better as a flicker than as a metal-on-metal hit.
- I see no dust, no bend in the shield and no visible camera kick.
- In the overhead view the hit can't be read at all.
- The attacker's sword is so thin that its path is often unclear.

### Regressions
None visible in B compared with A. The terrain, lighting, characters and positions all match.
