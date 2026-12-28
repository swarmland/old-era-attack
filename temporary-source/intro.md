## Temporary troops and the cost of losing a fight

Killing a temporary unit used to pay as much as killing a trained soldier. A single pair of shrine treants could give a Warrior or Wizard 44 gold and 40 XP. That made a free reinforcement a substantial source of income for the opposing team.

Muster reinforcements, shrine treants and Wizard summons now pay **11 personal gold, 10 XP and 4 city gold** per kill. The usual class rules still apply. Shooters earn no XP and Kings direct both gold payments to the city. Troops that expire on their own give nothing. Destroying a wall still gives nothing. A summon that defeats an enemy still earns its Wizard the full reward for that target.

### Comparing the same lineups

The [336 match records](balance-update.csv) cover 168 games per build with the current backup and shrine AI. Each pairing plays from both sides. The 120 control games change just one role, while the 48 mixed games change several roles. The figures count team wins per appearance. These are deterministic rematches on one map, so small differences may come from a handful of matchups.

| Role | Race | Control before | Control after | Mixed before | Mixed after |
| --- | --- | ---: | ---: | ---: | ---: |
| Warrior | Human | 9/18 | 9/18 | 13/24 | 9/24 |
| Warrior | Elf | 9/18 | 13/18 | 14/24 | 16/24 |
| Warrior | Dwarf | 7/18 | 5/18 | 8/24 | 10/24 |
| Warrior | Orc | 11/18 | 9/18 | 13/24 | 13/24 |
| Shooter | Human | 7/16 | 9/16 | 21/30 | 16/30 |
| Shooter | Elf | 6/16 | 6/16 | 17/34 | 18/34 |
| Shooter | Dwarf | 11/16 | 9/16 | 10/32 | 14/32 |
| Wizard | Human | 14/18 | 12/18 | 16/24 | 13/24 |
| Wizard | Elf | 12/18 | 8/18 | 14/24 | 10/24 |
| Wizard | Dwarf | 4/18 | 7/18 | 13/26 | 10/26 |
| Wizard | Orc | 6/18 | 9/18 | 5/22 | 15/22 |
| King | Human | 5/16 | 9/16 | 24/32 | 21/32 |
| King | Elf | 9/16 | 6/16 | 14/32 | 16/32 |
| King | Dwarf | 10/16 | 9/16 | 10/32 | 11/32 |

| Games | Tide / Ember | Wins avoiding first death | Median duration |
| --- | ---: | ---: | ---: |
| Mixed before | 30 / 18 | 34/48 | 236 s |
| Mixed after | 24 / 24 | 30/48 | 236.5 s |
| Control before | 68 / 52 | 69/120 | 241 s |
| Control after | 75 / 45 | 74/120 | 240 s |
| All before | 98 / 70 | 103/168 | 238 s |
| All after | 99 / 69 | 104/168 | 238.5 s |

### Where the tradeoffs landed

With temporary rewards halved, the gap between the strongest and weakest races in controlled games fell from ten wins to five for Wizards and from five to three for both Kings and Shooters. Warriors moved the other way. Elf Warriors won 13 of 18 against 5 of 18 for Dwarves. Mixed teams split the map evenly, but Tide won 75 of 120 controls and took 399 shrines across all games to Ember's 262. The overall first-death numbers barely changed. These games give no evidence of an overall comeback improvement.

I kept the existing class stats. A trial with revised healing and a faster Rift left Dwarf Warriors at 3/18 in controls. A second trial with smaller healing changes and faster Stonewarden cooldowns raised that to 9/18, but Human Wizards won 15/18 against 4/18 for Dwarves. Both trials used the same 168 games. All 168 games on the selected build finished before the 450-second cutoff.

## Earlier King and Shooter balance

