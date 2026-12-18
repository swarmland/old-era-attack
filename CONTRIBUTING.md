# Contributing to Old Era Attack

## First checkout

Use Godot 4.7.2, Python 3.10 or newer, Make and zsh. The commands below run from the directory containing `project.godot`. The generated models and textures are included. Blender is only needed for model work.

```sh
make setup
make check
```

Setup creates a local virtual environment in `.tmp/lint-env`. Repeat it after changes to `requirements-dev.txt`. If the test runner cannot locate Godot, set `GODOT` to the executable's absolute path. Import `project.godot` and press F5 to play. See the [project map](README.md#project) for module responsibilities.

## Making changes

- Keep changes focused. Use one space per GDScript nesting level to match the project, snake_case for functions and variables, and uppercase names for numeric constants. Give preloaded scripts descriptive PascalCase names.
- Put code in the directory that owns its responsibility (see the [project map](README.md#project)): `game/` for orchestration and input, `sim/` for authoritative rules, `net/` for multiplayer, `render/` and `render/shaders/` for 3D presentation, `hud/` for the interface, `audio/` for sound, `tools/` for offline scripts and `tests/` for suites. Simulation code must not depend on `render/`, `hud/` or `audio/`. Reference scripts and shaders by their full `res://` path.
- Keep authoritative rules in the simulation. Input, HUD and bots should use the same command IDs from `sim/commands.gd`. Preserve the 20 Hz simulation and unit update order unless deliberately changing behavior.
- For multiplayer changes, read [Multiplayer authority](MULTIPLAYER.md) and review `net/team_view.gd`, `net/replication.gd`, `net/state_stream.gd`, `net/snapshot.gd` and the RPCs in `game/game.gd`. Keep every RPC on the game node so node paths and method names stay compatible. Update the protocol and loopback tests, bump `Replication.VERSION` for incompatible changes, and document the upgrade. Keep team-only data out of shared snapshots.
- Add a regression case near the affected system. New `tests/test_*.gd` scripts should extend `"res://tests/suite.gd"` (or SceneTree), print a line beginning with `PASS ` for each successful check and exit nonzero on failure. Keep default tests offline. Register any new network-only suite as opt-in in `run_tests.py`.
- For balance changes, compare the same lineups from both sides and record the results in [BALANCE.md](BALANCE.md). For rendering changes, inspect Ultra and Potato with the same camera views.
- Keep source art, generated files and attribution together. Document the origin and license of new materials. Exclude local logs, caches and unrelated generated captures.

## Adding a lineage or ability

Use the shared modules instead of adding a second role switch to the menus or networking code.

1. Use `Roster.Race` for lineage IDs. Preserve the existing order in `sim/roster.gd`. Keep the playable subset in the relevant role’s title list. The menu and host both use `Loadouts.count(role)`.
2. Implement the role’s behavior and update its ability data. Check the four slots through `Loadouts.skill`, `Loadouts.description` and `Loadouts.cooldown`. For the King, use `Loadouts.lineage(sim, actor)` to read the city’s race.
3. Route human joins through `Loadouts.take_seat`. A bot can hold a previously claimed seat. A replacement inherits that seat’s lineage and progression.
4. Update the expected roster counts in `tests/test_roster.gd` and add focused ability tests. Check the character preview, HUD and role guide, then run `make verify`.

## Changing city production

- Edit the relevant entry in `Production.CATALOG` for prices, stone surcharges, required buildings and unit types. `Production.FOOD` sets the food cost per recruit. The first ten entries follow the numbered shortcuts. Keep existing command IDs stable in `sim/commands.gd`.
- Use `Production.affordable` for a budget check and `Production.prerequisite_error` for costs, development and technology checks. Neither reserves resources. Use `Production.order` to validate food, population and location and commit the purchase. A rejected order may notify the King but must leave the treasury, population and units intact.
- Keep strategic priorities and extra treasury reserves in the bot policy. Keep drawing and input hit testing together through `hud/hud.gd`’s `production_row`. Hover text comes from `Production.hint`.
- For an intentional balance change, update the independent expected prices in `tests/test_production.gd` and the player guide. Run the population, King, map and protocol suites as well as the production tests.

## Before review

Run `make graphics` with a local display to exercise the real Godot renderer across all four presets. This check reads the driver log and fails on shader compilation and linking errors even when Godot returns zero. It opens a window and saves no frames. For an extended eight-bot render, use `python3 run_graphics.py --seconds 2700`. It rotates viewpoints every 30 seconds until victory or the time limit. The default 1080p window has a 60 FPS cap and the HUD and audio are disabled. Logs live under `.tmp/tests/`. Use the separate benchmark for uncapped frame timings.

Use `python3 run_graphics.py --client --seconds 750` to render an accelerated bot match with the HUD and Tide's fog of war. This local test passes snapshots through the client decoder and skips three consecutive updates out of every 97. It runs at up to 4.6× match speed and stops at victory or the wall-clock limit. Check `.tmp/tests/graphics_client.log` for the final winner (-1 means the limit expired).

Run `make lint` for GDLint, Ruff and launcher syntax checks. Use `make check` for the offline suites too. Run `make verify` before a playtest release or when changing gameplay or networking. See [DevOps](DEVOPS.md) for diagnostics and asset checks. Fix violations at their source and explain any necessary lint exception in review.

Every PR needs a Linear issue. If one is missing, propose its title, team and description and obtain approval before creating it. Include the issue key in the branch, PR title and description. For example, use `codex/GAME-123-farm-preview` and `[GAME-123] Fix farm preview` with the actual key substituted.

Open a draft unless explicitly requested otherwise. Complete every section of the [PR template](.github/pull_request_template.md). Attach a demo video showing the change. If recording is unavailable, request the video and keep the placeholder and draft status until the video is attached.
