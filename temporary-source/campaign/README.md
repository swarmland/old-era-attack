# Crownfall

An original 4v4 fantasy strategy and action prototype for Godot 4.7.2. The Sundered Vale is a single fixed map. Tide starts west and Ember starts east.

![The Sundered Vale from the Wizard camera](art/wards/play-wizard.png)

[Before and after slider](art/wards/compare.html) · [First-person view](art/wards/play-shooter.png) · [Warrior](art/wards/play-warrior.png) · [King overview](art/wards/play-king.png) · [Role picker](art/wards/lobby.png)

The current build pairs the Blender mesh kit with [bundled surface maps and an HDR sky](art/surfaces/README.md). Open the slider locally to compare the previous build with the walled towns, new palace, stone bridge, cowl and forest undergrowth from the same cameras. The [first visual pass](art/realism/compare.html) is archived separately. To capture the current build again, run `godot --script render_review.gd` from the project root. It saves staged solo views in `.tmp/review/` without overwriting the reference shots.

Earlier builds · [Watch the autumn gameplay demo](Crownfall-autumn.mp4) · [Original prototype](Crownfall-demo.mp4)

## Play

On this Mac double-click **Play Crownfall.command**, or import **project.godot** in Godot 4.7.2 and press F5. The Blender assets are already generated. Choose a banner and role, then **Play with bots**.

**First game?** Choose **Solo**, pick a role and lineage, then click **Tutorial** above **Play with bots**. The match stays paused while you open the map with **M**. Find the opposing palace, then press **M** again to start play. Follow the prompts to practice movement, two role actions and calling for backup. **H** skips the guide. **Enter** dismisses the final prompt. Either way, you keep playing the same match.

![Character selection](art/ui-mage.png)

Use **Up / Down** to change role and **Left / Right** to change lineage. Click a banner to choose a side. Each combination has a live 3D preview. **Enter** starts the selected mode.

- **Solo** fills the other seven seats with bots.
- **Host** starts a 4v4 game immediately. Open seats are filled by bots.
- **Join** shows the [host address field](art/ui-join.png). Pick an open role, enter the host’s reachable IP address and select **Join match**. Use the same build on a trusted network. Crownfall uses ENet over UDP 28470.

Press **Esc** to open the [match menu](art/ui-pause.png) for role controls, sound and graphics. Solo play pauses. Online matches continue. If the map, roster or building placement is active, Esc closes that first. Leaving requires [confirmation](art/ui-confirm.png). Ending a hosted game disconnects everyone. After a solo game, **Play again** starts a fresh match with your selected character.

The server runs combat at 20 ticks per second and sends compressed snapshots at 10 Hz. This early build has direct connections only. It has no public matchmaking, NAT traversal, account authentication, anti-cheat, or prediction for high-latency connections. Fog hides units in the client presentation. Clients still receive the whole board. Use it with trusted players.

## Match chat

- Hold **C** for the [chat wheel](art/chat-wheel.png), move the mouse toward a call and release **C** to send it to your team. Return to the center or press **Esc** to cancel. **Need help** also makes the same AI backup request as **V**.
- Press **Enter** for team chat or **Shift+Enter** for everyone. Type up to 120 characters, then press **Enter** to send or **Esc** to cancel. Opening chat brings back recent messages. The match continues while you type.
- Hold **X** to talk to teammates in multiplayer. Release to stop. **J** toggles both incoming and outgoing voice. The sound setting also silences playback. If the meter stays flat, check microphone access for Godot and the system input device.

Solo chat is local. Bots only respond to the backup command. Online, the host relays text and voice using your assigned role. Traffic is unencrypted, so play on a trusted network.

## AI teammates and opponents

Every match has one Warrior, Shooter, Wizard and King on each side. Start solo for seven bots or host a game for friends. The host chooses one of six starting lineup pairs for the AI. Players keep their own selections. The first human in an open seat can choose a race. Later replacements inherit that seat’s race, health, purchases and progression.

