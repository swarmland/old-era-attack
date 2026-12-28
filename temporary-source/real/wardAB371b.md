# A/B review: sword-on-shield contact frames

I looked only at the twelve PNGs. Both builds use the same scene, camera, character poses and lighting. The only difference I can see is on the defender's red shield.

## First person (approach + guard)

| | Contact | Realism |
|---|---|---|
| A | 5 | 6 |
| B | 6 | 5 |

- **What I see in A:** The shield is turned almost edge-on, a narrow red sliver. Thin spark streaks sit at its left rim, right where the blade tip ends. You can tell the blade meets the shield, but it reads as a hit on the rim rather than a block with the shield's face.
- **What I see in B:** The shield is turned to face the attacker, so you see its full face. The blade tip ends at its left edge. The flash is a gold star in the middle of the shield face, away from the blade tip, so it reads more like a glowing emblem than sparks from the hit. This is a realism regression.
- **Pick:** B for contact, because the facing shield looks like a real block. A for realism.

## Hero follow (approach + guard)

| | Contact | Realism |
|---|---|---|
| A | 5 | 6 |
| B | 6 | 5 |

- **What I see in A:** The shield is angled away again. A spray of sparks fans out from the rim where the blade arrives, and the streaks look like they come from the impact point.
- **What I see in B:** The shield faces the blade squarely and the blade clearly ends at the shield. The star burst is flat and evenly lit, centred on the shield face, and looks pasted on.
- **Pick:** B for contact, A for realism.

## Army command (approach + guard)

| | Contact | Realism |
|---|---|---|
| A | unknown | 6 |
| B | unknown | 6 |

- **What I see:** The figures are about 15 pixels tall. Both builds show a similar small orange flash between the two soldiers. I can't tell the blade and shield apart at this size, and I see no visible difference between A and B.
- **Pick:** Tie.

## Stance, weight and feedback (both builds)

The poses are identical in A and B. The attacker's arm is fully extended, but the torso doesn't lean and the front knee doesn't bend. The defender stands straight, with no recoil, no backward lean of the shoulder and no shield pushed back. Nothing in the bodies shows that force was transferred, so the impact feels weightless in both builds. The only feedback is the flash itself. Shadows don't change between approach and guard.

## Regressions in B

1. The impact flash has moved from the point of contact to the middle of the shield face. It reads as a decal or emblem, not as sparks.
2. The flash is flat and evenly bright, with no streaks or falloff. It looks less photographic than A's streaks.

## Two recommended changes

1. **Keep B's facing shield, but spawn the sparks where the blade actually touches.** Make them a short spray of streaks that fly out from the surface, plus a brief scuff or dent on the shield. Don't draw a star on the shield face.
2. **Add weight to the contact frame.** Push the defender's shield arm back about 5–10°, bend their knees slightly and shift their torso back. Give the attacker's blade a small bounce off the shield and a forward lean. At army zoom, scale the flash up or show a brief outline so the hit can be read from far away.

## Overall

- **Contact:** B wins in the two close views because the facing shield makes a believable block.
- **Realism:** A wins because its sparks come from the point of contact.
- **Army view:** Tie, since contact can't be judged at that distance.
