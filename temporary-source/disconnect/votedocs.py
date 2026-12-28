from helpers import edit
edit("README.md",('A lost connection gets 30 seconds and a requested break gets 90 seconds.', 'Lost connections and requested breaks both reserve the seat for 10 minutes.'),
('within 90 seconds','within 10 minutes'),('Protocol 27','Protocol 28'),('for up to 20 seconds','for up to 10 minutes'),('holds your seat for 30 seconds','holds your seat for 10 minutes'),
('### Disconnecting','''### Pausing an online match

Press **F9** or open **Esc → Vote to pause**. Press **F9** to vote yes and **F10** to vote no. Use the same controls to resume. A vote lasts 20 seconds and needs more than half of the connected human players across both teams. With one player offline in a full match, four of the remaining seven need to agree.

During a pause you can chat and reconnect. Combat, respawns and production stop. Play resumes after a three-second countdown when the resume vote passes or the five-minute pause limit expires. Another pause is available after one minute. If a player still needs time, their seat stays reserved for the rest of their ten-minute window.

### Disconnecting'''))
edit("MULTIPLAYER.md",('Protocol 27','Protocol 28'),('90-second break','10-minute break'),('same 90 seconds','same 10 minutes'),('slot for 30 seconds','slot for 10 minutes'),('up to 20 seconds','up to 10 minutes'),
('## Temporary disconnects','''## Pause votes

Only the server decides the outcome. It maps each vote to the seated connection, rejects votes from a previous ballot generation and accepts one choice per connected human. Losing a connection removes that vote. The threshold is a strict majority of the current human roster. A failed vote expires after 20 seconds or ends when a majority is impossible.

During a pause the server continues sending acknowledged snapshots every 300 ms. They include the ballot, offline seat mask and relative timers. Simulation time and the catch-up accumulator stay frozen. After a successful resume vote or five minutes, the server counts down three seconds, discards input from earlier snapshot ticks and enforces a one-minute cooldown before another pause. The ten-minute seat reservation runs independently of simulation time.

## Temporary disconnects'''))
edit("DEVOPS.md",('after 90 seconds empty','after 10 minutes empty'))
