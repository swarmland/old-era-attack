from pathlib import Path
s=Path('.tmp/real/before245/steed.gd').read_text().replace('var sole_frames=[]','''var sole_frames=[]
var planted_mask=0
var anchors=PackedVector3Array([Vector3.ZERO,Vector3.ZERO,Vector3.ZERO,Vector3.ZERO])''')
s=s.replace(' if loaded>0.:',''' var pivot=smoothstep(.008,.075,absf(actor.turn))*(1.-rise)
 if pivot<=0. or loaded<=0.: planted_mask=0
 if loaded>0.:''').replace('   if shift.length_squared()<.000001: continue','''   # Shorten the stance on tight turns. Carry each grounded shoe
   # through the arc relative to its last supported world position.
   if pivot>0.:
    var bit=1<<i
    var point=actor.global_transform*(centre+shift)
    if distance>=1.67:
     planted_mask&=~bit
    elif not (planted_mask&bit) or point.distance_squared_to(anchors[i])>.81:
     anchors[i]=point
     planted_mask|=bit
    else:
     var offset=actor.global_basis.inverse()*(anchors[i]-point)
     offset.y=0.
     var correction=offset.limit_length(.162)
     var lock=1.-smoothstep(1.26,1.67,distance)
     shift+=correction*pivot*lock
     anchors[i]=point+actor.global_basis*correction
   if shift.length_squared()<.000001: continue''')
Path("steed.gd").write_text(s)
