# Blind review of builds A and B: skirmish impact and aftermath

## Scores (1–10)

| Aspect | A | B | Pick |
|---|---|---|---|
| Hit feedback | 6 | 6 | Tie |
| Damage label readability | 4 | 8 | **B** |
| Impact marks | 6 | 7 | **B** |
| Photographic realism of the world | 7 | 7 | Tie |

## Exact damage text
- **A:** `-62 ×3` and `-49 ×3`. The white text floats over the grass with no backing.
- **B:** `-62 each` / `3 units` and `-49 each` / `3 units`, in dark boxed labels.

Both builds say the same thing: six Ember (red-bar) cavalry were hit. Three took 62 each (186 total) and three took 49 each (147 total), so 333 damage in all. B states this outright. In A, "×3" could be read as a multiplier or as a number of hits.

## What changes on the ground
- **At 1 s (after):** a burst of dirt and clods where the hit landed. A's is a sooty black smudge. B's is torn earth with orange ember flecks.
- **At 5 s:** A has a black, charred blast-scar with scattered debris. B has a softer, brown patch of churned soil.
- **At 12 s:** A's scar is still dark and clear. B's has faded to light brown with a few clods.
- **At 25 s:** the mark is completely gone in both builds and the grass looks untouched.

## One clue per pair
- **Orders:** B has boxed labels with "each / 3 units"; A has bare "×3" text.
- **After:** A's burst is black soot; B's has orange ember sparks.
- **5 s:** A shows a charcoal-black scar; B shows brown, churned earth.
- **12 s:** A's scar stays dark; B's has faded and looks washed out.
- **25 s:** no difference I can see. Both are clean.

## Regressions
- **B:** the scar loses contrast faster, so by 12 s it is weak as a "fight happened here" marker. The two label boxes also sit close together above the rock and cover more of the battlefield.
- **A:** the floating text has low contrast against the sunlit grass, and "×3" is ambiguous. The black scar looks like a stamped decal rather than ground that was actually disturbed.
- **Both:** the sudden, complete clean-up by 25 s breaks the sense of a persistent world. Hit feedback at impact is the same in both: an orange flash over the enemy, with no per-unit reaction you can read.

## Two priority art fixes
1. **Make the ground scar last and fade in layers.** Keep B's natural brown churned earth, add hoofprints and flattened or scuffed grass, and fade it slowly toward a faint trampled tint instead of erasing it. Some of A's darker contrast should stay through about 12 s.
2. **Attach damage to the units that took it.** Give each hit unit a brief red flash or recoil, and connect B's boxed labels to their group with a short leader line. Stack the labels so they don't overlap each other or the terrain props.
