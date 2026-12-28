from pathlib import Path
s=Path('.tmp/real/before245/steed.gd').read_text().replace('   target.z-=actor.TROT_LENGTH*angle/TAU','''   var sweep=actor.TROT_LENGTH*angle/TAU
   target.z-=sweep
   # During a pivot each shoe traces a different arc around the
   # saddle. Place the outside foot ahead of the turn before loading.
   var pivot=smoothstep(.014,.19,absf(actor.turn))
   if pivot>0.:
    var direction=actor.travel.normalized()
    var rate=actor.turn*4./maxf(.45,pace)
    var tangent=direction-Vector3.BACK+Vector3(target.z,0.,-target.x)*rate
    var bend=(-tangent*sweep).limit_length(.174)
    shift=bend*pivot*(1.-smoothstep(.9,1.91,distance))''').replace('   var shift=Vector3.ZERO\n   shift.z=clampf','   shift.z+=clampf').replace('   var sweep=', '   var shift=Vector3.ZERO\n   var sweep=')
Path("steed.gd").write_text(s)
