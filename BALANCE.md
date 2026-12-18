# Old Era Attack balance report

Siege now requires a paid training order for every engine. Earlier match results and launch timings below describe the builds tested at the time.

## Role matchups

After aligning Shooter hits with the animated models, Warriors won **18 of 72** endgame duels starting 48 m apart (17 Vanguard, 1 Shade). This falls below the 40–60% target. At 2.8 m Warriors won 24 of 24 against Shooters. Shooters won 8 of 18 against 40 troops at 48 m, as in the previous run. These tests swap initiative across lineages and aim relative to the target's size. The earlier figures below used the old hitboxes and aim points.

The default eight-bot match finished in **44:34**. This is a single run against a 45-minute target. The duel and army results below measure controlled scenarios, not player win rates.

The table counts wins for the first role. Both sides play every opposing lineage. The opening uses one selected ability or the starting pistol. The next two columns give each side 400 or 3,000 gold and use bot purchases. Only Warriors and Wizards level up. Reproduce the first two columns with `godot --headless --script tools/fight_times.gd -- matrix` and the last with `godot --headless --script tests/test_matchups.gd`.

| Starting 2.8 m apart | Opening | Level 10 | Level 30 |
| --- | ---: | ---: | ---: |
| Warrior vs Shooter | 14/24 | 20/24 | 24/24 |
| Warrior vs Wizard | 24/32 | 20/32 | 24/32 |
| Shooter vs Wizard | 14/24 | 17/24 | 18/24 |

**Starting 48 m apart**, endgame Warriors won 39 of 72 duels. Vanguards won 24/36 and Shades won 15/36. Shield has an 18-second base cooldown and Poof has a 9-second base cooldown. The aggregate is close to even, with an advantage for the shield build. The Shooter opens with an upgraded Star rifle, switches to a carbine inside 20 m and aims high every third round. The Shooter backs away inside 25 m for the first 15, 20 or 25 seconds. The Warrior knows where to chase. The close tests use level aim and no deliberate retreat. These cases compare two styles of play, so distance alone does not explain the difference.

Across the 220 opening and level 10 duels including mirrors, the median duration was 62.9 seconds. 215 finished in 30–90 seconds. Two Vanguard mirrors lasted about 100 seconds, two opening Shooter vs Wizard fights lasted 90.6 seconds, and one geared Windrunner vs Wildkeeper duel timed out at 120 seconds. The timeout counts as a win for neither role.

### Field armies

Each [field test](tests/test_matchups.gd) pits one fully equipped hero against five rows. Cavalry leads two rows of soldiers, a row of archers and a final row alternating archers and siege engines. Kings use Siege works, all three races and either Plate or Field drills. A distant formation marches into sight. Closer formations immediately focus the hero. The hero attacks the nearest troop and uses skills without retreating or resupplying. Distances are measured to the front rank.

| Hero | Units | Start | Hero wins |
| --- | ---: | ---: | ---: |
| Warrior | 35 | 14 m | 24/24 |
| Warrior | 45 | 14 m | 12/24 |
| Shooter | 25 | 2.8 m | 18/18 |
| Shooter | 40 | 2.8 m | 6/18 |
| Shooter | 40 | 48 m | 18/18 |
| Wizard | 45 | 14 m | 24/24 |

The 45-unit Warrior case is an additional size check. These are scripted open-field trials. Unit composition matters. In the separate [elite test](tests/test_king_army.gd), 16 cavalry, eight archers and 16 siege engines won all 66 encounters at 14 m, while 16 soldiers and 24 archers lost all 66.

## Earlier skill unlocks and pistol starts

Warriors and Wizards start with one point. Rank one unlocks the ability. Basic skills can reach ranks two, three and four at levels 3, 5 and 7. Ultimates require a point at each of 6, 12 and 18 or later. Basic attacks and innate auras remain available while a player decides. The Wizard's alternate spells share their main slots. A fully trained level 30 hero has spent 15 points on skills and can spend 15 on stats.

To keep a single-skill opener viable, Warriors start with 4,400 HP and Wizards with 4,030. Level 10 still gives 5,750 and 4,750 base HP respectively. The early bonus on basic attacks against units fades as power grows. Tests check that damage rises every level and that the bonus ends at level 10. Fully upgraded cooldown reductions still cap at 24% before Hourglass.

Shooters open with only a Swift pistol and 80 gold. A carbine costs 90 and an explosive orb pack costs 18. The first purchase now matters. The 400-gold bot build can afford a carbine, explosives, two Power items, Vitality and the first carbine upgrade. The remaining gold covers a carbine refill. A fully equipped Shooter has the same gear health as before.

### Scripted duels

Run `godot --headless --script tools/fight_times.gd -- matrix`. The [220 results](skill-balance.csv) pair each duel with its result before these changes at 7eda3e8. The opening uses one bot-selected skill or the pistol. The second stage uses 400 gold and level 10 for leveling roles. Fighters start 2.8 m apart. Both sides play every matchup. These tests measure close-range pressure without retreats, terrain or support.

| Matchup | Opening wins | Second-stage wins |
| --- | --- | --- |
| Warrior vs Shooter | 14–10 | 20–4 |
| Warrior vs Wizard | 14–18 | 10–22 |
| Shooter vs Wizard | 8–16 | 11–12, one timeout |

Median duration moved from 60.4 to 61.8 seconds. 217 of 220 duels ended in the 30–90 second window. Every opening finished within it. Two geared Vanguard mirrors took 100.8 and 106.05 seconds. One Windrunner vs Wildkeeper fight reached the 120-second cutoff. The strongest remaining close-range skew favors geared Warriors against Shooters. The stationary test excludes the Shooter's ability to maintain distance.

### Match check

The default eight-bot match with the 18-gold explosive pack finished in **45:11**. The earlier 30-gold trial lasted 57:10. These are individual runs. More drafts are needed to estimate average length.

A blocked camp occasionally left a Wizard and a Shooter trying to reach a small isolated patch of walkable ground. A bounded connectivity check now rejects a destination only when it has explored the entire pocket without finding the start. In the fifth simulated minute of the default match, path planning fell from 12,241 ms to 24 ms across 109 requests, including 72 unsuccessful ones. Counts of actors, hero levels, Shooter ownership and fortress readiness matched at five-minute intervals through 30 minutes. This measures a local test case on macOS, not a universal frame-rate improvement.

## Earlier tests

The remaining sections describe the builds tested at the time.

## Hero balance after the rename

The [earlier 220-duel comparison](lineage-balance.csv) records the previous builds. The baseline is commit 4ffe58c. Each lineage faces ten other lineages twice per side, once at the opening and once with a 400-gold budget and level 10 for leveling heroes. The fighters start 2.8 m apart. This isolates sustained pressure and leaves out terrain, rotations and support. The sample measures scripted matchups, not live win rates.

| Wins in 40 duels per lineage | Before | After |
| --- | ---: | ---: |
| Vanguard, each lineage | 18 | 24 |
| Shade, each lineage | 30 | 22 |
| Sunwatch | 4 | 20 |
| Windrunner | 23 | 17 |
| Runekeeper | 34 | 24 |
| Arcanist | 26 | 24 |
| Wildkeeper | 20 | 15 |
| Geomancer | 8 | 12 |
| Stormbinder | 8 | 15 |

Median time rose from 59.85 to 60.40 seconds. The 30–90 second window covered 217 duels, up from 215. Two geared Vanguard mirrors ran to 95.4 seconds and one geared Windrunner vs Wildkeeper duel hit the 120-second cutoff. Seven of eight scripted 3v3 fights ended inside the window. One took 105.2 seconds.

