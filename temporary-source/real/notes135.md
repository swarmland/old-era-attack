## Hit reactions and march orders

[Three cameras at four times](falls.html) · [Command HUD](orders135.html) · [Original replay](crossview129.log) · [Revised fall](crossview134.log) · [Revised HUD](crossview135.log)

The three runs use the same opening positions, march order and spell. The controlled role changes between cameras. By 0.75 seconds the horse has lost all its health in every view. The guard has 2.05 health in command and zero in the other two. The 0.95 second image catches the dismount before landing. The first-person and follow runs hide the HUD. Reviewers saw the two middle times for each fall trial and all four times for the command trial.

| Compared with 129 | A / B | What changed | Reviews |
|---|---|---|---|
| 130 | 130 / 129 | Earlier reach, separation from saddle and last health interval. Neither reviewer saw a meaningful gain. | [Gemini](fallcheck130a.md) · [Claude](fallcheck130b.md) |
| 131 | 129 / 131 | Faster fall, command highlights and leader lines. Both preferred the new command feedback, but joint measurements showed clipping. | [Gemini](fallcheck131a.md) · [Claude](fallcheck131b.md) |
| 134 | 134 / 129 | Boots slow the descent before the hips land. New regression coverage samples both falls every 10 ms. | [Gemini](fallcheck134a.md) · [Claude](fallcheck134b.md) |

The round 131 [rider probe](extremes131.log) found a toe joint 32.4 cm below the local floor. An [infantry probe](extremes133.log) found a 23.5 cm dip. The [revised tests](final135/motion.log) measured four ankle and toe joints over 71 mounted and 89 infantry samples. Both minima were 4.5 cm above the local floor. These are level-ground joint checks. The boot mesh and uneven ground can still produce visible gaps or intersections.

The current fall scored as follows against round 129. Scores refer to two frames and cannot establish animation quality through the entire fall. Each pair shows original → current.

| Camera | Gemini hit identification | Claude hit identification | Gemini reaction physics | Claude reaction physics |
|---|---|---|---|---|
| First person | 2 → 3 | 4 → 4 | 3 → 4 | 3 → 3 |
| Hero follow | 8 → 7 | 6 → 6 | 5 → 6 | 5 → 5 |
| Command | 3 → 6 | 5 → 4 | 4 → 4 | 3 → 3 |

World realism was unchanged in all three comparisons. Gemini scored first person, follow and command 6, 7 and 7. Claude scored them 7, 7 and 6. The tradeoff is visible in the follow frame, where a more decisive dismount places the rider near the edge. The foreground mage, overlapping bodies and fire still obscure the action. The subsequent command comparison below isolates the route and status changes.

### Command feedback

[Gemini](ordersreview135a.md) · [Claude](ordersreview135b.md)

The last health interval now drains over a confirmed visible fall. Live troop bars keep priority. A line follows the falling torso where the last interval sits farther away. The route clears the centre of a visible impact. Selected marching troops show “March · In combat” while acting or recovering from a hit, then revert to “Marching”. Simulation orders are unchanged.

Both preferred round 135. Gemini scored order clarity 6 → 7 and Claude 5 → 7. Both gave HUD readability 6 in both versions. For hit identification Gemini gave 6 → 7 and Claude 4 → 4. The reviewers flagged small status text and units obscured by the fire. The HUD change did not raise world realism. Gemini gave the world 6 in both versions and Claude gave it 3 in both.

[Verification](verified135.log) includes 2,799 checks in 17 native suites, with [69 command UI checks](final135/king_ui.log) and [73 sound checks](final135/sound.log). The [movement replay](contacts135.log) again produced four contacts per unit, none at peak stagger and three during recovery in every view. Headless Chrome checked 48 fall image paths and eight command paths. The WebGL capture logs include dummy sample playback, pointer lock and worker cleanup messages. The native runs logged a certificate warning.

