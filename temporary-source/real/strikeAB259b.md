# Blind A/B review: spell impact (hit at 0.70 s, scar at 3.80 s)

| Pair | Pick | Impact score A / B | Realism score A / B | Visible clue |
|---|---|---|---|---|
| First-person hit | **B** | 6 / 7 | 6 / 5 | B's fireball is about 30% wider and covers the horse's forelegs. A's flames are thinner and you can see dark debris through them. B's fire is a flat, saturated orange blob. |
| Hero hit | **B** | 6 / 8 | 6 / 6 | B's fire reaches the horse's belly and throws ember flecks. A's burst is smaller and sootier, with greenish edges. |
| Army hit | **Tie (leaning B)** | 6 / 6 | 6 / 6 | B shows a few more flame tongues next to the damage numbers. At this zoom the difference is very small. |
| First-person scar | **B** | 6 / 7 | 6 / 7 | B has a taller, darker smoke column rising behind the trees. The ground scorch looks the same in both. |
| Hero scar | **B** | 6 / 7 | 7 / 6 | B has red-hot specks on the corpses and the scorched ground, plus a second wisp of smoke near the right-hand tree. A's char is cleaner and darker. |
| Army scar | **B** | 6 / 7 | 7 / 6 | B's crater has a scatter of red speckles. A's is a plain soot stain. |

**Overall:** B gives stronger impact feedback and leaves more visible marks. A looks slightly more photographic in the scar shots.

**Regressions in B**
- The fireball is an opaque, evenly orange sprite that hides the horse's legs. It has no internal brightness variation and no smoke at its edges.
- The red speckles at 3.80 s look like noise or confetti rather than cooling embers. Embers would be orange, would fade unevenly and would sit in cracks.

**Problems in both builds**
- The scorch is a flat dark decal: no crater depth, no lifted dirt, no flattened or burned grass. Grass blades go right through the burn area.
- The bodies lie in a stiff pile and don't sink into or disturb the ground.
- The burst barely lights up the nearby soldiers or the horse's flank.

**Two high-impact improvements**
1. **Make the impact physical:** add a ring of dust and dirt thrown outward for about 0.3 s, a brief strong flash of light that falls on nearby units and the ground, and grass bent or flattened away from the blast centre.
2. **Make the scar 3D:** give the crater surface depth (normal or height detail) with a charred, rough centre and a lighter ash rim. Replace the grass inside the radius with burnt stubble. Have the embers fade from orange to grey over a few seconds and cluster in low spots, not spread evenly.
