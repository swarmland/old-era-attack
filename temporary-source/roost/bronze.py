from pathlib import Path
s=Path('.tmp/roost/scutes.shader').read_text().replace('float density=UV2.y<-.5?1.94:1.04;','''float density=UV2.y<-.5?2.02:(type==10.?1.64:1.14);''').replace('  float heat=', '''  // Broken amber edges on the raised lip of each mineralized scale.
  float lip=smoothstep(.53,.83,scale_map.b)*(1.-smoothstep(.84,1.,scale_map.b));
  float oxide=smoothstep(.42,.81,mottling*.54+scale_map.g*.34+grain*.28);
  c*=.62+.35*groove+.25*oxide;
  c+=vec3(.37,.204,.064)*(lip+.22*raised)*oxide;
  h+=.005*lip*oxide+.0031*(fine.r-.5);
  float heat=''').replace('  c=mix(iron,c*vec3(.846,.89,.69)+vec3(.056,.038,.021),.08+.159*copper);','''  c=mix(iron,c*vec3(.846,.89,.69)+vec3(.056,.038,.021),.06+.18*copper);
  if(type==10. && COLOR.g>COLOR.r*.516){
   c*=vec3(1.22,1.05,.865);
   c+=vec3(.122,.072,.021)*smoothstep(.42,.93,grain+.14*dust);
  }''').replace(' if(type==5. || type==10.){\n  float jawline',''' if(type==5. || type==10.){
  float jawline''').replace('  c+=pale*vec3(.223,.154,.082)*(.41+.66*grain);','''  float folds=sin((p.y-.44*p.z)*49.+grain*3.+mottling*3.);
  c+=pale*vec3(.281,.195,.103)*(.51+.68*grain+.14*folds);
  c*=vec3(.94,.886,.8)+vec3(.19,.141,.073)*smoothstep(.41,.66,mottling);
  if(UV2.y>.5 && abs(p.x)>1.76){
   float band=p.y+.26*p.z+.028*grain;
   float cuffs=(1.-smoothstep(.56,1.27,p.y))*smoothstep(.19,.41,p.y);
   c*=1.-cuffs*.44*pow(.5+.5*cos(band*65.),3.);
  }''').replace('vec3(.134,.151,.173)','vec3(.127,.142,.166)').replace('vec3(.411,.352,.284)','vec3(.371,.321,.257)').replace('vec3(.336,.313,.28)','vec3(.383,.362,.337)').replace('2.142-p.z)/2.18','2.142-p.z)/2.35').replace('vec3(.623,.52,.38)','vec3(.41,.352,.273)').replace('float rimline=pow(.5+.5*rings,4.);','float rimline=pow(.5+.5*rings,2.);').replace('.162*rimline','.38*rimline').replace('vec3(.99,.312,.109)*thin','vec3(.94,.267,.061)*thin').replace('(.41+.53*back+.11*fury)','(.34+.41*back+.11*fury)')
Path('wyrm.gdshader').write_text(s)
