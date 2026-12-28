from pathlib import Path
from base64 import b64encode
out=Path(__file__).parent
pages=[
 ("hall","Opening hall","Use 1–4 to choose your role. The parchment shows how to start, how your character fights and how to finish the match."),
 ("l0","Pick a seat","The game recommends an open seat. Arrow keys move between teams and roles. Choose a race before pressing Enter."),
 ("l1","Inherited seat","An inherited character keeps its race and existing progress. The picker explains this before you join."),
 ("b0","First skill","Spend a point with Ctrl and a skill key. The ultimate stays locked until level six."),
 ("u0","Full inventory","Drink a tonic with 1–3 or click a slot below to forge its item. All three tonics share a cooldown."),
 ("c0","Warrior","The active ability strip shows Dark Side’s remaining duration and accumulated damage. Diamonds track individual skill ranks."),
 ("c2","Wizard","Track allies in the left column. The two globes show health and mana. The gold bar tracks experience."),
 ("b1","Armory","Compare a new weapon with the one equipped. Gold markers show the current values. A lock and gold shortfall explain unavailable purchases."),
 ("a1","Refill and upgrade","R and U apply to the inspected slot. The damage preview shows the effect before spending gold."),
 ("w3","Water supply","The spring list tracks population capacity, workers and control. Click a spring or its letter to inspect it as King."),
 ("m3","Battlefield","Click a resource type to filter. Use L for water supply or M to return to the field.")]
s='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Old Era Attack · Interface</title>
<style>
*{box-sizing:border-box}body{margin:0;background:#150e0b;color:#fff0d3;font:16px/1.5 system-ui}main{width:min(1440px,96%);margin:0 auto}header,footer{display:flex;align-items:center;justify-content:space-between;gap:1em;padding:.7em 0}header strong{font:1.55rem Georgia,serif;color:#ffe5a5}nav{display:flex;overflow:auto;gap:.3em;padding:4px 0 .8em}
button{font:inherit;font-size:.87em;border:1px solid #775236;padding:.45em .85em;color:#eddbc9;background:#2c1d16;white-space:nowrap;cursor:pointer;border-radius:.25em}button:focus-visible,button:hover{outline:2px solid #fdcd79}button[aria-pressed=true]{background:#ffd887;color:#20110b}figure{padding:0;margin:0;display:grid;place-items:center}img{display:block;max-width:100%;max-height:calc(100vh - 265px);border:1px solid #ad7544;cursor:zoom-in}img.zoom{max-height:none;cursor:zoom-out}h1{font:1.5em Georgia,serif;margin:.3em 0}p{margin:.3em 0;color:#e7caaa}small{color:#baa58f}#footer{border-top:1px solid #563b2c;padding:.6em 0} @media(max-width:760px){header{flex-wrap:wrap}img{max-height:none}footer{flex-wrap:wrap}}
</style><main><header><strong>Old Era Attack</strong><small>Interface review &nbsp; / &nbsp; Headless previews</small></header><nav aria-label="Screens"></nav>'''
for i,(img,title,desc) in enumerate(pages):
 data=b64encode((out.parent/(img+'.png')).read_bytes()).decode()
 s+=f'<section hidden><figure><img alt="{title}" src="data:image/png;base64,{data}" loading="lazy"></figure><h1>{title}</h1><p>{desc}</p></section>'
s+='''<footer><button id="prev">← Previous</button><span id="index"></span><button id="next">Next →</button></footer>
<div id="footer"><small>These previews replay Godot UI drawing commands over sample backgrounds. Fonts and rendering can differ from a live game. Click the image to enlarge.</small></div></main>
<script>
const screens=[...document.querySelectorAll("section")],nav=document.querySelector("nav")
let active=0
screens.forEach((s,i)=>{const b=document.createElement("button");b.textContent=s.querySelector("h1").textContent;b.onclick=()=>show(i);nav.append(b);const img=s.querySelector("img");img.onclick=()=>img.classList.toggle("zoom")})
function show(i){active=(i+screens.length)%screens.length;screens.forEach((s,j)=>{s.hidden=active!==j;nav.children[j].setAttribute("aria-pressed",String(!s.hidden))});nav.children[active].scrollIntoView({inline:"nearest",block:"nearest"});document.querySelector("#index").textContent=(active+1)+" / "+screens.length}
document.querySelector("#prev").onclick=()=>show(active-1);document.querySelector("#next").onclick=()=>show(active+1)
document.onkeydown=e=>{if(e.key==="ArrowLeft")show(active-1);if(e.key==="ArrowRight")show(active+1)};show(0)
</script></html>'''
(out/'Old-Era-Attack-UI.html').write_text(s)
