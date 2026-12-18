# Old Era Attack graphics review

[Open the local gallery](index.html) or [view three matched pairs](comparison.webp). The previous build is on the left of each pair. The gallery uses compressed Godot frames with no painted additions. Only the first eleven cameras have a previous Ultra capture. The extra views compare the two current presets. Water, foliage and idle animation use live shader time.

## Visual assessment

I judged the current Ultra frames at normal playing distance against a realistic fantasy look. These are subjective estimates based on the captures. The technical tests below do not measure artistic quality.

| Scene | Estimate | What stands out |
| --- | ---: | --- |
| Ford, grove and ridge | 8/10 | Ground detail, reflected ridges and the layered horizon read together. Distant vegetation still thins out. |
| Dragon raid | 8/10 | A continuous rocky backdrop, cooler scale highlights and light from the fire give the encounter depth. The wings still have a very regular silhouette. |
| Citadel and bridge | 8/10 | The courtyard and worn paving connect the architecture to the ground. Repeated bridge segments are visible from above. |
| Ships and coast | 7.5/10 | Rigging, cloth, curved hulls and wet stone hold up at gameplay distance. The shoreline still follows long polygon edges. |
| Heroes and first-person view | 7/10 | Fabric, skin and weathered trim respond to light. Facial proportions, hands and the first-person model remain stylized at close range. |

The far mountains are scenery. The den uses actual displaced geometry. Water reflections combine the sky, screen-space depth and Ultra terrain rays. Objects outside the frame can disappear from screen-space reflections. The shoreline, ship motion, lights and eye animation are visual and do not change the simulation.

## Frame costs

Godot 4.7.2 Compatibility on Apple M5 Pro at 1440 × 900. One final run per preset with 30 warm-up frames followed by 120 samples per camera. The benchmark pans the Wizard camera, then pans over 64 added troops with 24 bursts and 24 trails every eight frames. Frame times include updates and explicit presentation. Other local checks ran during the benchmark. These are short local samples, with no measurements on low-end hardware.

| Preset | View | Mean ms | 95th percentile ms | Median draws |
| --- | --- | ---: | ---: | ---: |
| Ultra | Wizard | 12.78 | 15.74 | 804 |
| Ultra | Army | 14.65 | 20.59 | 843 |
| Potato | Wizard | 9.94 | 13.46 | 549 |
| Potato | Army | 11.52 | 16.71 | 588 |

Both army runs exceeded the 16.67 ms frame budget for 60 fps at the 95th percentile. The benchmark supplies a fixed time step, so adaptive quality is tested separately in `test_graphics.gd`.

```sh
godot --windowed --resolution 1440x900 --script tools/benchmark.gd -- ultra capture pan storm
godot --windowed --resolution 1440x900 --script tools/benchmark.gd -- potato capture pan storm
godot --resolution 1440x900 --fixed-fps 60 --script tools/render_review.gd -- realism ultra
```