Vanguard bots now hold Stomp and Axe Dance during Dark Side. Shade keeps its movement speed with a shorter invulnerability window and less attack speed. Geomancer and Stormbinder have faster offensive spell cycles. All three nonhuman Wizards gain basic damage against units while structure damage stays unchanged. Wildkeeper gains that bonus gradually.

Sunmark protects its owner against the marked target. Stoneguard refreshes a smaller barrier. Shooters start with 350 less HP and gain 100 more HP per passive item, finishing 50 HP ahead at four slots. Opening Shooter wins against Warriors fell from 16 to 12 of 24. Opening Wizards won only 2 of 24 against Shooters, down from 6. With Prism raising the Runekeeper barrier from 16 to 18 HP, geared Warriors beat stationary Shooters in 20 of 24 duels, while geared Warriors and Wizards split their 32 duels evenly.

Run `godot --headless --script tools/fight_times.gd -- shooter` for the separate 2,400-gold test against level 30 heroes. Starting 28 m away and retreating for up to 20 seconds, Shooters won 4 of 24 against Warriors with body aim and 16 with periodic critical aim. Against Wizards those counts were 11 and 20. Stationary Shooters won zero against Warriors at both distances. The value of mobility is substantial.

The 14 m King army regression still passes all 132 cases. The other distances and mastery comparisons below are historical. In the [December 15 QA run](QA-2026-12-15.md), all 12 side-swapped bot matches finished. They averaged 49:31 against the 45-minute target. Ember won 10, and all 12 ended by regicide. Only one match registered keep damage. Retest how bots escort and intercept paid siege engines before adjusting the cost or durability of the engines.

## A 40-unit army against one hero

The [King army test](tests/test_king_army.gd) gives the King one focus order in open terrain. The heavy formation has 16 cavalry, 8 archers and 16 trained siege. The cheaper formation has 16 soldiers and 24 archers. Both deploy in five rows of eight. The hero targets the closest troop and uses abilities. The trial runs at 20 Hz with no reinforcements, structures, retreat or resupply.

Each column counts army wins across 66 matchups. These cover three King races, both Steel upgrades, four Warrior lineages, four Wizard lineages and three Shooter lineages. Warriors and Wizards have level 30, maximum skill ranks, seven Strength and seven Fortitude purchases, and four forged items. Shooters have four items, maximum armor and maximum upgrades on the carbine and Ember orb. These are deterministic matchups. Human play, alternative builds and terrain can change the outcome.

| Front rank distance | Mastery | Heavy wins | Cheaper army wins |
| --- | --- | ---: | ---: |
| 10 m | Siege works | 66 | 0 |
| 14 m | Siege works | 66 | 0 |
| 17 m | Siege works | 61 | 1 |
| 14 m | Citadel watch | 0 | 0 |

Run `godot --headless --script tests/test_king_army.gd` for the 14 m regression. Append `-- 10`, `-- 17` or `-- 14 watch` for the comparison runs. At 17 m, the Arcanist won five of six fights against the heavy formation. The one cheaper army win came from Human troops with Field drills against a Wildkeeper.

## Earlier balance pass

The Wizard starts with 3,400 HP and gains 150 HP per level through level 10. This moves 450 HP into the opening while keeping 4,750 base HP at level 10. Basic damage rises from 24 to 28. The Warrior gains 7.5% base power per level after 10, down from 8.5%. Level 30 Warriors still won all 64 tests against level 5 Warriors and Wizards.

The Shooter bot now saves the 12 gold needed for one standard refill when buying upgrades. The old 30-gold reserve prevented the first upgrade on a 400-gold budget. Hero XP payouts now count armor and the strongest weapon upgrade. Players get no extra XP for defeating an opponent who owns several equally upgraded weapons.

### Controlled duels

Run `godot --headless --script tools/fight_times.gd -- matrix` for all [220 before-and-after duels](hero-balance.csv). Role IDs 0, 1 and 2 mean Warrior, Shooter and Wizard. Lineages 0–3 mean Human, Elf, Dwarf and Orc. Winners 0 and 1 mean A and B regardless of side. A value of −1 means the duel timed out. Each pairing plays both sides. Opening heroes start at level 1. Geared heroes have 400 gold and leveling classes reach level 10. All begin 2.8 m apart, with no resupply, retreat or terrain.

| Outcome | Previous | Current |
| --- | ---: | ---: |
| Wizard wins against Shooter, opening | 0/24 | 6/24 |
| Shooter wins against Warrior, geared | 0/24 | 4/24 |
| Warrior wins against Wizard, both stages | 48/64 | 44/64 |
| Duels lasting 30–90 seconds | 213/220 | 215/220 |

The five exceptions were two 98-second Vanguard mirrors, two 25.30-second Sunwatch vs Arcanist duels and one unresolved Windrunner vs Wildkeeper duel at the 120-second cutoff. Seven of eight scripted 3v3 fights ended within the target window. The longest took 107.05 seconds. These are deterministic encounter tests. They do not estimate human win rates.

### Map and workers

Six additional guarded springs bring the total to 16. Four are on the mainland and the other two are on Westwatch and Northreach. The [route tests](tests/test_vale.gd) compare shortest paths from the muster points. After clearing the nearest mainland camps, two starting villagers reach and staff them in about 48 seconds for Tide and 49 seconds for Ember without combat.

| Spring | Tide | Ember |
| --- | ---: | ---: |
| Resource island | 243 m | 238 m |
| Mainland | 196 m | 199 m |

In the seven-minute opening probe before the six new springs, draft 3101 vs 0212 reached 420 and 401 study points respectively. The previous gap was 34 points. Both sides had staffed two springs and one other rich site. Workers with the same gathering job can now step past a stationary coworker at the edge of collection range. Regional stock budgets are unchanged.

### Final match sample

Run `godot --headless --script tools/balance.gd -- 2` for the two side swaps and `godot --headless --script tests/test.gd -- full` for the standard simulation.

| Tide vs Ember | Duration | Assault unlock, Tide / Ember | Peak population | Finish |
| --- | ---: | --- | --- | --- |
| 3101 vs 0212 | 42:51 | 39:52 / 40:06 | 105 / 105 | Tide by regicide |
| 0212 vs 3101 | 43:09 | 39:54 / 40:01 | 105 / 105 | Tide by siege |

Neither city suffered starvation in these runs. Before the western swap the same pairings peaked at 60 / 105. The standard match took 43:14. Across the three games the mean was 43:05, about two minutes short of the 45-minute target. Tide opened the assault first in both mirrored games, including the game where Ember won 25 of 37 shrines. More lineup pairs are needed to measure the advantage.

## Previous QA baseline · 14 December 2026

Bot Kings now secure a spring first and rank cleared camps by distance from the muster point. Previously, the order in which sites spawned could send a worker into midfield while a closer camp was available. In the opening of draft 3101 vs 0212, the study gap at seven minutes fell from 72 to 34. Both teams had three active claims by then.

Repeat the mirrored games with `godot --headless --script tools/balance.gd -- pace 2 0` and `godot --headless --script tools/balance.gd -- pace 2 1`. Lineup 3101 won by regicide on both sides in 42:21 and 45:52. The standard bot test finished in 43:18. This small sample still leaves a 20–24 second Tide advantage in unlocking the assault in the mirrored games.

The duel harness now follows the same backup equipment selection as live bots. In `godot --headless --script tools/fight_times.gd -- matrix`, the two late Windrunner vs Runekeeper duels resolved in 59.95 and 58.90 seconds. Of 220 trials, 213 ended within 30–90 seconds. One late Windrunner vs Wildkeeper trial reached the 120-second ceiling after all carried ammunition ran out. This arena has no resupply or recall. The timeout counts as an unresolved duel.

## Earlier Shooter armory and supply tests

