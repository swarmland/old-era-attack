exec(open('.tmp/spellmod.py').read().split("change('commands'")[0])
change('hud_art',('remaining,duration,royal,shifted=false,wizard=false):','''a,duration,shifted):
 var remaining=a.cd[j]
 var royal=a.role==Roster.KING and j==3
 var wizard=a.role==Roster.WIZARD'''),(' return ("%s   ·   20 MP   ·   Shared cooldown"%h.Z.SHIFT_HELP[j] if shifted else "%s   ·   20 MP   ·   %s"%[help,other])',''' if shifted: return "%s   ·   %d MP   ·   Shared cooldown"%[h.Z.SHIFT_HELP[j],h.Z.COST]
 if j==0: help+=" Double healing on other heroes."
 return "%s   ·   %d MP   ·   %s"%[help,h.Z.COST,other]'''))
change('hud',('hue,a.cd[j],duration,royal,shifted,r==Roster.WIZARD','hue,a,duration,shifted'),('   explain(card,"%s   ·   %s   ·   %ss"%[KEYS[j],Loadouts.skill(r,race,j),duration],help)','''   var spell=Z.SHIFT_NAMES[j] if shifted else Loadouts.skill(r,race,j)
   explain(card,"%s   ·   %s   ·   %ss"%[("Shift + " if shifted else "")+KEYS[j],spell,duration],help)'''))
change('test_wizard',('const Z=', 'const Cmd=preload("res://commands.gd")\nconst Z='),('func _initialize():\n for race in 4: check_kit(race)',Path('.tmp/extra_checks').read_text()+'''func _initialize():
 check_limits()
 for race in 4:
  check_kit(race)
  check_shift(race)'''))
change('test_map',(' var preview=InputEventMouseButton.new()', ''' var foe=g.sim.u[4]
 var original=foe.p
 foe.p=mage.p+Vector2.RIGHT*3
 heal.keycode=KEY_E
 g._unhandled_input(heal)
 check(foe.get("slow_until",0)>g.sim.clock and mage.mana==60,"Shift E triggers Frost pulse")
 foe.p=original
 var preview=InputEventMouseButton.new()'''))
