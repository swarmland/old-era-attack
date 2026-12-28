from pathlib import Path
import base64
cues=[
(.34,3.89,"Counter-Strike meets Age of Empires meets Dota."),
(15.3,17.7,"The goal is to kill the enemy king."),
(23.42,25.7,"This is a four versus four game."),
(28.08,30.32,"Each team starts on its own island,"),
(30.32,32.27,"with just one bridge to the mainland."),
(37.27,40.38,"A second bridge leads to a nearby resource island."),
(41.68,44.32,"You can expand there with less resistance,"),
(44.32,46.48,"or head straight to the mainland and fight."),
(49.7,52.5,"From the heart of the continent, cross the bridge"),
(52.5,55.33,"to Eldergold, a fifth island packed with resources."),
(57.94,60.31,"Want a bigger army? Capture an oasis."),
(60.46,62.98,"Put two villagers to work at the spring,"),
(62.98,65.45,"and your population cap jumps from fifteen to sixty."),
(65.64,68.44,"Eleven of the sixteen springs are on the mainland."),
(69.35,71.98,"Sooner or later, you'll have to fight for them.")]
def stamp(t):
 return '00:%02d:%06.3f'%(int(t//60),t%60)
vtt='WEBVTT\n\n'+''.join(f'{stamp(a)} --> {stamp(b)}\n{line}\n\n' for a,b,line in cues)
def enhance(html):
 v=base64.b64encode(vtt.encode()).decode()
 return html.replace('</video>',f'<track kind="captions" label="English" srclang="en" src="data:text/vtt;base64,{v}"></video>').replace('Three roles','Three views')
