from pathlib import Path
p=Path('reaction.gdshader')
s=p.read_text().replace('varying flat float height_above_ground;', '''varying float height_above_ground;
varying flat float strength;''').replace(' float energy=INSTANCE_CUSTOM.z>=2.?1.:.66;', ''' float energy=INSTANCE_CUSTOM.z>=2.?1.:.66;
 strength=energy;
 // Reserve enough pixels to resolve the core after coverage filtering.
 // Bound its physical width at maximum strategic zoom.
 vec3 eye=INV_VIEW_MATRIX[2].xyz;
 float span=PROJECTION_MATRIX[3][3]>.5?1.:max(1.,-(VIEW_MATRIX*vec4(p,1.)).z);
 float pixel=min(.088,2.*span/(PROJECTION_MATRIX[1][1]*VIEWPORT_SIZE.y));''').replace(' }else{\n  // Backscatter',''' }else if(layer>=12.){
  // Two short-lived parts of the same contact, a hot glint on the
  // visible surface and a broader scatter of light in the disturbed dust.
  float life=1.-smoothstep(.024,.165,t);
  float extent=(layer>12.5?.58:.22)*energy*sqrt(life);
  p.y+=1.32+.66*mounted;
  p-=push*(.18+.09*mounted);
  p+=eye*(.39+.21*mounted);
  p+=mat3(INV_VIEW_MATRIX)*vec3(q*extent,0.);
 }else{
  // Backscatter''').replace('  p.y-=4.905*t*t;', '''  p.y-=4.905*t*t;
  p+=eye*(.25+.2*mounted)*(1.-smoothstep(.04,.22,t));''').replace('  vec2 streak=axis*q.x*(.027+min(.17,length(v)*.029))+vec2(-axis.y,axis.x)*q.y*.021;', '''  float width=max(.018,pixel*(.92+.38*energy));
  float trail=.032+min(.22,length(v)*(.026+.019*seed));
  vec2 streak=axis*q.x*trail+vec2(-axis.y,axis.x)*q.y*width;''').replace(' }else{\n  opacity*=', ''' }else if(layer>=12.){
  float fade=1.-smoothstep(.041,.165,age*.58);
  float radius=dot(q,q);
  float core=1.-smoothstep(.01,.93,radius);
  opacity=core*fade*strength;
  ALBEDO=vec3(1.,.81,.43);
  EMISSION=vec3(2.7,1.77,.71);
  if(layer>12.5){
   opacity*=.43*core;
   EMISSION=vec3(1.22,.48,.14);
  }
 }else{
  opacity*=''')
p.write_text(s)
p=Path('impacts.gd')
s=p.read_text().replace('cards(12,preload("res://reaction.gdshader")','cards(14,preload("res://reaction.gdshader")')
p.write_text(s)
p=Path('rts_hud.gd')
s=p.read_text().replace('  h.draw_dashed_line(start+dir*10,end-dir*12,Color(h.INK,.67),3.8,7.)\n  h.draw_dashed_line(start+dir*10,end-dir*12,Color(tint,.92),1.8,7.)','''  # A continuous dark backing keeps the gaps legible over pale paving.
  var origin=start+dir*10
  var tip=end-dir*12
  h.draw_line(origin,tip,Color(h.INK,.87),5.,true)
  h.draw_dashed_line(origin,tip,tint.lightened(.18),2.55,8.)''')
p.write_text(s)
p=Path('.tmp/real/view.gd')
s=p.read_text().replace('print("DEBRIS ",g.world.impacts.clods.visible_instance_count)','print("DEBRIS ",g.world.impacts.clods.visible_instance_count," CONTACTS ",g.world.impacts.sparks.visible_instance_count," DAMAGE ",g.world.impacts.reactions.map(func(entry): return entry.style))')
p.write_text(s)
