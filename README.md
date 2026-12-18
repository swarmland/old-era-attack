# Old Era Attack

[Strategy and counterplay](STRATEGY.md) · [Contributing](CONTRIBUTING.md) · [DevOps and playtest releases](DEVOPS.md) · [Testing](#testing)

An original 4v4 fantasy strategy and action prototype for Godot 4.7.2. The Sundered Vale is a single fixed map with [two victory routes](#win-a-match). Tide starts west and Ember starts east.

[![Old Era Attack gameplay with a first-person shooter, settlement building and a mage battle side by side](art/gameplay-demo.jpg)][demo]

**[▶ Watch the narrated 4v4 gameplay demo (1:14)][demo]** · [Download the MP4](recordings/promo/Old-Era-Attack-Gameplay.mp4) · [Run a headless agent match](playtest/README.md)

[demo]: https://github.com/swarmland/old-era-attack/raw/refs/heads/main/recordings/promo/Old-Era-Attack-Gameplay.mp4

![The Sundered Vale crossing](art/valley-light/after-pass.png)

[Compare the woodland pass](art/craft/compare.html#elder) · [Scenery and portraits](art/craft/compare.html) · [Compare the new lighting](art/valley-light/compare.html) · [Wizard](art/valley-light/play-wizard.png) · [King](art/valley-light/play-king.png) · [Earlier preset comparison](art/alpine/compare.html) · [Dragon breath](art/alpine/ultra-play-dragon-breath.png) · [Spells](art/alpine/ultra-spells.png) · [Graphics settings and benchmarks](#performance)

[Watch the particle comparison](Crownfall-Particles.mp4) for fire, frost, renewal, storm magic, radiant bursts, river crossings and dragon breath. Recreate the seven scripted scenes with `godot --fixed-fps 30 --script tools/render_particles.gd -- latest`. Use `potato` in place of `latest` for the lowest preset. Each run writes 315 numbered frames to `.tmp/particles/<name>/`.

[Watch the 15-second animation comparison](Crownfall-Animations.mp4) for the Warrior, Wizard, Shooter, King and cavalry. The reel drives each rig with scripted movement and combat events. Run `godot --fixed-fps 30 --script tools/render_motion.gd` to capture the current 450 frames in `.tmp/motion-reel/`. A new run replaces those numbered frames.

[Compare the playable lineages, troops and guardians](art/cast/index.html) in Godot renders of the previous and current builds. Choose a group and drag across the image. Open the concept sheet or a Godot portrait below the slider. Run `godot --script tools/render_cast.gd -- latest` to reproduce all eight lineups in `.tmp/cast/latest/`. Append group names such as `warriors riders` to render a subset. See the [character pipeline](art/champions/README.md) for source art, rigging, LODs and the motion review.

The current build pairs the Blender kit with [bundled surfaces and an HDR sky](art/surfaces/README.md), wind-driven spruces and a mountain range shared by rendering and water reflections. Run `godot --script tools/render_review.gd -- alpine` to capture the staged gameplay views in `.tmp/review/`. Add `potato` after `alpine` to capture the low-end preset. The [walled towns](art/wards/compare.html) and [first visual pass](art/realism/compare.html) comparisons are archived separately.

Earlier builds · [30-second trailer](recordings/promo/Old-Era-Attack.mp4) · [Watch the autumn gameplay demo](Crownfall-autumn.mp4) · [Original prototype](Crownfall-demo.mp4)

[Compare the three royal guards on Potato and Ultra](art/cast/index.html#household). The Human Lionguard wears a plumed helm, the Elf Dawnwatch a winged crown and the Dwarf Sunforge a bronze sun mask.

## Play

On this Mac double-click **Play Old Era Attack.command**, or import **project.godot** in Godot 4.7.2 and press F5. The Blender assets are already generated. Pick a role and select **Play with 7 bots** to start a solo match.

**First game?** Select a role to see its in-game camera and first three tasks. In **Solo**, click the tutorial button for that role. The guide runs inside a solo match. **N** skips the current exercise and **H** ends the guide while keeping your match.

1. Press **M** to find the enemy keep. Press **L** to see the [nearest rich spring](art/tutorial-water.png). Staff captured springs to raise the population cap.
2. Close the map with **M**. Hold **F1** and move the pointer over any highlighted ability. Release **F1** to start the clock. If F1 is unavailable, press **N** to continue.
3. Follow the gold highlights to move and practice three actions. For Warriors and Wizards, learn each highlighted skill by clicking its gold **+** before casting. The Warrior practices E, Q and F. The Shooter zooms, takes a practice shot and reloads. The Wizard practices E, Q and R. Elves plant a grove and awaken it. The King starts gathering, sends the army and [checks the farm](art/tutorial-farm.png). During that lesson, **Space** returns the camera to the farm.
4. Press **V** to call an AI escort. If you recently rallied, wait for the shared cooldown. Press **Enter** to dismiss the final card and continue playing.

![Warrior role with gameplay preview and first steps](art/interface/painted-menu.webp)

Use **Up / Down** to change role. **Team & character** lets you change your starting side and race, inspect bonuses and preview the character in 3D. **Left / Right** opens that view and cycles races. **Done** or **Esc** returns to the overview with your choices intact. **Enter** starts the selected mode.

- **Solo** fills the other seven seats with bots.
- **Host game** opens a waiting room. Keep **Invite only** selected for a private game or choose **Open by IP** for direct admission.
- **Join game** accepts a private invite or an open host’s address.

### Play with friends

1. Pick a role and select **Host game → Create lobby**. Check the [lobby address](art/private-lobby.png). Use **Next IP** to switch network interfaces or type the address your friends can reach.
2. Select **Copy invite** and send it privately. The invite contains the address and an automatically generated session password. Anyone with that string can join an available seat until the host ends the session.
3. Friends pick a preferred role, then **Join game → Paste → Join lobby**. Review the [live seat picker](art/seat-picker.png), choose an open role and press **Join Tide** or **Join Ember**.
4. Check both teams and select **Start match**. The clock stays at zero until then. Bots cover empty seats. To invite someone mid-match, the host can use **Esc → Copy invite**.

**Best fit** recommends a seat within the chosen server. It favors the smaller human team, then your preferred hero role, lineage and banner. King is a separate preference. If you picked a hero, the game only suggests King when all hero seats are taken. You can choose another open seat to play alongside friends. Nobody changes teams automatically.

**Held** means the seat is reserved for a returning player. Lost connections and requested breaks both reserve the seat for 10 minutes. **Inherited** means the character keeps a previous player’s lineage. You can wait up to a minute for an opening. If someone takes your seat first, select another one in the same window.

Use the same build on a trusted network. Old Era Attack connects directly over UDP 28470. A local address works on the same network, and 127.0.0.1 works only on the host device. For remote friends, use a reachable address or a shared private network. Invites do not create a relay or configure your router.

### In the match

[Compare the HUD across all four roles](art/royal/index.html). The gold portrait ring tracks Warrior and Wizard experience. The Warrior bar shows aura rank or movement support. Each blue Wizard segment buys one spell. Darkened abilities show a cooldown or the missing resource cost. Teammate portraits carry the same role marks as the minimap.

Hover over a HUD icon for its name, shortcut and effect. **Hold F1** to [inspect icons](art/ui-inspect.png) with the mouse in any role, including Shooter and Wizard. Release F1 or press Esc to regain control. Inspection blocks new gameplay inputs while the match continues. With the Warrior, Wizard and King you can also hover directly during play.

The [King's training tray](art/interface/painted-train.webp) groups units on **1–6**. The [building tray](art/interface/painted-build.webp) groups buildings on **7–0**. Hover an icon for its cost and requirements. A padlock marks a missing building or assault requirement. The gold figure beside your race counts idle residents. Smaller figures beside resources count assigned workers. Press **M** for the assault checklist.

Matches start with the **Compact HUD**. Press **F7** for the full panels or **M** for objectives and the map legend. Hover a skill or command to see its effect and shortcut. Hold **Shift** as Wizard to preview alternate spells. Heroes can press **K** for the shop and upgrades. Warriors and Wizards can also click the gold bag. The King has four tools along the bottom. Select units to see their orders automatically. Click food to build a farm or population to inspect water. The tutorial uses the full layout.

The [sound effects and credits](sfx/README.md) cover combat, movement, construction and rewards. Combat sounds follow team visibility and fade with distance.

**Music** on the opening screen or in the match menu cycles through Off, Low, Mid and High. Turn it off to hear only effects and voice. [The Roads of the Vale](music/README.md) changes orchestration as you travel and adds percussion and brass when fighting intensifies.

Press **Esc** to open the [match menu](art/interface/painted-pause.webp) for role controls, sound and graphics. Solo play pauses. Online matches continue. If the map, roster or building placement is active, Esc closes that first. Leaving requires [confirmation](art/ui-confirm.png). Ending a hosted game disconnects everyone. After a solo game, **Play again** starts a fresh match with your selected character.

### Pausing an online match

Press **F9** or open **Esc → Vote to pause**. Press **F9** to vote yes and **F10** to vote no. Use the same controls to resume. A vote lasts 20 seconds and needs more than half of the connected human players across both teams. With one player offline in a full match, four of the remaining seven need to agree.

During a pause you can chat and reconnect. Combat, respawns and production stop. Play resumes after a three-second countdown when the resume vote passes or the five-minute pause limit expires. Another pause is available after one minute. If a player still needs time, their seat stays reserved for the rest of their ten-minute window.

### Disconnecting

- **Take a break as a guest** — During a match, choose **Esc → Disconnect → Take a break**. A bot plays your role while you disconnect. Select **Return to match** within 10 minutes to reclaim your seat. Keep the game open. Returning to the main menu or quitting discards your ticket and the hold expires on its own.
- **Step away as host** — Choose **Esc → End session → Keep hosting**. A bot takes your role and guests keep playing. If everyone steps away, the match pauses until someone returns. Select **Return to match** to take control again. Keep your computer awake, online and running the game.
- **Leave as a guest** — Select **Disconnect** in the lobby or **Esc → Disconnect** during play. When the host receives your request, a bot takes over and your seat opens immediately.
- **Host** — Choose **Close lobby** or **Esc → End session** to return everyone to the menu. Hosting ends when you close the game window too. There is no host migration.
- **Remove one guest** — Select **Remove** beside their role in the lobby or press **Tab** during play. Confirm the team and role. Everyone else stays connected. Removed players can join again if they still have access.

**All players need the same build.** Protocol 28 sends separate, visibility-filtered updates to each team. Earlier clients and hosts are incompatible. The host runs combat at 20 ticks per second and sends up to ten snapshots per second to each player. **Syncing match** stays visible until your first valid update arrives.

If updates stop for a second, the game shows **Waiting for host** and pauses gameplay input. A brief interruption recovers automatically when updates resume. After nine seconds without progress or a dropped connection, the client tries to reconnect for up to 10 minutes. Play resumes once a fresh update arrives. The host holds your seat for 10 minutes from when it detects the disconnect. A bot plays for you while the match runs, so your character can move, earn gold or die.

Press **Esc** to stop retrying. Cancelling, timing out or closing the game discards your reconnect ticket. You may need to wait for the reservation to expire before joining manually. When the host sends a closure or removal notice, the menu displays the reason and skips automatic retries.

The host decides what each team can see before sending updates. Hidden enemy heroes retain public scoreboard entries. Their live positions and health stay on the host. Enemy treasuries, army orders and private notices stay out of your updates. Public map landmarks, claims, palace and gate health, shrine status and announced objectives remain visible.

For fair play, use a dedicated host controlled by a trusted operator. A player hosting a game runs the authoritative simulation and can inspect it. This direct-connect prototype has no account authentication, encrypted transport, public matchmaking, NAT traversal or server-side detection of input automation. Use it with trusted players. See [Multiplayer authority](MULTIPLAYER.md).

### Dedicated hosting

Run `godot --headless -- dedicated` from the project root to host on this computer. Choose **Join** and enter `127.0.0.1`. All eight seats are playable. The server skips graphics and local audio, and relays team voice and chat. For a trusted LAN, pass the server’s local interface IP after `dedicated`. See [server operations](DEVOPS.md#dedicated-host).

The match pauses when everyone disconnects. Rejoin within 10 minutes to resume an unfinished match. A finished match resets when everyone leaves. Closing the server loses the in-memory match.

## Match chat

- Hold **C** for the [chat wheel](art/chat-wheel.png), move the mouse toward a call and release **C** to send it to your team. Return to the center or press **Esc** to cancel. **Need help** also makes the same AI backup request as **V**.
- Press **Enter** for team chat or **Shift+Enter** for everyone. Warrior, Wizard and King can also click or Shift-click the chat icon between the roster and menu. Type up to 120 characters, then press **Enter** to send or **Esc** to cancel. Opening chat brings back recent messages. The match continues while you type.
- Hold **X** to talk to teammates in multiplayer. Release to stop. Toggle incoming and outgoing voice with **Shift+J** as King or **J** as any other role. The King uses **J** to sail. The sound setting also silences playback. If the meter stays flat, check microphone access for Godot and the system input device.

Solo chat is local. Bots only respond to the backup command. Online, the host relays text and voice using your assigned role. Traffic is unencrypted, so play on a trusted network.

## AI teammates and opponents

Every match has one Warrior, Shooter, Wizard and King on each side. Start solo for seven bots or host a game for friends. The host chooses one of six starting lineup pairs for the AI. Players keep their own selections. The first human in an open seat can choose a race. Later replacements inherit that seat’s race, health, purchases and progression.

![Field roster showing one player and seven AI heroes](art/field-roster.png)

- **Tab** opens the live scoreboard. Compare palace health, King status, shrine captures and hero kills. Check ally health, AI tasks and respawn timers. Enemy hero health and assignments stay hidden. The [scouting report](art/scouting.png) remembers enemy hero sectors and siege sightings for 15 seconds, and farms, stables, armories and universities for 90 seconds. Times show how long ago your team saw each clue. A dash means no recent sighting. Hover over the icons for names. The match continues. Press **Tab**, **Esc** or **Close** to return.
- Watch **Tab** for **Cover siege**. A bot Shooter can screen the leading siege engine or fall back when a teammate spots an incoming one. Scout the approach early to give them time to return. [See how to play around the rotation](STRATEGY.md#force-a-split-at-the-gate).
- The [match summary](art/match-summary.png) shows kills, deaths and assists for each role. Stats stay with the role when control changes. Army and guardian kills can add a death without giving a hero a kill. A Wizard gets credit for kills by their summons.
- Press **Z** (**Shift+Z** in first person) to [rally teammates](art/rallies/king.png) at the cursor or where you aim on the ground (up to 18 m for Shooter). On the expanded map use **Z**, **V** or middle-click. The flag lasts at least 14 seconds and extends with the responding bot’s travel distance. A dotted line on the map tracks the responding bot. Follow the [direction marker](art/rallies/turn.png) during play. The squad strip shows each ally’s health, distance from your character and recall or respawn status.
- As King, use **Shift+Q** on a guarded gold-ringed camp to request a clear and reserve a worker for at least 30 seconds. A free bot heads there, and human teammates can help. The worker continues their old job until the last guardian falls. The [worker tracker](art/rallies/sent.png) then shows the trip to camp. The first harvest claims the resource. Farms and food carriers are excluded from the reservation. Use **G** to cancel the reservation and restore automatic gathering. Replacing the flag cancels a pending reservation too.
- One free combat bot heads to the flag and fights nearby enemies. Bots already escorting or rallying stay on their current assignments. With no free bot, the team still gets the marker. Placing a flag starts the same 15-second cooldown as calling an escort.
- **V** outside the expanded map calls one available AI combat hero to cover you for 10 seconds. The 15-second cooldown starts only if a teammate answers. A Wizard is preferred when you are hurt. Kings stay on city duty.
- Below 40% health, a nearby AI teammate within 16 m can come to help for four seconds. Bots also cover shrine duty if the usual runner is down or busy. Players already on the shrine can take over the capture.
- When a guest disconnects, the host hands the character to AI and clears stale movement and targeting. A replacement can join that role mid-match. The host can step away with **Keep hosting**. Closing the host application ends the session.

The bots use rule-based decisions on the host. No external AI service is required. The [latest balance tests](BALANCE.md) include backup and shrine rotations.

## Performance

See the [graphics review](GRAPHICS_REVIEW.md) for the current comparison route, full-population stress test and performance measurements.

The coast, mountain slopes and shallow water share terrain and lighting data across views. Blender supplies meadow, stone, leaf and dragon textures. See [surface generation](art/surfaces/README.md) for the offline recipes. Run `make graphics` on a machine with a display to check all four presets and catch graphics driver errors.

Use **F8** or the Graphics button in the hall or pause menu to cycle through the four presets. Ultra is the default. For a low-end machine, double-click **Play Old Era Attack - Potato.command** or start Godot with `-- potato`. You can also use `-- balanced`, `-- high` or `-- ultra`. Switching to or from Potato reloads textures and can cause a short pause. Settings last until quit.

| Preset | Requested 3D scale | Water reflections | Scenery and shadows | Burst / trail / wake cap |
| --- | ---: | --- | --- | ---: |
| Potato | 60% | Animated shallows | 256 px surface maps, simplified trees and coarse mountain meshes, no sun shadows or screen pass | 6 / 12 / 6 |
| Balanced | 82% | 9 screen steps | Single shadow map, fewer plants, no MSAA | 12 / 28 / 12 |
| High | 100% | 17 screen steps | Two shadow cascades, MSAA, brush and drifting leaves | 18 / 44 / 20 |
| Ultra | 100% | 26 screen steps and world-space mountain rays | Longest shadows, fullest canopy detail and particle density | 24 / 64 / 32 |

`impacts.gd` batches bursts, trails and wakes separately. Potato keeps the ground ring, initial flash and water ripples. Higher tiers add crystal shards, smoke, sparks, arcs, ribbons and droplets. Effect styles use the existing event colors and the simulation still controls damage areas and timing.

The overlay stays at native resolution. The engine and graphics driver determine the actual internal scale. The river and fourteen water sources use reflection rays against the visible scene depth on Balanced and above. Ultra additionally marches rays through the same terrain height field that displaces the mountains. This lets the water reflect peaks outside the camera view. Moving characters, buildings and trees can disappear from reflections when offscreen. The technique runs in shaders on the Compatibility renderer without requiring dedicated ray-tracing hardware. Ultra also traces reflections on nearby ocean water. Lower tiers use the sky and animated shallows there.

High and Ultra temporarily reduce shadows, foliage, effects and screen samples when slow frames accumulate. Four seconds of frames under 20 ms restores detail. There is no simulation slowdown or automatic texture reload. A distant King camera also switches to lighter trees, a single shadow map and simpler ground cover. Distant soldiers, riders, scouts and archers share animated meshes. Heroes and royal guards keep articulated models. Damage warnings, sight checks and control inputs remain separate from the limits on decorative effects.

### Battle rendering and HUD performance

The King’s camera overlooks 64 additional troops with 24 bursts and 24 trails every eight frames. The renderer reuses HUD drawing commands between unchanged simulation samples. Camera movement, input and simulation updates refresh the HUD. Visibility uses nearby observers and an exact distance test. The minimap reuses resource symbols from the shared icon atlas.

| Army view | Mean frame time, ms | Average of run p95 values, ms | Median draw calls per run |
| --- | ---: | ---: | ---: |
| Ultra, stationary | 18.10 → 11.60 | 23.77 → 17.81 | 1,083–1,084 → 867 |
| Potato, stationary | 18.13 → 8.72 | 24.82 → 12.57 | 879 → 663 |
| Ultra, panning | 14.99 → 12.21 | 17.65 → 15.65 | 1,083 → 867 |

[Individual runs including Wizard](art/performance/timings.csv) · [Original pan](art/performance/original.webp) · [Updated pan](art/performance/updated.webp)

Godot 4.7.2 OpenGL on Apple M5 Pro. Each camera warms up for 30 frames and measures 120. Stationary results average two runs per build with the order reversed on the second pair. Panning used one pair. Frame times varied between launches, especially in the Wizard view. One Potato Wizard run slowed from 11.66 to 12.36 ms. Both presets ran on the same Mac, so these figures do not predict performance on low-end hardware.

Reproduce with `godot --windowed --resolution 1152x720 --fixed-fps 60 --script tools/benchmark.gd -- ultra storm capture`. Replace `ultra` with `potato` or append `pan` for the moving camera. Capture mode explicitly draws each frame and saves the last image per camera to `.tmp/bench/`. The fixed step controls simulation time. Frame timings use elapsed wall time.

### Archipelago graphics review

Open the [interactive gallery](art/realism/index.html) locally. Eleven matched cameras compare the previous and current Ultra builds. All seventeen views support Potato and Ultra side by side. The fleet, portrait, knight and Veyra detail shots use staged cameras. The raid includes the HUD. Wind, water and idle motion can differ between captures.

Capture the views with `godot --windowed --resolution 1440x900 --fixed-fps 60 --script tools/render_review.gd -- realism ultra`. Substitute `potato`, `balanced` or `high` for other presets. Copy images out of `.tmp/review` before running another preset.

Ocean shelves, loose stone, ground cover and additional trees are decorative. Ultra reuses three shadowless lights for visible spell bursts, merging nearby flashes. Ships share a single mesh per design and team. See the [graphics measurements](art/realism/README.md) for frame costs and limitations.

### Valley lighting and performance

The [earlier valley comparison](art/valley-light/compare.html) opens at the fortress gate. Choose **Lamp towers · Ultra** or **Lamp towers · Potato** and drag the divider to see the changes. The new slate lantern roofs and warm windows appear on every setting. Potato uses moving cloud shadows and worn tracks in the ground material. Balanced and higher add trailing ivy, wildflowers, curved reeds and lilies. High and Ultra also sample the cloud field along the camera ray for low-lying mist in perspective views. The river plants use four independently culled sections and never cast shadows.

[Stress test measurements](art/valley-light/lanterns/timings.csv) compare one run per build and preset on an Apple M5 Pro at 1152 × 720 in Godot 4.7.2 OpenGL. Army mean frame time changed from 15.34 to 15.77 ms on Ultra and 14.56 to 14.83 ms on Potato. Army p95 changed from 19.60 to 18.51 ms on Ultra and 17.77 to 19.41 ms on Potato. Run-to-run variation and actual low-end hardware remain worth checking. Reproduce with `godot --windowed --resolution 1152x720 --script tools/benchmark.gd -- ultra storm` or `potato storm`.

Compare the previous citadel and landscape on [Ultra](art/valley-light/compare.html#high) and [Potato](art/valley-light/compare.html#low). Both use animated faction banners, inlaid courtyard stone and the same mountain relief map. Potato uses fewer than a fifth of the mountain triangles and skips cliff texture layers. The ground fog softens with distance in perspective views. The minimap still reads the original mask. Reproduce the shots with `godot --windowed --resolution 1152x720 --script tools/render_review.gd -- citadel`.

[Citadel stress tests](art/valley-light/citadel/timings.csv) used Godot 4.7.2 with OpenGL on an Apple M5 Pro at 1152 × 720. In the army scene, mean frame times went from 15.40 to 15.92 ms on Ultra and 14.49 to 15.09 ms on Potato. The 95th percentile went from 17.70 to 19.86 ms and 17.77 to 19.65 ms respectively. These are one baseline run and averages of two updated runs using `benchmark.gd -- ultra storm` and `benchmark.gd -- potato storm`. Low-end hardware remains untested.

The earlier [valley lighting comparison](art/valley-light/compare.html#valley) uses staged Godot captures with matching cameras. Drag the divider to compare the new mountain snow, valley haze, river shallows and foliage. Wind and water move independently on each run. Reproduce the views with `godot --resolution 1280x720 --script tools/render_review.gd -- valley`.

Grass is split into 24 m cells and fades before culling. Distant backdrop trees and buildings skip shadow submission. The water shader rejects bad depth matches and skips the mountain trace where a valid nearby reflection fills the pixel. The HUD builds a single tintable texture from its icon paths. Unit visibility, positions, health and objective status remain live.

[Measured runs](art/valley-light/timings.csv) on an Apple M5 Pro using Godot 4.7.2, OpenGL Compatibility and a 1280 × 720 window. Use `godot --audio-driver Dummy --resolution 1280x720 --script tools/benchmark.gd -- ultra storm` or replace `ultra` with `potato`. The King stress scene adds 64 troops and triggers repeated bursts and trails. Frame times are in milliseconds. Lower is better.

| Scene | Mean before → after | p95 before → after | Median draws before → after |
| --- | ---: | ---: | ---: |
| Ultra crossing | 16.70 → 12.91 | 18.37 → 17.34 | 1,236 → 788 |
| Ultra army | 23.31 → 16.52 | 28.44 → 18.63 | 1,888 → 1,104 |
| Potato crossing | 15.58 → 10.71 | 18.51 → 16.36 | 929 → 500 |
| Potato army | 23.40 → 15.71 | 28.29 → 20.86 | 1,668 → 920 |

Ultra averages two run means and two run p95 values for each build, in previous / updated / updated / previous order. Potato used one run per build on the same machine. Each camera warms up for 30 frames and measures 120. Actual low-end hardware and online matches were not benchmarked.

### Earlier alpine combat stress test

Run `godot --script tools/benchmark.gd -- storm ultra` and substitute each preset name. The test uses 30 warmup frames and 120 measured frames per camera at 1280 × 800. The King overlooks 64 additional troops with 24 area bursts and 24 trails requested every eight frames. The Wizard stands near the crossing. The benchmark advances the game by a fixed 1/60 second per frame so the time-based quality reduction stays off. It requests VSync off.

| Build | Wizard mean / p95 ms | King mean / p95 ms | King median draws | King median primitives |
| --- | ---: | ---: | ---: | ---: |
| Prior Quality | 16.89 / 20.73 | 29.15 / 33.87 | 2,722 | 2,478,543 |
| Ultra | 16.66 / 17.70 | 20.39 / 28.30 | 1,405 | 995,630 |
| High | 16.64 / 17.89 | 23.88 / 32.86 | 1,405 | 994,430 |
| Balanced | 16.31 / 18.27 | 20.99 / 29.90 | 1,405 | 993,758 |
| Potato | 16.38 / 17.77 | 20.49 / 28.77 | 1,185 | 300,042 |

These are single local runs on an Apple M5 Pro, Godot 4.7.2, OpenGL Compatibility. The prior build used the same effect injection and scene. Timing varies with system load, particularly around 16.7 ms. Potato reduces submitted geometry by about 88% from the previous build in this fight. Its frame rate on actual low-end hardware remains untested.

Run `godot --headless --script tests/test_graphics.gd` to verify burst limits, visibility, quality recovery and simulation independence. Regenerate the mountain data with `python3 art/bake_range.py` using NumPy. The generated field ships with the game.

### Walled towns and river update

One local run per mode at 1280 × 800 on an Apple M5 Pro with Godot 4.7.2 and the Compatibility renderer. Frame times are mean / 95th percentile in milliseconds. Changes of a few milliseconds can reflect system load.

| Scene | Previous Quality | Current Quality | Current Performance |
| --- | ---: | ---: | ---: |
| Setup (ms) | 1438 | 1556 | 1634 |
| Wizard at bridge | 14.86 / 20.09 | 17.01 / 26.27 | 15.89 / 25.19 |
| King with 64 extra troops | 24.30 / 25.90 | 26.13 / 33.42 | 22.59 / 27.34 |

In that build, perspective cameras traced river reflections against visible scene depth. Offscreen scenery fell back to the sky and water material. Overhead views skipped reflection tracing. Decorative town meshes are outside the playable bounds and take no part in targeting or pathfinding.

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

To repeat the comparison on this build, run the following commands from the project root. The standard headless run measures 300 simulation ticks each for the opening, 64 extra mixed troops and a battle with 260 extra soldiers. Compare mean and 95th percentile tick times on the same machine. Each scenario prints a hash of the final units, resources, shrine and pending attacks. [The turn index test](tests/test_turn_index.gd) also compares movement, targeting and combat effects with full scans on every tick. The network run measures compression on changing match states and checks snapshot round trips without connecting to a server.

```sh
godot --script tools/benchmark.gd
godot --script tools/benchmark.gd -- fast
godot --headless --script tools/benchmark.gd
godot --headless --script tools/benchmark.gd -- network
```

## Tactical map

Press **M** to open the map, then **M** or **Esc** to return. Combat continues. Hover markers in the expanded view to identify them. The white arrow is you. The King sees a rectangle, the Warrior and Wizard see their angled camera footprint, and the Shooter sees a wedge showing the direction of aim. Dark areas are outside team sight. Resources and palaces remain marked there.

- **King** can click or drag either map to pan, then press **Space** after closing to recenter. Right-click land on the compact map to advance your selected group. On the expanded map, right-click a deposit to send one villager or request a raid. Right-click open ground to advance the selected army group, or hold **Shift** while right-clicking to defend. Resource filters disable ground orders by right-click so a missed pin does not send the army away. On either map, hover a resource and press **Q** for all villagers or **Shift+Q** for one. **G** returns everyone to automatic gathering. Aim **E** at a rally point on either map.
- **Warrior and Wizard** can left-click either map to inspect a location, or drag across the minimap to pan. Right-click either map to send your hero. The dashed line marks a movement order.
- **Shooter** uses **F** for [eagle view](art/armory/eagle.webp). Pan with WASD, middle drag, or the minimap. Scroll to zoom, Space to recenter, and F to resume first person. Your character stays on the ground and remains vulnerable. Team fog still applies. Open **M** to see caches at rich sites.

The King can also click training orders or select a building and click the ground to place it. Esc cancels placement. Warriors and Wizards open skills and equipment with **K** or the bag above the shop. Shooters use **K** for their armory.

[King HUD](art/royal/king-city.webp) · [Expanded map](art/archipelago/headlands-atlas.webp) · [Respawn view](art/interface/wizard.png)

### Water map

Press **L** from the battlefield to see the [16 rich springs](art/archipelago/water.webp). The Crownlands have 11, Westwatch and Northreach have two each, and Eldergold has one. Press **L** again to switch between the two map views. **M** or **Esc** returns to play. Match each lettered pin to its row. Unseen springs show straight-line distance from your hero. Visible springs show guard or refill status. A flag shows the controlling team. Your springs show how many of the two required villagers have arrived. The bar tracks the remaining claim time. An unclaimed spring outside team sight hides its guards and stock. Gold dashed lines trace loaded carriers heading to the castle.

- **All roles** can hover a spring pin or its row and press **V** to rally there. Middle-click works too. The usual rally cooldown applies.
- **King** can click a spring row to close the map and pan there without moving the King. Hover a [spring row](art/rallies/water.png) and press **Shift+Q** to call a raid or send one villager immediately if clear. **Q** sends all villagers, including farmers.
- **While respawning**, use **L**, **M** or **Tab** to check water, the full battlefield or the roster. The respawn timer remains visible on either map.

## The Sundered Vale

![The Sundered Vale](art/archipelago/headlands-atlas.webp)

Tide starts on the southwest island and Ember on the northeast. The playable map spans 1,140 × 828 m. Seven bridges span 68–76 m between the new headlands. At least 51 m of open water separates the shores. The six landmasses cover 291,034 m² before bridges, measured at one metre per cell.

Each capital has two [tower-defended crossings](art/archipelago/headlands-bridge.webp). Tide connects to Westwatch and the Crownlands. Ember connects to Northreach and the Crownlands. To reach the opposite resource island by land, cross the mainland. Neutral guards defend the three independent crossings from Westwatch, Northreach and Eldergold to the mainland. Ships can pass beneath the bridges.

| Region | Starting harvestable stock |
| --- | ---: |
| Crownlands | 35,000 |
| Eldergold in the northwest | 6,700 |
| Westwatch and Northreach | 2,800 each |
| Tide and Ember | 1,350 each |

Each city has unguarded gold, wood, stone and water nearby. Gold rings mark the 51 rich sites. Defeat all guardians to open a site for **either team**. Guardians stay dead, so protect the route after the fight. Ordinary deposits yield 6 per villager every two seconds, rich deposits yield 12. Regional budgets cover deposits only. Farm output, passive income and dragon loot are separate.

The trails on the islands and mainland grant **12% extra speed**. Wading across the river away from the three crossings costs **38% speed**. Land units need a bridge or transport to cross open sea.

Hover a crossing on the expanded map to see its endpoints and length. Select a resource in the legend to isolate it. Click the same row to clear the filter. Hover a resource to preview the trip from your city gate. As King, click a deposit to pin the route and pan to the destination. Click again or click empty ground to clear it. A new hover temporarily replaces the pinned preview. The distance estimate follows public terrain and bridges. Units adjust for buildings, trees and other obstacles as they travel.

![Route to Eldergold](art/archipelago/headlands-route.webp)

The minimap prioritizes rich sites, water and active assignments. On the expanded map, move the cursor over a grove to reveal individual trees.

### King's fleet

![Warship and transport off Tide](art/royal/king-port.webp)

The Fleet panel expands at Steel age (level 3). Build a University if you do not already have one. Use the fleet panel below the treasury or these keys. The host checks ownership, research, funds and the six-ship limit.

| Key | Action |
| --- | --- |
| **I** | Research shipbuilding once for 120 gold and 160 wood. |
| **O** | Launch a warship for 100 gold, 120 wood and 10 food. It attacks nearby visible enemies automatically. |
| **P** | Launch a transport for 50 gold, 90 wood and 10 food. |
| **J** | Send the fleet to the cursor in the world or on the map. A land target selects the nearest coast. |
| **K** | Within 12 m, each empty transport takes one trained siege engine first, or up to six soldiers, archers, scouts or cavalry. Loaded transports disembark on open shore within 12 m. |

Hover any fleet command for costs and requirements. Click the Fleet heading to cycle the camera through your ships. The counters track ships against the fleet limit and occupied berths against total capacity. An engine uses all six berths but counts as one unit.

Click the sail icon to preview the lead ship’s anchorage, then click the destination in the world or on the map. Press **M** while targeting to preview the lead ship’s course, distance and estimated sailing time around land. After you give the order, dashed lines mark destinations.

![A transport plotting a landing behind Ember’s towers](art/archipelago/headlands-landing.webp)

For a siege landing, select **Ranged** and use **E** to march a trained engine to the coast near your transport. Press **K** to board, sail to an unguarded shore and press **K** again to unload. Give the group a new march order inland. The usual assault requirements still apply.

Each vessel and each embarked troop counts toward population. A sunken transport loses everyone aboard. Heroes must use bridges.

### Harvesting

Kingdom specialties add 3 per harvest. Choosing Harvest tools in Craft age adds 2 to every resource harvest. Both teams draw from the same stock. Empty sites refill after **24 seconds**. Hover a visible site to check yield and reserves. As King, look for dashed worker routes and aqua rings around assigned sites.

## Neutral guardians

![A Wizard and Warrior at the stone camp](art/guardian-camp.png)

| Rich site | Leader | Special attack | Escorts |
| --- | --- | --- | --- |
| Gold | Gilt Warden | Gold Rush hits your marked position after 0.85 seconds for 288 damage to heroes. | None |
| Wood | Briarheart | Bramble deals 152 damage to heroes after 1 second and slows movement by 40% for 1.8 seconds. | 1 Sentinel |
| Stone | Basalt Titan | Tremor hits a 3.65 m radius around the Titan after 1.2 seconds for 384 damage to heroes. | 2 Sentinels |
| Water | Tidecaller | Geyser erupts at your marked position after 0.9 seconds for 256 damage to heroes. | None |

Watch the [red warning circle](art/guardian-warning.png). Step clear before it fills, or blind or defeat the caster. Each leader waits five seconds after the scheduled impact before starting another special. Hover a visible deposit on the map to see how many guards remain.

Guards engage within 7 m of the deposit and stop chasing beyond 10 m. Attacks from outside that boundary deal half damage. After five quiet seconds, guardians regain 9 HP per second. Wizards can awaken a rich tree only after the last guard falls. Doing so consumes that resource permanently.

## Raid the northern mines

![Veyra guarding the hoard in Godot](art/dragon/references/roost/alpine.webp)

[Watch Veyra unfold her wings and defend the mines](Crownfall-Veyra-Roost.mp4) · [Veyra’s alpine visual target](art/dragon/references/veyra-alpine.png) · [Matched Godot views and art direction](art/dragon/references/README.md)

**Earlier builds**

[Watch Veyra Awakens](Crownfall-Veyra-Awakens.mp4) · [Before and after](art/dragon/awakening/comparison.webp) · [Raid footage, model details and frame costs](art/dragon/awakening/README.md) · [Earlier dragon review](art/dragon/review/README.md)

At **36:00** both teams get a warning. At **36:30** Veyra wakes between the two northern gold mines. Open [the map](art/dragon/play-dragon-map.png) and rally with **V**. Enter the 16 m circle to deal damage. Get within 9 m or land a hit to start the fight.

* The [Shooter can pick off flying hatchlings](art/dragon/play-dragon.png). Each living hatchling reduces damage to Veyra by 12%, up to 48%. Aim at their bodies as they rise and fall.
* Step sideways out of the rolling breath and back away from the close-range quake. Below half health Veyra casts every four seconds and calls up to three hatchlings every eight seconds.
* Leaving the basin empty for nine seconds restores Veyra to full health and clears the brood. Enemy heroes can stay behind and finish the fight.

The team landing the **last hit** immediately banks **600 gold, 350 wood, 300 stone and 200 water**. This payout does not count as gathering at rich sites. [Dragon Scale](art/dragon/play-dragon-scale.png) reduces incoming damage by **20% for five minutes** for the King, heroes, workers, summoned creatures and other living troops, including reinforcements. Buildings, walls and siege engines are exempt. Veyra returns seven minutes after defeat.

**Timing the push.** A kill at 37:30 protects your team until 42:30. If your assault unlocks at 40:00, that leaves 2½ minutes to escort an engine or enter the courtyard. Keep your rich sites staffed during the raid. If the other team takes Veyra, target its unprotected engines and delay the push until Scale wears off.

## Win a match

The target is a **45-minute average** on the seven-bridge map. See [match timings and playtest limits](BALANCE.md). There is no match timer that awards victory. Each side develops independently. The first side to destroy the opposing keep by siege **or** defeat the King in his courtyard wins immediately.

### Find your next move

The strip beside the shrine timer shows one action for your role. Press **M** to see all four assault goals or click the strip as Warrior or King. Hover a row for details. Goals can progress together. Once all four are complete, the map shows the two ways to win.

**Rich sites** counts different sites your team has harvested. **Sites held** counts active claims. Losing a claim slows research, but your team keeps credit for the harvest.

### Develop the kingdom

Open **City** with **F2** as King. Click a unit type to select your deployed troops of that type and center on the first one. Click again to cycle through their locations. Ship icons locate vessels. Use fleet controls to give them orders.

Open **City → Siege** or press **6** while siege is locked to see missing requirements and start the next building. Build an **Armory (7)** and a **University (9)**. One University also unlocks cavalry with a Stable and shipbuilding research at Steel age. Additional Universities give no research bonus. Once your team meets all four assault goals, **6** recruits a siege unit for **80 gold, 20 stone and 10 food**. Villagers keep working.

Friendly troops and workers can step aside for construction when there is safe ground nearby. The preview shows how many will move. Recruits can emerge beyond a crowded exit. If a building is completely surrounded by obstacles, choose a different training location.

The City panel shows population and staffed springs. Click the population row to open the water map. Hover for available slots and check the wheat counter for castle food. Low deposits show the amount remaining at 20% stock or less. An empty deposit shows seconds until refill. Open **M** to check visible sites across the map.

1. **Clear a gold-ringed camp.** Use **M** to locate one. Kill its neutral guardians, then send a villager with **Shift+Q** as King. Use **Q** for all workers. A successful harvest claims the site for 100 seconds. Each harvest renews the claim or flips it to the other team. The colored outer ring on the map shows control.
2. **Spread out and defend supply lines.** The first rich harvest starts development at 0.68 points per second. Each active claim adds 0.25, up to three. Each third of the research bar unlocks another choice at the University. Each capital starts with two city towers, four bridge towers, a fortified gate and two royal guards.
3. **Prepare the assault.** Earn 3,240 development points, gather at least 4,200 total resources from at least two distinct rich sites, and reach 12 combined Warrior and Wizard levels. Spending resources never removes progress. Both leveling heroes earn 60 XP per new rich site and 40 XP per 900 rich resources. The Shooter still progresses through equipment. The HUD tracks these goals.

At three continuously held claims, the Craft choice opens at **12:36**, Steel at **25:11** and Mastery at **37:46**, all measured from the first rich harvest. Steel unlocks shipbuilding research at the University. Two claims stretch full research to **45:46**. Hover Research on the map to see the remaining time at your current rate. Losing a claim slows future progress. It never removes an age or resets the research bar.

### Invest at the University

As King, build a **University (9)** and open **City (F2) → University · Upgrades**. Select a card to compare the cost with your treasury. Confirm with **Buy** to advance. Each choice permanently closes its alternative for the team. You can defer spending and save for a fleet or siege units. The assault checklist requires research progress independently of purchases.

| Research | First option | Second option |
|---|---|---|
| One third · Craft | Harvest tools give +2 per resource harvest for 400 gold and 240 wood | Granaries add 25% food on delivery for 300 gold and 120 stone |
| Two thirds · Steel | Plate armor gives new troops +20% HP for 900 gold and 360 stone | Field drills give infantry, archers, scouts and cavalry +15% attack damage for 1,050 gold and 540 wood |
| Full · Mastery | Siege works grant heavy armor and +25% trained siege damage for 1,800 gold and 960 wood | Citadel watch gives towers and royal guards +25% attack damage for 1,450 gold and 650 stone |

Each live rich claim cuts **10% off the gold cost**, up to 30%. Holding three claims brings Siege works down to 1,260 gold. Wood and stone costs stay fixed. Losing a claim affects future prices. Purchased upgrades remain active even if your University falls. Rebuild it to invest again. Either Steel choice opens shipbuilding research.

### Fighting an isolated hero

Choose **Siege works** at the University. Lead with **16 cavalry**, put **8 archers** behind them and keep **16 trained siege engines** in the rear. Select the formation and right-click the hero to focus attacks. This uses 40 of your 120 residents. The training orders cost 2,520 gold, 320 stone and 400 food. Close the distance before committing against a Wizard who can hit the whole formation.

Siege works gives cavalry and trained siege **55% protection against hero damage**. These units retain their full damage bonus against high-level heroes. Other trained troops deal triple base damage against Warriors and Wizards through level 15. By level 30 that multiplier falls to 2.5× against Warriors and 1× against Wizards. Shooters have no levels, so their equipment provides their defense.

### Choose a victory route

- **Siege.** Escort siege units to the enemy keep. Only siege can damage its 3,600 HP. Once assault is unlocked, build an Armory and University and choose **Train → Siege** or press **6**. Each order costs **80 gold, 20 stone, 10 food and one population slot**. An intact gate absorbs 55% of incoming keep damage up to its remaining HP. Once the gate breaks, heroes can enter. Each engine builds a [damage bonus against the exposed keep](art/stronghold/siege-pressure.png). The first hit deals normal damage. Land the next hit within three seconds to gain 25%, then 50%, then 75% on the fourth and later hits. A longer gap resets that engine. The label above it shows the next bonus and time remaining. Defenders can interrupt a streak or destroy the engine. A replacement starts at normal damage.
- **Regicide.** Break the gate tower, walk through the opening with a combat hero, defeat every royal guard (340 HP each) from inside the courtyard, then kill the 3,600 HP King. Army troops and summons cannot land the killing blow. This route needs no siege buildings.
- **Defense.** The King stays within the castle. Press **U** or click the gold shield in the Build row once to station two more guards for 60 gold, 80 stone and 20 food. City, bridge and gate towers start with an archer. New towers start empty. Build an Armory, train an archer with **3**, select the archer and **right-click a friendly tower** to staff it permanently. A staffed tower scouts 60 m and attacks at the Arc carbine’s 36 m range. The Shooter can pick off the exposed archer with the Star rifle. The stonework takes no sniper damage. An empty tower stops firing and sees only 4 m until a replacement arrives. Damaging a castle objective raises an 18-second alarm, refreshed by subsequent hits. A fresh alarm refreshes allied hero recalls. Losing the gate refreshes them once more, even during an ongoing alarm. Further hits during that alarm give no extra refresh. Combat heroes can press **B** during the alarm to channel directly into the courtyard. **F** as King brings the army back, calls AI heroes home during the alarm and prompts human allies to recall. Human allies choose whether to answer.

### Command siege

Every engine requires a separate training order. You can keep training after losing a rich site if you still have the resources and population space. Use **City → Siege** to check missing requirements or place an order. Select engines individually or command the **Ranged** group. Gold-edged diamonds mark siege on the map.

[Gate approach](art/stronghold/citadel.png) · [Inside the courtyard](art/stronghold/court.png) · [Timing tests](BALANCE.md)

## Fight for the shrines

![Warrior capturing the north shrine](art/shrine.png)

The north shrine opens at **1:25**. Each window lasts 30 seconds, followed by 20 seconds of downtime before the next shrine opens. Three consecutive captures by one side move the next contest to the opposite team's approach road, 75 metres east or west of the middle. Both teams have the same capture time and rewards. The following contest returns to a ford. The [tactical map](art/archipelago/headlands-atlas.webp) shows the next location. A gold diamond marks the objective.

Hold the circle with a living hero for four seconds. Troops and guardians cannot capture it. Both teams inside freeze progress. Leaving it empty slowly drains progress. An opponent must erase any progress you built before gaining their own. Sending several heroes helps defend the circle but does not speed up capture.

A capture grants **two treants** for 40 seconds, 50 city gold and 15 water. Each of the three combat roles on that team also earns 20 gold. Treants follow the King's march orders. Before assault readiness, bots alternate Warriors and Wizards on shrine duty, allowing 14 seconds for travel.

## Survive a fight

### Resurrection and rescues

Warriors and Wizards return at their base shrine after **60 seconds at level 1**, rising linearly to **100 seconds at level 30**, rounded to the nearest second. Shooters have no levels, so they wait 60 seconds plus 10 seconds per equipped armor piece, up to 100 seconds. The timer locks when you fall. Both timed and early returns restore full health and mana and grant three seconds of protection. A returning hero moves 65% faster for up to 30 seconds or until reaching 300 metres from home. Combat and recall end that travel bonus. It does not stack with haste.

1. Find the [fallen teammate](art/rescue/pickup.webp) marked with a gold cross. Move within 2.8 m and press **G** to pick them up. The closest available teammate is selected automatically.
2. Follow the dotted route on your map to the [turquoise resurrection shrine](art/rescue/return.webp) outside your own castle gate. Enter the circle to bring them back immediately. You can fight while carrying one ally. Or press **B** while carrying them to recall together. Finish the three-second channel to revive them immediately, even during a castle alarm. An interrupted recall leaves them in your care.
3. Press **G** again to drop them for another rescuer. Falling also drops your passenger. Their timer keeps counting down the whole time, so a failed rescue never delays them.

While down, press **M** to follow the route. The [respawn panel](art/rescue/dead.webp) shows the carrier and remaining distance. Nearby available hero bots can help when out of combat and close enough to beat the timer. Only Warriors, Shooters and Wizards can carry or be revived. The King’s death still ends the match. **G** retains its auto-gather function for Kings.

### Combat controls

- **B** starts a three-second recall for combat heroes to your home position while your palace stands. It restores 30% of maximum health and refills mana. Move, take damage, use a combat ability, fire, or press B again to cancel. A successful return has a 24-second cooldown.
- **Red striped circles** warn of enemy attacks. Blue circles belong to your team. Quake and Sunfall land after 0.8 seconds, Grenade after 0.95 seconds and Wizard E spells after 0.65 seconds. A Wizard’s warning lasts for the cast. Interrupting it prevents the hit. The damage check uses each target's collision radius.
- Damage an enemy hero in the last six seconds before defeat to earn an assist. Healing a wounded contributor or protecting them with Shield Wall in the same window also counts. Each helper earns 20 gold once. The King sends that gold to the city. Warriors and Wizards also get half their personal kill XP, rounded down. Last hits keep their usual rewards.

## Roles

| Role | Movement and attack | Q | E | F | R |
| --- | --- | --- | --- | --- | --- |
| Warrior | Click ground to move or an enemy's feet to chase. Basic attacks are automatic. | Battle Cry / Swift of Grace | Stomp / Knife Motion | Shield / Poof | Axe Dance / Dark Side |
| Shooter | WASD and mouse. Left click fires or throws. Right click toggles zoom. | Previous equipment | Lineage power | — | Reload |
| Wizard | Left-click to move or chase. Basic attacks are automatic. Aim spells with the cursor. | Heal or drain | Damage or roots | Shield, summon or meditate | Mountain, wall or forest |

Warrior and Wizard share a lower, north-up camera. Scroll to zoom between 9 and 36 metres. Use **WASD** or drag with the middle button to scout independently. **Space** follows your hero again. During a Wizard cast, Space cancels the spell first. Fog of war still applies.

Click terrain to walk or an enemy to chase. After seven seconds out of combat you travel 40% faster. Returning from the shrine uses the stronger return boost instead. Repeated orders to the same spot keep the current detour around obstacles.

The **King** manages a city and issues [army orders](#command-the-army). The role has no active skills, hero recall or spell cooldowns.

Wizard spells [take time to cast](#wizard-cast-times) and usually cost 20 mana. Elf meditation is free. Hold the right mouse button to preview your ultimate. Hold **Shift** for self-healing and three alternate spells. Warriors use cooldowns without mana.

## Surviving a fight

- **Warrior** — Close the gap against a Shooter. Face them with Shield or use Swift of Grace and Poof together. Once in reach, stay close.
- **Shooter** — Start at range and leave yourself room to retreat. Critical hits deal 2.25× damage against heroes and 1.25× against army troops.
- **Wizard** — Fight from behind your team. Basic bolts deal 20% less damage to Warriors and Shooters. From level 11 they splash onto other enemy troops within 6 m of the target, reaching 55% secondary damage at level 30.
- **King** — Spread troops beyond the splash radius or use cover. Cavalry and siege engines protected by Siege works ignore the secondary hits. A single formation of unprotected soldiers and archers is vulnerable even with superior numbers.

The Warrior starts with 4,400 HP, the Shooter with 3,200 and the Wizard with 4,030. Plan for multiple rounds of abilities. The [fight timing report](BALANCE.md) measures close-range fights from engagement to defeat. Focus fire can drop one hero much earlier.

- **Disengage to recover.** After seven seconds without dealing or taking damage, you recover 1.8% of maximum HP per second in the field and 6% near home. A pale segment previews the next second of healing. Inspect the health bar for the countdown. Recall and active heals still work during the delay.
- **Protect teammates.** Wizard Q restores twice the listed healing to other friendly heroes, including the King. Self-healing and healing for troops and buildings use the listed value.
- **Respect defenses.** Camps, the dragon, troops and castle defenses hit heroes harder than they hit one another. Summons controlled by a Wizard use their normal damage against heroes.

## Progression and comebacks

[Warrior starting skills](art/interface/painted-warrior-panel.webp) · [Wizard ranks and equipped items](art/interface/painted-wizard-panel.webp) · [Two-level kill reward](art/progression/rewards.webp)

These are staged in-game examples. In the reward example, a level 12 Wizard with 90 XP defeats a level 15 Warrior, earns 119 XP and reaches level 14 with 9 XP left over.

**Warriors and Wizards start with one point and no active skills.** Click a gold **+** on the skill bar, press **Ctrl + Q**, **Ctrl + E** or **Ctrl + F**, or open **K** to learn your first skill. Then press its plain key to cast. Basic attacks and Warrior auras work immediately. Wizard Shift spells unlock with the corresponding main skill and share its cooldown.

Earn another point every 100 XP through level 30. Learn a second skill at level 2, save the point, or spend it on a stat once you have learned a skill. From level 3 you can specialize instead of learning the third basic skill. The ultimate costs a point even at level 6. A fully trained kit costs 15 of your 30 points. The solo tutorial grants practice XP to reach its lessons.

| Choice | Shortcut | Effect |
| --- | --- | --- |
| Basic ability rank | Ctrl + Q, E or F | Learn at level 1 or later. Upgrades at levels 3, 5 and 7 each remove 8% of base cooldown. |
| Ultimate rank | Ctrl + R | Learn at level 6 or later. Upgrades at levels 12 and 18 each remove 12% of base cooldown. |
| Strength | 4 | +5% base power for Warriors or +7% for Wizards |
| Fortitude | 5 | +260 maximum and current HP |

Through level 10, Warriors gain 150 HP and 2% base power per level. Wizards gain 80 HP and 7% base power. Basic attacks against units start with an extra 4.5 damage for Warriors and 15.75 for Wizards. This bonus falls by 0.5 and 1.75 respectively each level as power grows, reaching zero at level 10. Levels 11–30 each grant 135 HP and 7.5% base power for Warriors or 6.5% for Wizards.

**Comebacks.** A level 5 hero earns 62 XP against another level 5, or 122 XP against a level 10. Hero kills pay between 20 and 240 XP. Each opponent level above 1 adds 3 XP to the base 50. Each level you trail adds 9 more, and each level you lead subtracts 3. Enemy Shooters and Kings use a rating of 1 plus twice their equipped item count. A Shooter also counts two levels per armor rank and two per rank on their most upgraded weapon. Only the strongest weapon counts, even when another is equipped. This rating affects the XP payout only. Camp guards pay 35 XP and ordinary troops pay 20. Gold keeps accumulating at level 30.

**Equipment.** Open **K** to compare nine permanent items. The six specialist items below are limited to one copy each. Click an equipped item in the bottom row to forge it once for 180 gold, adding 8% base power and 180 HP without consuming another slot.

| Specialist item | Gold | Effect |
| --- | ---: | --- |
| Striders | 90 | +12% movement speed |
| Bastion | 130 | −8% incoming damage |
| Fang | 140 | Heal for 10% of basic attack damage against mobile units |
| Hourglass | 150 | Reduce remaining cooldown durations after rank bonuses by 10% on future casts |
| Quicksilver | 120 | +18% basic attack speed |
| Bloom | 110 | Recover an extra 1% of maximum HP per second during recovery |

**Shooters** earn gold without leveling. Open the **K** armory for four unique pieces of armor. Equipping all four adds 1,350 HP and unlocks tonics.

**Temporary troops** from shrines and Wizard summons grant half the usual reward when killed. That's 11 gold and 10 XP for a Warrior or Wizard, plus 4 city gold. Shooters get the gold only. A King sends all 15 gold to the city. Expiring troops and destroyed walls yield nothing.

**Bounties** appear above heroes who have defeated at least three enemy heroes without dying. End the streak to earn up to 45 extra gold on top of the usual 45. Three kills are worth 15 extra, four are worth 30 and five or more are worth 45. A King who claims the bounty sends it to the city. Death clears the streak.

Each combat role has four inventory slots. Use **1–3** as Warrior or Wizard, or the bottom row of **K** as Shooter. Each of these items costs 60 gold. Power bonuses add together and the shop shows the bonus from the next purchase.

| Key | Item | First copy | Each additional copy |
| --- | --- | --- | --- |
| 1 | Power | +20% of base power | +10% |
| 2 | Vitality | +550 HP | +320 HP |
| 3 | Blast radius | +0.85 m | +0.85 m |

After the fourth slot fills, the shop offers [three tonics](recordings/squad/tonics.jpg) on the same three keys. Each costs 120 gold, lasts 45 seconds and starts a shared 120-second cooldown. Ember adds 10% damage against units, Oak reduces incoming damage by 12%, and Gale increases movement speed by 15% when a stronger speed bonus is absent. Your equipped items stay in place.

Bot heroes spend earned gold and talent points every eight seconds. The first person taking over a bot inherits its purchases. After a human has claimed the role, a substitute bot leaves the player's inventory and talents alone.

See the [balance report](BALANCE.md) for the bot match comparison and its limitations.

## Choose a Warrior

Choose one of four races. Humans and Orcs share Vanguard skills. Elves and Dwarves share Shade skills. Click ground to move or an enemy to pursue. Hover over a skill for the full effect. Hold F1 to inspect your 8 m aura. Both kits use cooldowns without mana.

### Vanguard · Human and Orc

Basic attacks deal 35 base damage against units and 33 against structures. Time Shield to catch the end of Dark Side, then use Stomp once the Shade becomes vulnerable.

| Key | Skill | Effect | Cooldown |
| --- | --- | --- | --- |
| Q | Battle Cry | Enemies close to melee range and attack you. Skill ranks 1/2/3/4 give 6/7/8/9 m reach and 2/2.5/3/3.5 seconds of control. | 18/15.64/13.44/11.4 s |
| E | Stomp | 55 damage within 5 m. Stun for 1.5 seconds and interrupt casts. | 14 s |
| F | [Shield](art/warrior-kits/barrier.webp) | Aim toward the threat. For 4 seconds the barrier intercepts incoming shots, including shots passing beside you. Other hits from the front 120° deal 65% less damage. | 18 s |
| R | [Axe Dance](art/warrior-kits/spin.webp) | Channel for 4 seconds at 30% speed. Eight half-second strikes within 5 m grow from 21 to 84 damage, 420 total. Replaces attacks and lowers Shield. | 42 s |

**Shield Wall** protects other allied field heroes and land troops within 8 m, including workers and siege. At levels 1/4/7/10 it prevents 10/15/25/35% plus 8 per hit. This aura alone can prevent at most 55% of any hit.

Save Stomp for the end of Battle Cry. An enemy Wizard outside the pull can free allies with Shift+F. Kings, dragons and boats resist the forced movement and stun. Flank a raised Shield or interrupt Axe Dance before its most damaging beats.

### Shade · Elf and Dwarf

| Key | Skill | Effect | Cooldown |
| --- | --- | --- | --- |
| Q | Swift of Grace | Gain 55% movement speed and 55% attack speed for 4 seconds. | 16 s |
| E | [Knife Motion](art/warrior-kits/path.webp) | Hold E, trace with the cursor and release. Tap for a straight cut. The path starts at your feet and runs up to 20 m. Each enemy takes 100 damage once, even if the line doubles back. | 10 s |
| F | Poof | Blink up to 8 m. Walls, coastlines and sealed castle entrances stop the blink. | 9 s |
| R | [Dark Side](art/warrior-kits/shade.webp) | Become invulnerable for 5 seconds. Store actual HP removed from enemy units, up to 450. On expiry each foe in the 90° cone up to 9 m ahead takes the stored amount before its own defenses. | 60 s |

**Light Step** grants other allied field heroes and land troops within 8 m an 8% movement bonus. Use Poof to line up the cone. Opponents can split up and leave the projected area before the echo.

## Choose a Shooter

![Shooter selection](art/shooter-races.png)

The first player to take each Shooter slot picks a race independently of the King. Replacements inherit that choice for the rest of the match.

![Shooter armory with equipment and upgrades](art/interface/painted-shooter.webp)

**K** opens the armory. Start with **only the Swift pistol** equipped on **5** and 80 gold. Save another 10 gold for a carbine or spend some of that gold on utility.

Inside the armory, click a card or press **1–9** to inspect it for free. The teal bars show the selected item. Gold ticks mark the gun currently in hand. Press **Enter** to buy the selection or equip it if already owned. Buying keeps the armory open. Press **U** to upgrade the selected slot or **R** to refill it at base. The bottom row buys armor and upgrades boots directly. Press **K** or **Esc** to close.

In play, number keys equip owned gear. Scroll to cycle or press **Q** to swap back. Right-click a gun to focus. **R** transfers rounds from reserve into the current magazine. Switching cancels reload without spending rounds.

| Key | Equipment | Purchase | Loaded + reserve | Full refill |
| --- | --- | ---: | ---: | ---: |
| 1 | Arc carbine | 90 | 24 + 168 | 12 |
| 2 | Star rifle, scoped sniper | 110 | 6 + 24 | 15 |
| 3 | Ember orb, explosion | 18 | 2 | 18 |
| 4 | Stun prism | 30 | 2 | 14 |
| 5 | Swift pistol | Starter | 16 + 176 | Free |
| 6 | Storm cannon, machine gun | 180 | 72 + 216 | 24 |
| 7 | Smoke orb | 50 | 2 | 12 |
| 8 | Sun repeater, rapid rifle | 120 | 32 + 128 | 15 |
| 9 | Frost lance, marksman rifle | 155 | 10 + 40 | 18 |

**Supply.** Recall with **B**. Use **K** in your castle or within 15 m of spawn to refill any owned slot. The pistol refill is always free. Death preserves your purchases and remaining ammunition. On **M**, teal bags mark ready chests at rich resource sites. Come within 5 m of a chest to restore half of each owned gun’s reserve capacity, up to its limit. Each chest takes 75 seconds to refresh for you. Bombs refill only at base.

**Armor.** Buy each piece once. HP increases apply to both current and maximum health and persist through respawns.

| Piece | Gold | HP | Effect |
| --- | ---: | ---: | --- |
| Helmet | 60 | 200 | Halves the bonus portion of headshot damage |
| Body armor | 60 | 750 | Largest health increase |
| Ward bracelet | 60 | 200 | Reduces damage from Wizards by 30% |
| Combat gloves | 100 | 200 | Charge your trait in two hits |

**Upgrades.** Each gun and the explosive orb have independent damage ranks. Pay 100, 160 and 220 gold to reach +53%, +82% and +163% total damage on the chosen slot. Swift boots upgrade separately for the same prices. Each rank adds 6% movement speed and grants 500, 1,000 or 1,500 additional HP respectively.

**Movement.** Hold **Shift** to sprint, **Ctrl** to crouch and tap **Space** to jump. Press **Z** to go prone. Enemies need an observer within 8 m to see you. You can crawl and fire, and stray shots can still hit you. Press **Z** or **Space** to stand. The pistol is the lightest choice. **Shift+Z** rallies your team.

**Bombs.** [Gold and teal markers](art/armory/throw.webp) preview the long throw (left click) and short lob (right click). After release you switch back to a gun. Explosions and stuns weaken toward the edge and solid cover blocks them. [Smoke](art/armory/smoke.webp) interferes with sight for nine seconds. Opponents within 3 m can still see one another.

Shooter attacks and abilities deal 65% damage to buildings within 18 m of the building edge and 30% beyond that distance.

Land three direct hits on enemy units or guardians to trigger your trait. Each hit renews the four-second timer under the reticle. You can switch targets. Misses and hits on buildings give no charge. Death clears it. Use the bottom row of **K** to buy **Combat gloves** for 100 gold. This reduces the requirement to two hits.

| Race | Trait | E power |
| --- | --- | --- |
| Human Sunwatch | **Sunmark** makes the target take 12% extra damage from your team for 4 seconds. The marked target also deals 20% less damage to you during that time. A finishing hit leaves you one hit from marking the next enemy. | **Rally** speeds up you and allies within 9 m for 4 seconds. Recharges in 13 seconds. |
| [Elf Windrunner](art/windrunner.png) | **Renewal** restores 25 HP and grants a short burst of speed. Once every 3 seconds it also restores 35 HP to the allied hero with the lowest health percentage within 15 m. | **Slipstep** dashes up to 7 m in your movement direction or forward if stationary. Solid terrain stops you. Recharges in 8 seconds. |
| [Dwarf Runekeeper](art/haven.png) | **Stoneguard** refreshes a 16 HP barrier lasting up to 5 seconds. With Combat gloves, each refresh grants 18 HP. | **Haven** protects allies inside a stationary 6 m radius for 5 seconds. Recharges in 16 seconds. |

When Rally or Haven is ready, the [number beside E](art/skills/rally.webp) counts other allies in range. For example, **+4** means the cast can cover you and four others. Haven stays where you cast it.

## Choose a Wizard

The first player in each Wizard slot picks a race independently of the other roles. Replacements inherit the choice. Aim at the ground up to 18 m away. Each of the five blue bars in the spell panel pays for one spell. Mana regenerates at 4 per second and each basic hit on an enemy unit or guardian restores another 4.

| Wizard | Q sustain | E area control | F support | R terrain |
| --- | --- | --- | --- | --- |
| [Human Arcanist](#human-arcanist) | Destruction | Fireball | Arcane Shield | Mountains |
| [Elf Wildkeeper](#elf-wildkeeper) | Healing Cloud | Trapping Roots | Clearing Restoration | Raise of the Forest |
| [Dwarf Geomancer](#dwarf-geomancer) | Runic Ward | Fault Line | Rune Golem | Citadel |
| [Orc Stormbinder](#orc-stormbinder) | Surge | Chain Storm | Stormheart | Thunder Cage |

### Human Arcanist

| Key | Spell | Cast | Cooldown | Effect |
| --- | --- | --- | --- | --- |
| Q | [Destruction](art/human-wizard/drain.webp) | Up to 20 s | 26 s | Drain 32 base HP per second from both teams, including yourself. The radius grows from 2.5 to 12.5 m. Aim and press Q again to restore health and mana to allies within 6 m of the cursor. |
| E | [Fireball](art/human-wizard/fireball.webp) | 0.65 s | 5 s | Hit enemies within 5 m for 110 base damage. The warning marks where the fireball will land. |
| F | [Arcane Shield](art/human-wizard/shield.webp) | 0.8 s | 65 s | For 30 seconds absorb 40% of incoming damage and return that amount to attacking enemy units. Reflections cannot bounce between shields. |
| R | [Mountains](art/human-wizard/peak.webp) | 1.75 s | 65 s | Raise a peak 11 m in radius and 5.5 m high. Press R again to [collapse it](art/human-wizard/collapse.webp) early. Otherwise it falls after 30 seconds. |

**Banking the orb.** The first half-second pulse spends 20 mana and starts the cooldown. Only health actually removed charges the orb. Space stops the drain and stores the orb for 12 seconds. Completing the full channel also stores it. Q releases the orb once, even while the spell is cooling down. Each ally in the circle receives up to 600 HP. Wizards also recover one mana per ten HP stored, up to 60. Death loses the orb. Shift+Q casts a short 85 HP self-heal instead of starting a drain and shares the Q cooldown.

**Playing around the peak.** Hold right click to preview the footprint. Siege engines cross at ground level at 40% speed. Other ground troops climb the slope and take up to 330 base damage when it falls, depending on their height. Leave the summit before calling the collapse. Neither friendly spell kills nor self-kills grant gold, XP or kill credit. Kings, boats, flying whelps and structures are exempt from the drain and fall. Castle assault restrictions still apply.

### Elf Wildkeeper

Basic attacks start at 28 damage. Against units they gain 1 base damage every two levels, reaching 33 at level 10. Structure damage stays at 28.

| Key | Spell | Duration | Cooldown | Effect |
| --- | --- | --- | --- | --- |
| Q | [Healing Cloud](art/elf-wizard/cloud.webp) | 4 s channel | 13 s | Rain within 7 m heals 48 HP/s, doubled for other allied heroes. Allies can enter and leave the rain. |
| E | [Trapping Roots](art/elf-wizard/roots.webp) | 5 s cast | 24 s | Hold E and trace a boundary, then release. The game connects the outer points and limits the radius to 10 m. Tap E for a 6.5 m circle. |
| F | [Clearing Restoration](art/elf-wizard/restoration.webp) | 5 s channel | 28 s | Sit within 6 m of a tree or water source, or in river shallows. Restore 170 HP/s and 18 mana/s in addition to normal recovery. Allies within 6 m heal 32 HP/s. Taking damage or losing the last natural source ends meditation. |
| R | [Raise of the Forest](art/elf-wizard/forest.webp) | 2 s cast | 60 s | Hold right click to count and highlight eligible trees. R converts every live, unguarded tree within 10 m of the target into a 220 HP treant for 30 seconds. |

Roots persist until enemies destroy the 240 HP heart. Passing through slows enemies by 40% and deals 20 base damage per second. Overlapping patches do not stack. Vines grow up to three trees where there is space. Either team can harvest each for 45 wood, or the Elf can turn them into fighters. Attacks cannot destroy the trees. Removing the heart leaves the wood available.

Both channels pulse twice per second. The first pulse starts the cooldown and charges 20 mana for rain or zero for meditation. Space cancels future pulses. Shift+Q centers the same rain on the Elf. The remaining Shift spells use the standard alternate timings below.

### Dwarf Geomancer

Basic attacks deal 36 base damage against units and 28 against structures.

Place a golem on the front line or raise Citadel just behind an enemy. Aim a spell so the initial circle touches your runes. [Gold rings show the active runes](art/wizard/runes.webp). Each checks its position again when the spell lands. Break the walls or kill the golem during the cast to deny the combo.

| Key | Spell | Cooldown | Effect |
| --- | --- | --- | --- |
| Q | Runic Ward | 8 s | Heal 45 HP in 4 m, doubled on other allied heroes. Shield units for 1.5 s. Each rune in reach spreads the ward to units within 5 m of itself. Overlapping wards apply once. |
| E | Fault Line | 7 s | Deal 75 base damage in 5 m and slow for 3 s. Enemies in the blast within 5 m of an activated rune also suffer a 1.5 s stun. |
| F | Rune Golem | 22 s | Summon a mobile rune with 300 HP on open ground for 16 s. |
| R | Citadel | 36 s | Raise up to five 450 HP rune walls in a V for 12 s. |

### Orc Stormbinder

Basic attacks deal 38 base damage against units and 28 against structures.

Stay close to your Stormheart and aim at groups. After the initial hit, the first jump reaches beyond the edge of the spell circle. Each jump reaches 6 m and skips previous targets. Spread out to break the chain.

| Key | Spell | Cooldown | Effect |
| --- | --- | --- | --- |
| Q | Surge | 7 s | Heal 50 HP in 5 m, doubled on other allied heroes. Jump to two injured allies for 40 HP each. Hasten recipients for 3 s. |
| E | Chain Storm | 5 s | Deal 85 base damage in 4 m. Restore up to 45 HP from damage dealt to units in the initial blast. Jump to two visible enemy units for 45 base damage each. Jumps grant no drain and skip neutrals. |
| F | Stormheart | 23 s | Turn an unguarded tree into a fast 230 HP fighter for 18 s. Cast Q or E within 6 m of it to double the number of jumps. |
| R | [Thunder Cage](art/wizard/cage.webp) | 40 s | Raise a curved wall for 6 s. Lightning hits enemy units inside 4 m for 55 base damage at 1.5, 3 and 4.5 s. Escape through the opening or destroy every section to end the storm. |

### Wizard cast times

Tap a spell key to lock the target. The Wizard stays in place and pauses basic attacks while the [cast bar](art/skills/cast.webp) fills. **Space** cancels. Blindness, death and starting a recall interrupt the cast. Ordinary damage interrupts meditation only. You can cast again as soon as the current spell finishes if its key is ready.

| Key | Standard spell | Cast time | With Shift | Cast time |
| --- | --- | ---: | --- | ---: |
| Q | Healing | 0.55 s | Self heal | 0.55 s |
| E | Area damage | 0.65 s | Frost pulse | 0.35 s |
| F | Summon | 1.15 s | Purify | 0.40 s |
| R | Wall | 0.90 s | Shatter | 0.60 s |

These standard timings apply to Dwarves and Orcs. Humans and Elves have separate timings above. The E warning starts immediately and damage lands when the bar fills. A small bar under a visible Wizard’s health shows cast progress. Only a successful release spends mana and starts the cooldown. A lost tree cancels its summon even if another tree is nearby.

### Hold Shift for alternate spells

[View the alternate spell bar and targeting rings](art/wizard-shift.png)

Every Wizard can use these from the start. Each costs 20 mana and shares the cooldown of its matching key. Casting Purify means waiting before you can shield, summon or meditate. Release Shift to return to your lineage spells.

| Key | Spell | Effect |
| --- | --- | --- |
| Shift + Q | Self heal | Humans restore 85 HP. Other lineages center their heal on themselves. |
| Shift + E | Frost pulse | Hit enemy troops and heroes within 6 m of you for 45 damage and slow movement by 40% for 2 seconds. Neutral creatures are unaffected. |
| Shift + F | Purify | Remove taunts, stuns, blindness, slows and Sunmark within 5 m of your aim point. Each cleansed ally gains a one-second shield. Longer shields are preserved. A blinded caster needs an ally to help. |
| Shift + R | Shatter | Break visible summoned wall sections within 5 m of your aim point, including your own. Permanent defenses stay intact. |

Hold Shift to see [green F markers](art/skills/purify.webp) over allies you can cleanse, the blue Frost pulse circle around you and the green Purify and Shatter target area. Frost pulse, Purify and Shatter spend no mana or cooldown when they have no valid target.

### Summoning and walls for Dwarves and Orcs

**F** picks the nearest eligible tree within 4 m of your aim point, except for Golem. A green ring shows the selected tree. Transforming it removes that wood source for the rest of the match. Summons earn gold and XP for their Wizard on kills.

**Hold right click** to preview the wall without casting. Green sections fit and red sections are blocked. **R** places the clear sections for a single spell cost. Moving units and unseen enemies can affect the final placement. Failed summons and fully blocked walls cost no mana or cooldown.

![Stormbinder preview with three clear and two blocked sections](art/wall-preview.png)

## Choose a kingdom

![Race selection for the King](art/royal/king-menu.webp)

Choose King, then choose one of the three races. The first human King on each side locks the choice for the match. A replacement inherits that city, including its treasury and orders. Team colors still identify Tide and Ember. A race affects the city, King and army. Your three teammates keep their own hero kits.

| Race | Workers bring back 9 instead of 6 | Specialty |
| --- | --- | --- |
| Humans | Gold | Vanguard soldiers move 25% faster and deal 35% more damage |
| Elves | Wood | Ranger archers move 15% faster and gain 2 m of range |
| Dwarves | Stone | Towers and trained Breaker siege units deal 30% more damage |

## King controls

![Compact King controls with the Build menu open](art/royal/king-tools.webp)

| Tool | What it does |
| --- | --- |
| **Orders** | Choose an army group, or select units on the field to get their own commands. Click the active Orders tab to locate the selection. |
| **Train** | Recruit villagers and troops or deploy the royal guard. The menu stays open for repeated purchases. Hover a lock to see what’s missing. |
| **Build** | Place a farm, settlement, military building, tower or wall. Select villagers first to choose the builders. |
| **City** · **F2** | Locate units by type, choose University upgrades, check siege requirements or open the water map. |

**Esc** closes the open menu or cancels placement before clearing your selection. The keyboard shortcuts work with the menus closed. **F7** switches to the full layout.

## Build stone walls

Both castles start with a permanent inner curtain, a gate tower and four destructible stone sections protecting the flanks. The King can extend defenses within 27 m of a keep or settlement.

1. Select villagers or let the city assign a free builder. Press **R** or choose **Build → Wall**. On the full HUD, Wall is beside City.
2. Click the start. Move the pointer to preview up to eight sections, snapped in 45° directions. The preview shows the total cost. A new line can snap to the end of an existing one.
3. Click again to confirm. Click the same spot twice for a single section. **Esc** or right-click cancels before placement.

Each section costs **15 wood and 35 stone** and takes one villager eight seconds to build after arrival. Builders work along the line. Finished walls have **1,800 HP** each. Siege deals four times its usual damage against them. Destroy a section to open a gap. Breaching an outer wall still leaves the inner gate to overcome.

Leave openings for friendly traffic. The castle road, shrine and bridges are reserved. A blocked section prevents the whole order from spending resources.

## Command the army

![King commanding the Line group at Steel age](art/royal/king-defense.webp)

The King stays in the castle and can still be assassinated. Pan with **WASD** or drag with the middle mouse button. The wheel zooms toward the pointer. **Space** returns to the castle. The starting army guards the approach.

- Click a unit, drag a box around several, **Shift-click** to add or remove one, or double-click to select the same type on screen. **Esc** clears the selection. **N** finds the next villager. **Shift + N** cycles idle villagers.
- In the compact HUD, click a resource counter to select its workers. Click again to locate them. The clock selects idle villagers and the wheat with a worker selects farmers. Right-click a floating resource pin to assign selected villagers, or send one worker with no selection.
- The number beside the drag box previews your selection. The cards above the commands show each unit type’s count and combined health. Click a card to isolate that type or **Shift-click** to drop it. Click the selection summary to center the camera on the first unit.
- **Ctrl + 1–9** saves a selection. **Alt + 1–9** recalls it and centers the camera. Plain numbers still train or build. In the compact HUD, click **+** to save a group and click its number to recall it. **Ctrl-click** overwrites the group or removes it when nothing is selected.
- **Right-click** ground to move in formation, or an enemy to focus attacks. **Shift + right-click** or **E** advances while fighting. **H** holds position. **G** releases selected units to automatic work or standing army orders.
- Send selected villagers to a deposit or farm with **right-click**. Press **Y** for a farm, **7–0** for military buildings or **B** for a settlement, then click the site. The projected footprint turns red when the site, labor or resources are unsuitable. Right-click cancels placement. Construction is paid once. Villagers walk to the site and work together. A single builder needs 6 seconds for a farm, 10 for other city buildings or 22 for a settlement. Reassigning every builder pauses work. Right-click an unfinished project with villagers to resume. Enemies can destroy the site. A finished building keeps the foundation’s remaining health percentage.
- A settlement costs **125 wood and 40 stone**. Scout a clear spot at least 42 m from either keep and 32 m from your other settlements. Build within 27 m of the new town. Farm deliveries still travel to the castle. To ferry a builder, have an empty-handed villager hold at the shore beside your transport before boarding.
- Select a palace, settlement, armory, stable or university to muster recruits there. Right-click land to set its rally point. Training uses the city's shared unlocks and population. Selecting a villager leaves their job unchanged when training.

![Two selected villagers building a farm by a settlement in a staged match](art/royal/king-settlement.webp)

### Army shortcuts

With no individual selection, right-click advances the current army group and Shift + right-click guards a position. Click an Army group or press **T** to cycle. **Line** controls infantry and treants, **Ranged** controls archers and trained siege, and **Riders** controls scouts and cavalry. **All** issues one order to all three groups. New units inherit the current orders.

- **E** advances the selected group to the cursor. Aim at the battlefield or either map.
- **Shift+E** guards a position. Troops stay near the flag and return after a fight. Try guarding a mine with Line while Ranged pushes down the road.
- **F** recalls every group to defend the palace approach and asks allied heroes for help during an alarm.

## Population and recruitment

Start with **6 residents**, 60 castle food and one farm. Every unit you recruit uses **one population slot and 10 food** in addition to its gold, wood or stone cost. The two reserve guards require two slots and 20 food together. Training adds units directly. Villagers stay on their jobs. Heroes and temporary summons use no slots.

Press **L** and clear a rich spring. Hover its row and press **Shift+Q** twice to send two different villagers, or select two workers and right-click the spring. The first harvest claims it for 100 seconds. Further harvests renew the claim. When both workers arrive, the population limit rises. Losing a worker or a claim can put the city over capacity. Existing units survive and recruitment resumes when there is room.

| Staffed springs | Population cap |
| ---: | ---: |
| 0 | 15 |
| 1 | 60 |
| 2 or more | 90 |

Each team can support up to **90 residents**. A third staffed spring keeps you at 90 if you lose one of the other two.

- **Farms.** Press **Y** to build a farm for 45 wood. One farmer carries each load back to the castle. Only delivered food can be spent. A load supplies 20 food, or 25 with Granaries. Food stays stored until you recruit. There are no automatic births, meals or starvation deaths.
- **Harvest.** Every 12 seconds, each empty field grows one load. Farms use no water and need no spring claims. Uncollected grain stays in the field until pickup.
- **Workers.** If a field says **Need farmer**, recruit a villager with **1** or point at the field and press **Q**. **G** restores automatic gathering. Gold dashed lines on the water map show loaded carriers heading home.
- **Recovery.** If you lose every worker and have less than 10 food, the castle tops up to 10 at the next harvest so you can hire a villager. Gold and the population limit still apply.

## Running a city

Press **7** and click open ground near your palace to start an armory. **1** trains villagers. New units alternate sides of the road in a mirrored formation. Each city advances its own formation when training succeeds. **2** and **3** recruit a soldier or archer directly. **8** builds a stable for scouts (**4**). A university (**9**) unlocks cavalry (**5**, stable required) and siege (**6**, assault readiness and armory required). **0** builds a defensive tower. Build within 27 m of the keep or a settlement, leaving the courtyard and gate approach clear. With no selection, the game dispatches an available worker. Hover over a row to see its requirements. The resource icons show costs and the small bars beneath each resource count assigned workers.

After farm jobs are covered, automatic workers seek the nearest stocked, unlocked site when their source runs dry. Manually assigned workers wait for the refill. If a Wizard transforms their tree, they seek a new site. At a clear site, **Shift+Q** assigns the nearest available villager not already working at the targeted site, leaving other assignments intact. Point Q at gold, trees, mountains or water to reassign them as a group. The city also earns a small passive income. Guard exposed workers against raids. Every eight seconds a bot King checks the treasury, builds, trains and looks for allies to protect using the same prices and construction times as a player. If a builder dies, the bot can send a replacement to resume work without paying twice. A blocked movement order can route around connected walls, forests, mines and buildings. Villagers approach the edge of a resource or farm. A hero ordered into a sealed enemy castle waits outside until the team qualifies and the gate falls. New orders cancel the current detour.

WASD movement and dashes stay directional. A narrow entrance can still slow a crowd, especially when siege engines need more room. Moving units use local separation, so a stationary group can temporarily block a passage.

## Project

`project.godot` starts `main.tscn`, whose script is `game/game.gd`. GDScript and shaders are grouped by responsibility. `game` wires everything together. Presentation (`render`, `hud`, `audio`) reads `sim` and `net`. `sim` depends on nothing outside itself, and `net` depends only on `sim`, so the authoritative rules and the wire format never reach into rendering, interface or input code.

| Directory | Responsibility |
| --- | --- |
| `game/` | Orchestration. The main scene script, local input routing, cameras, the King's selection controls and the tutorial. |
| `sim/` | The authoritative 20 Hz simulation and the rules shared with the HUD, bots and network: roster, command IDs, roles, economy, map and pathfinding. |
| `net/` | Multiplayer. Team views, snapshots, state streams, replication, seats, reconnects, lobby, pause votes, chat and voice. |
| `render/` | 3D presentation: world, landscape, characters, animation and effects. `render/shaders/` holds every `.gdshader` and `.gdshaderinc`. |
| `hud/` | 2D interface: match HUD panels, menus, tactical map, results and icons. |
| `audio/` | Synthesized sound effects and the adaptive score. |
| `tools/` | Offline bakes, render reels, benchmarks, balance runs and the renderer smoke check. Run with `godot --script tools/<name>.gd`. |
| `tests/` | Headless suites. `run_tests.py` runs `tests/test.gd` and every `tests/test_*.gd`. `tests/suite.gd` provides the shared `check()` helper. |

Art, audio and interface assets stay in `art/`, `sfx/`, `music/` and `ui/`. `playtest/` drives headless agent matches.

### Game

- **[game/game.gd](game/game.gd)** owns the match lifecycle, cameras, ENet and bot handoff. Every RPC lives here so node paths and method names stay compatible. **[game/player_input.gd](game/player_input.gd)** routes local keyboard and mouse events into the same `issue` path and command IDs used by remote players.
- **game/camera_motion.gd** moves the follow and overview cameras. **game/rts_controls.gd** handles the King's unit selection, groups and placement. **game/tutorial.gd** runs the guided lessons.

### Simulation

- **sim/match.gd** runs the authoritative simulation at 20 ticks per second. It extends **sim/turn_index.gd**, the private broad phase. Keep unit processing order stable when editing turn planning, targeting, attacks or movement.
- **sim/warrior.gd**, **sim/shooter.gd** and **sim/wizard.gd** define hero races, skills and combat bonuses.
- **[production.gd](sim/production.gd)** defines city prices, prerequisites, staffing and placement. The King’s production grid and bot rulers read the same catalog. **[test_production.gd](tests/test_production.gd)** verifies the cost and population effects of all eleven orders on both teams.
- **sim/population.gd** manages spring staffing, population capacity and grain delivery.
- **sim/stronghold.gd** handles site claims, development, courtyard movement, alarms and assault eligibility.
- **sim/kingdoms.gd** defines the three city races, troop groups and standing orders.
- **sim/dragon.gd** runs the northern raid, hatchlings, hoard and timed armor bonus.
- **sim/guardians.gd** defines camp patrols, pursuit, recovery and special attacks.
- **sim/vale.gd** defines the terrain routes, deposits, guardians and gathering rules.
- **sim/bots.gd** selects lineups, manages seat handoffs, chooses city investments and assigns AI escorts and shrine runners.
- **[roster.gd](sim/roster.gd)** defines team membership, player slot IDs, role and race identifiers, and lineage colors. Use `Roster.members(team)` for all four players or `Roster.heroes(team)` for the three field heroes.
- **[loadouts.gd](sim/loadouts.gd)** handles player seat claims, inheritance, and the ability names, descriptions and cooldowns used by the HUD. The role scripts implement the abilities. **[test_roster.gd](tests/test_roster.gd)** checks both teams and every playable lineage.
- **sim/commands.gd** defines the action IDs shared by controls, menus, bots and multiplayer. Use `production(index)` to translate a city menu row into an action. Farm construction uses ID 39 because ID 30 orders the whole army to advance.
- **[navigation.gd](sim/navigation.gd)** runs A* searches on the host when direct steering hits a solid obstacle. It shares grids by clearance and castle access, limits searches to six per simulation tick and keeps routes out of network snapshots. Run `godot --headless --script tests/test_navigation.gd` for movement fixtures.
- **sim/sight.gd** holds the visibility rules shared by team snapshots, fog and scouting.

### Network

- **[reconnect.gd](net/reconnect.gd)** manages temporary seat reservations and retry timing.
- **[replication.gd](net/replication.gd)** tracks each remote player's outstanding snapshots, acknowledgements and timeout. The host skips full queues and sends the latest world when space opens. Cosmetic events during missed frames may be skipped.
- **[state_stream.gd](net/state_stream.gd)** builds a separate unit delta per active team and sends a complete frame on join, recovery, every two seconds and at victory.
- **net/snapshot.gd** defines the shared state sent every second tick under normal conditions. The host sends rally orders separately for each team. Keep the field order compatible with the fixture in **tests/test_protocol.gd**. The host filters visibility in **net/team_view.gd** before encoding. The renderer uses the same **sim/sight.gd** rules for the fog overlay.

### Presentation

- **render/world.gd** builds the scene and renders combat effects. **render/kit_meshes.gd** turns the Blender kit into palette variants. **render/gait.gd** poses the limbs, head and rider. **render/formation.gd** shares the stride cycle with distant troops. **render/arc.gd** animates the Shooter’s first-person equipment.
- **render/veyra.gd** poses the boss and hatchlings. **render/shaders/wyrm.gdshader** projects the scale texture in model space and lights each creature independently. The texture ships with the game. Rebuild it with `python3 art/scales.py` in an environment with NumPy.
- **render/landscape.gd** places scenery and builds grass patches and a seamless noise texture. The **meadow**, **field**, **horizon**, **water** and **pulse** shaders render the terrain, wind, sky, shoreline and spells. **canopy** and **drift** animate treetops and falling leaves. **enamel** shades the heroes, bridge and mineral deposits. **telegraph.gdshader** draws the shrine, recall and delayed attacks.
- **hud/hud.gd** lays out match controls. **hud/hud_canvas.gd** draws shared widgets and tooltips, **hud/hud_art.gd** maps portraits and abilities to the four WebP sheets in **ui/** and **hud/hud_icons.gd** defines vector icons. **hud/roster_board.gd** draws the Tab field roster.
- **audio/sound.gd** synthesizes audio and **audio/score.gd** mixes the regional music.
- **art/Crownfall.blend** contains the editable low-poly models. Blender 5.2 generated it and **kit.json** from **art/forge.py**. The runtime reads the JSON. Regenerating overwrites both files. Preserve manual edits separately.


## Testing

Run `make setup` once to install lint tools. Use `make lint` for static checks, `make check` for lint and offline tests, or `make verify` for lint and the full suite.

Run from the project root with Python 3 and Godot. Set `GODOT` to the executable path if the runner cannot find it.

```sh
python3 run_tests.py
python3 run_tests.py --network --full
```

The [headless QA report](HEADLESS_QA.md) includes the longer movement, seat takeover and reconnect tests.

The runner launches each suite in a separate headless process and writes logs under `.tmp/tests/`. Add `--network` for the local ENet and voice test or `--full` for an accelerated bot match. The timeout is two minutes per suite and ten minutes for the full match.

To run just the protocol tests or benchmark the simulation with Godot on your PATH, use

```sh
godot --headless --script tests/test_protocol.gd
godot --headless --script tools/benchmark.gd
godot --headless --script tools/benchmark.gd -- network
```

Run `godot --script tools/preview.gd` with a display to capture the menu and all four roles in `.tmp/`. The scenery export includes a third array of per-vertex occlusion values for scenery and characters in their rest poses. Godot packs these into UV2.x. UV2.y marks crops that bend in the wind. To regenerate the models, run `blender --background --python art/forge.py` after backing up any manual edits to the Blender file and JSON.
