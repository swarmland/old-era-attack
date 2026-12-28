# Fire impact on the cobbled road: A vs B

**Overall: A wins.** In the cold shots, B's crater turns into a raised flat disc, and that's the regression to fix first.

### First person: **A, 7/10 vs B, 5.5/10**
- **Hot:** A shows a dark pit with chunky, chipped slabs and scattered chips that look like they're sitting on the dirt. B's embers read as a flat lit patch painted onto the road with the slabs lying flat, and there are fewer chips.
- **Cold:** A keeps a dark hollow next to the staff and broken slabs at its edge. B's lifted slabs look more stacked than blown out, the centre has no clear depth, and the chips nearer the camera have mostly gone.

### Hero-follow: **A, 6.5/10 vs B, 4/10**
- **Hot:** A has a sunken ember bowl with an outer edge, broken slabs pushed outward and chips spread unevenly. B's embers glow more strongly but sit on a flat surface with no bowl.
- **Cold:** A's crater has a real dip with cracks running out from the centre. It's let down by a perfectly round, sharp edge that looks stamped on. **B regresses badly here:** the crater shows as a smooth grey raised disc with pebbles lying on top, like a lid. In both builds the slab at the front (about 885,625) is too big compared with the road stones.

### Overhead: **A, 6/10 vs B, 4.5/10**
- **Hot:** Both have the same scorch area. A's slabs and dark holes break up the road edge. B is mostly an ember texture.
- **Cold:** A shows a crater with cracks, but the dark holes form an evenly spaced ring around it, which looks procedural. B again shows a light grey raised disc in the middle of the road, which goes against the scorch around it.

**Unchanged in both builds and not scored:** the HUD, the character poses and the camera framing all look the same.

### Top two fixes
1. **Fix B's cold crater so it sits below the road surface.** Its normals or height are flipped, or it's using a cap mesh. It should darken towards the centre, keep inner shadow and soot, and have rubble *inside* the bowl, not resting on a raised plate.
2. **Break up the crater shapes in both builds.** Make the edge irregular and let it follow the cobble joints. Spread the holes and chips unevenly instead of in a perfect ring, with more of them in the direction they were thrown. Cap fragment size at about one cobble.
