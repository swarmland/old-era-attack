# Multiplayer authority

Protocol 28 requires matching host and client builds. The host times Wizard casts and accepts cancellation (56). Allies receive the locked target. Opponents see timing for visible casters and area warnings within team sight. The King sends Gather (54) and Home Guard (55) as city orders. The host rejects hero skill slots and personal recall for the King. Use a trusted dedicated server for competitive playtests. A player host has the same access and powers as a server operator.

Upgrade host and clients together. Protocol 8 introduced the rescue action (16). The server selects the nearest eligible fallen ally using its own positions. The client cannot specify a body, revive time or destination. Only teammates receive the carrier link and respawn timer. Automatic returns, early delivery and dropping a body clear the link on the next update.

## Friends and private lobbies

Menu hosts wait for an explicit start. Invite-only hosting generates a fresh 16-byte random key per session. The in-game clipboard format is `old-era-attack://<address>#<32 hex digits>`. Treat the entire string as a password. The game leaves clipboard management to the user. Open lobbies, command-line hosts and dedicated servers accept direct addresses. Command-line hosts and dedicated servers skip the waiting room.

The host challenges each connection with a fresh nonce. A private client returns an HMAC-SHA256 proof covering the nonce and either a browse request or the direct slot and lineage request. Admission checks the proof before assigning a seat or creating a replication stream. The password stays outside RPC payloads and world state. A returning player needs both the lobby credential and the separate reconnect ticket. Changing the advertised address changes only the invite text.

The host keeps the roster current on the ordered snapshot channel every 400 ms while guests are present. Sequence numbers advance for acknowledgements, while simulation time stays frozen and the server rejects gameplay input. The first live snapshot releases the waiting screen. Lobby access does not encrypt game traffic or authenticate the host. Use trusted networks.

## Seat matching

Menu clients authenticate before browsing. The server sends a compact board once per second for up to 60 seconds. Each seat indicates availability, occupancy, a reconnect hold or an available character with a fixed lineage. Only the match phase and remaining selection time accompany the board. Browsing allocates no gameplay stream, reveals no world state and leaves an empty dedicated server idle. Two extra transport connections allow browsing when all eight seats are occupied.

[Seat ranking](net/matchmaking.gd) runs locally. Held seats count toward a team's human population. King preference takes precedence, followed by smaller team, matching hero role, compatible lineage and preferred banner. Slot order settles remaining ties. Recommendations never move existing players. This is a choice within one addressed session, with no skill ratings or cross-server queue.

The host checks the chosen seat and expected lineage again on confirmation. A stale or contested choice refreshes the board on the same connection and needs a fresh selection. The first valid claim uses the same admission path as a direct connection. Command-line clients and automatic reconnects skip browsing. A reconnect still requires the original slot and ticket. During staging the roster includes a bit mask of held seats, with no tickets or deadlines.

## Ownership

| System | Client | Server |
| --- | --- | --- |
| Player identity | Requests an open role and lineage | Maps the sending connection to a slot and manages bot handoff |
| Movement and actions | Sends input and the tick of a received update | Checks role, tick, rates and input bounds, then resolves movement, targeting, combat, cooldowns and costs |
| City and progression | Shows prices, previews placement and requests orders | Owns resources, workers, technology, population, XP, loot and win conditions |
| Visibility | Draws fog and interpolates models using the received state | Computes team sight and projects public and friendly data before encoding |
| Communication | Captures and plays audio, draws messages and markers | Associates senders with slots and routes team chat, voice, rallies and all-chat |
| Presentation | Owns camera, overlays, sound, animation and graphics presets | Supplies outcomes and visible event data |

The host owns the match at 20 Hz. Clients send requests, never a replacement match or a proposed amount of damage, gold or health. Acknowledgements affect delivery only. Action and continuous control budgets are separate. Multiple requests can legitimately refer to one snapshot, so the tick is a freshness check, not proof of identity.

## Visibility contract