The equal-gear Shooter duel exhausted the original 120 carbine rounds before either player won. With 24 loaded and 168 in reserve, the opening and geared tests finished in 38.55 and 37.80 seconds. A full refill costs 12 gold, covered by a single 20-gold assist. The free pistol refill gives a player with no gold a way back into play.

Run `godot --headless --script tools/fight_times.gd -- shooter` to repeat the late-game sample. Both sides get 2,400 gold and automated purchases. The leveling opponent reaches 30. Each cell counts Shooter wins in 24 duels covering every opposing lineage on both sides. The accurate variant aims at the head on every fourth carbine round. Movement, defenses and missed shots can change the actual critical rate. The opponent always closes distance.

| Starting separation and Shooter movement | Warrior, body aim | Warrior, mixed aim | Wizard, body aim | Wizard, mixed aim |
| --- | ---: | ---: | ---: | ---: |
| 2.8 m, stationary | 0 | 0 | 7 | 16 |
| 28 m, stationary | 0 | 0 | 3 | 15 |
| 28 m, retreat for up to 20 s | 0 | 11 | 11 | 18 |

Warriors remain a strong counter in these isolated duels. The test uses a carbine, a fixed movement rule and automated abilities. It does not measure player skill, weapon preference or outcomes in a full match.

## Level 30 progression · previous build

