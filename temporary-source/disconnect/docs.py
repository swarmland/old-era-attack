from helpers import edit
edit('README.md',('**All players need the same build.** Protocol 24', '''### Disconnecting

- **Guests** — Select **Disconnect** in the lobby or **Esc → Disconnect** during play. When the host receives your request, a bot takes over and your seat opens immediately.
- **Host** — Choose **Close lobby** or **Esc → End session** to return everyone to the menu. Hosting ends when you close the game window too. There is no host migration.
- **Remove one guest** — Select **Remove** beside their role in the lobby or press **Tab** during play. Confirm the team and role. Everyone else stays connected. Removed players can join again if they still have access.

**All players need the same build.** Protocol 26'''),('Choosing **Leave** during play frees the seat when the host receives the request. If the host closes the match, the session ends for everyone.', 'When the host sends a closure or removal notice, the menu displays the reason and skips automatic retries.'))
edit('MULTIPLAYER.md',('Protocol 14 requires','Protocol 26 requires'),('## Returning to a match','''## Intentional disconnects

A guest requests release of their own seat. The server derives the seat from the sending connection. A player host can remove a guest using the lobby or live roster. The confirmation tracks the connection ID and expires if that guest leaves. Removal frees the seat, clears its ticket and stream, and hands control to a bot.

When a player host ends the session, the server stops accepting connections and sends a reliable shutdown notice to guests and seat browsers. Only the authority can send a shutdown or removal notice. The recipient suppresses retries and acknowledges using the same release request. Both ends wait at most two seconds for a graceful close. Forced termination or a lost link can prevent notice delivery, in which case the normal retry policy applies. Dedicated servers keep running when a guest leaves.

## Returning to a match'''))
