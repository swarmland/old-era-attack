# Blind review of the two forest builds

**Scores (photographic plausibility):** A **5/10**, B **6/10**. Overall winner: **B**, by a small margin.

| Pair | Pick | Visible cue |
|---|---|---|
| First / lane | A (slight) | A's centre oaks spread wider, with a darker shaded underside. B's crowns are rounder, lollipop shapes that are lit evenly and look flatter. |
| First / wood | B | A has a hard brightness seam across the left trunk at about y≈540. B's trunk is continuous. A's crowns also break into stretched, flat leaf sheets with fir-like drooping fringes. |
| Hero / lane | B | B's right-hand crowns are more open, so you can see the trunk forks and branches and there is real depth between the trees. A reads as one dark solid blob. |
| Hero / wood | B (slight) | B's canopy varies more in light, and the soldier at the right is easier to see. Both builds have bare branch stubs sticking out of the crown at about (820–930, 215). |
| Army / lane | B | B's crowns have lit tops and the trunks and roots show underneath, so they read more clearly from above. A's crowns are spiky and murky. |
| Army / wood | Tie | Nearly identical. Shadows and placement match. |

**Regressions and artifacts**
- The seam on A's trunk in the first-person wood shot is a texture or LOD seam.
- In both builds, the floating branch stubs poke out of the canopies.
- In both builds, the pale star-shaped root flares look stamped on and don't blend into the grass. This is clearest in the top-down army shots.

**Repetition:** In both builds the same broadleaf model appears in mirrored pairs and clusters of three. Trunks are all the same pale grey, and crowns are about the same size. The two lanes show the same autumn trio.

**Gameplay obstructions**
- In the army/lane shot, the tree cluster at the bottom hides about 300px of the stone road and wall, where units could be hidden.
- In the hero/wood shot, the canopy partly covers an enemy at the right edge.
- In the first-person wood shot, the trees fill most of the frame and block the sightline.

**Two most effective changes**
1. **Rebuild the canopy shading.** Use smaller and more numerous leaf-card clusters with alpha-to-coverage, darken the inner crown with self-shadowing and ambient occlusion, and add light passing through the leaves at the edges. This would remove the flat-sheet and blob look in both builds.
2. **Fix how trees meet the ground, and add variety.** Blend the root flares into the terrain with a darker contact patch and grass growing over them. Randomise trunk colour, scale, lean and crown shape. Fade or cut away canopies that hide units or roads in the top-down cameras.
