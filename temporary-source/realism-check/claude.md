I opened all seven images. My ratings are based only on still frames.

**Proof of viewing**
- **demo8:** The middle panel has a cyan ring with a diamond on a cobblestone road, and a yellow cursor ring below it. The shop panel lists "Star rifle" at 360 gold.
- **demo22:** A "Victory · Tide · Regicide" screen at 00:48. Grove King has 1 death and the panel reads "King down".
- **demo47:** A cavalry clash on grass crossed by dirt cart tracks, with a foamy rocky coastline at bottom-right.
- **demo72:** A lightning ring surrounds a rock-and-snow mound whose texture is visibly smeared.
- **work:** Four stages of one building: scaffold with ladder, open roof, chimney still in scaffold, then a finished slate roof with a teal flag.
- **land:** A first-person pistol in a brown glove with a cyan orb, aimed at a treant. Another view looks straight down on a river with a stone bridge and lanterns.
- **studies:** Shallow water with sun glints. A second water patch ends in a hard polygon edge against a grey void. A crowned king in ermine, and a hooded druid with ivy in his beard.

**Photographic plausibility (1–10)**
- **First person (land, top-left and bottom-right): 3.** The tree bark and dappled shadows are believable. The pistol is toy-like, the grass tiles visibly, and there's a hard fog band where the grass meets the treeline.
- **Following hero (demo72, land top-right, demo8 right panel): 2.** The slope texture is stretched, models pass through each other, and the screen is crowded with UI.
- **Overhead command (demo47, land bottom-left, demo8 middle): 3.** The river and coast read well from above, but units are stacked blobs and the buildings look like toys.
- The isolated studies portraits score about 7–8 and the top-left water about 6. They're far more realistic than the in-game models, so the styles don't match.

**Game-feel goals**
1. **Camera and perspective:** Partly met. All three views are readable, but the first-person horizon has that fog seam.
2. **Movement weight and grounding:** Weak in stills. In demo72 the horses overlap, and demo47 has few contact shadows. How motion feels is unverified.
3. **Hit feedback:** demo47 shows yellow tracers and an orange flash. In demo72 the stacked "TAUNT" labels can't be read. Timing is unverified.
4. **Terrain and water interaction:** Shore foam (demo47) and stepping stones (land) are present. I saw no wakes, wet edges or splashes. The grey void in studies is a test-scene setting, not a bug.
5. **Spatial sound and footfalls:** Unverified (no audio).
6. **Construction progression:** Clearly shown in work across four stages. There are no workers, material piles or disturbed ground, and the proxy lighting rules out a lighting judgment.
7. **Persistent impact marks:** Not seen. The cart tracks are painted terrain, and there's no scorch mark under the demo72 lightning. Unverified.
8. **Atmospheric lighting and effects:** land top-left has haze and dappled light. The demo72 lightning rings look like interface graphics, not physical light.
9. **Command feedback:** Strong and readable (demo8 and demo47 rings, unit counts, order bar).
10. **Match ending:** The demo22 scoreboard is clear. The in-world killing of the king isn't shown, so that's unverified.

**Readability vs realism**
Rings, health bars, icons and TAUNT labels make the game easier to read and lower photo realism. That trade is acceptable. The real caps on realism are the stylized building textures and the gap in model quality between the studies and the game.

**Top five changes by likely visual impact**
1. **Fix stretched slope textures (demo72, centre of the mound).** Use projection mapping that doesn't stretch on steep slopes, with consistent texture density.
   *Test:* Overlay a checker texture at the same camera. No stretch beyond 2:1.
2. **Ground units and separate crowds (demo47 central cavalry blob, demo72 horses).** Add contact shadows and ambient occlusion, plus rules that stop units overlapping.
   *Test:* In a 50-unit clash, 0 units visibly overlapping in 20 sampled frames.
3. **Fix the horizon and atmosphere (land bottom-right, grass meeting the fogged treeline).** Use distance-based height fog, fade grass detail with distance, and add depth to the mountain backdrop.
   *Test:* Five viewers blind-rate matched game and real photos. Target +2 points.
4. **Add persistent impact marks (demo72 ring area, demo47 battle line).** Scorch marks and churned turf that stay after hits.
   *Test:* Screenshot 0s, 10s and 60s after an ability. The marks should still be visible at 60s.
5. **Make buildings look weathered and sit in the ground (work, bottom-right finished house).** Add grime and wear to the textures, roughness variation, and blend the foundation into the terrain. Leave the final lighting call until production lighting is in, since this study uses proxy lighting.
   *Test:* Under final lighting, check a greyscale value view and confirm there's no visible floating seam at the base.

Overall this is a readable, stylized game. It's nowhere near photographic, and realism beyond about 4 would need an art-direction decision, not bug fixes.