1. Build one [team view](net/team_view.gd) per active side from the live simulation. Keep the views read-only. Friendly units and city state are shared within a team.
2. Retain public score, role, lineage, King survival, fixed landmarks, resource claims and objective information. Mask unseen hero slots with inert records for the scoreboard. Omit unseen mobile enemies and neutral patrols. Visible opponents expose presentation fields through an allowlist.
3. Send visible hazards without their caster's tracking data. Suppress effects crossing fog if either endpoint is hidden. Send team orders and notices only to the recipients' side.
4. Run full, incremental and recovery encoding on the filtered view. Never reuse an opposing team's baseline. A unit leaving sight must disappear or become an inert scoreboard entry. A field disappearing from a visible record requires replacement of that record.

When adding a mechanic, decide which values are public, friendly, visible to enemies, or server-only. Use [test_authority.gd](tests/test_authority.gd) for both sides and verify the actual serialized state across sight transitions. Run `make verify` and the [network benchmark](DEVOPS.md#multiplayer-checks).

## Pause votes

Only the server decides the outcome. It maps each vote to the seated connection, rejects votes from a previous ballot generation and accepts one choice per connected human. Losing a connection removes that vote. The threshold is a strict majority of the current human roster. A failed vote expires after 20 seconds or ends when a majority is impossible.

During a pause the server continues sending acknowledged snapshots every 300 ms. They include the ballot, offline seat mask and relative timers. Simulation time and the catch-up accumulator stay frozen. After a successful resume vote or five minutes, the server counts down three seconds, discards input from earlier snapshot ticks and enforces a one-minute cooldown before another pause. The ten-minute seat reservation runs independently of simulation time.

## Temporary disconnects

During play a guest can ask for a 10-minute break. The server derives the slot from the connection, drops its input authority and replication stream, hands control to a bot and confirms the hold. The guest acknowledges and goes offline. The countdown starts at request time. Returning uses the original ticket and invite proof, and requires a fresh full snapshot. A lost confirmation can leave the slot held until expiry. A dedicated server keeps an empty unfinished match for the same 10 minutes.

A player host can step away locally. The host process keeps the server, replaces its local player with a bot and reserves that slot until the host returns. The simulation runs only while guests are connected. The host can return even if everyone else is offline. No authority transfers to a guest. Use a dedicated server on another machine if the host computer needs to shut down.

## Intentional disconnects

A guest requests release of their own seat. The server derives the seat from the sending connection. A player host can remove a guest using the lobby or live roster. The confirmation tracks the connection ID and expires if that guest leaves. Removal frees the seat, clears its ticket and stream, and hands control to a bot.

When a player host ends the session, the server stops accepting connections and sends a reliable shutdown notice to guests and seat browsers. Only the authority can send a shutdown or removal notice. The recipient suppresses retries and acknowledges using the same release request. Both ends wait at most two seconds for a graceful close. Forced termination or a lost link can prevent notice delivery, in which case the normal retry policy applies. Dedicated servers keep running when a guest leaves.

## Returning to a match

The host issues a random 24-byte ticket directly to the admitted peer. Keep it in memory and out of shared snapshots, logs and saves. On unexpected disconnect the host reserves that slot for 10 minutes. A matching ticket can reclaim a held seat only after the previous peer disconnects. Leave releases the seat on receipt. A match reset clears every ticket.

The client discards its previous state and retries for up to 10 minutes with increasing delays capped at three seconds. Wait for a valid full team view before sending gameplay input. Cancel clears the local ticket but cannot reliably notify a disconnected host. A stale ticket must never silently join a replacement match.

## Remaining limits

Connections have no authenticated accounts or persistent seat ownership. After a reservation expires, anyone admitted to the session can claim the open seat. Anyone who intercepts the ticket can present it during the reservation. The server does not detect input automation or collusion. Clients can retain anything previously revealed and infer information from public objectives. Traffic is unencrypted. Keep playtests on trusted networks. Before public competition, add authenticated sessions, protected transport, account-bound reconnects and match-level auditing.
