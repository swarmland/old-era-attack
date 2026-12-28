## Summit trials

[Compare the six views](ground.html) · [Gemini](gcheck167a.md) · [Claude](gcheck167b.md)

Each trial places the same sixteen troops in two positions on the raised ground. The hill moves between positions. All of the troops stay in a fixed grid. These images isolate changes in stance and perspective. They cannot show the spacing of moving units. The A/B ordering varies by trial. The gallery identifies which version each reviewer saw.

- Round 159 eased the approach to the crest and the toe. Gemini preferred the older plateau. Claude saw a small benefit in the closer views.
- Round 160 added horse leg rotation. The actual hooves cleared the seeded sweep but the fixed ledges produced an 8.3 cm ankle deviation from the neutral pose. I removed the leg rotation.
- Round 161 kept neck counterbalance, reduced body pitch and cleared an isolated patch of paving. Both reviewers preferred the change in the hero and command views. First person tied.
- Round 162 showed little difference when the road bed continued up the hill. In round 166, both [Gemini](gcheck166a.md) and [Claude](gcheck166b.md) preferred the original in all three views. I removed the bright paving. The [eight-scene Gemini](p166a.md) and [Claude](p166b.md) reviews include that rejected version.
- Round 167 restores exposed bedrock with gravel near the road. The follow camera rises and widens on the near slope. The hero is easier to see behind the foreground horse. The formation still overlaps in projection.
- Round 168 carries forward that terrain and camera. Damage numbers leave more room for units in the rank behind them. Three numbers remain for six hits in the orders scene. All six health bars show the change. Smoke thins as it travels downwind and the broken soil catches more light. The mark still looks small at command distance.

- Both [Gemini](gcheck167a.md) and [Claude](gcheck167b.md) preferred 167 over the starting version in hero and command views. First person tied. Gemini noted that a foreground rise still hides parts of the horse.
- Round 169 widens the disturbed turf beside each foot and lets trailing dust drift clear of the troop. Compare the [previous review](through168.md) with [Gemini](p168a.md) and [Claude](p168b.md) before the turf change. Scores also varied in scenes that had no movement. A score change alone cannot establish the effect of this edit.

## Ground contact and tests

- [Before](gradesweep158.log) and [after](gradesweep159.log) use 18,000 equal-area samples. The 90th percentile incline measured across 1.26 m dropped from 43.2° to 35.9°. Samples above 36.67° went from 5,784 to 1,242. This measures the terrain, independent of a horse’s orientation.
- [Seeded sweep](hoof127161.log) sampled 6,000 skinned hooves with the retained horse pose and terrain. Signed sole gaps ranged from −4.46 to +3.15 cm. The [motion suite](final169/motion.log) checks both lead feet for soldiers and archers across 1,920 placements. Gaps ranged from −4.82 to +4.75 cm. Small penetrations remain.
- [Camera tests](final169/map.log) check near rider clearance and the return to flat terrain. [HUD tests](final169/king_ui.log) check that an isolated hit can still show its value. [Audio tests](final169/sound.log) cover 73 checks. In the [movement replay](contacts142169.log), infantry and cavalry each produced four contacts per view, none during the stagger and three during recovery. The [normal](march169.wav) and [faster](fast169.wav) headless recordings had 5.07 dB lateral separation for grass and paving in opposite directions. Attenuation from 3 to 12 m measured [14.87 dB](march169.txt) and [14.97 dB](fast169.txt). There is no independent listening score.
- [Verification](verified169.log) checks both reviewers’ image copies against the headless captures and counts native tests. The WebGL logs include pointer lock and unsupported audio sample warnings, plus a worker pool cleanup error after the summit captures. Native Godot logs contain a macOS certificate warning. These tests do not measure hardware frame rate.
- All 2,869 assertions passed in 17 suites. In the [headless Ultra benchmark](benchmark169.log), the 95th percentile CPU update took 4.76 ms in first person, 4.37 ms in hero follow and 24.56 ms with a full army in command. The latter averaged 22.27 ms on simulation ticks and 3.76 ms between them. These scenes have different unit counts. This is a single run with rendering disabled.
