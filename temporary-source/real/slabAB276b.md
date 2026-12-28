# Paving review: Build A vs Build B

I looked at all 12 images. **Hero-wood can't be scored:** both A and B show only the battlements, with no paving in view, and the two images look the same. That camera needs to be re-captured.

| Pair | A | B | Pick | Visible cue |
|---|---|---|---|---|
| First-lane | 4 | 6 | **B** | A's foreground stones are evenly spaced squares with hard edges and a blotchy, marble-like texture, so they look pasted on. B's stones vary in shape and size, look worn, and blend into the dirt. |
| First-wood | 5 | 6 | **B** | A's grid of rounded stones with salt-and-pepper speckle repeats obviously. B's larger, uneven flagstones (bottom-left) fit a castle yard better, though their surface looks a little smeared and wet. |
| Hero-lane | 5 | 6 | **B** | A's strip has rows of identical rounded stones with a hard edge, and stray loose stones scattered beside it. B's edges thin out into the soil more believably, but its stones are too pale. |
| Hero-wood | – | – | tie | No paving visible. |
| Army-lane | 5 | 5.5 | **B** (narrowly) | A reads as a separate band laid on top of the ground. B's left end fades into the dirt, but it is mushier and harder to read from top-down. |
| Army-wood | 5 | 6 | **B** | A's small, dense stones tile visibly across the yard. B's larger flagstones are a better scale, but stones that are too close in tone flatten the depth. |

**Regressions in B:** joints are shallower, contrast is lower, and stones look washed out (hero-lane) or smeared (first-wood). B fixed shape and how the paving meets the ground, but lost depth.

**Repetition:** A repeats the same speckle on every stone and lays stones in an even grid. B's repetition is much less noticeable.

**Gameplay:** the paving doesn't block anything. The first-person weapon covers part of the foreground paving in the first-person shots, but that's expected.

**Two most effective changes:**
1. **Keep B's uneven stone shapes and add depth back.** Give each stone a small height or bevel with ambient occlusion (shadowing) in the joints. Fill the joints with darker grit, and let soil and moss creep into the outer edges of the paving.
2. **Make stones vary from one another in colour and shine.** Replace the fine speckle with larger, softer grain, and add broad dirt and wear patches across the yard. This breaks up tiling, especially in the army-wood yard.
