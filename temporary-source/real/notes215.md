## Swift pistol

[Compare all six poses](swift.html) · [Generated art reference](../../art/armory/references/swift-pistol.png) · [Gemini](handcheck215a.md) · [Claude](handcheck215b.md) · [Checks](verified215.log)

The default shooter begins with the Swift pistol in slot 4. The existing Meshy carbine, orb and staff are different models. This pistol uses a hand-authored Godot mesh and a new OpenAI image reference. Meshy was unavailable for this pass. The reference was not part of the review. Reviewers saw only the game renders.

- In round 212 the first tapered shape replaced the boxy red panels. [Gemini](handcheck212a.md) and [Claude](handcheck212b.md) flagged regular wood stripes and weak glove anatomy.
- In round 213 the raised backstrap, less regular grain and scene lighting helped. [Gemini](handcheck213a.md) preferred four views and tied two. [Claude](handcheck213b.md) preferred all six.
- In round 214 both [Gemini](handcheck214a.md) and [Claude](handcheck214b.md) preferred the new pistol in all six comparisons with the original. They saw a hard line on the glove. The wider evidence is in the independent [Gemini](p214a.md) and [Claude](p214b.md) reviews.
- Round 215 replaced that strip with a seam in the shader. The glove has staggered fingertips, a defined thumb joint and a raised palm. The game still owns the original aim, recoil and reload curves. The [pose harness](hand.gd) stages those states for the comparison. Stills alone cannot verify motion.

The final camera assembly has 9,438 vertices against the original 4,326. Both use one surface. The mesh for other views stops at the end of the pistol so the character rig supplies its own hands. The [shop sheet](../../ui/armory.webp) uses the round 214 carried mesh. Round 215 only changed the glove and its camera shader. Pixel checks found no changes to the other eight shop tiles and their baked shading remained byte-identical. These checks do not benchmark frame time.

All 18 native suites ran headlessly, including arsenal, movement, sound and graphics. The headless WebGL renderer used silent audio and logged an allocator warning on shutdown after the captures. The [earlier stereo checks](#sound-and-test-evidence) are unchanged.

### Lighting and other cameras

A separate diagnostic holds the camera still in the open field and toggles the sun. The same patch of metal averaged RGB (188, 177, 168) [with sun](remote215/lit.png) and (79, 84, 93) [without sun](remote215/ambient.png). This establishes that the model responds to scene light. The bridge and meadow poses in the gallery use different locations and should not be treated as an isolated lighting experiment. [Measurement](illumination.py)

Both the [hero view](remote215/hero.png) and [command view](remote215/army.png) showed the shooter. The rig reported that its visible mesh matched the slot 4 carried mesh in both [diagnostics](remote215.log). The weapon occupies very few pixels overhead. The six-pair review evaluates only first-person poses.

### Matched first-person scores

The reviewers saw the new model as A and the original as B. Both identified stronger material separation. The lighting responds in the controlled test, but both found the difference between the two normal gameplay locations subtle. Both flagged the glove in the centred pose. Gemini preferred the original for framing, 7 to 6. Claude preferred the new framing, 7 to 5.

| Pose | Gemini original → current | Claude original → current |
|---|---|---|
| Bridge | 3 → 5 | 3 → 4 |
| Open field | 3 → 5 | 3 → 4 |
| Turn | 3 → 6 | 3 → 4 |
| Aim | 2 → 4 | 3 → 3 |
| Reload | 3 → 5 | 3 → 4 |
| Firing | 3 → 6 | 3 → 4 |