In one unmodified eight-bot simulation at 20 ticks per second, Tide won in 43:01. The table shows the [leveling heroes](README.md#progression-and-comebacks). One game cannot establish an average duration or a faction advantage. The large Wizard kill gap warrants testing more lineups.

| Hero | 10 min | 20 min | 30 min | Final level | Kills / deaths |
| --- | ---: | ---: | ---: | ---: | ---: |
| Tide Warrior | 7 | 14 | 18 | 29 | 7 / 13 |
| Tide Wizard | 8 | 16 | 24 | 30 | 19 / 2 |
| Ember Warrior | 6 | 11 | 17 | 25 | 6 / 12 |
| Ember Wizard | 6 | 9 | 13 | 21 | 1 / 19 |

The close-range test in `test_fights.gd` gives each side 400 gold and spends points as each level is awarded. A level 30 Warrior won 32 of 32 duels against level 5 Warriors and 32 of 32 against level 5 Wizards. Median durations were 31.7 and 20.9 seconds respectively. Both sides played each lineage combination. This setup excludes kiting, terrain and outside support. The standard late-gear comparison below still uses level 10 for continuity.

## Two Warrior kits · previous build

[Controls, damage and counters](README.md#choose-a-warrior) describe the current build. Earlier match reports below use previous Warrior kits.

The close-range arena runs at 20 ticks per second. It starts heroes within melee reach and excludes retreats, terrain, external troops and respawns. All 24 late Warrior versus Shooter pairings across lineages and team sides finished in the 30–90 second window after reducing Knife Motion from 125 every eight seconds to 100 every ten, shortening Swift of Grace to four seconds and limiting the echo to 450. One late Shade versus Shooter sample moved from 26.30 to 30.40 seconds.

In the standard fight sample, eight Warrior duels ran 57.90–87.00 seconds. Seven of eight team fights ended within target. The remaining starting-gear team fight lasted 105.35 seconds. This measures time to wipe the opposing team. First deaths occurred earlier, from 11.75 to 23.05 seconds. Run `godot --headless --script tests/test_fights.gd` for the duration checks and `godot --headless --script tools/fight_times.gd` for individual times.

## Tide Council playtest

[Watch the match](recordings/squad/index.html) or inspect the [original telemetry](recordings/squad/trace.jsonl) and [repeat run](recordings/return_test/trace.jsonl). Four Terra 6.1 agents gave orders to Tide at six checkpoints. Ember used the built-in bots. The second run replayed the saved orders, with the shrine destination tracking the live location. The first run targeted the north ford even when the shrine was in the south. In both runs the Wizard held a quiet grove for over 17 minutes. Future live sessions pause for decisions every 90 seconds.

| Metric | Recorded game | Revised build with saved orders |
| --- | ---: | ---: |
| Winner and duration | Tide · 47:33 | Ember · 43:41 |
| Shrine captures, Tide / Ember | 1 / 44 | 4 / 38 |
| Dragon | Ember | Ember |
| Tide field hero deaths | 42 | 38 |
| Warrior median return | 51 s (17 trips) | 31 s (18 trips) |
| Shooter median return | 51 s (15 trips) | 31 s (12 trips) |
| Wizard median return | 56 s (9 trips) | 36 s (7 trips) |

Return time uses one-second samples. Start on the first live sample within 15 m of the home shrine after a fallen sample. Stop at the first sample at least 300 m from the shrine. Discard incomplete trips. The timer excludes the wait for resurrection. All heroes filled their inventory by 05:27 in the recording. The new tonics were tested separately because the recorded agents never had that option.

The second match still had highly concentrated shrine control. The changed winner followed multiple gameplay and controller changes, including faster return travel and a side shrine after a three-capture streak. Use mirrored drafts with live reactions before drawing conclusions about which faction is stronger.


## Short crossings · 45-minute target

All seven [bridges](art/archipelago/headlands-bridge.webp) remain 9 m wide. The average deck length fell from 221 m to 71 m. Broader shore approaches give units space to spread out on either side. The capitals, resource sites and [island connections](art/archipelago/headlands-atlas.webp) stay in place. Both Warriors reached the first shrine by 1:20 in an opening simulation.

| Unopposed travel test | From Tide | From Ember |
| --- | ---: | ---: |
| Trained engine from muster to enemy keep range | 7:53 | 7:53 |
| Time on bridge decks during that march | 1:11 | 1:11 |
| Loaded transport from launch to enemy flank | 1:55 | 1:54 |

The land test uses a 2 m/s engine with terrain speed modifiers and no combat. Previously it spent about 3:09 on decks. The total march time changed little because land replaced the outer sections of the spans. The naval test measures sailing only. Both landings still bypass the bridge towers. Full-match duration on these shores has yet to be measured.

## Archived wider channels · 45-minute target

The previous layout kept seven 9 m wide bridges and the same regional deposits. The nearest shores were 105.6 m apart. Both Warriors could reach the shrine before it opens at 1:25.

| Unopposed travel test | From Tide | From Ember |
| --- | ---: | ---: |
| Trained engine from muster to keep range via bridges | 7:52 | 8:01 |
| Loaded transport from launch to the enemy flank | 1:39 | 1:41 |

The sea test ends outside the starting towers’ range. It excludes research, assembly, boarding, unloading and the final approach. A single transport carries one engine and loses it if sunk. The [archipelago tests](tests/test_archipelago.gd) check both landings and the assault requirement. A new full-match average remains unmeasured.

The simulations below predate the removal of King powers. Their race win rates include the old active abilities.

## Archived seven-bridge layout · 45-minute target

**The final 12 bot matches averaged 46:00**, one minute above target. The median was 46:11 and every match finished between 41:10 and 49:25. Across the four games tested at both the original and final settings (pairs 2 and 3, with sides swapped), the mean rose from 33:08 to 44:22. Times here use the [individual match records](archipelago-balance.csv) rounded to seconds.

| Settings | Games | Mean | Tide / Ember wins | Siege / regicide |
| --- | ---: | ---: | ---: | ---: |
| Original · 2,100 research · 21:30 wake | 4 | 33:08 | 2 / 2 | 3 / 1 |
| Trial · 3,060 research · 34:30 wake | 12 | 42:50 | 9 / 3 | 9 / 3 |
| Previous baseline · 3,240 research · 36:30 wake | 12 | 46:00 | 8 / 4 | 11 / 1 |

Research sets the pace without changing combat damage, movement or respawns. Three maintained claims take 37:46 from the first rich harvest to complete research. Two take 45:46. Veyra wakes shortly before a well-supplied team can attack so a five-minute Scale reward can support the opening push. The first team unlocked assault at 39:03 on average, leaving 6:57 of play. There is no live time limit.

**Balance remains uneven.** Tide unlocked first in all 12 final games. Ember never unlocked in two, and only one game ended in regicide. Check the two sides' routes to early harvests and the bots' courtyard decisions in follow-up playtests. These are six deterministic drafts played on both sides, with the same bot policies and no naval play. Human teams may contest supply more often, use transports or coordinate an earlier courtyard attack. The sample measures bot pacing and cannot establish a multiplayer win rate.

Run `godot --headless --script tools/balance.gd -- pace` for all six current drafts at 20 Hz, or append a pair ID and swap flag (for example `pace 2 1`) for one orientation. The CSV combines the first trial's tuning pairs 2, 3 and 5 with validation pairs 1, 4 and 6. The final pass repeats all six. Winner 0 is Tide and 1 is Ember. Event times are seconds from match start, with −1 for unobserved events. Breach, entry and palace hit record the earliest occurrence on either side.

The following sections preserve earlier experiments. Their map layouts and timings can differ from the current build.

## Dragon timing and castle pressure (previous map)

Veyra now warns both teams at **21:00** and wakes at **21:30**. The first wave of royal engines usually leaves around 25 minutes. Under the old rules, teams that secured the first dragon had a median of 53 seconds of Scale left when they unlocked assault. They now have **146 seconds**. The armor still reduces damage by 20% for five minutes and excludes buildings, walls and siege engines. Disrupting supply lines or destroying the first engine can still run out the clock.

The previous build's 24 recorded matches are the baseline. We tried 22:00 first, but the team that secured the dragon won 9 of 10 games with a kill. We tested 21:30 on the same six pairs and checked that setting on another six pairs. Each pair plays twice with sides reversed. The comparisons use first kills only. Breach and entry count games where Scale was active when the team that killed Veyra first broke the enemy gate or entered the courtyard. The first three ratios exclude games without a kill. The last three columns include every match.

| Pairs | Wake | Scale at breach | Scale at entry | Raid team wins | Siege / regicide | West / east | Median duration |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: |
| Tuning | 20:00 | 1/9 | 1/9 | 4/9 | 7/5 | 7/5 | 28:39.0 |
| Tuning | 22:00 | 7/10 | 7/10 | 9/10 | 8/4 | 4/8 | 28:57.0 |
| Tuning | 21:30 | 6/9 | 5/9 | 6/9 | 9/3 | 6/6 | 28:48.0 |
| Validation | 20:00 | 1/8 | 1/8 | 4/8 | 9/3 | 7/5 | 29:57.0 |
| Validation | 21:30 | 8/10 | 8/10 | 6/10 | 6/6 | 6/6 | 28:37.0 |
| All | 20:00 | 2/17 | 2/17 | 8/17 | 16/8 | 14/10 | 28:43.0 |
| All | 21:30 | 14/19 | 13/19 | 12/19 | 15/9 | 12/12 | 28:43.5 |

The median remaining buff at first courtyard entry was just five seconds across the 19 games with a kill, counting missed entries as zero. The advantage mostly covers the approach. Hero deaths including Kings changed from 1,794 to 1,788. The standard 46 duels and eight team fights produced identical times to the previous build, with 3v3 fights lasting 30.05–89.80 seconds. A team strong enough to secure the dragon may already be ahead. These bot matches cannot isolate the causal effect of armor or predict human win rates.

[Per-game results](raid-balance.csv) use 0 for West and 1 for East. Times are rounded seconds. A missing event uses −1. The at_ready, at_breach and at_entry columns give remaining Scale seconds at the specified event, or zero if inactive. Run `godot --headless --script tools/balance.gd -- raid 1290 0` for the first pair and repeat through index 11. Substitute 1200 for the baseline or 1320 for the 22:00 trial (indices 0–5). This override only changes the first spawn in the balance harness. Use `godot --headless --script tools/fight_times.gd` to check arena pacing.

## Castle assaults after the pathfinding update (previous build)

Siege won 11 of the first 12 baseline games. The goal was to give raiders time to enter the castle and give defenders a chance to respond while keeping matches close to half an hour.

* The gate takes 55% of incoming palace damage while intact, up from 40%. On a fresh castle, one uninterrupted royal engine now opens the gate on hit 12 and leaves 2,774 palace HP. It takes another 22.8 seconds to finish if nobody intervenes. The previous opening took 17 hits and left 2,034 HP. A hero attack on the gate, a repair or a second engine changes this timing.
* Royal engines launch every 90 seconds while supplied, up from 75. The first still leaves on readiness with the necessary buildings and an active claim. Trained siege remains available between waves.
* Development takes 2,100 points, up from 2,000. Keeping three claims active needs 24:29 of research starting with the first rich harvest. Losing an active site still slows research. The other assault requirements are unchanged.

### Side-swapped matches

Each row for tuning covers the same six pairs (0–5) in both directions. Validation uses six different pairs (6–11), with settings held fixed. The final column measures median time from the first gate breaking on either side to the end of the match. Every game finished before the 45-minute cutoff.

| Lineups | Rules | Siege / regicide | West / east | Median duration | After breach |
| --- | --- | ---: | ---: | ---: | ---: |
| Tuning | Baseline | 11 / 1 | 8 / 4 | 27:17.5 | 69 s |
| Tuning | Gate and waves only | 7 / 5 | 10 / 2 | 27:30.5 | 86 s |
| Tuning | Final | 7 / 5 | 7 / 5 | 28:39 | 102 s |
| Validation | Baseline | 9 / 3 | 3 / 9 | 27:03 | 128 s |
| Validation | Final | 9 / 3 | 7 / 5 | 29:57 | 163 s |
| All | Baseline | 20 / 4 | 11 / 13 | 27:12 | 87.5 s |
| All | Final | 16 / 8 | 14 / 10 | 28:43 | 116.5 s |

The first change opened more opportunities for regicide, but West won 10 of 12 tuning games. Extending development moved the median closer to 30 minutes and reduced that split on the same fixtures. On the validation lineups the median moved to 29:57, but the split stayed at nine sieges and three regicides. All four additional regicides came from the tuning set. Across both sets the side split moved from 11–13 to 14–10. These deterministic games cannot establish human win rates or map fairness.

**Dragon timing.** A team taking the first dragon at the usual time now has less of the five-minute armor effect left for the assault. Among games with a dragon kill, median time remaining when that team unlocked assault went from 118 s (21 games) to 53 s (17 games). The buff duration and armor stay unchanged.

**Fight pacing.** All 54 standard arena times were unchanged. All eight 3v3 fights finished in 30.05–89.80 seconds.

[Match results](assault-balance.csv) use 0 for West and 1 for East. Breach and entry columns name the attacking team, and −1 means the event did not happen. Times are rounded seconds. Reproduce the final rules with `godot --headless --script tools/balance.gd -- 0` through index 11. Run `test_stronghold.gd` for isolated castle checks and `fight_times.gd` for the arena.

## Earlier four-kit Warrior auras

The eight team fights in `godot --headless --script tools/fight_times.gd` lasted 30.05–89.80 seconds with a median of 57.18 seconds, previously 56.95. All 46 standard duel times were unchanged. The Warrior cannot benefit from their own aura.

The first pass gave Vanguard a bonus throughout combat and Sun Knight healing at any injury level. One team fight lasted 93.30 seconds and another ended in 29.30 seconds. The current bonuses favor different phases of a fight. Vanguard helps open a fight above half HP, Sun Knight rescues allies below half, and Reaver helps finish enemies below a quarter. Stonewarden rewards keeping a formation against distant attacks and slows. These scripted fights do not test large player-led armies.

## Wizard alternate spells

All three new spells cost 20 mana and share their corresponding lineage cooldown. Purify competes with a summon, Shatter with a new wall, and Frost pulse with a delayed attack. A wounded bot uses Frost pulse against approaching melee threats while they are still outside striking distance. Casting it whenever enemies were close stretched one 3v3 to 110.30 seconds.

The same eight team fixtures as the progression pass now last 31.05–89.05 seconds with a median of 56.95 seconds. All 220 duel winners were unchanged. Eight base Sunwatch versus Wizard duels lasted 0.25 seconds longer with Purify available. The count in the 30–90 second window remains 208. Reproduce with the two arena commands below. These stationary fixtures give little information about the value of slowing pursuers or opening a route through a wall.

## Hero progression and melee pressure (previous build)

Warriors were ending late fights too quickly. In that build, each level added 2% of base power and Strength added 5%, down from 7% each. Wizard scaling stayed at 7% for each, with 2,950 starting HP (+100). Shooters get 100 HP per paid slot, including Prism, for up to 400 extra HP. This gives them a durability curve without adding levels. The resurrection rules are unchanged.

Reaver's Frenzy now doubles attack speed for 2.5 seconds, with half a second of protection and 15% healing from eligible basic damage. Reaver won 5 of 12 duels against other Warriors, down from 12 of 12, counting both builds and both starting sides.

| Scenario | Median before | Median now | In 30–90 s before | In 30–90 s now |
| --- | ---: | ---: | ---: | ---: |
| All distinct hero pairs | 35.3 s | 43.6 s | 174/220 | 208/220 |
| Late Warrior vs Shooter | 22.5 s | 35.8 s | 6/24 | 20/24 |
| Late Warrior vs Wizard | 28.6 s | 39.7 s | 16/32 | 32/32 |
| Three heroes per side | 48.8 s | 58.8 s | 8/8 | 8/8 |

The team fights lasted 31.05–89.30 seconds. Median time to the first elimination rose from 14.55 to 17.03 seconds. The [duels](duel-balance.csv) deliberately start at melee range with body aim, repeated abilities and no deliberate retreat. Warriors still won 22/24 late duels against Shooters and 32/32 against Wizards. This measures survival under pressure. It cannot establish human win rates or the value of fighting from range.

Run `godot --headless --script tools/fight_times.gd -- matrix` for 55 distinct pairings at two stages with sides swapped. Roles 0/1/2 mean Warrior/Shooter/Wizard. Winner 0/1 identifies hero A/B even when swapped. Late heroes spend all available talent points at level ten and use the bot item builds. Omit `-- matrix` for the standard rotation including team fights.

### Full matches

The [first six pairs](progression-matches.csv) played on both sides before and after tuning. Median duration changed from 27:04.5 to 26:57. Siege and regicide went from 7–5 to 6–6. West and East went from 7–5 to 3–9. Recorded deaths fell from 921 to 835.

In the additional six pairs East won 5 of 12 games. Across all 24 current games, West won 10 and East won 14. There were 15 sieges and 9 regicides with a median duration of 26:57.0. This small deterministic sample warrants monitoring side bias in human play.

Run `godot --headless --script tools/balance.gd -- 0` and repeat through pair 11. Winner 0 means West and 1 means East. Blank baseline cells mark the additional fixtures.

## Resurrection timing (previous build)

Both lineups played on each side using the same simulation as the 10× castle setup below. The old clock-based returns are compared with level and equipment timers plus bot rescues. Reproduce with `godot --headless --script tools/balance.gd -- 0` and repeat with pair 1.

| Pair | Swap | Before | With rescues | Winner | Route |
| --- | --- | ---: | ---: | --- | --- |
| 0 | 0 | 28:17 | 29:22 | East | siege |
| 0 | 1 | 28:16 | 26:08 | West | regicide |
| 1 | 0 | 27:03 | 29:18 | West | siege |
| 1 | 1 | 28:37 | 28:38 | West | siege |

Median match length rose from 28:16.5 to 28:58. Three games ended by siege and one by regicide. Four scripted matches check pacing only. They do not measure how often human teams will choose to carry someone home.

## Hero fight timing (earlier durability pass)

The goal is a typical engagement lasting 30–90 seconds, measured from first contact until one side falls. There is no invulnerability window or scripted minimum duration. The [54 before-and-after trials](fight-times.csv) include every pair of field roles and eight three-on-three fights.

| Scenario | Previous median | New median | New range | In target |
| --- | ---: | ---: | ---: | ---: |
| 46 duels | 0.95 s | 36.83 s | 17.30–78.70 s | 37 of 46 |
| 8 team fights | 1.75 s | 48.80 s | 33.80–89.05 s | 8 of 8 |
| Combined | 0.95 s | 38.98 s | 17.30–89.05 s | 45 of 54 |

The median first elimination in a team fight was 14.55 seconds. A concentrated attack can still punish an isolated hero. The shortest duel was a fully equipped Warrior against a Shooter starting within melee range.

Run `godot --headless --script tools/fight_times.gd` to print the current matchup, equipment stage, lineage rotation, first elimination and end time. The arena uses 50 ms simulation ticks, continuous body aim, offensive abilities and defensive cooldowns. Fighters start 2.8 m apart and prioritize the lowest remaining health fraction. The rotation sets the first team's lineage index and the other side takes the next index, wrapping within each class. Late builds use the bot shopping list and maximum level where applicable. The round cuts off at 120 seconds. There are no respawns, external troops, terrain, disengagements or deliberate headshots. These are controlled pressure tests. Actual players can kite, take cover, chain blinds or focus fire more effectively.

### Castle checks with the new health pools

Each [castle trial](fight-matches.csv) uses pairs 0–3 from `balance.gd` with a side swap. The first two columns are damage multipliers against heroes for towers and for the palace and royal guard. Damage to regular troops is unchanged for those sources. Ordinary army attacks against heroes get a 3× multiplier and neutral attacks get 8×. Wizard summons use their own base damage.

| Towers | Courtyard | King HP / attack | Siege / regicide | West / east | Median duration |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 6× | 6× | 1,800 / 22 | 0 / 8 | 3 / 5 | 26:53.5 |
| 8× | 8× | 3,000 / 65 | 2 / 6 | 1 / 7 | 27:01 |
| **10×** | **10×** | **3,600 / 85** | **6 / 2** | **1 / 7** | **27:59** |
| 6× | 10× | 3,600 / 85 | 2 / 6 | 1 / 7 | 27:34.5 |

The selected row was closest to the half-hour target while retaining both victory routes. A reinforced castle still falls to three fully equipped heroes left uncontested in the courtyard regression. The side split is a concern. These small deterministic samples cannot establish fairness or player win rates.

**Additional lineups.** After selecting the tuning, pairs 4–7 ran twice each with sides swapped. West and east won four games each, with four sieges and four assassinations. Across all 16 matches using the selected rules, the median was 28:07 with 10 sieges and 6 assassinations. East led 11–5 overall. Run `godot --headless --script tools/balance.gd -- 4` to reproduce both sides of pair 4.

## Earlier balance passes

The following reports predate the current hero durability changes.

### Opening symmetry and courtyard defense

The [comparison log](courtyard-balance.csv) records deterministic games with fixed lineages, then the same lineages on opposite sides. Pairs 0–3 are the tuning set. The baseline includes the four previously recorded games for pairs 0 and 2 plus four new games for pairs 1 and 3. Each row below uses those same eight fixtures. Changes accumulate down the table.

| Rules | West / east wins | Siege / regicide | Median | First to assault won |
| --- | --- | --- | --- | --- |
| Baseline | 7 / 1 | 1 / 7 | 28:05 | 6 of 8 |
| Refresh recall at breach | 7 / 1 | 1 / 7 | 28:05 | 6 of 8 |
| Defend from inside the courtyard | 8 / 0 | 3 / 5 | 28:11.5 | 7 of 8 |
| Independent training formations | 6 / 2 | 3 / 5 | 27:39 | 8 of 8 |
| Rotate opening positions with the camps | 4 / 4 | 3 / 5 | 29:20.5 | 7 of 7, one tie |

**Additional games.** Pairs 4 and 5 were reserved until the rules were chosen. East won three of these four games and siege won one. Across all 12 final games, west won five, east won seven, siege won four and regicide won eight. Median duration was 28:54.5 with a range of 24:36 to 31:57. No game timed out.

**What changed.** Heroes and starting workers now have equal travel distances to corresponding rich camps. The two cities train into opposite formations. Previously, even a neutral spawn or an enemy construction order could shift the next recruit. Pairing offsets around the road keeps each city's first eight recruits evenly distributed. The ninth uses the center.

Defenders have another chance to recall at the instant the gate falls. The normal three-second channel, interrupts and cooldown after arrival still apply. This option alone changed no winner or match length in the eight fixtures. It gives human defenders a choice during a sustained alarm. The bot Wizard and heroes answering the King's call now return inside a breached gate and prioritize intruders there. Compare pair 0 with sides swapped. With just the recall change, west won by regicide at 29:33. With the courtyard response too, the defense held until west won by siege at 30:18. No health, damage, research or income values changed.

**What remains unresolved.** The team that unlocked assault first won all 11 games with a clear lead across the 12 final games. The other game had simultaneous unlocks. Four matches ended before the losing side unlocked assault. In five of eight regicides, seven seconds or less elapsed between the winning team's first recorded courtyard entry and victory. A first entry can also be an unsuccessful attempt. This makes early scouting and a preemptive return important. The side split alone cannot establish fairness. Each of pairs 1 and 2 still favored one side on both runs.

**Other comparisons.** With the original opening on pairs 0 and 2, running only the Shooter escort produced two siege wins in four games. Interception alone produced one. Both active produced zero. This is too small a sample to single out either behavior. The recorder accepts `godot --headless --script tools/balance.gd -- siege escort 2` and `intercept` to repeat these comparisons using current rules.

To repeat the final fixtures, run `godot --headless --script tools/balance.gd -- 0` through index 5. Rows labeled `rotation` and `holdout` use the current build. Other rows are historical steps. Times are rounded seconds, −1 means unobserved, and breach and entry are recorded for the attacking side. These are bot tests on a single map.

## Shooter rotations and counterplay

[Raw results from 12 deterministic bot games](siege-rotation.csv) compare the same lineups on opposite sides, with unchanged combat stats. Pair 0 isolates who changes tactics. Pair 2 checks whether the same pattern appears with different races. In the CSV, first hit and breach belong to the attacking side, in seconds. −1 means the event was never observed.

| Pair | Lineups using the new response | Original sides | Swapped sides |
| --- | --- | --- | --- |
| 0 | Neither | 0000 regicide 24:55 | 0000 siege 31:20 |
| 0 | First (0000) | 0000 regicide 24:54 | 0000 siege 32:27 |
| 0 | Second (1111) | 0000 regicide 24:56 | 0000 siege 32:21 |
| 0 | Both | 0000 regicide 24:54 | 1111 regicide 29:33 |
| 2 | Neither | 0212 siege 30:08 | 0212 siege 28:50 |
| 2 | Both | 3101 regicide 29:25 | 0212 regicide 28:51 |

In the swapped pair 0 game, the east team landed the first keep hit at 25:52 both when it alone adapted and when both teams adapted. Changing the western response brought the west team's gate breach forward from 31:25 to 28:45. That gave west a chance to win inside the courtyard. With the original sides the finish varied by only two seconds across all four policies.

**Balance risk.** West won all four games with both responses enabled, each by regicide. The median length was 29:08. These two pairs cannot establish side fairness or the long-run viability of siege. The next comparison should isolate escort and interception separately across more mirrored drafts, especially where defenders turn home early. Keep the existing combat values fixed during that test.

The baseline used the previous scripts. The one-sided runs suppressed observations for the other lineup. [Recorder options](STRATEGY.md#replaying-a-strategic-matchup) reproduce those choices in the current build.

## Siege and courtyard balance

The previous village economy tests produced one siege victory in 12 games. Royal guards now have 340 HP each, up from 260. Siege engines get a bonus for repeated hits on an exposed keep. Each engine starts at normal damage and gains 25 percentage points per hit up to +75%. A gap of more than three seconds resets that engine. The gate still diverts 40% while intact. The hit that breaks it earns no bonus.

[Match records](castle-balance.csv) compare the archived village runs with new simulations on the same six lineup pairs. Each pair played once from each side. Another six pairs tested the revision separately. All games ran at 20 Hz and finished before the 45-minute limit.

| Games | Median | Range | Siege / regicide | Tide / Ember |
| --- | ---: | ---: | ---: | ---: |
| Previous, pairs 0–5 | 29:03.5 | 24:54–31:50 | 1 / 11 | 8 / 4 |
| Revised, pairs 0–5 | 29:01 | 24:55–31:42 | 4 / 8 | 7 / 5 |
| Revised, pairs 6–11 | 27:56.5 | 24:38–31:11 | 6 / 6 | 6 / 6 |
| All revised games | 28:27 | 24:38–31:42 | 10 / 14 | 13 / 11 |

In the matched games, assault unlock times and dragon captures were unchanged. Pair 1’s first game ended with Ember killing the King while its own keep had 99 HP left. In pair 4’s first game, Tide won by siege without a hero entering the courtyard. The two changes were tested together. The results cannot isolate their individual effects or predict human win rates.

Run `godot --headless --script tools/balance.gd -- 0` with indices 0 through 11 for both sides of each pair. Run `godot --headless --script tests/test_stronghold.gd` for guard clearance, damage progression, interruption and gate spillover. In the CSV, west is Tide (0), east is Ember (1). Breach and entry times refer to attacks by that side. A value of -1 means the event was never observed. Keep HP is the defending side’s remaining health at victory, rounded to an integer and unavailable for archived matches.

## Earlier village economy

These results predate wood-only farms and the removal of irrigation.

[Population runs](population-results.csv) use the normal 20 Hz simulation. Lineup pairs 0, 2 and 3 with sides swapped had a median of **26:48.5** with the new economy and 1,850 research. At 2,000 research the median for those same games was **29:31**. Tide won all six, so the second round added pairs 1, 4 and 5 from both sides.

Across all **12 games at 2,000 research**, the median was **29:03.5**. Matches lasted 24:54 to 31:50. Tide won 8 and Ember won 4. There were 11 regicide wins and one siege win. This sample favors the courtyard route. Human play and more lineups are needed to measure side and victory route balance. Run `godot --headless --script tools/balance.gd -- 0` and repeat with 1 through 5 for the current build.

Peak resident counts sampled every ten seconds ranged from 24 to 105. Famine affected 4 of 24 cities and claimed 55 residents in total. Food columns count cumulative deliveries, excluding starting stock. A separate controlled test runs seven farms with no stored water for seven harvests in a 120-person city. It tests delivery capacity without combat or supply disruption. Reproduce it with `godot --headless --script tests/test_population.gd`.

## Castle breaches and supply after the dragon update

[Matched results](siege-results.csv) compare the previous dragon build with the revised assault rules. Each build ran the same three lineup pairs on both sides at 20 Hz. Repeat the current games with `godot --headless --script tools/balance.gd -- 0`, replacing 0 with 2 and 3 for the other pairs.

| Measure | Previous | Revised |
| --- | ---: | ---: |
| Median match length | 31:28.5 | 29:06 |
| Games with a broken gate | 1/6 | 6/6 |
| Games with a courtyard entry | 1/6 | 5/6 |
| Siege / regicide wins | 6 / 0 | 4 / 2 |
| Wins by the team securing Veyra | 3/6 | 2/6 |
| Combat hero deaths per game | 332 | 268 |

Previously, siege could destroy the keep while both gates were intact. Now a gate diverts 40% of siege damage from the keep until it breaks. Ranged bots keep moving through the entrance while fighting and prioritize guards once inside. Royal engine health depends on supply at launch. Longer late respawns give a surviving party time to follow through after a fight. These changes were tested together, so the results cannot isolate any one effect.

An intermediate run with gate diversion and longer respawns but without the final approach behavior or supply scaling still produced six siege wins. In the revised games, lineup 3101 beat 0212 by regicide from both sides, at 26:09 and 26:55. Both other pairs ended in siege in both directions. Each pairing had the same winning lineup after swapping sides. This sample shows both routes work and leaves race balance, human downtime and the value of Dragon Scale open for further playtesting.

Times in the CSV are rounded simulation seconds. The west and east gate, entry and keep-hit columns track attacks by that side, sampled every half second and at victory. A value of -1 means no observed event. Guard counts are for the defending side. Hero death counts exclude the King. Team 0 is Tide and team 1 is Ember.

## Earlier expanded Vale and castle victories

[Six bot games](stronghold-results.csv) ran at the normal 20 Hz simulation rate using three starting lineups with sides reversed. Use `godot --headless --script tools/balance.gd -- 0`, then repeat with 2 and 3. The timeout is 45 minutes. The CSV uses 0 for Tide and 1 for Ember.

| Pair | First game | Sides swapped |
| --- | ---: | ---: |
| 0 | 27:43 | 30:13 |
| 2 | 31:46 | 32:17 |
| 3 | 29:05 | 28:48 |

The median was **29:39**. Each lineup that won its first match also won the rematch. Every win was by siege. Both sides typically held three sites and could attack around 22 minutes. These games measure pacing under similar development conditions. They leave open how human teams will respond to raids and denial of resources.

The separate `test_stronghold.gd` scenario starts an equipped party at the castle approach with defending heroes away. It checks that normal combat clears the gate and four guards and defeats the King with the keep intact. Other checks cover recall, reinforcement costs, site transfers and wall bypass attempts. This does not measure relative win rates.

## Historical results on the smaller map

The following results predate the new economy, enlarged map and independent victory routes.

### Temporary troops and the cost of losing a fight

Killing a temporary unit used to pay as much as killing a trained soldier. A single pair of shrine treants could give a Warrior or Wizard 44 gold and 40 XP. That made a free reinforcement a substantial source of income for the opposing team.

Muster reinforcements, shrine treants and Wizard summons now pay **11 personal gold, 10 XP and 4 city gold** per kill. The usual class rules still apply. Shooters earn no XP and Kings direct both gold payments to the city. Troops that expire on their own give nothing. Destroying a wall still gives nothing. A summon that defeats an enemy still earns its Wizard the full reward for that target.

### Comparing the same lineups

The [336 match records](balance-update.csv) cover 168 games per build with the current backup and shrine AI. Each pairing plays from both sides. The 120 control games change just one role, while the 48 mixed games change several roles. The figures count team wins per appearance. These are deterministic rematches on one map, so small differences may come from a handful of matchups.

| Role | Race | Control before | Control after | Mixed before | Mixed after |
| --- | --- | ---: | ---: | ---: | ---: |
| Warrior | Human | 9/18 | 9/18 | 13/24 | 9/24 |
| Warrior | Elf | 9/18 | 13/18 | 14/24 | 16/24 |
| Warrior | Dwarf | 7/18 | 5/18 | 8/24 | 10/24 |
| Warrior | Orc | 11/18 | 9/18 | 13/24 | 13/24 |
| Shooter | Human | 7/16 | 9/16 | 21/30 | 16/30 |
| Shooter | Elf | 6/16 | 6/16 | 17/34 | 18/34 |
| Shooter | Dwarf | 11/16 | 9/16 | 10/32 | 14/32 |
| Wizard | Human | 14/18 | 12/18 | 16/24 | 13/24 |
| Wizard | Elf | 12/18 | 8/18 | 14/24 | 10/24 |
| Wizard | Dwarf | 4/18 | 7/18 | 13/26 | 10/26 |
| Wizard | Orc | 6/18 | 9/18 | 5/22 | 15/22 |
| King | Human | 5/16 | 9/16 | 24/32 | 21/32 |
| King | Elf | 9/16 | 6/16 | 14/32 | 16/32 |
| King | Dwarf | 10/16 | 9/16 | 10/32 | 11/32 |

| Games | Tide / Ember | Wins avoiding first death | Median duration |
| --- | ---: | ---: | ---: |
| Mixed before | 30 / 18 | 34/48 | 236 s |
| Mixed after | 24 / 24 | 30/48 | 236.5 s |
| Control before | 68 / 52 | 69/120 | 241 s |
| Control after | 75 / 45 | 74/120 | 240 s |
| All before | 98 / 70 | 103/168 | 238 s |
| All after | 99 / 69 | 104/168 | 238.5 s |

### Where the tradeoffs landed

With temporary rewards halved, the gap between the strongest and weakest races in controlled games fell from ten wins to five for Wizards and from five to three for both Kings and Shooters. Warriors moved the other way. Elf Warriors won 13 of 18 against 5 of 18 for Dwarves. Mixed teams split the map evenly, but Tide won 75 of 120 controls and took 399 shrines across all games to Ember's 262. The overall first-death numbers barely changed. These games give no evidence of an overall comeback improvement.

I kept the existing class stats. A trial with revised healing and a faster Rift left Dwarf Warriors at 3/18 in controls. A second trial with smaller healing changes and faster Stonewarden cooldowns raised that to 9/18, but Human Wizards won 15/18 against 4/18 for Dwarves. Both trials used the same 168 games. All 168 games on the selected build finished before the 450-second cutoff.

## Earlier King and Shooter balance

I reran the 48 mixed-lineup games and added 48 games where only one role changes. For each comparison, the same lineups play once from each side. The [192 game records](role-balance.csv) include both builds. Results describe these deterministic bots. They do not estimate human win rates.

### Gameplay changes

- Windrunner can reach a wounded teammate from 15 m away, up from 9 m. Renewal heals that teammate for 35 HP every 3 seconds, up from 25 every 4 seconds. It still restores 25 HP to the Windrunner on each activation.
- Sunmark grants 12% extra team damage for four seconds, down from 15%.
- Muster gives the two newly summoned Vanguard 1.5 seconds of protection. Existing allies still get four seconds. A trial with four seconds for reinforcements and shorter Ranger range overshot the goal. Human Kings won 26 of 32 mixed games in that trial.
- Royal Bloom restores 50 HP and grants three seconds of haste, down from 65 HP and five seconds. Ranger range is unchanged.
- Bot Warriors start moving toward the first shrine at 0:02 instead of 0:08. The shrine still opens at 0:15. Later rotations are unchanged.

### Team wins by role and race

In the control games both lineups are identical except for the role under test. Each race appears 16 times in that role. The mixed games change several roles together, so a result can reflect a teammate or matchup.

| Role | Race | Mixed before | Mixed after | Control before | Control after |
| --- | --- | ---: | ---: | ---: | ---: |
| Warrior | Human | 11/24 | 13/24 | — | — |
| Warrior | Elf | 15/24 | 14/24 | — | — |
| Warrior | Dwarf | 10/24 | 10/24 | — | — |
| Warrior | Orc | 12/24 | 11/24 | — | — |
| Shooter | Human | 17/30 | 20/30 | 12/16 | 8/16 |
| Shooter | Elf | 8/34 | 13/34 | 4/16 | 8/16 |
| Shooter | Dwarf | 23/32 | 15/32 | 8/16 | 8/16 |
| Wizard | Human | 14/24 | 16/24 | — | — |
| Wizard | Elf | 14/24 | 11/24 | — | — |
| Wizard | Dwarf | 10/26 | 13/26 | — | — |
| Wizard | Orc | 10/22 | 8/22 | — | — |
| King | Human | 9/32 | 18/32 | 8/16 | 8/16 |
| King | Elf | 26/32 | 18/32 | 10/16 | 12/16 |
| King | Dwarf | 13/32 | 12/32 | 6/16 | 4/16 |

### Side advantage and pacing

| Games | Tide / Ember wins | Tide / Ember shrines | Wins avoiding first death | Median seconds |
| --- | ---: | ---: | ---: | ---: |
| Mixed before | 22 / 26 | 95 / 116 | 20 / 48 | 243.0 |
| Mixed after | 25 / 23 | 118 / 113 | 27 / 48 | 268.0 |
| Control before | 18 / 30 | 92 / 130 | 29 / 48 | 246.5 |
| Control after | 24 / 24 | 128 / 107 | 21 / 48 | 279.0 |

All 96 final games finished within 450 seconds. Both bot Kings now advance after 6:40 when both palaces have fallen. One controlled game previously lasted 459 seconds. With this change it ended at 411. I reran both sides of all three pairings that reached 400 seconds. The other games ended before this behavior can activate.

The strongest improvement was side parity. Shooter controls also converged, though mixed teams still varied. King controls remain uneven. Elf Kings won 12 of 16 while Dwarf Kings won 4 of 16. Check those matchups with human players, especially how often Dwarf teams can afford siege and use Reforge.

## Neutral guardians

The [48 guardian matches](guardian-results.csv) replayed the Vale matchups on both sides. Tide won 22 and Ember won 26 again. Median duration dropped from 272.5 to 243 seconds, with a range of 168–439 seconds. Tide took 95 shrines and Ember took 116, down from 131 for Ember. These bot games test match flow. Human groups should still test whether the extra yield pays for the time spent clearing each camp.

## River crossings and resource changes

The [48 new bot games](vale-results.csv) repeated the same 24 matchups with sides swapped. All finished in 144–420 seconds. Tide won 22 games and Ember won 26, matching the previous build. Median duration increased from 253.5 to 272.5 seconds. Shrine captures went from 101 Tide and 113 Ember to **95 Tide and 131 Ember**. Check the approach to each ford in human playtests. These results alone cannot separate bot behavior from a map advantage.

In the new CSV, team 0 is Tide in the west and team 1 is Ember in the east. Shrine totals follow that order.

## Earlier balance pass before the river changes

Godot 4.7.2 simulated 24 fixed matchups on the Sundered Vale, playing each twice with the teams swapped. The original and revised builds each played 48 games at 20 ticks per simulated second. Every game had eight bots. Times are rounded to the nearest second.

| Measure | Before | After |
| --- | ---: | ---: |
| Tide wins | 16 | 22 |
| Ember wins | 32 | 26 |
| Unfinished after 450 seconds | 0 | 0 |
| Wins by the side that avoided the first hero death | 37 | 28 |
| Games over before royal siege at 120 seconds | 5 | 0 |
| Median duration (seconds) | 213.5 | 253.5 |
| Longest game (seconds) | 311 | 371 |
| Highest Warrior or Wizard level | 27 | 10 |
| Shrines captured by Tide / Ember | 77 / 105 | 101 / 113 |

### What changed in the earlier pass

- That build capped progression at level 10. Ordinary kills grant less XP and temporary walls grant no rewards. Repeat purchases of Power or Vitality are less efficient. A visible bounty rewards ending streaks of three or more hero kills.
- Hero bots use the shop and talents. Unit processing order reverses each tick and neutral guards start at mirrored offsets. Royal siege health caps at 2,400.
- Vanguard has a shorter defensive window and a smaller Quake. Reaver gains brief protection and can regain health during Frenzy.
- Shooters deal less damage to buildings, especially at long range. Sunmark gives 15% bonus damage. Windrunner can heal a nearby teammate once every four seconds when Renewal triggers.
- Wizard bots can find trees beyond the narrow patch ahead of them. The Archon and Geomancer summons have less health. The Stormbinder has a stronger Wildling and more frequent Tempest casts.
- Elf Rangers have less range and speed. Dwarf siege and tower damage bonuses are now 30%. Elf bot Kings aim Bloom at allies they can heal.

The [game guide](README.md) lists current prices, controls and spell effects. Players taking over a bot inherit its equipment. A substitute bot does not make new purchases for a player who disconnects.

### Team wins with each race in the earlier pass

Each entry counts the wins and appearances of teams that fielded that race in the indicated role. Roster choices are correlated. These numbers can highlight a matchup to investigate, but they cannot isolate one skill or predict results for human players.

| Role | Race | Before | After |
| --- | --- | ---: | ---: |
| Warrior | Human | 17 / 24 | 16 / 24 |
| Warrior | Elf | 16 / 24 | 13 / 24 |
| Warrior | Dwarf | 11 / 24 | 10 / 24 |
| Warrior | Orc | 4 / 24 | 9 / 24 |
| Shooter | Human | 20 / 30 | 22 / 30 |
| Shooter | Elf | 10 / 34 | 8 / 34 |
| Shooter | Dwarf | 18 / 32 | 18 / 32 |
| Wizard | Human | 16 / 24 | 14 / 24 |
| Wizard | Elf | 13 / 24 | 14 / 24 |
| Wizard | Dwarf | 14 / 26 | 14 / 26 |
| Wizard | Orc | 5 / 22 | 6 / 22 |
| King | Human | 16 / 32 | 13 / 32 |
| King | Elf | 18 / 32 | 21 / 32 |
| King | Dwarf | 14 / 32 | 14 / 32 |

## Reproduce the current build

Run these benchmarks from the project root. All three use 20 simulation steps per second and reverse the sides for each matchup.

```sh
godot --headless --script tools/balance.gd
godot --headless --script tools/balance.gd -- control
godot --headless --script tools/balance.gd -- heroes
```

The first command runs the 24 mixed pairings. The second tests every pair of Shooter races and every pair of King races with four fixed supporting lineups each. The third tests all six race pairings for each of Warrior and Wizard. The other three roles are all Human, all Elf or all Dwarf. Append `-- 0` to the first command or ` 0` to either of the others for just the opening pairing. Each RESULT line contains one game. SUMMARY includes win methods, games with a breach, median seconds after the first breach in completed games and wins and appearances in Human, Elf, Dwarf, Orc order, omitting Orc where unavailable. The control summary counts only the role that changed. The runner exits with a failure if a match reaches 75 minutes without a winner. On any timeout, the overall mean and median are null. The completed-game mean is reported separately.

[Earlier match data](balance-results.csv) covers the two builds before the river changes. Read each roster code as four digits in Warrior, Shooter, Wizard, King order. The races are 0 Human, 1 Elf, 2 Dwarf and 3 Orc. Tide starts west and Ember east. A first palace loss of -1 means both palaces were standing when the run stopped.

The first-death measure uses the first hero observed dead, even when a guardian dealt the last hit. Same-tick deaths are counted in slot order. The benchmark uses deterministic bot behavior, including the revised item purchases and targeting. It does not measure human aiming, coordinated wall placement, network latency or long-term win rates.
