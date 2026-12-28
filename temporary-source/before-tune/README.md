# Crownfall

An original 4v4 fantasy strategy and action prototype for Godot 4.7.2. The Sundered Vale is a single fixed map. Tide starts west and Ember starts east.

![Crownfall role picker](art/warrior-races.png)

[Watch the autumn gameplay demo](Crownfall-autumn.mp4) · [Original prototype](Crownfall-demo.mp4)

## Play

On this Mac double-click **Play Crownfall.command**, or import **project.godot** in Godot 4.7.2 and press F5. The Blender assets are already generated. Choose a banner and role, then **Play with bots**.

Use the same build on all computers. The Wizard update changes the multiplayer role selection message. To play with friends on a trusted network, one player chooses **Host 4v4**. Each other player picks an unoccupied team and role, types the host's reachable IP in the field beside **Join**, then clicks **Join**. The game uses ENet over UDP 28470. The match starts immediately. Bots occupy empty slots and take over when players leave. Esc leaves a match. If the host leaves, the match ends for everyone.

The server runs combat at 20 ticks per second and sends compressed snapshots at 10 Hz. This early build has direct connections only. It has no public matchmaking, NAT traversal, account authentication, anti-cheat, or prediction for high-latency connections. Fog hides units in the client presentation. Clients still receive the whole board. Use it with trusted players.

## Tactical map

Press **M** to open the map, then **M** or **Esc** to return. Combat continues. Hover markers in the expanded view to identify them. The white arrow is you. The rectangle shows the overhead camera, while the wedge shows the direction and angle of the Shooter or Wizard view. Dark areas are outside team sight. Resources and palaces remain marked there.

- **King** can click or drag either map to pan, right-click to move, and press Space after closing to recenter. On either map, hover a resource and press **Q** for all villagers or **Shift+Q** for one. **G** returns everyone to automatic gathering. Aim **E** at a rally point on either map.
- **Warrior** can click either map to move. The dashed line marks a movement order.
- **Shooter and Wizard** get a free cursor while the map is expanded. Mouse look, firing and ability hotkeys resume after closing.

The King can also click training orders or select a building and click the ground to place it. Esc cancels placement. The Warrior can click shop rows. All existing number shortcuts still work.

[King HUD](art/vale-west.png) · [Expanded map](art/vale-atlas.png)

## The Sundered Vale

![The Sundered Vale](art/vale-atlas.png)

Both cities share one fixed battlefield. Cross the timber bridge for a direct attack, or follow the curved trails to the [north and south shrine fords](art/vale-ford.png). Trails grant **12% extra speed**. Wading across the river away from the three crossings costs **38% speed**.

![The bridge from the riverbank](art/vale-bridge.png)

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

Destroy the other palace and have the enemy King down at the same time. Heroes normally return after eight seconds. After your palace falls, new deaths take 16 seconds to respawn. A dead King cannot respawn without a palace. Both sides receive a heavy siege unit at 2:00 and every 40 seconds thereafter while both palaces stand. Its health scales with match time up to 2,400 HP. Escort it down the middle road. A purple bar marks a neutral guardian. Your team shares sight, with extra range from scouts and the Shooter.

## Fight for the shrines

![Warrior capturing the north shrine](art/shrine.png)

The north shrine opens at **0:15**. Each window lasts 30 seconds, followed by 20 seconds of downtime before the opposite shrine opens. The [tactical map](art/vale-atlas.png) shows the next location. A gold diamond marks the objective.

Hold the circle with a living hero for four seconds. Troops and guardians cannot capture it. Both teams inside freeze progress. Leaving it empty slowly drains progress. An opponent must erase any progress you built before gaining their own. Sending several heroes helps defend the circle but does not speed up capture.

A capture grants **two treants** for 40 seconds, 50 city gold and 15 water. Each of the three combat roles on that team also earns 20 gold. Treants follow the King's march orders. Bots alternate sending a Warrior and Wizard until a palace falls.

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

**Warriors and Wizards** gain a level every 100 XP up to level 10. A hero kill grants 50 XP, a hero assist grants 25 XP and other kills grant 20 XP. Destroying a temporary wall gives no XP or gold. Each level adds 20 maximum HP, 7% of base power and one talent point. Press **4** for another 7% of base power or **5** for 30 more HP. Shooters earn gold without leveling.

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
| Human Sunwatch | **Sunmark** makes the target take 15% extra damage from your team for 4 seconds. A finishing hit leaves you one hit from marking the next enemy. | **Rally** speeds up you and allies within 9 m for 4 seconds. Recharges in 13 seconds. |
| [Elf Windrunner](art/windrunner.png) | **Renewal** restores 25 HP and grants a short burst of speed. Once every 4s it also heals the most wounded allied hero within 9 m for 25 HP. | **Slipstep** dashes up to 7 m in your movement direction or forward if stationary. Solid terrain stops you. Recharges in 8 seconds. |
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
| Humans | Gold | Vanguard soldiers move 25% faster and deal 35% more damage | **Muster** summons two Vanguard for 20 seconds beside a friendly unit or building |
| Elves | Wood | Ranger archers move 15% faster and gain 2 m of range | **Bloom** heals living allies for 65 HP and speeds them up for five seconds |
| Dwarves | Stone | Towers and trained Breaker siege units deal 30% more damage | **Reforge** restores 160 HP to siege units and buildings, or 65 HP to a palace |

Each power also shields allies within 10 m of the cursor for four seconds. It costs 15 water and has a 20-second cooldown. Aim at an allied position. Empty casts cost nothing.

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
- **match.gd** contains the authoritative match simulation, economy and abilities.
- **game.gd** handles input, cameras, ENet and bot handoff.
- **world.gd** builds the meshes, animates leg pivots and renders combat effects. **arc.gd** draws the first-person crystal focus.
- **landscape.gd** places scenery and builds a grass mesh and seamless noise texture. **meadow**, **field**, **horizon**, **water** and **pulse** shaders render the terrain, wind, sky, shoreline and spells. **telegraph.gdshader** draws the shrine, recall and delayed attacks.
- **hud.gd** and **sound.gd** provide the interface and synthesized sound.
- **art/Crownfall.blend** contains the editable low-poly models. Blender 5.2 generated it and **kit.json** from **art/forge.py**. The runtime reads the JSON. Regenerating overwrites both files. Preserve manual edits separately.

Run these commands from the project root with Godot and Blender on your PATH.

```sh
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

The first nine commands check the map, kingdom rules, hero races, balance and combat. Omit `-- full` to skip the accelerated bot match. The tenth captures the menu and all four roles in `.tmp/`. The eleventh rebuilds the art.
