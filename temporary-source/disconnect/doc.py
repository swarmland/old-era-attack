from helpers import edit
edit('README.md',('Protocol 26','Protocol 27'),('**Held** means a disconnected player has up to 30 seconds to return.', '**Held** means the seat is reserved for a returning player. A lost connection gets 30 seconds and a requested break gets 90 seconds.'),
('- **Guests** — Select', '''- **Take a break as a guest** — During a match, choose **Esc → Disconnect → Take a break**. A bot plays your role while you disconnect. Select **Return to match** within 90 seconds to reclaim your seat. Keep the game open. Returning to the main menu or quitting discards your ticket and the hold expires on its own.
- **Step away as host** — Choose **Esc → End session → Keep hosting**. A bot takes your role and guests keep playing. If everyone steps away, the match pauses until someone returns. Select **Return to match** to take control again. Keep your computer awake, online and running the game.
- **Leave as a guest** — Select'''),
('If the host leaves, the session ends.', 'The host can step away with **Keep hosting**. Closing the host application ends the session.'))
edit('MULTIPLAYER.md',('Protocol 26','Protocol 27'),('## Intentional disconnects','''## Temporary disconnects

During play a guest can ask for a 90-second break. The server derives the slot from the connection, drops its input authority and replication stream, hands control to a bot and confirms the hold. The guest acknowledges and goes offline. The countdown starts at request time. Returning uses the original ticket and invite proof, and requires a fresh full snapshot. A lost confirmation can leave the slot held until expiry. A dedicated server keeps an empty unfinished match for the same 90 seconds.

A player host can step away locally. The host process keeps the server, replaces its local player with a bot and reserves that slot until the host returns. The simulation runs only while guests are connected. The host can return even if everyone else is offline. No authority transfers to a guest. Use a dedicated server on another machine if the host computer needs to shut down.

## Intentional disconnects'''))