![Field roster showing one player and seven AI heroes](art/field-roster.png)

- **T** opens the live scoreboard. Compare palace health, King status, shrine captures and hero kills. Check ally health, AI tasks and respawn timers. Enemy hero health and assignments stay hidden. The match continues. Press **T**, **Esc** or **Close** to return.
- The [match summary](art/match-summary.png) shows kills, deaths and assists for each role. Stats stay with the role when control changes. Army and guardian kills can add a death without giving a hero a kill. A Wizard gets credit for kills by their summons.
- **M**, then **V** over a location or **middle-click** on the expanded map places a [team rally](art/team-rally.png) for 14 seconds. The flag appears on both maps. A dotted line points to the responding bot. Travel time counts, so rally early to contest a shrine or send help to a nearby ally.
- One free combat bot heads to the flag and fights nearby enemies. Bots already escorting or rallying stay on their current assignments. With no free bot, the team still gets the marker. Placing a flag starts the same 15-second cooldown as calling an escort.
- **V** outside the expanded map calls one available AI combat hero to cover you for 10 seconds. The 15-second cooldown starts only if a teammate answers. A Wizard is preferred when you are hurt. Kings stay on city duty.
- Below 40% health, a nearby AI teammate within 16 m can come to help for four seconds. Bots also cover shrine duty if the usual runner is down or busy. Players already on the shrine can take over the capture.
- When a guest disconnects, the host hands the character to AI and clears stale movement and targeting. A replacement can join that role mid-match. If the host leaves, the session ends.

The bots use rule-based decisions on the host. No external AI service is required. The [latest balance tests](BALANCE.md) include backup and shrine rotations.

## Performance

Use the **Graphics** button in the hall or press **F8** to switch modes, even during a match. Quality is the default. Performance turns off dynamic sun shadows, 3D multisample anti-aliasing, drifting leaves, extra grass, ferns, trail gravel and the screen pass for grading, contact shading and river reflections. Unit ground shadows, spell warnings, terrain and unit visibility remain active. The setting lasts until you quit.

### Walled towns and river update

One local run per mode at 1280 × 800 on an Apple M5 Pro with Godot 4.7.2 and the Compatibility renderer. Frame times are mean / 95th percentile in milliseconds. Changes of a few milliseconds can reflect system load.

| Scene | Previous Quality | Current Quality | Current Performance |
| --- | ---: | ---: | ---: |
| Setup (ms) | 1438 | 1556 | 1634 |
| Wizard at bridge | 14.86 / 20.09 | 17.01 / 26.27 | 15.89 / 25.19 |
| King with 64 extra troops | 24.30 / 25.90 | 26.13 / 33.42 | 22.59 / 27.34 |

The perspective cameras trace river reflections against visible scene depth. Offscreen scenery falls back to the sky and water material. Overhead views skip reflection tracing. Decorative town meshes are outside the playable bounds and take no part in targeting or pathfinding.

### First visual pass

The previous visual update was measured at 1280 × 800 on an Apple M5 Pro with Godot 4.7.2 and the Compatibility renderer. These are single local runs. Frame times show the mean followed by the 95th percentile in milliseconds. Performance cut the army scene from 2.39 million to 0.83 million primitives, though the frame time benefit varied.

| Scene | Before | Quality | Performance |
| --- | ---: | ---: | ---: |
| Setup (ms) | 925 | 1438 | 1768 |
| Wizard at the bridge | 17.15 / 25.83 | 14.86 / 20.09 | 15.89 / 19.06 |
| King with 64 extra troops | 22.63 / 29.05 | 24.30 / 25.90 | 23.12 / 27.19 |

### Historical benchmarks

The earlier [benchmark results](performance.csv) cover the optimization work preceding this visual update. Each figure below is the median of three run averages. Lower times are better.

