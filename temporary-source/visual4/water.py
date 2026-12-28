p='field.gdshader'
s=open(p).read().replace('varying vec3 tint;', 'uniform float fade_end=38.;\nvarying vec3 tint;').replace('float fade=(1.-PROJECTION_MATRIX[3][3])*smoothstep(23.,38.,distance(p,CAMERA_POSITION_WORLD));','float fade=(1.-PROJECTION_MATRIX[3][3])*smoothstep(fade_end*.66,fade_end,distance(p,CAMERA_POSITION_WORLD));').replace('VERTEX.y*=1.-fade;', 'VERTEX.y=mix(VERTEX.y,-.045,fade);')
open(p,'w').write(s)
p='landscape.gd'
s=open(p).read().replace(' var bank=blades(material("field"))',' var reeds=material("field")\n reeds.set_shader_parameter("fade_end",160.)\n var bank=blades(reeds)').replace(' surface.set_material(material("field"))',' var paint=material("field")\n paint.set_shader_parameter("fade_end",28.)\n surface.set_material(paint)')
open(p,'w').write(s)
p='daylight.gdshader'
s=open(p).read().replace(' vec3 normal=normalize(cross(dFdx(p),dFdy(p)));',''' vec3 dx=dFdx(p),dy=dFdy(p);
 float reject=smoothstep(.08,.65,abs(dx.z)+abs(dy.z));
 float range_fade=1.-smoothstep(50.,92.,-p.z);
 if(range_fade<=0. || reject>=1.) return 0.;
 vec3 normal=normalize(cross(dx,dy));''').replace(' float reject=smoothstep(.08,.65,abs(dFdx(p.z))+abs(dFdy(p.z)));\n return min(.405,.153*sum*12./float(samples))*(1.-reject);',' return min(.405,.153*sum*12./float(samples))*(1.-reject)*range_fade;')
s=s.replace(' float bank=abs(wp.x-1.45*sin(.24*wp.z));',' if(abs(wp.y)>.048) return color;\n float bank=abs(wp.x-1.45*sin(.24*wp.z));')
s=s.replace(' color=mountains(color,wp,mat3(inv_view)*dir,inv_view[3].xyz,weight);',''' // A nearby reflection replaces the distant one. Trace the range only
 // for missing rays and at the edge of the screen.
 float hit=0.;
 vec3 reflected=vec3(0.);''')
s=s.replace('   vec3 reflected=textureLod(scene,uv,0.).rgb*vec3(.84,.94,.99);\n   color=mix(color,reflected,fade*weight);','''   float contact=reconstruct(uv,inv_proj).z;
   float error=abs(contact-(p.z+dir.z*t));
   hit=fade*(1.-smoothstep(.12,.42,error))*smoothstep(1.,1.8,-contact);
   reflected=textureLod(scene,uv,0.).rgb*vec3(.78,.91,.95);''')
s=s.replace(' return color;\n}\nvoid fragment()', ''' vec3 distant=color;
 if(hit<.999) distant=mountains(color,wp,mat3(inv_view)*dir,inv_view[3].xyz,weight*.82);
 return mix(distant,mix(color,reflected,weight),hit);
}
void fragment()''')
open(p,'w').write(s)
p='meadow.gdshader'
s=open(p).read()
a=s.index(' float ripple=')
b=s.index(' float basin=')
c=s.index(' vec2 waves=')
d=s.index(' slope=mix(slope,dirt_n')
e=s.index(' slope=mix(clamp')
f=s.index(' vec3 up=')
water=s[a:b]
water=water.replace(' vec3 stream=', ' stream=').replace('texture(soil_diff,p*.47+shift)','textureGrad(soil_diff,p*.47+shift,dpdx*.47,dpdy*.47)').replace('float ripple=noise(vec2(p.x*.18,p.y*.46+TIME*.16));','float ripple=textureGrad(noise_map,vec2(p.x*.18,p.y*.46+TIME*.16),dpdx*vec2(.18,.46),dpdy*vec2(.18,.46)).r;').replace('float drift=noise(vec2(p.x*.41+sin(p.y*.88)*.075,p.y*.17+TIME*.077));','float drift=textureGrad(noise_map,vec2(p.x*.41+sin(p.y*.88)*.075,p.y*.17+TIME*.077),dpdx*vec2(.41,.17),dpdy*vec2(.41,.17)).r;')
water=water.replace('float foam=smoothstep(.72,.84,ripple*.42+drift*.58);','''float eddy=textureGrad(noise_map,p*vec2(.85,1.7)+vec2(drift*.34,TIME*.41),dpdx*vec2(.85,1.7),dpdy*vec2(.85,1.7)).r;
 float foam=smoothstep(.64,.83,ripple*.42+drift*.35+eddy*.23)*(ford*.6+.4);''')
water=water.replace('vec3(.06,.218,.249),vec3(.20,.438,.416)','vec3(.035,.205,.239),vec3(.157,.465,.389)').replace('foam*.48+smoothstep(2.12,2.33,bend)*.52+lace*.47+light*.085','foam*.54+smoothstep(2.12,2.33,bend)*.43+lace*(.12+eddy*.62)+light*.085')
water=water.replace('stream=mix(stream,gravel+light*.13,smoothstep(.62,2.31,shore)*.69);','''float shelf=smoothstep(.52,2.31,shore);
 stream=mix(stream,gravel*(.8+.25*eddy)+light*.16,shelf*.66);
 stream+=vec3(.22,.31,.23)*smoothstep(.71,.92,eddy)*shelf;''')
s=s[:a]+s[b:c]+s[d:e]+''' vec2 dpdx=dFdx(p),dpdy=dFdy(p);
 vec3 stream=vec3(0.);
 float ripple=.5,drift=.5;
 slope=clamp(slope,vec2(-.45),vec2(.45));
 if(wet>.0){
 '''+water.replace('float ripple=', 'ripple=').replace('float drift=', 'drift=')+s[c:d].replace('waves.y+=.047','waves.x+=(eddy-.5)*.055;\n waves.y+=.047')+''' slope=mix(slope,waves,wet);
 }
'''+s[f:]
s=s.replace('float shine=pow(max(0.,dot(ray,normalize(vec3(-.67,.485,.562)))),245.);','float shine=pow(max(0.,dot(ray,normalize(vec3(-.67,.485,.562)))),185.);')
open(p,'w').write(s)
