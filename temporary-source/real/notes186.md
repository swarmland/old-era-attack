## Selection and damage tests

[Compare five trials](clashes.html) · [Simulated spell and march](spell186.html) · [Verification](verified186.log)

Eight friendly troops are selected and six opponents lose 36% of their health. Two groups of three take different amounts. These four-frame comparisons use scripted motion. The original full-health bars covered the commander. Earlier frames also hid some of the six numbers behind the rank above.

| Trial | Change | Gemini and Claude feedback |
|---|---|---|
| [181 Gemini](clashcheck181a.md) · [Claude](clashcheck181b.md) | Group simultaneous identical losses and hide healthy squad bars | Cleaner selection. Both flagged that ×3 might mean a combo. |
| [182 Gemini](clashcheck182a.md) · [Claude](clashcheck182b.md) | Raise clods and cut radial streaks | Reverted. Gemini saw a smeared edge. Claude could barely tell the difference. |
| [183 Gemini](clashcheck183a.md) · [Claude](clashcheck183b.md) | Spell out the number of units | Both gave selection 8. Per-unit damage remained ambiguous. |
| [184 Gemini](clashcheck184a.md) · [Claude](clashcheck184b.md) | Keep numbers visible through recovery | Both gave commands and damage 8 against the original. |
| [186 Gemini](clashcheck186a.md) · [Claude](clashcheck186b.md) | Show the amount per unit and label keep health in the compact HUD | Both gave damage 8. Commands scored 7 and 8. Impact marks scored 6 and 5. |

The current HUD retains bars for injured troops, single selections and selected targets. It combines losses within a bounded screen area and a 25 ms time window, keeping different teams, amounts and fatal hits separate. It cannot distinguish two simultaneous sources dealing the same damage. Crowded labels still yield to nearby bars. The readout fades by 0.94 seconds. In the simulated encounter, the three different losses keep their own labels.

The road now picks up soil and plant growth in recessed joints. The canopy has cooler shadows, reduced saturation and less flare at tree bases. The [first broad Gemini review](p185a.md) and [Claude review](p185b.md) still found flat leaves and weak grounding. The raised summit remains a recurring problem. It is a staged grid on a magically raised surface, so the scene exaggerates formation regularity.

## Tests and limitations

All 2,888 assertions passed in 17 native headless suites, including 104 command UI checks and 73 sound checks. [Motion replay](transitions186.log) measured zero stationary drift in all three views. The [contact replay](contacts142186.log) recorded no mid-stagger footsteps and three resumed steps on each actor per view. These measure behavior. The audio evidence below comes from earlier isolated captures. No audio score can be derived from the PNGs.

Headless WebGL used software rendering with dummy audio. Logs include sample playback warnings, pointer lock restrictions and a worker allocator warning at shutdown. Native Godot logged a macOS certificate warning. None prevented capture or the assertions. Frame rate on player hardware remains unverified.

## Simulated encounter

[Gemini](spellcheck186a.md) · [Claude](spellcheck186b.md) · [Twelve frames](spell186.html)

Each cell gives Gemini then Claude. These are the detailed category scores from the reviews. Claude also gave separate overall headings for the cameras.

| Camera | Grounding | Hit clarity | Lasting damage to ground | Visible steps |
|---|---|---|---|---|
| First person | 6 / 6 | 4 / 5 | 7 / 7 | 7 / 6 |
| Hero follow | 7 / 7 | 8 / 7.5 | 8 / 7.5 | 7 / 7 |
| Command | 7 / 6 | 4 / 6 | 7 / 7 | Unknown |

A foreground wizard blocks the spell in first person. Hero follow exposes the horse rearing and the rider falling. At command distance, smoke conceals the middle of the group. Clear damage amounts alone do not resolve those problems.
