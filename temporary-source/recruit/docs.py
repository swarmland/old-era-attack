from pathlib import Path
p=Path("README.md")
s=p.read_text()
s=s.replace("A flag shows the controlling team and remaining claim time.","A flag shows the controlling team. Your springs show how many of the two required villagers have arrived. The bar tracks the remaining claim time.")
s=s.replace("100 gold and 120 wood. It attacks","100 gold, 120 wood and 10 food. It attacks").replace("50 gold and 90 wood.","50 gold, 90 wood and 10 food.").replace("Embarked troops still count toward population and consume food.","Each vessel and each embarked troop counts toward population.")
s=s.replace("**6** converts one villager for **80 gold and 20 stone**. Select a specific villager first to choose who converts.","**6** recruits a siege unit for **80 gold, 20 stone and 10 food**. Villagers keep working.")
s=s.replace("The City panel shows the next meal, the population limit and what to do if growth stops.","The City panel shows castle food, free population slots and how many springs have a full crew.")
s=s.replace("2,520 gold and 320 stone, plus 24 villagers for conversion.","2,520 gold, 320 stone and 400 food.").replace("two more guards for 60 gold and 80 stone","two more guards for 60 gold, 80 stone and 20 food")
s=s.replace("Selecting a villager before a conversion chooses who changes jobs.","Selecting a villager leaves their job unchanged when training.")
s=s[:s.index("## Feed the village")]+'''## Population and recruitment

Start with **6 residents**, 60 castle food and one farm. Every unit you recruit uses **one population slot and 10 food** in addition to its gold, wood or stone cost. The two reserve guards require two slots and 20 food together. Training adds units directly. Villagers stay on their jobs. Heroes, temporary summons and automatic royal engines use no slots.

Press **L** and clear a rich spring. Hover its row and press **Shift+Q** twice to send two different villagers, or select two workers and right-click the spring. The first harvest claims it for 100 seconds. Further harvests renew the claim. When both workers arrive, the population limit rises. Losing a worker or a claim can put the city over capacity. Existing units survive and recruitment resumes when there is room.

| Staffed springs | Population cap |
| ---: | ---: |
| 0 | 15 |
| 1 | 60 |
| 2 | 105 |
| 3 or more | 120 |

- **Farms.** Press **Y** to build a farm for 45 wood. One farmer carries each load back to the castle. Only delivered food can be spent. A load supplies 20 food, or 25 with Canals. Food stays stored until you recruit. There are no automatic births, meals or starvation deaths.
- **Irrigation.** The home supply irrigates one farm. Each claimed spring unlocks three more plots, up to ten. Stored water pays for irrigation. Every 12 seconds an empty field uses three water, or two with Canals, to produce its next load. Older fields get water first.
- **Workers.** If a field says **Need farmer**, recruit a villager with **1** or point at the field and press **Q**. **G** restores automatic gathering. Gold dashed lines on the water map show loaded carriers heading home.
- **Recovery.** If you lose every worker and have less than 10 food, the castle tops up to 10 at the next harvest so you can hire a villager. Gold and the population limit still apply.

'''+s[s.index('## Running a city'):]
s=s.replace('**2** and **3** convert an existing villager into a soldier or archer.','**2** and **3** recruit a soldier or archer directly.').replace('assault readiness, armory and villager required','assault readiness and armory required').replace("manages water capacity, irrigation, grain delivery, births, meals and famine.","manages spring staffing, population capacity, irrigation and grain delivery.")
p.write_text(s)
p=Path('BALANCE.md')
p.write_text(p.read_text().replace('a 120-person city with water and seven working farms for seven meals','a 120-person city with water and seven working farms for seven harvests'))
p=Path('CONTRIBUTING.md')
p.write_text(p.read_text().replace('required buildings and staffing.', 'required buildings and unit types. `Production.FOOD` sets the food cost per recruit.').replace('to validate staffing and location','to validate food, population and location'))
