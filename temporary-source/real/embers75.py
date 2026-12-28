from pathlib import Path
p=Path("landscape.gd")
s=p.read_text().replace('  for j in 84:\n   var lateral=rangef(-2.65,2.65)','  for j in 24:\n   var lateral=rangef(-2.65,2.65)')
p.write_text(s)
p=Path('lingering.gdshader')
s=p.read_text().replace('  p.y+=age*(3.58+drift);','''  // Hot gases rise quickly then slow and spread downwind. Carry the
  // column above mounted units before it disperses.
  float rise=kind==1.?age*(8.4-3.4*age):age*3.58;
  p.y+=rise+age*drift;''').replace('  p.xz+=age*vec2(1.65,1.06);','''  p.xz+=age*vec2(1.65,1.06);
  if(kind==1.){
   p.xz+=vec2(1.4,.88)*age+vec2(.17,-.25)*sin(age*8.+phase);
  }''').replace('   vec3 smoke=mix(vec3(.084,.069,.058),vec3(.54,.487,.41),billow+.16*q.y);','''   float light=smoothstep(.22,.79,.66*billow+.34*fine+.27*q.y-.16*q.x);
   vec3 smoke=mix(vec3(.124,.112,.104),vec3(.779,.758,.705),light);''').replace('   ALPHA=density*soot*smoothstep(.0,.064,age)*(.65+.37*fine);','   ALPHA=density*soot*smoothstep(.0,.064,age)*(.49+.45*fine);')
p.write_text(s)
p=Path('ejecta.gdshader')
s=p.read_text().replace('hot=1.-smoothstep(.32,2.45,seconds);','hot=1.-smoothstep(.68,4.6,seconds);').replace('  EMISSION=ash*.26+hot*vec3(1.06,.163,.012)*smoothstep(.69,.91,fleck)*crack;','''  // Hot seams sit between the cooler flakes. Modulate brightness,
  // never position, as each exposed patch cools.
  float seam=1.-smoothstep(.016,.095,abs(crack-.54+.24*(fleck-.5)));
  float pulse=.88+.12*sin(TIME*6.+37.*crack+19.*fleck);
  float heat=seam*smoothstep(.31,.59,fleck)+.18*smoothstep(.4,.81,crack);
  EMISSION=ash*.26+hot*pulse*vec3(2.4,.52,.046)*heat;''').replace('  EMISSION=hot*vec3(1.18,.195,.014)*glow*(1.-top);','  EMISSION=hot*vec3(1.56,.283,.021)*glow*(1.-.73*top);')
p.write_text(s)
p=Path('reaction.gdshader')
s=p.read_text().replace('  float extent=(layer>12.5?.58:.22)*energy*sqrt(life);','''  float radius=layer>12.5?max(.58,12.*pixel):max(.22,5.*pixel);
  float extent=radius*energy*sqrt(life);''').replace('  p+=eye*(.39+.21*mounted);','  p+=eye*(.39+.21*mounted+min(.22,pixel*4.));').replace('  float trail=.032+min(.22,length(v)*(.026+.019*seed));','  float trail=max(.032,2.*pixel)+min(.29,length(v)*(.031+.023*seed));')
p.write_text(s)
