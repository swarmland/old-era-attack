from pathlib import Path
for f in ['arcana_art.gd','summit_profile.gdshaderinc']:
 p=Path(f)
 s=p.read_text().replace('-1.35,1.35,.68*d.x-.55*d.y+1.48*strata','-3.,3.,.68*d.x-.55*d.y+.52*strata').replace('.32,.55,s+.14*strata+.035*fold','.17,.59,s+.07*strata').replace('.62,.82,s-.18*joint+.085*fold','.55,.95,s-.12*joint+.026*fold').replace('2.66*joint+1.64*strata+.46*fold+2.13','3.55*joint+1.12*strata+.32*fold+1.14')
 p.write_text(s)
