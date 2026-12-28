from pathlib import Path
for f in ['arcana.gd','summit_profile.gdshaderinc']:
 p=Path(f)
 s=p.read_text().replace('Ease the crest and toe around a long, even grade. Avoid the','Give the crest a broad cap and ease into the meadow over the').replace('abrupt changes of pitch that leave one end of a mount unsupported.', 'last 6% of the radius. The straight grade joins both quadratics.')
 s=s.replace('(r-.1)/.8','(r-.15)/.82').replace('r<.2','r<.30').replace('r*r/.32','r*r/.492').replace('r>.8','r>.94').replace('(1.-r)/.32','(1.-r)/.0984')
 s=s.replace('s*(1.-s)*rock*smoothstep(.0,.39,s)','1.476*r*r*(1.-fall)*rock')
 p.write_text(s)
p=Path('summit.gdshader')
s=p.read_text().replace('height/(.8*radius)','height/(.82*radius)').replace('min(t,1.-t)*5.','min(t/.30,(1.-t)/.06)')
p.write_text(s)
p=Path('troop_contact.gdshader')
s=p.read_text().replace(' float opacity=grounded',''' // The chest and hindquarters cast separate lobes under the barrel.
 // Preserve the lighter space between the legs on a steep bank.
 vec2 barrel=(q-vec2(.0,.39))*vec2(1.57,2.17);
 float mass=1.-smoothstep(.0,1.,dot(barrel,barrel));
 broad+=mounted*mass*(.122+.088*elevated);
 float opacity=grounded''').replace('vec2(.16,.19),vec2(.132,.19)','vec2(.205,.238),vec2(.156,.219)').replace('(.23+.16*elevated-.15*spread)','(.32+.16*elevated-.09*spread)').replace('(.47+.11*spread)','(.54+.13*spread)')
p.write_text(s)
p=Path('test_graphics.gd')
s=p.read_text().replace(' var steep=0',' var crest_grade=0.\n var steep=0').replace('   peak_grade=maxf(peak_grade,incline)','   peak_grade=maxf(peak_grade,incline)\n   if i<10: crest_grade+=incline').replace(' check(steep<360',' print("Mount grade in radians, crest mean ",crest_grade/360.," steep samples ",steep," peak ",peak_grade)\n check(crest_grade/360.<.4,"Summit cap reduces the average grade under a standing mount")\n check(steep<360')
p.write_text(s)
