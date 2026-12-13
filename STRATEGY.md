# Crownfall strategy and counterplay

**Design target.** At minute 20, two teams with the same lineages, the same bank and the same number of camps should still make different decisions about where to send their next hero. The deciding information should be something they worked to see.

The game has two finishes. Only siege destroys a keep. Heroes can win by entering the courtyard after the gate falls, clearing the royal guards and defeating the King. The following playbook describes ways to get there under the current rules. Its matchups are hypotheses for human playtests. Proposed changes appear at the end.

## What the match records suggest

In the [24 revised bot matches](castle-balance.csv), siege won 10 and regicide won 14. Three findings matter more than the split.

* The first team ready to assault won 18 times, the second team won five, and one game had a recorded tie. Four of the 18 ended before the other team unlocked assault. Early development looks valuable, but the teams able to win fights may also be the ones able to harvest.
* For the 14 regicides, the median delay from the eventual winner's first recorded courtyard entry to victory was 13.5 seconds. Six ended within ten seconds. First entry can be an earlier failed attempt. The median from gate breach was 38.5 seconds. A defender needs a reason to start rotating before the King is in danger.
* In nine of 12 side-swapped pairs the same lineup won both games. In six pairs the finishing method changed. A healthy split of finishes can coexist with a predictable winner. We need to test whether a losing lineup can reverse a rematch by changing its decisions.

These are archived simulations with shared bot policies. The [recorder](balance.gd) samples entry and breach every half second and stores rounded seconds. Reproduce the comparisons with the revised rows, treating −1 as unobserved, grouping by pair, and using the winning side's event times.

## Read the opponent

Press **T** to see the [field roster](art/scouting.png). The screenshot uses a staged match. The timer beside an icon is the age of an observation. A dash means no recent sighting. Hover over the five bottom icons for their names.

* Heroes show the last observed sector for 15 seconds. West and east are fixed compass directions. The river sector includes both approaches. A hero can leave the sector immediately.
* Farm, stable, armory and university sightings last 90 seconds. Siege sightings last 15 seconds. A farm exists at the start, so a farm icon alone says little. A stable can mean scouts or a future cavalry investment. An armory and university enable a siege plan but also unlock other troops.
* The client samples team sight every quarter second of game time. It remembers no hidden updates, counts, orders, exact positions or production queues. A destroyed building can stay in the notes until they expire. Reconnecting clears them. Use **M** to confirm live movement and **Z** to share a location.

The best call contains an observation, an uncertainty and a cheap test. For example, “Two north seven seconds ago. Could be Veyra. Send one scout and keep the other two heroes south.”

## Seven plans with answers

| Plan and intended finish | Evidence to look for | A skilled answer and its cost | How the original team can adapt |
| --- | --- | --- | --- |
| **Spring expansion**. Bank food, grow reserves and replace losses through a long siege. | Repeated spring renewals, several fields and visible grain deliveries. | Draw the escort toward a second spring, then contest the delivery route. Giving up the shrine for this is expensive if food is already stored. | Stop expanding once a reserve exists. Use the defending army to escort the next engine while the raiders are far away. |
| **Fast breach**. Reach the minimum development requirements, then send three heroes through the gate. | The Warrior and Wizard clear camps together. Hero sightings converge near the castle while the engine is elsewhere. | Buy the two extra guards while affordable. Keep a defender close enough to cover the three-second recall. A home defender gives up map pressure. | Show two heroes at the gate to draw the recall, then escort the engine or reclaim an unguarded camp. |
| **Siege escort**. Protect an engine through repeated hits. | Siege sighting followed by nearby hero sightings and a protected road. | Draw the escort off the road. Destroy the engine or deny it a successful keep hit for more than three seconds. Committing everyone outside leaves the court exposed. | Send the Warrior and Wizard through the breach when defenders leave. Keep the Shooter with the engine. |
| **Naval landing**. Reach Steel, research shipbuilding and land a trained engine behind the bridge towers. | A University, a transport offshore and a siege engine moving toward the beach. | Patrol the far shore with warships or hold a mobile reserve. Each defender at the beach weakens the bridge. | If the fleet draws a response, keep the loaded hull offshore and push the crossing with heroes. |
| **Supply denial**. Slow development, then win the next favorable assault. | Riders revisit worked camps. A spring changes hands soon after the villagers arrive. | Guard one valuable route, concede the distant site and take a closer one. Chasing riders across the map loses harvest time. | Attack the unguarded site just before an engine launch. If the opponent holds only one, taking it can delay a wave. |
| **Dragon conversion**. Secure Veyra and use five minutes of armor for a courtyard push. | Multiple heroes cross north after the 36:00 warning. A scout confirms the fight in the den. | If the gate is weak, threaten entry instead of racing north. Otherwise contest from inside the den while the opposing team is occupied. Splitting too late can lose both. | Leave one player screening the approach. If defenders turn north early, disengage and take a southern objective. |
| **Defend and reverse**. Hold the first assault, then use enemy respawn time to finish. | Extra guards, towers and a hero repeatedly seen close to home. | Decline the courtyard fight. Rotate through springs and rich sites, protect deliveries and build a stronger wave. This gives the defenders more time to develop. | Send one mobile group to renew a contested claim while the heroes threaten the exposed escort. |

