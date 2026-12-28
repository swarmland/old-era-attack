from pathlib import Path
s=Path("flash.html").read_text().replace("Spell impact","From impact to landing").replace("Before · A","Before · B").replace("After · B","After · A").replace('crossview105','crossview129').replace('crossview107','crossview130').replace('flashcheck107','fallcheck130').replace('<a href="cross.html?trial=107">Full encounter</a> · ','')
s=s[:s.index('<p>')]+'''<p>Drag to compare the original on the left with the revised fall on the right. Check the rider as the horse rears and the guard’s shoulders. In command view, watch the health bars as units disappear from the simulation. Only the middle two times went to the reviewers.</p>
'''+s[s.index('<div class="controls">'):]
s=s.replace('</nav></div>','''</nav><select id="time" aria-label="Encounter time"><option value="windup">0.55 s · Approach</option><option value="reaction">0.75 s · Contact</option><option selected value="fall">0.95 s · Fall</option><option value="clash">2.45 s · Aftermath</option></select></div>''').replace("+view+'reaction.png'", "+view+el('time').value+'.png'").replace("range.oninput=slide;", "range.oninput=slide;el('time').onchange=render;")
Path('fall.html').write_text(s)
