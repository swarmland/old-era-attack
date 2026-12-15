# Local squad playtest

Godot runs one authoritative game in headless mode. Tide occupies the four normal player slots. Ember uses its built-in bots. The local coordinator pauses between orders so model latency never advances the game. Use only the public map, your observations and team decisions. Each role submits one JSON object per checkpoint. Never edit simulation state or read hidden opponents. The coordinator will send fresh observations at each checkpoint.

Choose strategic orders for an entire interval. The local input adapter repeats them with navigation, target acquisition, casting, buying, combat and emergency reactions in between. All positions are metres [x,z]. Reference sites in order by name. Public map from Tide, spawn [-395,240], enemy gate [401,-240]. Westwatch camps are spring [-438,15], gold [-475,-6], wood [-426,-44], stone [-373,-60]. Mainland camps are plain [-181,149], grove [-120,91], quarry [-81,164], lake [-35,193]. Mid is [0,0], shrine [0,-15], dragon [0,-46], home [-395,240], gate [401,-240], court [407,-240], king [408,-240]. Capture by clearing all guardians then sending a villager. Need 2 rich deposits, 4200 gathered, 12 total levels and 3240 study for assault. Study accrues only after first rich harvest, 0.68/s plus 0.25 per active claim up to 3. Veyra wakes at 36:30. Win by siege or gate breach and regicide.

For Warrior (0), Shooter (1), Wizard (2), example JSON

    {"route":["spring","gold","wood","stone","shrine"],"focus":"support","leash":12,"recall":0.22,"defend":true,"raid":true,"push":true,"items":[6,5,7,5],"talent":8,"skills":[3,1,0,2],"reason":"..."}

Route stops advance on camp clearance. The final destination is held. Non-camp stops advance on arrival. Focus can be support (focus enemy mage), siege (carts first), closest or hero. Leash is metres to divert into fights, 0 to 36. Recall is fraction of HP to retreat. Defend answers a castle alarm, raid joins the dragon when active, push overrides route when assault unlocks. Items 5 damage, 6 health, 7 area, 8 prism (Shooter only). Talent 8 damage or 9 health. Skills by priority. Warrior 0 melee 1 rush 2 frenzy 3 quake. Wizard 0 heal 1 damage 2 summon 3 wall 17 frost 18 cleanse 19 shatter. Shooter sets "weapon" to 0 carbine or 1 long range. The controller uses the starter pistol and saves for the requested weapon before buying items. Warriors and Wizards follow their bot skill build and use "talent" when that build calls for a stat. Optional Wizard "heal" fraction. Do not use arbitrary points.

For King (3), example JSON

    {"sites":["spring","gold","wood","stone"],"workers":10,"farms":3,"build":["armory","academy","stable"],"train":["archer","soldier","siege"],"orders":["spring","mid","gate"],"reinforce":true,"reason":"..."}

Sites are preferred in priority order for workers. 4-24 workers, 1-10 farms, train cycles when staffed every 8s, skip unaffordable or locked. Orders are army objectives before the first claim, after a claim and when assault unlocks. Available troops soldier archer scout cavalry siege. Actor roles never receive internal game state or privileged actions. Keep reason to one short line.

The shrine objective now follows the active shrine, including side-road events. Heroes may optionally specify "tonic" with 0 for Ember, 1 for Oak or 2 for Gale. The adapter buys it when eligible after the inventory fills. Leave the field out to save gold. A tonic costs 120 gold, lasts 45 seconds and starts a shared 120-second cooldown.
