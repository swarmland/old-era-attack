# Old Era Attack · December 15 follow-up QA

Local tests on macOS with Godot 4.7.2. This pass builds on the [earlier QA run](QA-2026-12-15.md). All network tests used local clients or in-memory snapshots. No production servers were involved.

## Fixes and regression cases

| Area | Reproduction and expected result | Coverage |
| --- | --- | --- |
| Shooter input | Click and release between simulation ticks, open a panel, then resume. The buffered click must expire. Tested pause, scoreboard, map, inspection, chat and the build panel. | [Map and controls](tests/test_map.gd) |
| Window and match changes | Switch applications during a drag or pending shot. Both gestures should stop. Changing matches after a move order should clear its marker. | [Map and controls](tests/test_map.gd) |
| Wizard channels | Both teams should see healing rain, meditation and drain cues when the caster and target are visible. Hiding the caster or target should hide the cue. Private pulse data stays on the caster's team. | [Forest](tests/test_forest.gd), [graphics](tests/test_graphics.gd) |
| Summoned mountains | A hidden enemy mountain should neither render nor alter cursor targeting. The edge becomes visible when allied vision reaches it. | [Graphics](tests/test_graphics.gd) |
| Fang | Finish a tower, wall or vine. The final blow should give no healing. Finishing a soldier should still restore 10% of actual damage dealt. | [Progression](tests/test_progression.gd) |
| Reflected damage | Die to a reflected hit. The hit must leave the fallen Shooter's charge and hit timer cleared. | [Shooter](tests/test_shooter.gd) |

## Stress runs

- Eight local clients finished connected after 22 minutes with 125 forced disconnections and 30 deliberately missing snapshot baselines. The test included disconnecting every client together and checking seat recovery.
- Randomized input exercised 51,200 events across all eight seats, including focus changes and modal panels.
- The replication endurance run verified 58,742 delivered frames with 1,874 updates skipped. Ember won at simulation tick 60,616 (50 minutes, 30.8 seconds).
- The [220 scripted duels](lineage-balance.csv) retained their winners and times after the combat changes. Median duration was 60.4 seconds. 217 ended within 30–90 seconds.

## Verification

- `make verify` passed lint and **3,645 checks across 47 suites**, including network coverage. The standard bot match lasted 45:53. The accelerated client test used a different draft.
- A display-backed 1080p test rendered 36,596 frames through the same 50:30 Ember victory as the replication run. It rotated all four Tide roles at 30-second intervals with the HUD enabled and three consecutive updates dropped in every 97. Every periodic report showed zero orphan nodes. Godot's adaptive detail was active.
- The display smoke test completed Ultra, Potato, Balanced, High and a return to Ultra. These checks detect script and shader failures, invalid cameras and frames without draw calls. They cannot establish that every frame was free of flicker. No gameplay was recorded.

### Repeating the client test

Run `python3 run_graphics.py --client --seconds 750` with a local display. The duration is a wall-clock ceiling. Check `.tmp/tests/graphics_client.log` for the winner and frame total. This uses the same snapshot decoder as a joining player. It does not measure public network latency or Internet packet delivery.

### Open observation

One 128-second client run reported eight ObjectDB instances still allocated on exit. Two more 128-second runs with verbose logging completed without that warning, as did the full-match run. The affected object types are unknown. If it recurs, run Godot with `--verbose --script tools/graphics_check.gd -- 128 --client` and retain the shutdown log.