| Workload | Previous | Quality |
| --- | ---: | ---: |
| Scene setup | 784 ms | 661 ms |
| Wizard frame at the bridge | 12.77 ms | 10.29 ms |
| King frame with 64 extra troops | 21.49 ms | 18.67 ms |
| Opening simulation tick | 1.85 ms | 0.66 ms |
| Crowded simulation tick | 3.39 ms | 1.26 ms |

The frame test uses 30 warmup frames and 120 measured frames per scene, with a fixed gameplay step and VSync requested off. Frame timings vary with system load. One baseline army run averaged 123 ms despite a 32 ms 95th percentile. The CSV retains that run and one separate Performance mode sample. These measurements cover local play only.

To repeat the comparison on this build, run the following commands from the project root. The headless run checks 300 simulation ticks per scenario and prints a hash of the final units, resources, shrine and pending attacks.

```sh
godot --script benchmark.gd
godot --script benchmark.gd -- fast
godot --headless --script benchmark.gd
```

## Tactical map

Press **M** to open the map, then **M** or **Esc** to return. Combat continues. Hover markers in the expanded view to identify them. The white arrow is you. The rectangle shows the overhead camera, while the wedge shows the direction and angle of the Shooter or Wizard view. Dark areas are outside team sight. Resources and palaces remain marked there.

- **King** can click or drag either map to pan, right-click to move, and press Space after closing to recenter. On either map, hover a resource and press **Q** for all villagers or **Shift+Q** for one. **G** returns everyone to automatic gathering. Aim **E** at a rally point on either map.
- **Warrior** can click either map to move. The dashed line marks a movement order.
- **Shooter and Wizard** get a free cursor while the map is expanded. Mouse look, firing and ability hotkeys resume after closing.

The King can also click training orders or select a building and click the ground to place it. Esc cancels placement. The Warrior can click shop rows. All existing number shortcuts still work.

[King HUD](art/light-west.png) · [Expanded map](art/vale-atlas.png)

## The Sundered Vale

![The Sundered Vale](art/vale-atlas.png)

Both cities share one fixed battlefield. Cross the timber bridge for a direct attack, or follow the curved trails to the [north and south shrine fords](art/light-ford.png). Trails grant **12% extra speed**. Wading across the river away from the three crossings costs **38% speed**.

![The bridge from the riverbank](art/light-bank.png)

Each city has unguarded gold, wood, stone and water nearby. Each half also has one rich site of each type. Gold rings mark these sites and purple dots show guardians. Defeat the site’s guardians (one to three per site) to unlock a site for **either team**. Guardians stay dead, so protect the route after the fight.

| Source | Stock | Per villager every 2 seconds |
| --- | ---: | ---: |
| Ordinary tree | 90 | 6 |
| Ordinary gold, stone or water | 180 | 6 |
| Rich site | 300 | 12 |

Kingdom specialties add 3 per harvest. Both teams draw from the same stock. Empty sites refill after **24 seconds**. Hover a visible site to check yield and reserves. As King, look for dashed worker routes and aqua rings around assigned sites.

## Neutral guardians

![A Wizard and Warrior at the stone camp](art/guardian-camp.png)

| Rich site | Leader | Special attack | Escorts |
| --- | --- | --- | --- |
| Gold | Gilt Warden | Gold Rush hits your marked position after 0.85 seconds for 36 damage. | None |
| Wood | Briarheart | Bramble deals 19 damage after 1 second and slows movement by 40% for 1.8 seconds. | 1 Sentinel |
| Stone | Basalt Titan | Tremor hits a 3.65 m radius around the Titan after 1.2 seconds for 48 damage. | 2 Sentinels |
| Water | Tidecaller | Geyser erupts at your marked position after 0.9 seconds for 32 damage. | None |

Watch the [red warning circle](art/guardian-warning.png). Step clear before it fills, or blind or defeat the caster. Each leader waits five seconds after the scheduled impact before starting another special. Hover a visible deposit on the map to see how many guards remain.

