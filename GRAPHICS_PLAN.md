# Old Era Attack graphics plan

**Goal** — Make the world feel like a lived-in medieval landscape with believable scale, movement and materials. Keep the fantasy readable through faction colors, magic and the dragon. Aim for a substantial improvement during play in all four roles. Use 8/10 as a player perception target, never as a score assigned by the implementer.

## What to fix first

The recent staged knight view shows detailed engraved armor beside flat wall blocks, evenly spaced trees and a road with a sharp grass boundary. At King height, the repeated towers and uniform ground dominate the picture. At Shooter height, the mountain skyline repeats narrow spikes. In the dragon close-up, the head has character but the straight wing edges, bright underside and similar cliff shapes compete for attention.

Start with one existing route from Tide's gate through the woods to the bridge and shoreline. It puts stone, humans, foliage, water and a distant ridge in one view. Keep the path, sight lines, cover, resource positions and bridge width unchanged. Build a reusable set of assets here before touching the rest of the continent.

Review sources include the [castle and grove comparison](art/craft/compare.html), [earlier realism gallery](art/realism/index.html) and [performance history](README.md#performance). The more recent local studies are under `.tmp/light15/final/`. Their cameras were staged. Establish a repeatable live baseline in the current build before judging changes.

## Delivery order

These are planning estimates for one full-time generalist familiar with Godot and Blender. Allow about 8–12 working weeks, with the first review after five working days. Re-estimate after the first route. New character sculpts or extensive animation cleanup may need additional time.

| Stage | Effort | Deliverable and decision |
| --- | ---: | --- |
| 1. Prove the look | 5 days | One playable route, four role views, matched old and new comparisons. Continue when players prefer the new route and still recognize cover and objectives. |
| 2. World and settlements | 8–12 days | Reusable cliff, shore, road, woodland and fortress pieces. Validate the opposite city and one resource island before distributing them across the map. |
| 3. Characters and movement | 10–15 days | One finished Warrior, Wizard, Shooter view and army group first. Validate movement and silhouette at gameplay scale, then fit the rest of the lineages. |
| 4. Dragon and raid | 6–10 days | A complete encounter from the approach through the first attack, landing and recovery. Review at ground level and overhead. |
| 5. Combat and finishing | 6–10 days | Readable ability effects, environmental reactions and audio-synced impacts in a full battle. Verify all presets. |
| 6. Release checks | 4–6 days | Long-match stability, hardware tests, blind comparisons and a prioritized list of unresolved defects. |

## First five days

1. **Baseline.** Extend [render_review.gd](tools/render_review.gd) with saved positions, yaw, pitch, zoom, weather state and a repeatable camera path. Use an identical match seed, orders, animation phase and effect timing. Include the existing HUD in the gameplay comparisons. Pin the requested quality tier for cost measurements and log the actual tier in adaptive runs.
2. **Light and contact.** Tune [world.gd](render/world.gd), [daylight.gdshader](render/shaders/daylight.gdshader) and [sky_light.gdshaderinc](render/shaders/sky_light.gdshaderinc) together. Use a warm directional key, cooler sky fill, softer distant contrast and localized contact shading at feet, walls, rocks and roots. Check a dark armored figure in shade and a pale robe in direct sun. Protect detail in both.
3. **Ground and stone.** In Blender make a modular wall corner, foundation, road shoulder and three rock clusters. Bake normal, roughness and occlusion maps with consistent world scale. Model the edges that break the silhouette. Blend ruts, grit, weeds and damp soil into the road using [field.gdshader](render/shaders/field.gdshader). Keep paths visible from the King camera.
4. **Trees, coast and distance.** Group trees by age and species, expose roots at the edge of paths and vary the canopy height. Replace one repeated ridge with broad shelves, erosion channels and talus. Break up the straight beach with inlets, wet stone and shallow water color. Keep visual detail inside existing movement boundaries.
5. **Review in motion.** Walk the Shooter along the wall, follow the Warrior through tree cover, cast a Wizard area spell at the crossing and pan the King from the city to a 40-unit formation. Compare Ultra and Potato at identical camera positions. If the improvement disappears at normal zoom, revisit shapes and lighting before adding more texture detail.

## Production priorities after the route

### World, scale and weathering

- Give Tide and Ember distinctive rooflines, masonry and timber construction. Use a common doorway, stair and wall scale. Share material atlases and vary dirt, chipped edges and repairs per instance. Preserve the same playable footprint on both sides.
- Author mountain silhouettes at three distances. Use real geometry in the playable den, simplified middle ridges and cheap distant silhouettes. Reduce repetition in [ridge.gdshader](render/shaders/ridge.gdshader). Carry the same forms into the water reflection fallback.
- Vary foliage by altitude and moisture. Match crown shape and average brightness across detail levels. Use stable distance bands so trees do not blink out when the camera reverses. Preserve trunks at tactical distances.
- Improve [water.gdshader](render/shaders/water.gdshader) with depth-colored shallows, shore foam driven by the coastline, hull wakes and stable reflections as objects leave the screen. Retain the existing Compatibility renderer for the first milestone. Evaluate an optional higher-end renderer only through a matched test on supported hardware.

### Four cameras, four different priorities

| View | Highest-value work | Review action |
| --- | --- | --- |
| Warrior | Weight transfer, planted feet, shield arm alignment, cloth follow-through and clear recovery poses | Turn downhill, block, pivot and attack in a crowd. Inspect hand attachments frame by frame. |
| Wizard | Hand silhouettes, robe deformation and distinct anticipation, channel, release and cancel poses | Interrupt a cast in shade. Check that its outline and timing remain unambiguous. |
| Shooter | Articulated gloves, sleeves, prop materials and natural transitions between movement states | Sprint, crouch, switch equipment and cross the bridge. Check near-camera clipping, arm stretch and excessive camera movement. |
| King | Unit silhouettes, formation spacing, banner movement and age-specific architecture | Select archers among infantry, follow cavalry and identify siege at maximum zoom. Preserve team colors in shadow. |

Keep the shared skeleton and private actor poses in [champion.gd](render/champion.gd). Prototype Blender-authored movement clips on one rig, then layer procedural aiming and hand placement over them. Check [gait.gd](render/gait.gd) and [formation.gd](render/formation.gd) for synchronized motion across ranks. Offset idle and walk cycles while preserving the timing of gameplay events. Use the close model where players can see faces and fingers. Spend the distant model budget on readable shapes.

### Dragon and combat

- Inspect the current joint chain in [veyra.gd](render/veyra.gd). Sculpt a continuous transition from chest to shoulder to wing. Vary scale size by anatomy, break up the wing edge and add membrane tension between fingers. Reduce the bright seam beneath the throat. Test a silhouette render before further texture work.
- Animate breath through the ribs, jaw and throat. Lead turns with the eyes and neck, then shoulders, hips and tail. Give landings a compressed pose and visible weight transfer. Keep claws planted during recovery. Tie the breath warning, attack and damage window to the same simulation event.
- Give each effect a readable anticipation, impact and decay. Use small dust, leaf or water responses at contact. Reserve bright highlights for meaningful hits, kills and level-ups. When the particle budget fills, drop decorative sparks first. Always draw hazard boundaries, team markers and cast warnings.

## Performance and stability

The local December 15 review recorded these figures on an Apple M5 Pro at 1440 × 900 using Godot 4.7.2 Compatibility. The army scene had 64 added troops and 48 effects every eight frames. These are historical references. Remeasure the current branch with the same hardware and settings.

| Scenario | Previous mean / p95 | Proposed p95 ceiling |
| --- | ---: | ---: |
| Ultra Wizard | 10.05 / 13.16 ms | 16.7 ms |
| Ultra army | 13.49 / 19.05 ms | 20 ms |
| Potato Wizard on the same Mac | 8.27 / 10.63 ms | 12 ms |
| Potato army on the same Mac | 11.50 / 16.65 ms | 18 ms |

- Use [benchmark.gd](tools/benchmark.gd) for stationary and moving views. Match the review's 90 warmup and 300 measured frames, three runs each. Extend the harness if needed. Report medians of run means and p95 values, p99, draw calls, memory and tier changes. The army view has little spare time. Recover cost through batching, culling and simpler distant shadows before adding expensive passes.
- Add a separate stress case with **90 residents per side**, all heroes, water, spells and siege. Measure rendering and simulation separately. Verify that no preset changes the simulation result. Keep HUD resolution native. On a real lower-end machine, target p95 below 33.3 ms at 1280 × 720 on Potato. Record the hardware and leave that target unverified until tested.
- Run a 60-minute camera cycle through all four roles. Include rapid zoom, occluded heroes, equipment swaps, repeated respawns and shoreline turns. Check for stretched triangles, flicker, missing scenery, growth in node counts and shader failures. Log the frame, actor, pose, camera and detail tier on abnormal mesh bounds. Review the surrounding frames visually.
- Use [run_graphics.py](run_graphics.py) and [test_graphics.gd](tests/test_graphics.gd) alongside the live runs. Keep fixed-tier numbers separate from adaptive tests. The previous high-resolution run sometimes dropped to Balanced.

## How to decide whether the improvement is significant

Run randomized, unlabeled comparisons with at least five players across the gate, forest, shoreline, full army, first-person movement and dragon raid. Show each scene in motion at its normal camera distance. Ask which version looks more believable, what still looks artificial and whether the player can identify the next threat. Separately score materials, lighting, scale and motion from 1 to 10.

Proposed release criteria are at least 75% preference for the new build across paired reviews, a median realism rating of 8/10, no decline in identifying enemies or cast warnings, and the performance and stability checks above. Publish the raw counts by role, including disagreements. If the visual score misses, use the most frequent criticism to choose the next pass.
