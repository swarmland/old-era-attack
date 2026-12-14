# Tide Council

## Watch the recorded game

Open [the match viewer](../recordings/squad/index.html) locally or play [the full film](../recordings/squad/Tide-Council.mp4). The film follows one clock with cuts between the four allies. The 10 fps source includes the entire match plus four seconds on the result screen. King framing follows a rotation of allied units. The footage shows the mechanics at the time of capture.

For a continuous view, open **Watch Tide Council.command** from the project folder on this Mac. The Godot viewer reads the local state archive and needs one window. Press 1, 2, 3 or 4 for Warrior, Shooter, Wizard or King, or 0 for automatic cuts. Space pauses, left and right seek by 30 seconds, Tab cycles through playback speeds and Escape exits. Seeking snaps to two-second keyframes. The local viewer uses the current game renderer.

## Who made the decisions

Four separate Codex agents using gpt-6.1-terra took the four Tide player slots. The initial plan sent the Warrior and Wizard to Westwatch, the Shooter to mainland camps and the King to develop the city. The agents chose orders at 00:00, 04:00, 18:20, 36:00, 39:50 and 45:00. Each numbered JSON file in the recording folder contains their four orders in slot order and a short explanation from each player. The coordinator merged their later changes into the last complete batch. Every agent had access to the same friendly observation and known map. Ember used the ordinary AI.

The game ran on the Mac. Agent inference ran through Codex. No model weights, credentials or API keys are installed by this harness. A session never contacts a server. Starting Godot alone does not start new model calls. The local coordinator supplies orders as data files. The agent loop is strategic. Between checkpoints the adapter handles repeated inputs including routing, target selection, aim, casting, purchases and building placements. It uses team visibility to select enemies. Player slots use normal combat and production rules. This is a local simulator with privileged access to the match object, unsuitable for running arbitrary external code on a server.

## Re-run the saved decisions on the current build

From the project root, give every run an unused name.

```sh
GODOT=/Applications/Godot-4.7.2.app/Contents/MacOS/Godot
"$GODOT" --headless --script playtest/session.gd -- experiment_01 --repeat
```

This creates a fresh simulation and does not spend inference credits. It reuses the six sets of orders. Outcomes can change with balance patches. For exact playback use the archived game.bin.

## Drive a fresh game

```sh
"$GODOT" --headless --script playtest/session.gd -- experiment_02
```

1. Assign one model session to each role. Give each [the order guide](ORDERS.md), its slot and a shared objective.
2. At each WAIT message, read the last complete line of recordings/experiment_02/trace.jsonl. Share it with the four players. Each hero row contains x, z, HP percent, level, kills, deaths, ammo and items. The report includes visible enemies, team economy, castle health and current objectives. Keep the binary archive private during play.
3. Collect four complete JSON objects. Write a temporary JSON array ordered Warrior, Shooter, Wizard, King. Rename it atomically to the indicated filename such as recordings/experiment_02/90.json. The harness validates each batch. It checks for new orders every 90 simulated seconds and near the raid and siege. Model latency only changes wall time. Create an empty file named stop in the session folder to end at the next checkpoint.
4. Capture ends on victory. A 75-minute limit bounds stalled simulations. Only completed matches are suitable for export.

## Render once

```sh
python3 playtest/export.py experiment_02
```

This starts one minimized Godot renderer at a time, with FFmpeg and FFprobe on PATH. It writes six-minute intermediates under .tmp, then joins and decodes the MP4. Only render trusted local captures. Keep several GB free. The HTML review page and camera schedule were prepared for the original match. The exporter produces an MP4. For a single uninterrupted POV, pass a slot after the session name. For example, `python3 playtest/export.py squad 2` renders the Wizard. The slots are 0 Warrior, 1 Shooter, 2 Wizard and 3 King. Each gets a separate file and cache.