Guards engage within 7 m of the deposit and stop chasing beyond 10 m. Attacks from outside that boundary deal half damage. After five quiet seconds, guardians regain 9 HP per second. Wizards can awaken a rich tree only after the last guard falls. Doing so consumes that resource permanently.

## Win a match

Destroy the other palace and have the enemy King down at the same time. Heroes normally return after eight seconds. After your palace falls, new deaths take 16 seconds to respawn. A dead King cannot respawn without a palace. From 6:40 onward, bot Kings advance toward each other if both palaces are gone. Human Kings keep full control. Both sides receive a heavy siege unit at 2:00 and every 40 seconds thereafter while both palaces stand. Its health scales with match time up to 2,400 HP. Escort it down the middle road. A purple bar marks a neutral guardian. Your team shares sight, with extra range from scouts and the Shooter.

## Fight for the shrines

![Warrior capturing the north shrine](art/shrine.png)

The north shrine opens at **0:15**. Each window lasts 30 seconds, followed by 20 seconds of downtime before the opposite shrine opens. The [tactical map](art/vale-atlas.png) shows the next location. A gold diamond marks the objective.

Hold the circle with a living hero for four seconds. Troops and guardians cannot capture it. Both teams inside freeze progress. Leaving it empty slowly drains progress. An opponent must erase any progress you built before gaining their own. Sending several heroes helps defend the circle but does not speed up capture.

A capture grants **two treants** for 40 seconds, 50 city gold and 15 water. Each of the three combat roles on that team also earns 20 gold. Treants follow the King's march orders. Bot Warriors turn toward the north shrine two seconds into the match. After that, bots alternate Wizards and Warriors, leaving seven seconds before each opening until a palace falls.

## Survive a fight

- **B** starts a three-second recall to your home position while your palace stands. It restores 30% of maximum health and refills mana. Move, take damage, use a combat ability, fire, or press B again to cancel. A successful return has a 24-second cooldown.
- **Red striped circles** warn of enemy attacks. Blue circles belong to your team. Quake and Sunfall land after 0.8 seconds, Grenade after 0.95 seconds and Wizard damage spells after 0.65 seconds. A cast already in flight lands even if its caster falls. The damage check uses each target's collision radius.
- Damage an enemy hero in the last six seconds before defeat to earn an assist. Healing a wounded contributor, shielding them with a royal power or rallying them with War cry in the same window also counts. Each helper earns 20 gold once. The King sends that gold to the city. Warriors and Wizards also get 25 XP. Last hits keep their usual rewards.

## Roles

| Role | Movement and attack | Q | E | F | R |
| --- | --- | --- | --- | --- | --- |
| Warrior | Click ground to move or an enemy's feet to chase. Basic attacks are automatic. | Sweeping attack | Rush toward cursor | Defense or Frenzy | Delayed area attack |
| Shooter | WASD and mouse. Hold left click to fire. Right click toggles scope. | Grenade | Flash | Scope | Racial power |
| Wizard | WASD and mouse. Hold left click to attack in a forward cone. Aim at the ground for spells. | Heal an area | Damage an area | Summon an ally | Raise a temporary wall |
| King | WASD pans, wheel zooms, Space recenters. Click moves the King. | Assign workers to a resource | Send troops to cursor | Recall troops and King | Use the royal power at the cursor for 15 water |

Wizard spells cost 20 mana each. Hold the right mouse button to preview your wall. Press **Shift + Q** to center healing on yourself. Warriors use cooldowns without mana.

## Progression and comebacks

![Shop prices, a talent point and a 30 gold bounty on an enemy](art/balance.png)

**Warriors and Wizards** gain a level every 100 XP up to level 10. A hero kill grants 50 XP and a hero assist grants 25 XP. Most other kills grant 20 XP. Each level adds 20 maximum HP, 7% of base power and one talent point. Press **4** for another 7% of base power or **5** for 30 more HP. Shooters earn gold without leveling.

