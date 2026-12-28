exec(open('.tmp/incant/edit.py').read().split("s=read('wizard')")[0])
s=read('hud_art')
s=s.replace('func wizard_tip(h,j,shifted,help):','''func cast_bar(h,a,clock):
 var spell=a.spell
 var slot=spell.slot
 var shifted=spell.action>=h.Cmd.FROST
 var caption=h.Z.SHIFT_NAMES[slot] if shifted else h.Z.SKILLS[a.lineage][slot]
 var tint=h.Z.SHIFT_COLOR[slot] if shifted else [Color("76edc5"),Color("ffb078"),Color("96ccff"),Color("d9afff")][slot]
 var left=h.size.x*.5-185
 var top=h.size.y-206
 var progress=h.Z.progress(spell,clock)
 h.frame(left,top,370,55)
 var icon_box=Rect2(left+7,top+7,41,41)
 if shifted: h.draw_texture_rect(spells[slot],icon_box,false)
 else: icon(h,icon_box,skill_id(a.role,a.lineage,slot))
 h.draw_rect(icon_box,h.BRASS,false)
 h.label(left+61,top+24,caption,17,h.IVORY,h.bold)
 h.label(left+199,top+24,"Space   Cancel",13,h.FAINT,h.bold)
 h.label(left+331,top+24,"%.1fs"%(ceilf(maxf(0.,spell.ends-clock)*10.)*.1),15,tint,h.bold,true)
 h.bar(left+61,top+34,294,8,progress,tint)
 h.diamond(left+61+294*progress,top+38,5,h.IVORY)

func wizard_tip(h,j,shifted,help):''')
s=s.replace(' var other="Shift + %s', ' var timing="%.2fs cast   ·   "%(h.Z.SHIFT_SECONDS[j] if shifted else h.Z.CAST_SECONDS[j])\n var other="Shift + %s').replace('if shifted: return "%s   ·   %d MP','if shifted: return timing+"%s   ·   %d MP').replace('return "%s   ·   %d MP   ·   %s"','return timing+"%s   ·   %d MP   ·   %s"')
save('hud_art',s)
s=read('hud').replace(' if preview.is_empty(): return',' if preview.is_empty() or a.spell: return').replace('  bar(q.x-w/2,q.y,w,5,b.hp/b.cap,c)','  bar(q.x-w/2,q.y,w,5,b.hp/b.cap,c)\n  if b.get("spell"): bar(q.x-w/2,q.y+7,w,4,Z.progress(b.spell,sim.clock),Color("acccff"))')
s=s.replace(' if sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:\n  box(mid-195',' if r==Roster.WIZARD and a.spell: art.cast_bar(self,a,sim.clock)\n elif sim.notices.has(a.id) and sim.notices[a.id][1]>sim.clock:\n  box(mid-195')
s=s.replace('WASD moves. Hold Shift for alternate spells. RMB previews walls.', 'Shift for alternate spells. Space cancels a cast.').replace('   explain(card,"%s   ·   %s   ·   %ss"','   explain(card,"%s   ·   %s   ·   %ss cooldown"')
save('hud',s)
s=read('world').replace('   if preview.get("shift",false):','''   if preview.get("casting",false) and not preview.walls:
    var caster=sim.u[me]
    var spell=caster.spell
    if spell and spell.action!=sim.Cmd.SECONDARY:
     var radius=1.5
     if spell.action==sim.Cmd.PRIMARY: radius=sim.Wizard.HEAL_RADIUS[caster.lineage]+spell.rad
     elif spell.action>=sim.Cmd.FROST: radius=sim.Wizard.SHIFT_RADIUS[spell.slot]
     field(index,spell.q,radius,sim.Wizard.SHIFT_COLOR[spell.slot],sim.Wizard.progress(spell,sim.clock),true)
     index+=1
   elif preview.get("shift",false):''')
save('world',s)
