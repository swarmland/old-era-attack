from pathlib import Path
import html
out=Path('../../recordings/vale-5048')
p=out/'index.html'
import re
txt=re.sub(r'const media=\[\],names=\[.*?\]', 'const media=[]',p.read_text())
txt=txt.replace('bugs.md','bugs.html').replace("[2862,5,'Gate falls']","[2862,7,'Gate falls']").replace("[3036,7,'Final push']","[3036,0,'Final push']")
p.write_text(txt)
def link(i,t,desc):
 return f'<a href="index.html#p={i}&t={t}">{t//60:02d}:{t%60:02d} &nbsp;{desc} ↗</a>'
def issue(level,title,detail,links):
 return f'<article><span>{level}</span><h2>{title}</h2>'+''.join('<p>'+x+'</p>' for x in detail)+'<nav>'+''.join(link(*x) for x in links)+'</nav></article>'
body="""<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Match findings • The Sundered Vale</title>
<style>
:root{color-scheme:dark}body{margin:auto;padding:36px 5vw;max-width:850px;background:#09131b;color:#eaf2f3;font:16px/1.55 system-ui}h1{font:normal clamp(32px,5vw,48px) Georgia,serif;color:#f7d69e;margin-bottom:14px}h2{margin:5px 0 10px;font-size:23px;line-height:1.25}p{color:#c4d1d5;margin:10px 0}b{color:#f4f6f9}a{color:#8ededa;text-decoration:none}a:hover{text-decoration:underline}nav{display:flex;gap:8px;flex-wrap:wrap;margin:14px 0}nav a{font-size:14px;background:#12232d;border-radius:5px;padding:6px 10px}article{padding:22px 0 10px;border-top:1px solid #273943}span{font-size:12px;font-weight:700;letter-spacing:1px;text-transform:uppercase;color:#f8ab84}code{color:#ffdaaf}footer{margin:22px 0;font-size:14px}
</style>
<a href="index.html">← Match replay</a>
<h1>The Sundered Vale</h1>
<p><b>Eight bots · 50:48 · Tide won by siege</b></p>
<p>Ember took all 28 shrine captures and claimed Veyra at 37:02. Tide destroyed the Ember palace with 2,219 of 3,600 HP left on its own palace. Both Kings survived. The links below load a specific perspective at match time. Use T to switch sides or G to compare teammates.</p>
<nav><a href="timeline.csv" download>Download telemetry · CSV</a>"""+link(6,2190,'Veyra')+link(0,3036,'Final push')+'</nav>'
body+=issue('01 · Critical · Navigation','Tide Wizard loses 42 minutes on the Westwatch bridge',[
'In the recording the Wizard stands outside the visible bridge railing, over the water, while the simulation still classifies the position as deck. The Wizard stalls at 00:41.3, moves briefly and then stays at <code>(−434.27246, 92.04800)</code> from 01:08.9 to 43:44.6. The bot receives camp, shrine, dragon and siege orders. It reaches level 10 through team progression without making a basic attack before recall. The castle alarm finally brings it home.',
'<b>Reproduced</b> at 02:00, 04:00, 15:00, 30:00 and 40:00. Replanning and running 100 movement steps produced zero displacement each time, with no living neighbor within seven map units. The next waypoint (−436.5, 91.5) is valid. The first 0.28-unit step lands on an invalid water pixel (−434.5443, 91.9811). A slight move along the deck is legal.',
'<b>Investigate</b> <code>navigation.gd</code> waypoint selection, <code>match.gd</code> direct_step and the floor-based walkability mask in <code>archipelago.gd</code>. Check the first segment before accepting a route and add a sideways recovery after repeated rejected steps.'],[(2,37,'First stall'),(2,68,'Long stall'),(2,2190,'Dragon call'),(2,2623,'Recall')])
body+=issue('02 · High · Bot combat','Both AI Shooters bypass ammunition and reloads',[
'Tide started 4,918 attack timers and Ember started 4,832. Across 30,481 snapshots, both primary magazines stayed at 24/24 and neither last-shot timestamp advanced. Attack starts measure attempts, not confirmed hits.',
'<b>Confirmed in code.</b> In <code>match.gd</code>, player fire calls <code>Shooter.trigger</code> and <code>shoot</code>. Bots use <code>basic_attack</code>, which applies damage and sets a delay directly. This also skips normal shot feedback. Use the same firing and reload rules for bot and human input. This finding concerns AI opponents.'],[(5,235,'Ember combat'),(1,2197,'Tide duel'),(5,2197,'Ember duel')])
body+=issue('03 · Medium · Movement and readability','Heroes stack at the central rally point',[
'At 10:44 the three Ember heroes stand within one map unit of each other. At 15:03 the Warrior and Shooter centers are just 0.485 apart, against a combined radius of 1.08. Their models and overhead indicators merge. The pair were alive and closer than 0.6 units in 875 one-second samples.',
'<b>Likely cause.</b> The default advance order sends every Ember hero to (−24, 0). Soft separation in <code>match.gd</code> competes with repeated movement to the same point. Try formation offsets or a minimum arrival radius.'],[(4,644,'Warrior'),(6,644,'Wizard'),(4,903,'Repeat'),(4,1345,'Repeat')])
body+=issue('04 · Medium · First-person visibility','An ally fills the Shooter’s reticle',[
'At 00:44 and 01:32 the Ember Wizard’s cloak obscures the center of the Shooter view. The ally is about 1.18 units ahead. The friendly model cutoff in <code>world.gd</code> is 0.95 units. Consider fading only the part of an ally covering the center of the view.',
'<b>Scope.</b> This is visible in the bot-facing camera. A human can turn away. Verify the same alignment with live mouse input before changing the camera.'],[(5,44,'First crossing'),(5,92,'Second crossing')])
body+=issue('05 · Low · Bot production','The fallback archer order is unreachable',[
'Ember fielded infantry and siege, with zero archers in the two-second army samples. In <code>bots.gd</code>, <code>govern</code> returns on odd waves before <code>choose_troop</code> can select its odd-wave fallback archer. Even waves select a soldier. This affects the fallback branch only. Tide trained archers through its preferred unit branch.',
'<b>Check intent.</b> If fallback units should alternate, count eligible production cycles instead of testing the parity of an already filtered wave.'],[(7,32,'Ember economy'),(3,1680,'Tide economy')])
body+=issue('06 · Medium · Bridge scenery','First-person camera clips through a bridge fixture',[
'At 43:43 the Ember Shooter is walking beside the right railing toward the Crownlands. At 43:44 dark geometry fills the view and the scene returns by 43:45. The Shooter is alive at 4,500 HP, moving continuously. The effect is distinct from the ally obstruction above.',
'<b>Likely cause.</b> The position (332.522, −169.821) is 4.05 units from the centerline on a deck with half-width 4.5. Compare the lamp and railing mesh in <code>landscape.gd</code> against the movement mask in <code>archipelago.gd</code>. Verify camera clearance at the outermost walkable position.'],[(5,2623,'Bridge edge'),(5,2624,'Obstructed frame')])
body+=issue('07 · Low · Camera check','Both Wizard views open behind castle stonework',[
'At 00:00 stone fills most of both Wizard views and hides the local character. Both clear by 00:01 as the party leaves the shrine. Check the initial camera arm against the wall and shorten it when the line to the Wizard is obstructed.',
'<b>Capture caveat.</b> This was observed with the bot-facing replay camera. The default live player orientation may differ.'],[(6,0,'Ember spawn'),(2,0,'Tide spawn')])
body+=issue('08 · High · Recall and unit collision','Tide Shooter overlaps an enemy siege cart at the shrine',[
'After recalling to defend, the Shooter stays at (−395, 240). From 49:58 through 50:06, the cart fills the foreground and hides the first-person model. The Shooter is alive, at full health, and the attack timer continues.',
'<b>Confirmed overlap.</b> At 49:58, 50:00, 50:02 and 50:06, Ember cart 985 is at (−395.538, 239.018). The centers are 1.119 apart against a combined radius of 1.34. Test occupied recall destinations and separate overlapping units even when both have stopped to attack.'],[(1,2980,'Recall'),(1,2998,'Cart obstruction'),(1,3008,'View clears')])
body+=issue('Visual polish · Siege','Royal siege carts read as unfinished in first person',[
'At close range the cart is a box with flat wheels and a rectangular bar. At 47:46 a hit flash turns the entire cart a flat tan. This is an asset and feedback issue. The footage does not show a failed attack or missing unit.'],[(5,2604,'Side view'),(5,2866,'Hit flash')])
body+=issue('Observations · Balance and AI coverage','Naval play went unused and neither Shooter reached Veyra',[
'Both sides researched Steel, had universities and could afford shipbuilding in hundreds of two-second samples. Neither researched it or launched a boat. The King AI in <code>bots.gd</code> has no fleet order. Idle residents peaked at 45 for Tide and 98 for Ember.',
'During the dragon fight both Shooters continued their mid-lane duel despite the dragon assignment. Ember’s Warrior and Wizard secured the kill. The raid lasted roughly 32 seconds. This single match cannot establish faction balance, especially given the stranded Tide Wizard.'],[(3,1648,'Tide Steel'),(7,1677,'Ember Steel'),(4,2200,'Raid'),(5,2200,'Duel')])
body+="""<footer><b>Recording and review</b><p>One local 4v4 bot simulation at 20 ticks per second, lineup 0. All eight videos replay the same state snapshots at 10 fps and normal speed, with game audio, the native HUD and about four seconds of results. Balanced graphics, 1280 × 800. Cameras follow the Warrior, track the Shooter and Wizard facing, or cycle the King between units, base and map. Early Ember King cuts occasionally favor rear units. Camera smoothing and transient effects can reset at ten-minute render boundaries. The HUD clock rounds down and may trail an exact second by one.</p>
<p>Findings come from sampled video frames, full-match state analysis, movement replays and code review. Human controls and online network conditions were outside this run. No gameplay changes were made.</p>
<p>The CSV has one row per player per second. Attack timer starts are cumulative. City data repeats for each teammate. Idle residents and shipbuilding use the previous even-second sample. Cast actions are instantaneous samples and can miss short casts. Age indices 0, 1 and 2 represent the opening age, Craft and Steel.</p></footer></html>"""
(out/'bugs.html').write_text(body)