**Temporary troops** from Muster, shrines and Wizard summons grant half the usual reward when killed. That's 11 gold and 10 XP for a Warrior or Wizard, plus 4 city gold. Shooters get the gold only. A King sends all 15 gold to the city. Expiring troops and destroyed walls yield nothing.

**Bounties** appear above heroes who have defeated at least three enemy heroes without dying. End the streak to earn up to 45 extra gold on top of the usual 45. Three kills are worth 15 extra, four are worth 30 and five or more are worth 45. A King who claims the bounty sends it to the city. Death clears the streak.

Each combat role has four inventory slots. Each of these items costs 60 gold. Power bonuses add together and the shop shows the bonus from the next purchase.

| Key | Item | First copy | Each additional copy |
| --- | --- | --- | --- |
| 1 | Power | +20% of base power | +10% |
| 2 | Vitality | +60 HP | +35 HP |
| 3 | Blast radius | +0.85 m | +0.85 m |

Bot heroes spend earned gold and talent points every eight seconds. The first person taking over a bot inherits its purchases. After a human has claimed the role, a substitute bot leaves the player's inventory and talents alone.

See the [balance report](BALANCE.md) for the bot match comparison and its limitations.

## Choose a Warrior

The first player to take each Warrior slot picks a race independently of the King and Shooter. Replacements inherit that choice. Hover over the ability bar to see each skill and cooldown. Click an enemy to chase it. Rush away with **E** to break pursuit.

**Momentum** builds on basic hits against enemy units and guardians. You can change targets. Land three hits to empower **Q**, refreshing the six-second timer with each hit. A miss costs the cooldown but preserves your charge. Death clears it.

| Warrior | Q and its Momentum bonus | E | F | R |
| --- | --- | --- | --- | --- |
| [Human Vanguard](art/warrior-races.png) | Cleave gains 45 damage and 2 m of reach | Charge 9 m | Iron skin reduces damage by 68% for 3 seconds | Quake deals 135 within 6 m around you |
| [Elf Sun Knight](art/sun-knight.png) | Siphon heals you for 36 on hit. Empower it to also heal allies and yourself for 45 | Vault 13 m | War cry shields and hastens the group | Aim Sunfall at a distant cluster |
| [Dwarf Stonewarden](art/stonewarden.png) | Crush slows by 40%. Empower it to double the slow duration to 4 seconds and shield yourself | Tremor rushes 6 m and slows | Bulwark shields nearby allies for 3 seconds | Aim Fault line to slow enemies for 4 seconds |
| [Orc Reaver](art/reaver.png) | Rend hits wounded units harder. Empower it to recover 25 HP per unit, up to 75 | Pounce 10 m and gain haste | Frenzy shields you for 1 second. For 4 seconds it doubles attack speed and heals 25% of basic damage to units | Ruin deals 210 instead of 130 to units below half health |

All four ultimates land after 0.8 seconds. Sunfall and Fault line can target ground up to 18 m away. Quake and Ruin strike where you stood when you cast them.

![Reaver at full Momentum during Frenzy](art/warrior-combat.png)

## Choose a Shooter

![Shooter selection](art/shooter-races.png)

The first player to take each Shooter slot picks a race independently of the King. Replacements inherit that choice for the rest of the match.

Scope trades fire rate for power and range. Shooter attacks and abilities deal 65% damage to buildings within 18 m of the building edge and 30% beyond that distance.

Land three direct hits on enemy units or guardians to trigger your trait. Each hit renews the four-second timer under the reticle. You can switch targets. Misses and hits on buildings give no charge. Death clears it. Press **4** to spend 100 gold and one slot on a unique **Prism** that reduces the requirement to two hits.

