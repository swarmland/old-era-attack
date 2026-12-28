exec(open('.tmp/damage/first.py').read().split("edit('game'")[0])
edit('resurrection',('const LIGHT=', 'const FALL=Color("ffd493")\nconst LIGHT='))
edit('match',(' fx(b.p,b.p,Color("ff754a"),2.)',' var person=b.id<Roster.SIZE or b.k in ["villager","soldier","archer","guard","warden","cavalry","scout"]\n fx(b.p,b.p,Rescue.FALL if person else Color("ff754a"),2.)'))
edit('impacts',('RADIANT, FIRE, FROST, RENEWAL, STORM','RADIANT, FIRE, FROST, RENEWAL, STORM, FALL'),('const COLORS={','const COLORS={\n Rescue.FALL:Style.FALL,'),('if e.time>.76: continue','if e.time>.76 or e.style==Style.FALL: continue'),('emit(bursts,pose,e[2],style,.92 if style==Style.RADIANT else 1.)','var duration=1.32 if style==Style.FALL else (.92 if style==Style.RADIANT else 1.)\n    emit(bursts,pose,e[2],style,duration)'))
edit('sound',('if color==Color("ff754a")','if color in [Color("ff754a"),Impacts.Rescue.FALL]'))
edit('world',('if effect[2]==Color("ff754a") and in_sight(effect[0]): deaths.append(effect[0])','if effect[2]==sim.Rescue.FALL and in_sight(effect[0]): deaths.append(effect[0])'),
 ('  if b and (deaths.is_empty() or b.hp>0 or (id<Roster.SIZE and b.t==sight_team)): continue','  if b and (deaths.is_empty() or b.hp>0 or b.get("hidden",false) or (id<Roster.SIZE and b.t==sight_team)): continue'),
 ('   if departures.size()<[3,6,10,16][detail] and n.last_site in deaths:', '''   var confirmed=n.last_site in deaths or (b and b.p in deaths)
   if confirmed and departures.size()<[3,6,10,16][detail] and in_sight(n.last_site):'''),
 ('  var variant=b.t\n  if b.k in REALMS:', '  if b.hp<=0 and b.t!=t and not models.has(b.id): continue\n  var variant=b.t\n  if b.k in REALMS:'),
 ('var age=sim.clock-entry.at','var age=sim.clock-entry.at+damage.between'))
p=Path('pulse.gdshader')
s=p.read_text().replace('const float STORM=4.;','const float STORM=4.;\nconst float FALL=5.;').replace(' if(i<.5){',''' if(style==FALL){
  // Delayed dust on landing, with a few drifting sparks above the shoulders.
  kind=8.;
  vec3 drift=vec3(cos(angle),0.,sin(angle));
  if(i<2. || mod(i,3.)<.5){
   life=clamp((age-.48-.1*h)*2.45,0.,1.);
   p+=drift*(.06+.79*life)+camera*vec3(q*vec2(.56,.22)*(.6+life),0.);
   p.y+=life*.16;
  }else{
   kind=4.;
   p+=drift*(.12+.44*t)+camera*vec3(q*vec2(.024,.048),0.);
   p.y+=.42+.72*h+t*(.66+.67*k);
  }
 }else if(i<.5){''').replace(' }else if(kind>6.5){',''' }else if(kind>7.5){
  float dust=texture(noise_map,q*.24+seed+vec2(0.,life*.13)).r;
  c=mix(vec3(.24,.18,.13),vec3(.68,.60,.46),dust);
  a=fade*(1.-smoothstep(.18,1.,r))*dust*.49;
 }else if(kind>6.5){''')
p.write_text(s)
edit('damage_motion',(' if last_clock!=clock: between=0.', ' if last_clock!=clock: between=clampf(last_clock+between-clock,0.,.085) if clock>last_clock else 0.'))
