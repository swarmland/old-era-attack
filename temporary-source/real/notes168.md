## Summit trials

[Compare the six views](ground.html) · [Gemini](gcheck167a.md) · [Claude](gcheck167b.md)

Each trial places the same sixteen troops in two positions on the raised ground. The hill moves between positions. All of the troops stay in a fixed grid. These images isolate changes in stance and perspective. They cannot show the spacing of moving units. The A/B ordering varies by trial. The gallery identifies which version each reviewer saw.

- Round 159 eased the approach to the crest and the toe. Gemini preferred the older plateau. Claude saw a small benefit in the closer views.
- Round 160 added horse leg rotation. The actual hooves cleared the seeded sweep but the fixed ledges produced an 8.3 cm ankle deviation from the neutral pose. I removed the leg rotation.
- Round 161 kept neck counterbalance, reduced body pitch and cleared an isolated patch of paving. Both reviewers preferred the change in the hero and command views. First person tied.
- Round 162 showed little difference when the road bed continued up the hill. In round 166, both [Gemini](gcheck166a.md) and [Claude](gcheck166b.md) preferred the original in all three views. I removed the bright paving. The [eight-scene Gemini](p166a.md) and [Claude](p166b.md) reviews include that rejected version.
- Round 167 restores exposed bedrock with gravel near the road. The follow camera rises and widens on the near slope. The hero is easier to see behind the foreground horse. The formation still overlaps in projection.
- Round 168 carries forward that terrain and camera. Damage numbers leave more room for units in the rank behind them. Three numbers remain for six hits in the orders scene. All six health bars show the change. Smoke thins as it travels downwind and the broken soil catches more light. The mark still looks small at command distance.

## Ground contact and tests

- [Before](gradesweep158.log) and [after](gradesweep159.log) use 18,000 equal-area samples. The 90th percentile incline measured across 1.26 m dropped from 43.2° to 35.9°. Samples above 36.67° went from 5,784 to 1,242. This measures the terrain, independent of a horse’s orientation.
- [Seeded sweep](hoof127161.log) sampled 6,000 skinned hooves with the retained horse pose and terrain. Signed sole gaps ranged from −4.46 to +3.15 cm. The [motion suite](final168/motion.log) checks both lead feet for soldiers and archers across 1,920 placements. Gaps ranged from −4.82 to +4.75 cm. Small penetrations remain.
- [Camera tests](final168/map.log) check near rider clearance and the return to flat terrain. [HUD tests](final168/king_ui.log) check that an isolated hit can still show its value. [Audio tests](final168/sound.log) cover 73 checks. See the earlier movement audio section for stereo samples. There is no independent listening score.
- [Verification](verified168.log) checks both reviewers’ image copies against the headless captures and counts native tests. The WebGL logs include pointer lock and unsupported audio sample warnings, plus a worker pool cleanup error after the summit captures. Native Godot logs contain a macOS certificate warning. These tests do not measure hardware frame rate.
