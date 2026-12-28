from pathlib import Path
def change(name,changes):
 p=Path(name)
 s=(Path('.tmp/real/before261')/name).read_text()
 for a,b in changes:
  assert s.count(a)==1,a
  s=s.replace(a,b)
 p.write_text(s)
change('pulse.gdshader',[
 ('float spread=1.-pow(1.-t,3.);','''// Start the dust front ahead of the slower incandescent gas.
   life=clamp((age-.024*h)/(.48+.29*k),0.,1.);
   t=life;
   float spread=1.-pow(1.-t,4.);'''),
 ('(.12+(.53+.34*k)*spread)','(.29+(.46+.32*k)*spread)'),
 ('(.04+.46*h*t)','(.062+.42*h*t)'),
 ('float burn=smoothstep(.14,.74,density-.56*life);','''// Break gaps between fire tongues. Cooler soot curls around
  // the thinner outer skin, leaving a few white-hot knots at depth.
  float pocket=.41*(curl-.5)+.38*(grain-.5);
  float burn=smoothstep(.26,.89,density+pocket-.53*life);'''),
 ('vec3(1.,.115,.009),vec3(1.,.93,.39)','vec3(.82,.102,.009),vec3(1.46,1.18,.68)'),
 ('a=fade*smoothstep(.089,.52,density)*(.27+.46*burn)','a=fade*smoothstep(.1,.59,density+pocket*.56)*(.36+.37*burn)'),
 ('if(PROJECTION_MATRIX[3][3]>.5) a*=mix(.78,1.26,flash);','''if(PROJECTION_MATRIX[3][3]>.5) a*=mix(.84,1.32,flash);
  else if(kind==2.) a*=.81;''')])
change('impacts.gd',[('light.position.y+=.83*e.time','light.position.y+=.32+.68*e.time'),('light.light_energy=6.2*pow(1.-e.time/.76,1.17)','''# Brief reflected flash before the slower orange tail.
    var flash=1.-smoothstep(.04,.21,e.time)
    light.light_energy=6.2*pow(1.-e.time/.76,1.17)+5.8*flash''')])
change('ejecta.gdshader',[
 ('float seam=1.-smoothstep(.008,.052,broken);','float seam=1.-smoothstep(.012,.067,broken);'),
 ('float exposed=smoothstep(.43,.68,fleck-.23*grit.y);','float exposed=smoothstep(.46,.68,fleck-.12*grit.y);'),
 ('float heat=hot*hot;', '''float heat=hot*hot;
 float cluster=smoothstep(.29,.67,vein+.12*(grain-.5));
 hot*=mix(cluster,1.,heat);'''),
 ('vec3(4.4,.72+1.72*heat,.24*heat)','vec3(3.65,1.29+1.13*heat,.12+.12*heat)'),
 ('vec3(1.45,.26,.016)','vec3(1.26,.42,.035)'),
 ('vec3(.19,.151,.105)*shoulder*(.17+.11*distant)','vec3(.27,.245,.214)*shoulder*(.33+.29*distant)')])
