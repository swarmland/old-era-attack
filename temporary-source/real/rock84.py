from pathlib import Path
p=Path('summit.gdshader')
s=Path('.tmp/real/summit83.gdshader').read_text().replace('uniform bool fragmented','uniform sampler2D shingle : repeat_enable, filter_linear_mipmap_anisotropic;\nuniform bool fragmented')
s=s[:s.index(' // Project in metres')]+''' // Use the large-scale slope for texture weights. Small chips inherit the
 // same rock coordinates instead of sampling three new faces at every edge.
 vec3 hill=normalize(hill_normal);
 float proud=fragmented?smoothstep(.015,.132,chip_height):0.;
 vec3 axis=normalize(mix(hill,normalize(slope_normal),proud*.86));
 vec3 w=hill*hill;
 w*=w;
 w/=dot(w,vec3(1.));
 vec3 p=local*.34;
 p.y+=.17*p.x-.09*p.z;
 vec2 u=vec2(p.z,-p.y);
 vec2 v=vec2(p.x,-p.z);
 vec2 t=vec2(p.x,-p.y);
 vec3 rock=texture(cliff_diff,u).rgb*w.x+texture(cliff_diff,v).rgb*w.y+texture(cliff_diff,t).rgb*w.z;
 vec2 x=texture(cliff_nor_gl,u).rg*2.-1.;
 vec2 y=texture(cliff_nor_gl,v).rg*2.-1.;
 vec2 z=texture(cliff_nor_gl,t).rg*2.-1.;
 vec3 relief=w.x*vec3(0.,-x.y,x.x)+w.y*vec3(y.x,0.,-y.y)+w.z*vec3(z.x,-z.y,0.);
 vec3 n=normalize(axis+1.14*(relief-dot(axis,relief)*axis));
 // Loose gravel accumulates on broken ledges. Rotate into the strike
 // of the beds and spread the downward projection along the fall line.
 vec2 bed=mat2(vec2(.86,-.51),vec2(.51,.86))*local.xz;
 float rubble=texture(noise_map,bed*.21+vec2(.53,.71)).r;
 float grit=texture(noise_map,bed*.94).r;
 float strata=texture(noise_map,bed*.062+vec2(.19,.35)).r;
 vec2 drift=bed/max(.001,length(bed));
 vec2 uv=(bed+drift*extension(min(1.,r)))*.43;
 vec3 chips=texture(shingle,uv).rgb;
 float flecks=texture(soil_diff,uv*1.61).g;
 float seam_noise=.66*rubble+.34*strata+.24*(grit-.5);
 float pockets=1.-smoothstep(.34,.66,seam_noise+.29*(.82-axis.y)+.38*proud);
 vec3 stone=mix(rock,vec3(dot(rock,vec3(.24,.65,.11))),.46);
 stone*=vec3(1.035,1.058,1.094)*(.74+.45*strata+.21*(grit-.5));
 vec3 gravel=chips*vec3(1.33,1.27,1.24)*(.59+1.02*flecks);
 vec3 face=mix(stone,gravel,pockets);
 // Screen derivatives retain sub-stone highlights without extra vertices.
 float micro=dot(chips,vec3(.28,.6,.12))*.015*pockets+.004*flecks;
 vec3 a=dFdx(local), b=dFdy(local);
 vec3 da=cross(b,axis), db=cross(axis,a);
 float area=dot(da,a);
 vec3 dg=da*dFdx(micro)+db*dFdy(micro);
 n=normalize(n-sign(area)*dg/max(abs(area),.00001));
 float apron=smoothstep(.67,.976,r+.23*(rubble-.5)+.18*(strata-.5));
 float seam=r-.59+.19*(strata-.5)+.081*(rubble-.5)+.025*(grit-.5);
 vec2 offset=course_offset;
 if(seam>0.) offset-=local.xz/max(length(local.xz),.001)*extension(1.);
 float fault=1.-smoothstep(.008,.042,abs(seam));
 if(!fragmented && local.y<.057*rubble+.034*grit) discard;
 vec3 color=lifted_ground(terrain_pos,offset,face,hill,apron,strata,fault,n);
 if(fragmented){
  float edge=proud*smoothstep(.18,.62,.31+chip_height+.26*grit);
  color=mix(color,stone*(.78+.38*COLOR.r),edge);
  color*=1.-.18*(1.-proud)*smoothstep(.0,.041,chip_height);
 }
 ALBEDO=color;
 NORMAL=mat3(VIEW_MATRIX)*normalize(n);
 ROUGHNESS=.84+.13*pockets;
 SPECULAR=.23;
}
'''
p.write_text(s)
