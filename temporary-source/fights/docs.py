from pathlib import Path
p=Path('README.md')
s=p.read_text().replace('Each level adds 20 maximum HP','Each level adds 200 maximum HP').replace('for 30 more HP','for 260 more HP').replace('| 2 | Vitality | +60 HP | +35 HP |','| 2 | Vitality | +550 HP | +320 HP |')
s=s.replace('## Progression and comebacks','''## Surviving a fight

The Warrior starts with 3,950 HP, the Shooter with 3,550 and the Wizard with 2,850. Plan for multiple rounds of abilities. The [fight timing report](BALANCE.md) measures close-range fights from engagement to defeat. Focus fire can drop one hero much earlier.

- **Disengage to recover.** After seven seconds without dealing or taking damage, you recover 1.8% of maximum HP per second in the field and 6% near home. A pale segment previews the next second of healing. Inspect the health bar for the countdown. Recall and active heals still work during the delay.
- **Protect teammates.** Wizard Q restores twice the listed healing to other friendly heroes, including the King. Self-healing and healing for troops and buildings use the listed value.
- **Respect defenses.** Camps, the dragon, troops and castle defenses hit heroes harder than they hit one another. Summons controlled by a Wizard use their normal damage against heroes.

## Progression and comebacks''')
for old,new in [('for 36 damage','for 288 damage to heroes'),('deals 19 damage','deals 152 damage to heroes'),('for 48 damage','for 384 damage to heroes'),('for 32 damage','for 256 damage to heroes')]:
 s=s.replace(old,new)
p.write_text(s)
p=Path('BALANCE.md')
s=p.read_text().replace('## Opening symmetry and courtyard defense','''## Hero fight timing

The goal is a typical engagement lasting 30–90 seconds, measured from first contact until one side falls. There is no invulnerability window or scripted minimum duration. The [54 before-and-after trials](fight-times.csv) include every pair of field roles and eight three-on-three fights.

| Scenario | Previous median | New median | New range | In target |
| --- | ---: | ---: | ---: | ---: |
| 46 duels | 0.95 s | 36.83 s | 17.30–78.70 s | 37 of 46 |
| 8 team fights | 1.75 s | 48.80 s | 33.80–89.05 s | 8 of 8 |
| Combined | 0.95 s | 38.98 s | 17.30–89.05 s | 45 of 54 |

The median first elimination in a team fight was 14.55 seconds. A concentrated attack can still punish an isolated hero. The shortest duel was a fully equipped Warrior against a Shooter starting within melee range.

Run `godot --headless --script fight_times.gd` to print the current matchup, equipment stage, lineage rotation, first elimination and end time. The arena uses 50 ms simulation ticks, continuous body aim, offensive abilities and defensive cooldowns. Fighters start 2.8 m apart and prioritize the lowest remaining health fraction. The rotation sets the first team's lineage index and the other side takes the next index, wrapping within each class. Late builds use the bot shopping list and maximum level where applicable. The round cuts off at 120 seconds. There are no respawns, external troops, terrain, disengagements or deliberate headshots. These are controlled pressure tests. Actual players can kite, take cover, chain blinds or focus fire more effectively.

## Opening symmetry and courtyard defense''')
p.write_text(s)
