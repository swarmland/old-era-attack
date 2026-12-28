exec(open('.tmp/real/impl51.py').read().split('edit("gait.gd"')[0])
edit('lifted_ground.gdshaderinc',(' vec3 land=mix(mix(grass,soil,bare),stone,road);',''' // Only level shelves can carry intact paving. Replace stretched courses
 // on the steep apron with gravel before blending into the rock face.
 float separation=smoothstep(.018,.116,length(offset)+.062*(grain-.5));
 float breakup=smoothstep(.017,.108,1.-axis.y+.046*(debris-.5));
 float loose=max(breakup,separation*(1.-apron));
 float intact=road*(1.-loose);
 vec3 gravel=mix(soil*.87,cliff,.26+.47*grain);
 vec3 land=mix(mix(grass,soil,bare),mix(stone,gravel,loose),road);'''),
(' // Keep courses of paving on moderate grades. Break whole sections',' // Keep courses of paving on level shelves. Break whole sections'),
('float edge_grade=mix(.12,.14,road);','float edge_grade=mix(.12,.074,road);'),
('float cut=(1.-apron)*max(cliff_weight,max(fault,smoothstep(edge_grade,edge_grade+.059,fracture)));','''float exposed=max(cliff_weight,max(fault,smoothstep(edge_grade,edge_grade+.059,fracture)));
 float cut=max(road*breakup*.72,(1.-apron)*exposed);'''),
('paving_normal,road*bare','paving_normal,intact*bare'))
edit('daylight.gdshader',('  float distant=smoothstep(33.,72.,-p.z);','  float distant=smoothstep(29.,71.,-p.z);'),
('  float air=distant*(.055+.101*cover)*(1.-smoothstep(1.,9.,pos.y));','''  float air=distant*(.076+.125*cover)*(1.-smoothstep(1.,9.,pos.y));
  // Soft sky fill in open shade. Preserve occlusion around foundations
  // and feet. Apply before the transparent contacts and command overlay.
  float shade=1.-smoothstep(.072,.405,dot(col,vec3(.24,.66,.10)));
  col+=vec3(.038,.051,.066)*shade*(1.-1.84*ao);'''))
edit('canopy.gdshader',('  float scatter=(.11+.16*value+.48*pow(glow,4.))*(.35+.65*openness);','''  // Thin outer leaves transmit warm light toward the observer. Use
  // the local blade normal to keep adjacent sprays from lighting as a slab.
  vec3 sun=normalize(vec3(-.67,.485,.562));
  float light=abs(dot(mat3(INV_VIEW_MATRIX)*blade,sun));
  float edge=smoothstep(.32,.87,veins+.24*(value-.5));
  float thin=(1.-stem)*edge*openness*light;
  float scatter=(.123+.19*value+.48*pow(glow,4.))*(.35+.65*openness);
  scatter+=thin*(.45+.68*glow);'''))