### The commitments that make these answers work

**Map control has two clocks.** Past harvests count toward 4,200 supplies and two distinct sites. Those gains persist. Active claims last 100 seconds from the last harvest and affect research speed and royal siege. A team that wants to deny a wave must take the claim or keep it from being renewed. Briefly driving off a worker may do very little.

**A late raid has a deadline.** With an armory and university, a ready city can launch a royal engine every 90 seconds while supplied. At launch one, two and three active sites give 70%, 85% and 100% of its potential health. Stealing a site after launch does nothing to that engine. If it is already on the road, decide whether the next wave or the current one matters more.

**Time the breach together.** The gate takes 55% of incoming palace damage while intact. Against a fresh castle, one uninterrupted royal engine breaks the gate on its twelfth hit. With no repairs or extra damage, the palace then lasts another 22.8 seconds. Stage heroes near the door before it opens. Defenders can interrupt the engine while the royal guards occupy the raiders.

**Defenders can be baited, with limits.** A fresh castle alarm resets hero recall cooldowns. A gate breach resets them again, even under continuous pressure. Watch for the second rotation before committing to the King. A defending bot Wizard now moves inside the broken gate and prioritizes raiders in the courtyard. The three-second channel can still be interrupted. A feint buys the time opponents spend at home and walking back. Do not assume a full 24-second window on their next alarm.

**Veyra changes who can risk a fight.** Dragon Scale protects heroes and ordinary troops. Siege, buildings and walls remain vulnerable. When facing a buffed escort, the engine can still be the best objective. Dragon loot also supplies water, so a food or water shortage can reverse suddenly.

## Combine roles before choosing a finish

| Four-player lineup, ordered King / Warrior / Shooter / Wizard | First commitment | Decision if the opponent reads it |
| --- | --- | --- |
| Dwarf / Human / Elf / Dwarf | Trained Breakers increase siege damage. Iron Skin buys time, Slipstep checks a flank and Citadel splits a defense. | If the enemy sends riders around the wall, leave the Warrior with the engine. Use the Wizard to keep one route open for the Shooter to return. |
| Elf / Orc / Human / Elf | Rangers keep pace with a fast group. Frenzy and Sunmark reward a shared target, and Bastion can delay reinforcements. | If the courtyard is stacked, redirect to the next camp or shrine. Protect ranged troops and let siege draw defenders out. |
| Human / Dwarf / Dwarf / Human | Vanguard infantry and Bulwark protect a contested site. Haven and Mend keep workers and escorts in play. | If the other side avoids the fight, stop spending everyone on one camp. Move the Warrior and Wizard together to gain levels while the Shooter watches the crossing. |

These are starting ideas. Every lineup should be able to pivot without repicking. Test the defense against all three before adding a lineage-specific bonus.

## Force a split at the gate

The bot Shooter now decides whether to cover the leading royal engine, turn home, or join a breach. There is no extra damage, vision or movement speed. A human Shooter keeps full control.

