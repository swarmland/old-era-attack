# Old Era Attack operations guide

Old Era Attack supports a player host or one dedicated match per Godot process. This repository has no export presets or automatic publishing. The release procedure below covers private playtests from a source checkout.

## Local checks and CI

Follow [first checkout](CONTRIBUTING.md#first-checkout) to install the tools. The Make targets use a POSIX shell. On macOS, the game launchers require zsh. On Linux install zsh for the launcher syntax check.

| Command | Scope |
| --- | --- |
| `make setup` | Install pinned GDLint and Ruff versions into an isolated environment |
| `make lint` | Recursively check GDScript and Python, then parse each root launcher with zsh |
| `make test` | Run the offline Godot suites without requiring lint tools |
| `make check` | Run lint and offline tests |
| `make verify` | Run lint, all suites, a complete accelerated bot match and localhost ENet tests |

The [GitHub Actions workflow](.github/workflows/lint.yml) runs lint on pull requests, pushes to main and manual dispatch. It uses a read-only repository token. It does not install Godot, exercise the GPU or publish a build. Run the full checks on a machine with Godot 4.7.2 before distributing a playtest. To change lint versions, update `requirements-dev.txt`, rerun setup and inspect any rule changes.

## Release checklist

1. Start with a clean checkout of the candidate revision. Record the revision, Godot version, OS and GPU. Keep the last working checkout available for rollback.
2. Stop any local game host using UDP 28470. Run `make verify`. Keep the console summary and relevant logs from `.tmp/tests/` before rerunning. The network test uses loopback and synthetic audio.
3. With the Godot executable on PATH as `godot`, run the following commands. The last two require a display. Copy the first capture set out of `.tmp/review/` before the Potato run overwrites it.

```sh
godot --headless --script tools/benchmark.gd
godot --script tools/render_review.gd -- alpine
godot --script tools/render_review.gd -- alpine potato
```

4. Compare mean and p95 tick times on the same machine for the opening, 64 extra mixed troops and 260 extra soldiers. Each case runs 300 ticks. Check that state hashes match when gameplay is unchanged. The 20 Hz host has 50 ms per tick including networking and other work. Inspect water, terrain, spell effects and HUD readability in both presets. Play a solo match opening and check the map and role controls. Test Host, Join, disconnect and bot takeover with the same revision on a trusted network.
5. Share only the reviewed revision with authorized testers. Include `kit.json` and the entire `art/surfaces/` directory. The runtime reads files directly under the ignored-by-Godot art directory. If adding export presets later, verify these files inside the packaged build. Keep caches, virtual environments and logs out of distributions.

## Dedicated host

Use Godot 4.7.2 from the same revision as the clients. Start in the project root. The first command binds only to loopback. For a trusted LAN, use the second command with the address of the host’s own interface.

```sh
godot --headless -- dedicated
godot --headless -- dedicated 192.168.1.42
```

Check for the startup line identifying the listening address and UDP 28470. An invalid address or bind failure exits nonzero. Use **Join** from the client. The host reserves no player seat and starts simulating with the first admitted player. Empty matches pause immediately. The process keeps listening and resets the match after 10 minutes empty or as soon as a finished match empties. A process restart discards state. Stop with Ctrl+C after playtesting. Stop any billed instance separately when no longer needed.

**Capacity planning.** The headless path skips the world, UI and local audio. It caps the main loop at 30 FPS and keeps the 20 Hz match clock. Measure CPU and memory under your intended load before choosing a machine. Estimate outbound snapshot bytes per second from average payload size × updates per second × connected clients. Allow extra bandwidth for retransmissions, full refreshes after stalls, team orders, chat, audio and protocol overhead. The project uses direct unauthenticated connections and is intended for trusted networks.

## Multiplayer checks

Run `godot --headless --script tests/test_comms.gd` with UDP 28470 available on loopback. The test pauses one client while polling the other, checks recovery and seat inheritance, then forces a timeout to verify bot takeover, automatic return and a fresh state. It also checks deliberate departure. Run `godot --headless --script tests/test_recovery.gd` for reservation expiry, retry timing, incomplete updates and removed rally targets. For a real playtest use the same protocol and revision on every machine.

`godot --headless --script tools/benchmark.gd -- endurance` runs a bot match at accelerated speed, skips three consecutive sends per team every 97 updates and compares every replicated field with the team’s filtered view after each delivery. It fails on drift, rejected frames or no winner by 75 simulated minutes. It covers snapshot recovery in memory. Use `make verify` for loopback transport.

`godot --headless --script tools/benchmark.gd -- network` compares full and incremental protocol 9 Zstandard snapshots over 60 updates of both teams each for the opening and a battle with 260 extra units. It verifies reconstructed state against each filtered team view. Sizes are per recipient. View preparation and encoding times cover both teams. It excludes transport headers, team orders, chat and audio. This benchmark does not open a network port.

New clients receive a full snapshot. Clients on the same team share encoded unit changes when their last sent tick matches the baseline. Skipped or rejected frames trigger a full refresh. The server disconnects a client after three consecutive rejected frames. A full state is also sent every 40 ticks and at victory. Scoreboards stop generating snapshot traffic once the final update is delivered.

Each player can have two outstanding updates on reliable channel 2. Acknowledging a complete update releases its slot and any earlier ones. A consistently slow connection lowers the effective update rate. Investigate repeated **Waiting for host** notices by checking host frame times and testing another client on the same LAN. Gameplay actions based on snapshots older than one second of host simulation are discarded.

## Asset builds

Blender 5.2 generates both `art/Crownfall.blend` and `kit.json`. To compare a rebuild without overwriting either file, run the generator from a temporary copy preserving the directory layout.

```sh
mkdir -p .tmp/rebuild/art
cp art/forge.py .tmp/rebuild/art/
blender --background --factory-startup --python-exit-code 1 --python .tmp/rebuild/art/forge.py
cmp kit.json .tmp/rebuild/kit.json
```

Review differences before replacing any assets. For an intentional terrain rebuild, install NumPy into the local environment and run `.tmp/lint-env/bin/python art/bake_range.py`. This rewrites `art/surfaces/vale_range.png`, shared by mountains and reflections. Check both views after regeneration.

## Troubleshooting and rollback

- **Lint tools missing** — run `make setup` from the project root. Use the same `VENV` override on all targets if you change its location.
- **Test failure** — read the first script or shader error in `.tmp/tests/<suite>.log`. Reproduce with `godot --headless --script tests/test_protocol.gd` substituting the failing filename. The runner allows 120 seconds per suite and 600 seconds for the full match.
- **Connection failure** — verify matching revisions, the host address and availability of UDP 28470. Use a trusted LAN. The prototype has unencrypted voice and chat, no account authentication and server-filtered fog of war.
- **Regression during a playtest** — notify players before ending the host session, which disconnects everyone. Retain logs and reproduction steps, switch every participant back to the same known-good revision including its assets, then restart the host and confirm a client can join. Plan for a fresh match.
