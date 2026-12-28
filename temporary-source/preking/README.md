# Crownfall

An original 4v4 fantasy strategy and action prototype for Godot 4.7.2. The Sundered Vale is a single fixed map. Tide starts west and Ember starts east.

![Crownfall role picker](art/preview.png)

[Watch the autumn gameplay demo](Crownfall-autumn.mp4) · [Original prototype](Crownfall-demo.mp4)

## Play

On this Mac double-click **Play Crownfall.command**, or import **project.godot** in Godot 4.7.2 and press F5. The Blender assets are already generated. Choose a banner and role, then **Play with bots**.

To play with friends on a trusted network, one player chooses **Host 4v4**. Each other player picks an unoccupied team and role, types the host's reachable IP in the field beside **Join**, then clicks **Join**. The game uses ENet over UDP 28470. The match starts immediately. Bots occupy empty slots and take over when players leave. Esc leaves a match. If the host leaves, the match ends for everyone.

The server runs combat at 20 ticks per second and sends compressed snapshots at 10 Hz. This early build has direct connections only. It has no public matchmaking, NAT traversal, account authentication, anti-cheat, or prediction for high-latency connections. Fog hides units in the client presentation. Clients still receive the whole board. Use it with trusted players.

## Tactical map

Press **M** to open the map, then **M** or **Esc** to return. Combat continues. Hover markers in the expanded view to identify them. The white arrow is you. The rectangle shows the overhead camera, while the wedge shows the direction and angle of the Shooter or Wizard view. Dark areas are outside team sight. Resources and palaces remain marked there.

- **King** can click or drag either map to pan, right-click to move, and press Space after closing to recenter. On the compact map, aim Q at a resource or E at a rally point.
- **Warrior** can click either map to move. The dashed line marks a movement order.
- **Shooter and Wizard** get a free cursor while the map is expanded. Mouse look, firing and ability hotkeys resume after closing.

The King can also click training orders or select a building and click the ground to place it. Esc cancels placement. The Warrior can click shop rows. All existing number shortcuts still work.

[King HUD](art/king-hud.png) · [Expanded map](art/tactical-map.png)

## Win a match

Destroy the other palace and have the enemy King down at the same time. Heroes return after eight seconds. A dead King cannot respawn without a palace. Both sides receive a heavy siege unit at 2:00 and every 40 seconds thereafter while both palaces stand. Escort it down the middle road. A purple bar marks a neutral guardian. Your team shares sight, with extra range from scouts and the Shooter.

## Fight for the shrines

![Warrior capturing the north shrine](art/shrine.png)

The north shrine opens at **0:15**. Each window lasts 30 seconds, followed by 20 seconds of downtime before the opposite shrine opens. The [tactical map](art/shrine-map.png) shows the next location. A gold diamond marks the objective.

Hold the circle with a living hero for four seconds. Troops and guardians cannot capture it. Both teams inside freeze progress. Leaving it empty slowly drains progress. An opponent must erase any progress you built before gaining their own. Sending several heroes helps defend the circle but does not speed up capture.

A capture grants **two treants** for 40 seconds, 50 city gold and 15 water. Each of the three combat roles on that team also earns 20 gold. Treants follow the King's march orders. Bots alternate sending a Warrior and Wizard until a palace falls.

## Survive a fight

- **B** starts a three-second recall to your home position while your palace stands. It restores 30% of maximum health and refills mana. Move, take damage, use a combat ability, fire, or press B again to cancel. A successful return has a 24-second cooldown.
- **Red striped circles** warn of enemy attacks. Blue circles belong to your team. Quake and Sunfall land after 0.8 seconds, Grenade after 0.95 seconds and Nova or Spark after 0.65 seconds. A cast already in flight lands even if its caster falls. The damage check uses each target's collision radius.
- Damage an enemy hero in the last six seconds before defeat to earn an assist. Healing a wounded contributor, shielding them with Ward or rallying them with War cry in the same window also counts. Each helper earns 20 gold once. The King sends that gold to the city. Warriors and Wizards also get 25 XP. Last hits keep their usual rewards.

## Roles

| Role | Movement and attack | Q | E | F | R |
| --- | --- | --- | --- | --- | --- |
| Warrior | Click ground to move or an enemy's feet to chase. Basic attacks are automatic. | Cleave | Charge toward cursor | Iron skin | Quake |
| Shooter | WASD and mouse. Hold left click to fire. Right click toggles scope. | Grenade | Flash | Scope | Sprint |
| Wizard | WASD and mouse. Hold left click to attack in a forward cone. Aim at the ground for spells. | Heal an area | Damage an area | Turn a tree into an ally | Raise a temporary wall |
| King | WASD pans, wheel zooms, Space recenters. Click moves the King. | Assign workers to a resource | Send troops to cursor | Recall troops and King | Shield nearby allies at cursor for 15 water |

The Sun knight trades Cleave for a healing strike, charges farther, rallies allies and targets a smaller area at range. The Archon heals a wider area, concentrates damage, awakens a tougher short-lived tree and raises a longer, shorter-lived wall. Wizard spells cost 20 mana each. Look down to heal yourself. Warriors use cooldowns alone.

The three combat roles can spend 60 gold per item with **1** for power, **2** for health or **3** for blast radius. Each has four slots. The Shooter gains gold without leveling and deals extra damage on headshots. Scope trades fire rate for power and range. Warriors and Wizards gain a level at 100 XP, earning 50 per kill and 25 per hero assist. Use **4** for strength or **5** for fortitude each level. This is a two-choice progression system, with a shared item shop and two presets per magic and melee role.

## Running a city

Start by hovering open ground near your palace and pressing **7** to build an armory. **1** trains villagers. **2** and **3** convert an existing villager into a soldier or archer. **8** builds a stable for scouts (**4**). A university (**9**) unlocks cavalry (**5**, stable required) and siege (**6**, armory and villager required). **0** builds a defensive tower. Buildings must be within 17 map units of the palace. Orders resolve immediately. Prices in the sidebar use g for gold, w for wood and s for stone.

Villagers gather automatically. **Shift+Q** assigns the nearest available villager not already working at the targeted site, leaving other assignments intact. Point Q at gold, trees, mountains or water to reassign them as a group. The city also earns a small passive income. Defend the workers from guardians. The bot King gets timed waves instead of playing the human economy. Troops use simple steering and may bunch around obstacles.

## Project

- **match.gd** contains the authoritative match simulation, economy and abilities.
- **game.gd** handles input, cameras, ENet and bot handoff.
- **world.gd** builds the meshes, animates leg pivots and renders combat effects. **arc.gd** draws the first-person crystal focus.
- **landscape.gd** places scenery and builds a grass mesh and seamless noise texture. **meadow**, **field**, **horizon**, **water** and **pulse** shaders render the terrain, wind, sky, shoreline and spells. **telegraph.gdshader** draws the shrine, recall and delayed attacks.
- **hud.gd** and **sound.gd** provide the interface and synthesized sound.
- **art/Crownfall.blend** contains the editable low-poly models. Blender 5.2 generated it and **kit.json** from **art/forge.py**. The runtime reads the JSON. Regenerating overwrites both files. Preserve manual edits separately.

Run these commands from the project root with Godot and Blender on your PATH.

```sh
godot --headless --script test_map.gd
godot --headless --script test.gd -- full
godot --script preview.gd
blender --background --python art/forge.py
```

The first command checks tactical map interactions. The second checks gameplay and runs an accelerated bot match. Omit `-- full` to skip the match. The third captures the menu and all four roles in `.tmp/`. The fourth rebuilds the art.
