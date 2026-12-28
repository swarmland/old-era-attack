# Fire-spell impact check: A vs B

**Overall: B wins, but only by a little.** The two builds look nearly the same. Both share the same core problems.

## First person: **B** (A 5/10, B 6/10)
- **At 1.25 s:** A's thrown clods are big, saturated orange-glowing slabs. They look like lava rocks lying on top of the ground. B uses the same shapes but the glow is darker and patchier, so they read more like smouldering turf.
- **At 3.2 s:** both have cooled to brown clods. The large slab in front of the bodies is about the size of a horse's barrel, which is far too big for turf thrown by a spell. The scorch is a flat, darkened decal with no crater, rim or thrown soil lip. Green grass tufts still poke into the left edge of the scar in both builds.

## Hero follow: **B** (A 5/10, B 6.5/10)
- **At 1.25 s:** same clod layout in both. A's ember slabs look like bright, clean orange plates. B's are darker and speckled, so they sit into the burn better.
- **At 3.2 s:** this is the clearest difference. A's clods turn salmon/terracotta and look like broken brick. B's are a charred grey-brown that fits burnt soil. In both, the scar is a flat stain under the bodies. Nothing looks dug out, and the small chips scattered on the dirt road look like they were placed there rather than thrown.

## Overhead: **Tie, leaning B** (A 6/10, B 6.5/10)
- **At 1.25 s:** B has finer ember speckle where A has larger orange chunks. Both splatter shapes are believable from this height.
- **At 3.2 s:** the scars are close to identical: a dark, soft-edged blot with brown debris. B is very slightly darker. At this zoom you can't see the missing depth.

I didn't see any clear floating pieces or new regressions. HUD, poses and camera framing were identical between builds and didn't affect the scores.

## Top two fixes
1. **Shrink and multiply the debris, and use natural colours.** Clods should be about a quarter of their current size, with many more small chips spread out by distance from the impact. Fade them from ember to dark char or soil colour instead of terracotta or bright orange.
2. **Give the scar real depth.** Add a shallow bowl with a raised, broken soil rim (via a height or normal offset or a parallax decal). Also flatten or burn the grass blades inside the scar so green tufts don't poke through the burnt area.
