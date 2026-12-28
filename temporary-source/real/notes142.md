The broad review rated tactical UI readability 8.5 from Gemini and 7.5 from Claude. The command objective was 8 and 7. The review used staged still images. Both reviewers agree that hit feedback improved from the prior broad score of 5, but neither scored it 8. The latest marker spacing was tested in a separate simulation below.

## Selected troops and hit feedback

[Compare all four moments](orders142.html) · [Latest gameplay](crossview142.log) · [Gemini](ordersreview142a.md) · [Claude](ordersreview142b.md)

The selected squad panel has larger labels, explicit action names and a highlight when troops share an order. Mixed groups keep their own status. Escape returns from Build to the active selection. A second Escape clears the selection and releases the space. Health bars now clear hero badges and use a thin trace to distinguish recent losses from remaining health. The large numbers show lost health rounded up. They appear for heavy hits and the last visible health of a fallen troop. Nearby health bars take priority when space is limited.

The headless replay uses the same three selected soldiers, a march order and a spell each time. It captures 0.55, 0.75, 0.95 and 2.45 seconds. The first three frames are less than one second into the match, which is why the clock still shows 00:00. The two team percentages show keep health. The reviews compare one pair at a time, and ratings for the same baseline vary between sessions.

Both reviewers preferred the new build for play. They both rated order clarity and hit visibility 8 in this four-frame command encounter. Both also flagged crowding around the affected units. The latest changes did not improve the photographic realism score.

| Round 135 → 142 | Gemini | Claude |
|---|---|---|
| Order clarity | 4 → 8 | 5 → 8 |
| Hit visibility | 5 → 8 | 3 → 8 |
| HUD readability | 5 → 8 | 5 → 7 |
| World realism | 6 → 6 | 4 → 4 |

| Review | A / B | What the independent comparisons tested | Reads |
|---|---|---|---|
| 136 | 136 / 135 | Labeled buttons, larger status and one bar per soldier. Both gave the new HUD 8. | [Gemini](ordersreview136a.md) · [Claude](ordersreview136b.md) |
| 137 | 135 / 137 | Bar and portrait spacing. Both preferred the changes to the original. | [Gemini](ordersreview137a.md) · [Claude](ordersreview137b.md) |
| 138 | 138 / 137 | Active orders and final loss numbers. Both gave the revised order clarity 8. | [Gemini](ordersreview138a.md) · [Claude](ordersreview138b.md) |
| 139 | 138 / 139 | Surviving units, thin lost-health intervals, waypoint outline. Hit identification rose by one point from each. | [Gemini](ordersreview139a.md) · [Claude](ordersreview139b.md) |
| 140 | 140 / 139 | Higher contrast numbers and fall markers. Both gave the new hit indicators 8. | [Gemini](ordersreview140a.md) · [Claude](ordersreview140b.md) |
| 141 | 135 / 140 | The combined change. Both noted a marker over a selected live unit. | [Gemini](ordersreview141a.md) · [Claude](ordersreview141b.md) |
| 142 | 135 / 142 | Markers use troop colors and move away from selected units. When all nearby positions are blocked the marker is skipped. | [Gemini](ordersreview142a.md) · [Claude](ordersreview142b.md) |

[Verification](verified142.log) · [Command UI](final142/king_ui.log) · [Motion](final142/motion.log) · [Sound](final142/sound.log) · [Stride integration](contacts142.log)

All 2,826 checks across 17 suites passed. The movement replay confirmed four initial steps for each unit, no contacts at the peak of a stagger and three during recovery in all three views. This checks event timing. The independent visual reviews cannot establish audio quality. The comparison viewer checked 28 command frames and the broad gallery decoded 912 image loads. All capture and test runs were headless. Native logs include the macOS certificate warning. The WebGL log includes dummy audio and worker cleanup messages. The saved captures had no script or shader errors.
