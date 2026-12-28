**Per-pair scores (A / B)**

**First bend: A 6 / B 5. Prefer A.**
A has crisp ripple normals, bright specular streaks, a blue-grey sky reflection, and a riverbed you can see in the near field. B is teal and soft, with blurry normals and weaker reflection. Its right bank has a continuous rope-like foam band. Dark angular quads sit near the bottom-left (about 120,630, 185,590 and 300,640), and the far-left channel reads as a flat dark slab.

**Hero bend: A 5 / B 6. Prefer B.**
A's water is bright, flat cyan-blue, with sparse foam and weak contact at the banks. B has a believable deep-to-shallow colour change and foam where the water meets rocks, lily pads and the hero's feet. Its sky reflection is weaker, and the foam strips are the same width along both banks.

**Army bend: A 5 / B 5. Tie.**
A's foam sits around the stepping stones, but the surface looks opaque grey-blue. B has better darkening in deeper water, but both banks are traced by an even white outline, which looks drawn on. B's small pool at top-left is oversaturated cyan.

**First pool: A 6 / B 3. Prefer A.**
A is dark and deep, with a visible statue/sky reflection and ripple normals. B is bright swimming-pool cyan, with almost no reflection and a visible diagonal crosshatch tiling pattern. Grass blades poke up across the whole water surface. There's no foam or soft edge where the water meets rock in either build.

**First ford: A 6 / B 4. Prefer A.**
Between the stones, A shows white broken water with blue showing through, and its left pool picks up the sky. In B, the gaps between stones are smooth green, gel-like and mostly without foam. B's left shore foam is acceptable.

**Army ford: A 5 / B 4. Prefer A.**
A's foam gathers at the stones, where obstructions would cause it. B outlines the whole channel in foam of equal width and its pool is oversaturated cyan. B's centre does read as deeper.

**Artifacts / regressions in B**
- Grass blades show through or poke out of the pool water.
- A tiling grid pattern is visible in the pool.
- Dark quads appear in the first-person bend view.
- The whole look shifts to teal, and sky/scene reflection is lost.
- Foam bands are the same width everywhere and form an outline.

These are only differences between stills. I'm not inferring motion from them.

**Top two fixes**
1. **Bring back A's reflection and surface detail, keep B's depth colouring.** Restore Fresnel sky/scene reflection and A-level normal-map detail. Keep B's darkening in deep water, but limit teal saturation in shallow water, especially in the pool.
2. **Make foam and shore contact physically driven.** Base foam on depth, the distance to obstacles and noise breakup, instead of a fixed-width outline. Also clear the vegetation out of the pool, hide the tiling pattern and remove the dark quads.