* **Attacking with siege.** Look for **Cover siege** on the friendly roster. The Shooter takes a position ahead and to one side of the leading engine while the enemy gate stands. The Warrior can threaten the gate or peel off to raid a claim. The Shooter won't backtrack more than 14 m along the lane to join a fresh wave. If the engine falls, the screen ends.
* **Buying time.** Scout ahead of the home gate. Once per second the bot checks for a royal engine in team sight within 50 m of the keep. It moves to the muster point and gives the engine extra targeting priority. Beyond 60 m from home it attempts a normal recall. Losing sight clears the assignment on the next check. A recall already underway still costs time. A regular siege unit can hurt the keep without triggering this early rotation.
* **Punishing a rotation.** If you see the enemy Shooter return, use the brief numbers advantage elsewhere. Take a claim before their next launch or switch to the courtyard. An assault-ready Shooter within 18 m of an open enemy gate stays on the attack even when a royal engine threatens home. This is the window to race the keep. The King can still call defenders during an alarm.

Human backup and rally assignments, shrine duty, an active dragon expedition and the King's alarm response take priority over automatic siege duty. The other two heroes retain their own objectives. A player can therefore spend a rally on a different plan, at the cost of pulling the Shooter off the wave.

### Replaying a strategic matchup

Run `godot --headless --script balance.gd -- siege second 0` to let only the second lineup use these decisions. Replace `second` with `first`, `both` or `neither` to isolate the response. The number selects a pair in [balance.gd](balance.gd). Each run swaps sides and keeps the behavior with the lineup. Use `escort` or `intercept` to isolate just one behavior across both teams. Normal games use `both`. The switch exists only in the offline recorder.

## Choosing a response at 36:30

Two enemies were seen north. You have two springs and your King wants to send everyone to Veyra. Check your assault progress and the supply lines first. If you need four more minutes of research, a quick kill will leave little armor for the push. Then spend one player's time to test the read.

1. **The scout sees an active raid.** If the castle is still sealed, contest an enemy rich site to slow their research. On a later raid with an exposed gate, threaten the courtyard. Keep vision north. Count how many defenders take the recall.
2. **The scout sees an empty den.** Stop rotating. Check the central crossing for an escort and protect the next delivery. The enemy may have shown north simply to draw you away.
3. **The scout loses sight.** The old report is now uncertain. Keep one player between the threatened objectives and make a reversible move, such as renewing a claim. Avoid staking all three heroes on a stale marker.

The opponent can anticipate this response. Their visible pair can screen while the third hero escorts a siege wave. A good bluff costs time, positioning or resources. If the same feint always works for free, it needs a balance review.

## Playtest before changing numbers

Run four games per matchup. Keep the eight players and their lineages fixed. Swap sides for the second game. In games three and four, repeat those sides with the losing team briefed on the proposed answer. Let the first team adapt too. Rotate which team gets the briefing in later blocks to reduce practice bias.

| Controlled scenario | Change between attempts | What to record |
| --- | --- | --- |
| Three sites versus one contested site | Raid immediately before versus after a royal launch | Active claims at launch, engine HP, delivery losses, time to first keep hit |
| Courtyard pressure versus reserve guards | Recall at first approach versus at entry | Alarm, recall start and completion, guards alive, time to regicide, keep HP |
| Dragon threat versus split pressure | Full rotation versus one scout and two heroes elsewhere | First sighting, den engagement, forced recalls, gate damage, claims gained |
| Early lead versus recovery | Repeat the same losing draft with a changed opening | Time to assault, first correct read, cost of wrong reads, winner and finish |

Before the first rotation and at 36:30, ask each team privately what they think the opponent will do and which clue changed their mind. Compare that with the opponent's stated plan after the match. Watch for a single cheap observation that solves every read, or a response that requires knowing something the players could never see.

**Next experiments, only if playtests justify them.** If the optimal plan always takes the same three sites, try moving a temporary harvest bonus between publicly marked regions. If courtyard entry consistently leaves no response time, test a visible gate preparation cue before touching guard health. If every winning team builds both siege and a full hero push for free, test spending one shared reserve on either an accelerated wave or extra courtyard guards. Change one variable per block. Keep the two victory rules, the single map and the roughly 45-minute target.
