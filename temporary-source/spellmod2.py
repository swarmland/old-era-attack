exec(open('.tmp/spellmod.py').read().split("change('commands'")[0])
change('wizard',('or b.t==2 or sim.solid(b):','or b.t==2 or sim.solid(b) or not sim.Fort.permitted(sim,a,b):'),('  sim.command(a.id,Cmd.FROST,a.p)','  sim.command(a.id,Cmd.FROST,a.p)'))
change('match',('  Wizard.bot_response(self,a,enemy,gap)','  Wizard.bot_response(self,a,enemy,gap)\n  if enemy.hp<=0: return gap'))
change('hud',(' if preview.is_empty(): return',' if preview.is_empty() or preview.get("shift",false): return'),('Q heals other heroes for double    /    Shift + Q heals you    /    20 mana per spell','Hold Shift for self heal, Frost pulse, Purify and Shatter. Each shares its usual key’s cooldown.'),('  art.action(self,card,art.skill_id(r,race,j),j,ready,empowered,hue,a.cd[j],duration,royal)','''  var shifted=r==Roster.WIZARD and Input.is_key_pressed(KEY_SHIFT)
  art.action(self,card,art.skill_id(r,race,j),j,ready,empowered,hue,a.cd[j],duration,royal,shifted,r==Roster.WIZARD)'''),('   if r==2:\n    if j==0: help+=" Double healing on other heroes."\n    help+="   ·   %d mana"%Z.COST','''   if r==2: help=art.wizard_tip(self,j,shifted,help)'''),('  "WASD moves. Shift + Q heals you. RMB previews walls."','  "WASD moves. Hold Shift for alternate spells. RMB previews walls."'),(' section(left,y+370,456,"QUICK KEYS")',''' if role==Roster.WIZARD: label(left,y+341,"Shift    Self heal   /   Frost pulse   /   Purify   /   Shatter",15,GOLD,bold)
 section(left,y+370,456,"QUICK KEYS")'''))
change('hud_art',('remaining,duration,royal):','remaining,duration,royal,shifted=false,wizard=false):'),(' icon(h,card,id,Color.WHITE if ready else Color("6a7382"))',''' if shifted:
  hue=h.Z.SHIFT_COLOR[j]
  spell_icon(h,card,j,hue if ready else h.FAINT)
 else: icon(h,card,id,Color.WHITE if ready else Color("6a7382"))
 if wizard:
  h.box(x+42,card.position.y,38,17,h.BASE)
  h.label(x+61,card.position.y+13,"Shift",12,h.GOLD if shifted else h.FAINT,h.bold,true)'''))
