from pathlib import Path
p=Path('champion.gd')
s=Path('.tmp/real/before254/champion.gd').read_text().replace(' var lower=INF\n var axes=', ' var lower=INF\n var clearance=INF\n var axes=').replace('   if weight<.76: sole_contacts.erase(side)','''   clearance=minf(clearance,gap-lift)
   if weight<.76: sole_contacts.erase(side)''').replace(' lower=minf(lower,.19*actor.scale.y)',''' # While walking, one boot carries the body across the crest. Lower
 # both targets with the pelvis to keep the relative swing and grip.
 # A full run can still have a suspended phase between contacts.
 if clearance<INF and actor.pace>0.:
  var walking=smoothstep(.03,.27,actor.pace)*(1.-smoothstep(.75,.98,actor.pace))
  var drop=clampf(clearance+.004*actor.scale.y,0.,.055*actor.scale.y)*walking
  lower-=drop
  for foot in feet: foot[1]-=up*drop
 lower=minf(lower,.19*actor.scale.y)''')
p.write_text(s)
p=Path('formation.gd')
s=p.read_text().replace('pitch*=1.-.12*smoothstep(.23,.61,absf(pitch))','''var brace=(1.-actor.pace)*smoothstep(.23,.61,absf(pitch))
 pitch*=1.-.12*smoothstep(.23,.61,absf(pitch))-.125*brace''')
p.write_text(s)
