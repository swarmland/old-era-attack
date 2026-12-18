# Headless QA • December 15, 2026

Starting revision `db64f13`. Godot 4.7.2 on macOS. Tests used local simulation, in-memory client snapshots and a loopback ENet server. All times in the simulations use a 50 ms step. No external server, graphics driver or human playtest was involved.

**Final run** — 3,956 checks passed across 49 suites, including the full bot game and localhost multiplayer. GDScript and Python lint passed.

## Reproduced and fixed

| Symptom | How to reproduce | Fix and regression coverage |
| --- | --- | --- |
| A city at 15 residents could buy its sixteenth after losing its only spring crew. Returning the worker also left recruitment blocked until the next economy update. | Staff a claimed spring with two villagers, send one to hold position, then recruit before the next update. | Recheck living, present workers for training, fleets and reserve guards. Compute the periodic water count after staffing farms. Bot fleet plans now use the ship returned by a successful purchase. [Population tests](tests/test_population.gd) cover both teams, resources and immediate restaffing. |
| Joining a Warrior seat cleared an enemy stun or taunt. | Control a bot Warrior, take over its seat before the effect ends and issue a move. | Separate the equipment reset from the death reset. [Handoff tests](tests/test_bots.gd) verify the new controller remains locked until the original expiry. |
| A Wizard who switched schools inherited the Human shield and an unusable healing orb. | Take a Human bot's seat during Destruction after the first pulse, while Arcane Shield is active. Choose Elves. | Cancel the outgoing channel before removing its private spell state. [Handoff tests](tests/test_bots.gd) also verify a same-school takeover retains the shield and stored charge. |
| Villagers cycled between a mountain and a guard while trying to reach gold. | Walk from (−22.61, 30.99) to (−23, −14) or from (22.00, −34.79) to (23, 14). A guard occupied a required corner. | A mover stalled within one cell of an intermediate waypoint tries the next segment. Collision, shore and gate checks still apply. [Navigation tests](tests/test_navigation.gd) cover both routes and bound the number of searches. |
| Fleet members sailed toward a distant port when a formation offset crossed the map edge. An inland order could split a landing across two beaches. | Order six transports to (570, 414) or (−462, −306). The southeast order sent three ships nearly 300 m away. | [Fleet routing](sim/navy.gd) now centers water berths on the selected area and subsequent landings on the lead berth. [Archipelago tests](tests/test_archipelago.gd) cover all four corners, open water and Eldergold. |

## Test reliability

The score test reported that the battle and regional layers were out of time in 18 of 20 instrumented runs under load. The sampled difference was about 3 ms. The combined assertion also required the song to have reached 300 ms. The startup timer could expire during loading, before playback had reached that point. [The revised test](tests/test_score.gd) waits for 350 ms of actual audio progress with a two-second deadline, then checks playback and layer alignment separately. The original 80 ms synchronization limit is unchanged. All 20 repeats passed. This checks driver timing, not subjective sound quality.

## Repeat the checks

```sh
python3 run_tests.py --full --network
godot --headless --script tools/benchmark.gd -- endurance 0
godot --headless --script tools/benchmark.gd -- endurance 0 handoffs
godot --headless --script tools/benchmark.gd -- endurance 0 handoffs swap
godot --headless --script tests/test_navigation.gd -- matrix
godot --headless --script tests/loopback_soak.gd -- 3300 potato
make lint
```

Use draft numbers 0 through 5. The endurance runner compares every installed field with that team's projected state and omits bursts of three updates. The handoff variant alternates teams, cycles roles and starts each new controller without a baseline. The swap option exchanges the opening bot lineups and reverses the joining order. The first controller for each seat picks a school or race, which can override the bot choice. A controller holds a seat for three simulated seconds every 30 seconds. The run fails on rejected joins, mismatches or no winner by 75 simulated minutes. These runs exercise serialization and recovery. The separate loopback suite tests actual connections.


Run the ENet tests separately. Each needs exclusive access to UDP port 28470 on localhost. The long test starts one dedicated host and two client branches in the same Godot process. It runs for the requested number of seconds and finishes its current cycle before exiting. It tests actual ENet delivery within one machine. It cannot reproduce independent device clocks or public network behavior.

## Movement and fleet checks

- Both cities reached every rich site in a direct test (102 routes). An initial alert for idle bots used the player order field. All flagged bots were within half a metre of their assigned waiting positions. These were excluded from the bug count.
- The extended test checks 51 × 50 directed paths at eight speeds from 3 to 10 m/s, alternating teams. All 20,400 traversals reached gathering range. It holds guards in place and disables combat. A unit can move away from its destination to find a bridge, so stalls are measured by displacement over 20 seconds.
- A separate sweep sampled 368 fleet targets with six ships each. Destinations below the berth spacing threshold fell from 132 to zero. All 738 destinations from inland orders had land on the intended island within unloading range. This sweep checks route endpoints and shoreline geometry. The short suite also sails transports and unloads troops.


## Network checks

- The first hour-long loopback run completed 125 cycles with 63 forced reconnects and a match reset. That temporary test revisited a subset of seats. The [revised runner](tests/loopback_soak.gd) advances each team's role independently. In 3,300 seconds it logged 124 cycles, 125 joins, 62 forced reconnects and 124 missing baselines. Each seat received 15 or 16 joins. All periodic samples reported zero orphan nodes. Both runs released the peer and snapshot queues on exit.
- The sandbox initially prevented binding a socket. The loopback checks then ran with local networking enabled. Standalone sandboxed runs also emitted a macOS certificate lookup message. These checks do not use TLS or contact an external service.
- The twelve paired takeover simulations finished after 1,440 joins. Both projections matched across 834,240 installed snapshots with 26,612 intentionally skipped sends. The side-swapped runs started before the last fleet formation adjustment. The final suite verified the changed fleet orders in isolation.

## Balance observation

Ember won 9 of 12 paired takeover simulations. Mean duration was 59:47. Each pair used a single deterministic draft and a scripted sequence of short player visits. The experiment changes two factors together, the opening lineup and the order of player arrivals. It cannot isolate a map advantage from startup timing or bot behavior. No combat values or team bonuses were changed.

| Draft | Tide joins first | Reversed lineup, Ember joins first |
| --- | --- | --- |
| 0 | Ember · 69:59 | Ember · 57:08 |
| 1 | Ember · 53:09 | Tide · 67:19 |
| 2 | Ember · 42:55 | Tide · 42:55 |
| 3 | Ember · 73:12 | Ember · 61:28 |
| 4 | Ember · 64:09 | Ember · 65:08 |
| 5 | Ember · 57:05 | Tide · 62:55 |
