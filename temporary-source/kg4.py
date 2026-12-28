from pathlib import Path
def change(file,*pairs):
 p=Path(file+'.gd')
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
change('world',('  if b.k=="foundation": model_key="armory"+str(b.t+2*sim.crowns[b.t].race)','''  if b.k=="foundation":
   var kind="palace" if b.blueprint=="settlement" else b.blueprint
   model_key=kind+str(b.t+2*sim.crowns[b.t].race if kind in REALMS else b.t)'''),
('   if b.k=="foundation": node.scale*=Vector3(.85,.24,.85)\n',''),
('  if b.k=="villager": n.get_node("Grain").visible=b.cargo>0','''  if b.k=="foundation":
   var footprint=.69 if b.blueprint=="settlement" else 1.
   n.scale=Vector3(1.,lerpf(.13,1.,b.progress),1.)*footprint
  if b.k=="villager": n.get_node("Grain").visible=b.cargo>0'''))
change('team_view',(' "gate","royal","school"',' "blueprint","progress","gate","royal","school"'))
change('hud',('  var cursor=get_local_mouse_position()\n  if not village_bounds()', '''  if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock: return
  var cursor=get_local_mouse_position()
  if not village_bounds()'''))
change('rts_controls',(' if e.keycode==KEY_Q:\n  context(g,g.aim_point())',''' if e.keycode==KEY_Q:
  if e.shift_pressed: return false
  context(g,g.aim_point())'''),(' if workers: task="Right-click a resource, farm or building site"',' if workers: task="Right-click a resource, farm or building site"'),
(' elif workers and g.sim.u.has(b.job): detail="Working   ·   "+g.sim.u[b.job].k.capitalize()',' elif b.k=="villager" and g.sim.u.has(b.job): detail="Working   ·   "+g.sim.u[b.job].k.capitalize()'))
change('rts',(' if units.is_empty():\n  var best=INF',' if units.is_empty() or (units.size()==1 and centre(units[0],t)):\n  var best=INF'),
(' if verb==BUILD: return build(sim,king,units,index,p)',' if verb==BUILD: return build(sim,king,units,index,p)'),
(' if d.verb==ATTACK:', ' if d.verb==ATTACK:'))
p=Path('README.md')
s=p.read_text().replace('Protocol 14 sends','Protocol 23 sends')
i=s.index('Pan with **WASD** and zoom with the wheel. Click the portrait')
j=s.index('Click an Army group',i)
s=s[:i]+'''The King stays in the castle and can still be assassinated. **WASD** pans the camera, the wheel zooms and **Space** returns to the castle. The starting army guards the approach.

- Click a unit, drag a box around several, **Shift-click** to add or remove one, or double-click to select the same type on screen. **Esc** clears the selection. **N** finds the next villager.
- **Ctrl + 1–9** saves a selection. **Alt + 1–9** recalls it and centers the camera. Plain numbers still train or build.
- **Right-click** ground to move in formation, or an enemy to focus attacks. **Shift + right-click** or **E** advances while fighting. **H** holds position. **G** releases selected units to automatic work or standing army orders.
- Send selected villagers to a deposit or farm with **right-click**. Press **Y** for a farm, **7–0** for military buildings or **B** for a settlement, then click the site. Right-click cancels placement. Construction is paid once. Villagers walk to the site and work together. A single builder needs 6 seconds for a farm, 10 for other city buildings or 22 for a settlement. Reassigning every builder pauses work. Right-click an unfinished project with villagers to resume. Enemies can destroy the site.
- A settlement costs **125 wood and 40 stone**. Scout a clear spot at least 42 m from either keep and 32 m from your other settlements. Build within 27 m of the new town. Farm deliveries still travel to the castle. To ferry a builder, have an empty-handed villager hold at the shore beside your transport before boarding.
- Select a palace, settlement, armory, stable or university to muster recruits there. Right-click land to set its rally point. Training uses the city's shared unlocks and population. Selecting a villager before a conversion chooses who changes jobs.

### Army shortcuts

With no individual selection, right-click advances the current army group and Shift + right-click guards a position. '''+s[j:]
s=s.replace('and sends the King home.', 'and asks allied heroes for help during an alarm.').replace('Build within 27 m of the keep, leaving the courtyard and gate approach clear. Orders resolve immediately.', 'Build within 27 m of the keep or a settlement, leaving the courtyard and gate approach clear. With no selection, the game dispatches an available worker.').replace('Start by hovering open ground near your palace and pressing **7** to build an armory.', 'Press **7** and click open ground near your palace to start an armory.')
p.write_text(s)
