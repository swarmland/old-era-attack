from pathlib import Path
p=Path('README.md')
s=p.read_text().replace('Protocol 23','Protocol 24').replace('leading royal engine','leading siege engine').replace('Heroes and automatic royal siege waves must use bridges.','Heroes must use bridges.').replace(' Automatic royal siege travels separately.','').replace(' Royal engines keep their existing stats.','').replace(' Heavy royal siege reinforcements pursue the palace independently.','').replace('Heroes, temporary summons and automatic royal engines use no slots.','Heroes and temporary summons use no slots.')
s=s[:s.index('Train them with **6** after building')]+'''Once assault is unlocked, build an Armory and University and choose **Train → Siege** or press **6**. Each order costs **80 gold, 20 stone, 10 food and one population slot**. '''+s[s.index('An intact gate absorbs'):]
s=s[:s.index('### Supply the royal engines')]+'''### Command siege

Every engine requires a separate training order. You can keep training after losing a rich site if you still have the resources and population space. Use **City → Siege** to check missing requirements or place an order. Select engines individually or command the **Ranged** group. Gold-edged diamonds mark siege on the map.

'''+s[s.index('[Gate approach]'):]
p.write_text(s)
p=Path('STRATEGY.md')
s=p.read_text().replace('Attack the unguarded site just before an engine launch. If the opponent holds only one, taking it can delay a wave.','Take a spring to reduce recruitment capacity or contest a quarry to slow siege replacement.')
s=s[:s.index('**Map control has two clocks.**')]+'''**Map control has two clocks.** Past harvests count toward 4,200 supplies and two distinct sites. Those gains persist. Active claims last 100 seconds from the last harvest and speed research. Losing a claim after readiness leaves siege unlocked.

**Budget for a breach.** The King orders each engine individually after building an Armory and University and unlocking assault. Reserve 80 gold, 20 stone, 10 food and one population slot per engine. Defenders can raid quarries or disrupt food deliveries to slow replacements.

'''+s[s.index('**Time the breach together.**'):]
s=s.replace('one uninterrupted royal engine','one uninterrupted unupgraded engine').replace('a royal engine','a siege engine').replace('leading royal engine','leading siege engine').replace('a fresh wave','a new engine').replace(' A regular siege unit can hurt the keep without triggering this early rotation.','').replace('Take a claim before their next launch','Raid a quarry').replace('automatic siege duty','siege escort duty').replace('Raid immediately before versus after a royal launch | Active claims at launch, engine HP','Raid before versus after a siege purchase | Time to replace siege').replace(' If every winning team builds both siege and a full hero push for free, test spending one shared reserve on either an accelerated wave or extra courtyard guards.','')
p.write_text(s)
p=Path('BALANCE.md')
p.write_text(p.read_text().replace('# Crownfall balance report\n','# Crownfall balance report\n\nSiege now requires a paid training order for every engine. Earlier match results and launch timings below describe the builds tested at the time.\n',1))
