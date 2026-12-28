**Photographic plausibility (world only)**
- **First person: 5/10.** The sun and haze look convincing. The foliage looks like flat cards, the distant mountains are low-poly and chalk-white, and the gun is a glossy toy-like prop that fills the lower right.
- **Hero-follow: 6/10.** This is the strongest view: long tree shadows fall across the cobbles, and the river has lily pads and a foam edge. The water itself is still flat teal.
- **Overhead: 5/10.** The castle and fields look like a tidy diorama. There's little ambient occlusion and no aerial depth.
- **Tactical UI readability (scored separately): 8/10.** Rings, health bars, the minimap and the command bar are all clean.

**Proof of viewing, one detail per frame**
- first: an antlered treant stands right of the gun's cyan muzzle gem.
- hero: three lit black lanterns sit on the bridge railing.
- army: a gold eight-point star mosaic fills the courtyard.
- battle: a red-haired armoured figure stands among the cavalry.
- site: a worker in a white hat gestures at the timber scaffold.
- orders: a "March" tooltip shows at 00:00.
- after: the timer reads 00:01 and the enemy ranks are back in a grid at upper right.
- ending: the Ember panel reads "King down" beside a gold PLAY AGAIN button.

**Game feel objectives**
1. **Camera and perspective: 6.** The field of view works in first person and the hero-follow angle is useful. Overhead is flat, with no tilt or depth cues.
2. **Weight and grounding: 5.** Contact shadows exist in hero and site. On the summit, the horses don't tilt with the slope, rocks look pushed into the mesh, and grass never parts under units.
3. **Hit feedback: 5.** The orange starburst and red bars read fine. The effect is cartoonish and has no secondary motion.
4. **Terrain and water: 5.** The river is good. The raised summit shows concentric contour bands, smeared texture and a perfectly smooth dome, so it reads as procedural rather than geological.
5. **Spatial audio and footfalls:** audio is unknown. No footprint or dust decals are visible anywhere.
6. **Construction: 7.** The scaffold, plank pile and finished tiled house make a clear progression.
7. **Impact marks: 4.** About a second after orders, the mark is an opaque black splat with hard edges floating over the units. It doesn't read as a scorch on the ground.
8. **Atmosphere and lighting: 6.** There's strong key light, lantern glow and haze in first person. Overhead has no fog and no bounce light.
9. **Commands: 7.** Cyan rings, a dashed attack-move line, the "8 units / Attack move" panel and the March marker are all legible. The ring clutter hides the cavalry.
10. **Match ending: 8 for the UI.** The world presentation is unknown: the background is only a blurred dark map, with no victory scene.

**Three highest-impact art changes**
1. **Rebuild the summit surface.** Blend rock, soil and grass by slope instead of tiling one texture. Add erosion gullies and scree, and remove the contour banding. Sink props into the ground with blended edges, tilt feet and hooves to the slope, and add contact AO under units.
2. **Replace the black impact splat.** Use a scorch decal projected onto the ground, with radial falloff and scattered soil. Add a separate short-lived smoke puff and warm embers. Let the decal fade over 5–10 seconds, and make it follow the cobbles and grass.
3. **Add depth to overhead and distance views.** Add height fog and aerial perspective, plus SSAO and bounce light, at RTS heights. Give the water depth colour and reflections. Replace the low-poly white mountains with silhouettes that fade into the atmosphere. Thin the selection rings so the units stay visible under them.