| Race | Trait | R power |
| --- | --- | --- |
| Human Sunwatch | **Sunmark** makes the target take 12% extra damage from your team for 4 seconds. A finishing hit leaves you one hit from marking the next enemy. | **Rally** speeds up you and allies within 9 m for 4 seconds. Recharges in 13 seconds. |
| [Elf Windrunner](art/windrunner.png) | **Renewal** restores 25 HP and grants a short burst of speed. Once every 3 seconds it also restores 35 HP to the allied hero with the lowest health percentage within 15 m. | **Slipstep** dashes up to 7 m in your movement direction or forward if stationary. Solid terrain stops you. Recharges in 8 seconds. |
| [Dwarf Runekeeper](art/haven.png) | **Stoneguard** refreshes a 30 HP barrier lasting up to 5 seconds. | **Haven** protects allies inside a stationary 6 m radius for 5 seconds. Recharges in 16 seconds. |

## Choose a Wizard

The first player in each Wizard slot picks a race independently of the other roles. Replacements inherit the choice. Aim at the ground up to 18 m away. Each of the five blue bars in the spell panel pays for one spell. Mana regenerates at 4 per second and each basic hit on an enemy unit or guardian restores another 4.

| Wizard | Q healing | E damage | F summon | R terrain |
| --- | --- | --- | --- | --- |
| [Human Grove Sage](art/grove-sage.png) | Mend restores 85 HP within 5 m | Nova deals 95 within 5 m | Awaken turns a tree into a 260 HP treant for 38s | Rampart raises a straight wall for 10s |
| [Elf Archon](art/archon.png) | Bloom restores 60 HP within 8 m | Spark deals 132 within 2.5 m | Elder oak turns a tree into a 360 HP treant for 22s | Bastion spans five sections for 7s |
| [Dwarf Geomancer](art/geomancer.png) | Ward restores 45 HP and shields units for 1.5s | Rift deals 75 and slows units for 3s | Golem summons a 300 HP stone guardian on open ground for 16s | Citadel forms a reinforced V for 12s |
| [Orc Stormbinder](art/stormbinder.png) | Surge restores 50 HP and hastens units for 3s | Tempest deals 85 and drains up to 25 HP per unit, capped at 45 | Wildling turns a tree into a fast 230 HP treant for 18s | [Snare](art/snare.png) curves around the far side of the target for 6s |

**F** picks the nearest eligible tree within 4 m of your aim point, except for Golem. A green ring shows the selected tree. Transforming it removes that wood source for the rest of the match. Summons earn gold and XP for their Wizard on kills.

**Hold right click** to preview the wall without casting. Green sections fit and red sections are blocked. **R** places the clear sections for a single spell cost. Moving units and unseen enemies can affect the final placement. Failed summons and fully blocked walls cost no mana or cooldown.

![Stormbinder preview with three clear and two blocked sections](art/wall-preview.png)

## Choose a kingdom

![Race selection for the King](art/king-races.png)

Choose King, then choose one of the three races. The first human King on each side locks the choice for the match. A replacement inherits that city, including its treasury and orders. Team colors still identify Tide and Ember. A race affects the city, King and army. Your three teammates keep their own hero kits.

| Race | Workers bring back 9 instead of 6 | Specialty | R power |
| --- | --- | --- | --- |
| Humans | Gold | Vanguard soldiers move 25% faster and deal 35% more damage | **Muster** summons two Vanguard for 20 seconds beside a friendly unit or building. They arrive shielded for 1.5 seconds |
| Elves | Wood | Ranger archers move 15% faster and gain 2 m of range | **Bloom** heals living allies for 50 HP and speeds them up for three seconds |
| Dwarves | Stone | Towers and trained Breaker siege units deal 30% more damage | **Reforge** restores 160 HP to siege units and buildings, or 65 HP to a palace |

Each power also shields existing allies within 10 m of the cursor for four seconds. It costs 15 water and has a 20-second cooldown. Aim at an allied position. Empty casts cost nothing.

