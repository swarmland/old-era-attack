from pathlib import Path
p=Path('steed.gd')
s=Path('.tmp/real/before245/steed.gd').read_text().replace('var sole_frames=[]','''var sole_frames=[]
var planted_mask=0
var anchors=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])''')
s=s.replace(' if loaded>0.:',''' var pivot=smoothstep(.009,.11,absf(actor.turn))*(1.-rise)
 if loaded<=0. or pivot<=0.: planted_mask=0
 if loaded>0.:''').replace('   if shift.length_squared()<.000001: continue','''   # Preserve the point where a diagonal pair first took the load.
   # Sample before the terrain pass so the shoe fits its new support.
   if pivot>0.:
    var bit=1<<i
    var point=actor.global_transform*(centre+shift)
    if distance>=1.57:
     planted_mask&=~bit
    elif not (planted_mask&bit) or point.distance_squared_to(anchors[i])>.81:
     anchors[i]=point
     planted_mask|=bit
    else:
     var offset=actor.global_basis.inverse()*(anchors[i]-point)
     offset.y=0.
     var correction=offset.limit_length(.175)
     shift+=correction*pivot*(1.-arc)
     # Rebase on a tight turn instead of stretching the pastern.
     if offset.length_squared()>.175*.175: anchors[i]=point+actor.global_basis*correction
   if shift.length_squared()<.000001: continue''')
p.write_text(s)
