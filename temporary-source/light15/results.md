# Old Era Attack graphics review

[Open the nine-scene comparison](compare.html)

The divider compares staged views at 1440 × 900. The ships and beach use the first terrain pass as the reference because the original ship pose sat on dry land. The other seven compare against the starting build. The simulation was stopped for these studies. Wind, waves, character poses and other shader animation can vary slightly between runs.

## Frame times

Godot 4.7.2 Compatibility, Apple M5 Pro. The table uses the median of three run means, and the median of three run p95 values. At 1440 × 900 each camera warmed up for 90 frames and measured 300 frames with explicit rendering and a fixed simulation step. The second camera includes 64 extra troops and 48 effects every eight frames. Lower is faster. These small differences do not establish an overall speedup.

| Preset and camera | Initial mean | Updated mean | Initial p95 | Updated p95 |
| --- | ---: | ---: | ---: | ---: |
| Ultra Wizard | 10.24 ms | 10.05 ms | 13.58 ms | 13.16 ms |
| Ultra army | 13.46 ms | 13.49 ms | 18.92 ms | 19.05 ms |
| Potato Wizard | 8.33 ms | 8.27 ms | 10.57 ms | 10.63 ms |
| Potato army | 11.41 ms | 11.50 ms | 16.55 ms | 16.65 ms |

## Long runs

- [45 minutes at 1920 × 1080](battle_soak.log) with eight bots, hidden HUD, a 60 FPS cap and a role change every 30 seconds. 161,341 frames, 89 reports on Ultra, no orphaned nodes at checkpoints. The slowest reported interval had a p95 of 20.24 ms. No winner by the cutoff. This run preceded the final roadside plants, wave texture and shared dragon binding.
- [Final 11-scene preset cycle](tiers_final.log) at 1920 × 1080, 17 seconds per scene, twice through four presets. 160,275 presented frames. Reported graphics memory settled around 1,482 MB in Potato and 1,726 MB in Ultra. Switching across the Potato boundary took 486–566 ms. Other switches took less than one millisecond in this run.
- [Full project verification](../qa15/graphics15) passed 3,605 checks across 47 suites. [Driver smoke test](../tests/graphics_driver.log) exercised the graphics device. This check also inspects output for shader failures because the engine can exit with status zero after a shader link failure.

All timings are local. A lower preset on this laptop cannot predict performance on an older GPU. Frame timings and memory counters cannot detect every visual artifact.

## Higher resolution

[Final 2560 × 1600 bot render](../tests/graphics_soak.log) ran for 450 seconds and rendered 25,268 frames, averaging 56.2 FPS. Eleven checkpoints reported Ultra. Three reported the adaptive reduction to Balanced detail, then Ultra returned at 360 seconds. The slowest reported p95 was 28.25 ms. This run included the latest roadside vegetation and wave field.
