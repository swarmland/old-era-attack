from pathlib import Path
def source(name):
 return Path('.tmp/wyrm2/orig/'+name).read_text()
s=source('world.gd').replace('environment.append(Vector2(shadow,float(k=="wheat" or (k=="dragon" and part==0))))','''var channel=float(k=="wheat")
     if k=="dragon":
      # +1 torso, 0 wings, -1 skull, -2 lower jaw.
      channel=1. if part==0 else (-1. if part==8 else (-2. if part==9 else 0.))
     environment.append(Vector2(shadow,channel))''')
Path('world.gd').write_text(s)
s=source('veyra.gd').replace('3.96,2.32','3.992,2.389').replace('part.extra_cull_margin=.7','part.extra_cull_margin=3.4')
s=s[:s.index(' var inhale=')]+''' # The long attack timer begins with a weight shift and inhalation.
 # The shorter bite starts at full extension. Both use simulation time.
 var draw_back=0. if small or not sim.raid.fight else smoothstep(1.24,1.65,b.wait)*(1.-smoothstep(1.72,2.,b.wait))
 var inhale=sin(t*1.73+.31*sin(t*.93))*.75+draw_back
 var alert=0. if small else float(sim.raid.fight)
 var flex=0. if small else clampf(.76-.27*alert-.42*surge+.075*sin(beat*.57),0.,1.)
 skin.set_shader_parameter("inhale",inhale)
 skin.set_shader_parameter("fold",flex)
 skin.set_shader_parameter("blink",eyelids(t-sim.Dragon.WAKE-.84+b.id*.11*float(small)))
 skin.set_shader_parameter("beat",beat)
 skin.set_shader_parameter("tail_phase",t*1.47)
 var scan=(sin(t*.93)+.32*sin(t*2.04))*(1.-.83*alert)
 skull.position=NECK+Vector3(.42*scan,.109*inhale-.27-.29*surge+.46*draw_back,.37+.091*inhale+.39*surge-.31*draw_back)
 skin.set_shader_parameter("neck_shift",skull.position-NECK)
 skull.rotation=Vector3(.093+.046*sin(t*1.68)+.145*surge-.19*draw_back,.29*scan,.073*sin(t*1.3)-.053*scan)
 jaw.rotation.x=-.011+.013*inhale+.43*surge+.053*draw_back
 for i in 2:
  var flap=sin(beat+.14*i)
  var side=2*i-1
  var sweep=(flap+.18*(1.-flap*flap))*(.69 if small else .055)
  wings[i].position.y=2.48+.058*inhale
  wings[i].rotation=Vector3(.043*cos(beat),side*(.23*flex-.074*flap),side*(sweep+.11*surge))
 var palate=skull.global_transform*(Vector3(0,3.89,4.21)-NECK)
 var chin=jaw.global_transform*(Vector3(0,3.834,4.21)-HINGE)
 return palate.lerp(chin,.46)
'''
Path('veyra.gd').write_text(s)
s=source('wyrm.gdshader').replace('uniform float beat;', 'uniform float beat;\nuniform float fold;')
s=s.replace(' local=VERTEX;', ''' local=VERTEX;
 if(UV2.y<-.5){
  // Return to the sculpt's original socket coordinates for eye and tooth detail.
  local.x/=.826;
  local.z=1.89+(local.z-1.89)/1.16;
  float muzzle=clamp((local.z-2.83)/1.26,0.,1.);
  local.y=4.19+(local.y-4.19)/.863+.138*muzzle*muzzle-(UV2.y< -1.5?.075*muzzle:0.);
 }''').replace('VERTEX.y=mix(local.y,seam,','VERTEX.y=mix(VERTEX.y,4.19+.863*(seam-4.19),')
s=s.replace('float fold=clamp','float tuck=clamp').replace('+=fold*(.48','+=tuck*(.48')
s=s.replace('  float tail=smoothstep(2.2,5.95,-local.z);','  float tail=smoothstep(2.,6.25,-local.z);').replace('tail*sin(tail_phase+local.z*.87)*.47','tail*sin(tail_phase+local.z*.74)*.49').replace('  float chest=', '''  VERTEX.z+=tail*smoothstep(1.,5.,-local.x)*sin(tail_phase+local.x*.55)*.81;
  float chest=''').replace('  VERTEX+=neck_shift*smoothstep(2.66,4.12,local.y)*smoothstep(-.45,1.3,local.z);','''  float neck=smoothstep(2.17,4.17,local.y)*smoothstep(-.62,.87,local.z);
  VERTEX+=neck_shift*neck;
  VERTEX.z-=.146*sin(neck*PI);
  VERTEX.x*=1.+.076*breath*sin(neck*PI);''')
s=s.replace(' }else{\n  float span=smoothstep(1.8,8.4,abs(local.x));',''' }else if(UV2.y>-.5){
  // Sweep the digits back around each carpus and gather the inner sail.
  float span=smoothstep(1.6,9.1,abs(local.x));
  float reach=abs(local.x)-3.71;
  float trail=max(0.,.12-local.z);
  float weight=smoothstep(1.08,3.71,abs(local.x));
  float arc=fold*weight*(.58+.25*smoothstep(.1,4.,reach));
  float lateral=reach*cos(arc)-trail*sin(arc)*.59;
  VERTEX.x+=sign(local.x)*(lateral-reach);
  VERTEX.z-=max(0.,reach)*sin(arc)*.91;
  VERTEX.y-=fold*weight*(.34+.72*span);
  VERTEX.z+=sin(local.x*8.3+local.y*1.64)*weight*fold*.063;''')
s=s.replace('3.94,5.98','3.71,6.68').replace('1.13-.15*abs(p.x))/.221','.865-.11*abs(p.x))/.245').replace('vec3(.38,.186,.098),vec3(.683,.374,.203)','vec3(.242,.187,.14),vec3(.461,.353,.221)').replace('vec3(.135,.099)','vec3(.112,.081)').replace('vec3(.21,.117,.105),vec3(.89,.734,.481)','vec3(.134,.115,.102),vec3(.623,.52,.38)').replace('vec3(.95,.86,.66),vec3(.48,.22,.109)','vec3(.745,.664,.517),vec3(.363,.194,.118)').replace('  c*=.72+.18*grain+.081*grainline;','  c*=vec3(.51,.47,.45)*(.72+.18*grain+.081*grainline);')
s=s.replace('  c=mix(c,c*vec3(.63,.78,.96)+vec3(.021,.035,.053),.36+.52*patina);','''  float luma=dot(c,vec3(.29,.57,.14));
  vec3 iron=vec3(.81,.925,1.02)*luma+vec3(.023,.035,.042);
  float copper=smoothstep(.26,.85,patina+.15*up);
  c=mix(iron,c*vec3(.88,.83,.67)+vec3(.04,.031,.018),.18+.48*copper);
  if(type==1.) c*=vec3(1.,.86,.73);
  if(type==10. && COLOR.b>COLOR.r*.83) c*=vec3(.74,.826,.79);''')
s=s.replace('  float fold=p','  float fold=p').replace('float fold=smoothstep','float rib=smoothstep').replace('.4*fold)', '.4*rib)').replace('.006*fold*breast','.006*rib*breast').replace('.82*fold)', '.82*rib)')
Path('wyrm.gdshader').write_text(s)