## Command the army

Click an Army group or press **Tab** to cycle. **Line** controls infantry and treants, **Ranged** controls archers and trained siege, and **Riders** controls scouts and cavalry. **All** issues one order to all three groups. New units inherit the current orders. Heavy royal siege reinforcements pursue the palace independently.

- **E** advances the selected group to the cursor. Aim at the battlefield or either map.
- **Shift+E** guards a position. Troops stay near the flag and return after a fight. Try guarding a mine with Line while Ranged pushes down the road.
- **F** recalls every group to defend the palace approach and sends the King home. **B** channels a personal recall without changing army orders.

## Running a city

Start by hovering open ground near your palace and pressing **7** to build an armory. **1** trains villagers. **2** and **3** convert an existing villager into a soldier or archer. **8** builds a stable for scouts (**4**). A university (**9**) unlocks cavalry (**5**, stable required) and siege (**6**, armory and villager required). **0** builds a defensive tower. Buildings must be within 17 map units of the palace. Orders resolve immediately. Hover over a row to see its requirements. The resource icons show costs and the small bars beneath each resource count assigned workers.

Automatic workers seek the nearest stocked, unlocked site when their source runs dry. Manually assigned workers wait for the refill. If a Wizard transforms their tree, they seek a new site. **Shift+Q** assigns the nearest available villager not already working at the targeted site, leaving other assignments intact. Point Q at gold, trees, mountains or water to reassign them as a group. The city also earns a small passive income. Guard exposed workers against raids. Every eight seconds a bot King checks the treasury, builds, trains and looks for allies to protect using the same prices as a player. Troops use simple steering and may bunch around obstacles.

## Project

- **warrior.gd**, **shooter.gd** and **wizard.gd** define hero races, skills and combat bonuses.
- **kingdoms.gd** defines the three city races, troop groups and royal powers.
- **guardians.gd** defines camp patrols, pursuit, recovery and special attacks.
- **vale.gd** defines the terrain routes, deposits, guardians and gathering rules.
- **bots.gd** selects lineups, manages seat handoffs and assigns AI escorts and shrine runners.
- **match.gd** contains the authoritative match simulation, economy and abilities.
- **game.gd** handles input, cameras, ENet and bot handoff.
- **world.gd** builds the meshes, animates leg pivots and renders combat effects. **arc.gd** draws the first-person crystal focus.
- **landscape.gd** places scenery and builds a grass mesh and seamless noise texture. **meadow**, **field**, **horizon**, **water** and **pulse** shaders render the terrain, wind, sky, shoreline and spells. **canopy** and **drift** animate treetops and falling leaves. **enamel** shades the heroes, bridge and mineral deposits. **telegraph.gdshader** draws the shrine, recall and delayed attacks.
- **hud.gd** and **sound.gd** provide the interface and synthesized sound.
- **art/Crownfall.blend** contains the editable low-poly models. Blender 5.2 generated it and **kit.json** from **art/forge.py**. The runtime reads the JSON. Regenerating overwrites both files. Preserve manual edits separately.

Run these commands from the project root with Godot and Blender on your PATH.

```sh
godot --headless --script test_menu.gd
godot --headless --script test_tutorial.gd
godot --headless --script test_bots.gd
godot --headless --script test_map.gd
godot --headless --script test_king.gd
godot --headless --script test_shooter.gd
godot --headless --script test_warrior.gd
godot --headless --script test_wizard.gd
godot --headless --script test_balance.gd
godot --headless --script test_guardians.gd
godot --headless --script test_vale.gd
godot --headless --script test.gd -- full
godot --script preview.gd
blender --background --python art/forge.py
```

The first eleven commands check menus, bots, the map, kingdom rules, hero races, balance and combat. Omit `-- full` to skip the accelerated bot match. The twelfth captures the menu and all four roles in `.tmp/`. The thirteenth rebuilds the art.
