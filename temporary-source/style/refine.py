from pathlib import Path
def edit(file,*pairs):
 p=Path(file)
 s=p.read_text()
 for a,b in pairs:
  assert a in s,a
  s=s.replace(a,b)
 p.write_text(s)
edit('build_hud.gd',('static func skill_row','''const EFFECTS=[
 ["Force melee","Stun nearby foes","Block frontal hits","Spinning attack"],
 ["Haste","Draw a slash","Blink","Shadow echo"],
 ["Drain and heal","Area damage","Reflect damage","Raise a peak"],
 ["Healing rain","Root field","Restore HP and MP","Awaken trees"],
 ["Heal and shield","Damage and slow","Summon golem","Raise walls"],
 ["Heal and hasten","Chain lightning","Awaken a tree","Lightning trap"]]

static func skill_row'''),
(' h.label(x+105,y+59,"%.1fs    ·    −%d%% per rank"%[cd,12 if i==3 else 8],15,h.FAINT)',''' var kit=(0 if h.W.front(a) else 1) if a.role==h.Roster.WARRIOR else 2+a.lineage
 h.label(x+105,y+59,"%.1fs    ·    %s"%[cd,EFFECTS[kit][i]],15,h.FAINT)'''),
(' h.explain(r,skill,Loadouts.description(a.role,a.lineage,i))',''' var detail=Loadouts.description(a.role,a.lineage,i)
 if gate: detail+="\\nCooldown decreases by %d%% per rank."%(12 if i==3 else 8)
 h.explain(r,skill,detail)'''))
edit('hud.gd',(' role_icon(Vector2(left+22,y+91),role,hue)',' art.badge(self,Vector2(left+22,y+91),art.ROLE+role,42,hue)'))
edit('lobby_hud.gd',('   h.role_icon(Vector2(left+30,top+24),role,c if taken else h.FAINT)','   h.art.badge(h,Vector2(left+30,top+24),h.art.ROLE+role,36,c if taken else h.LINE,Color.WHITE if taken else h.FAINT)'))
edit('hud_art.gd',('var relics:Array','''var coin:ImageTexture
var relics:Array'''),
(' for role in Roster.TEAM_SIZE:',''' var disc=paintings[0].get_image().get_region(Rect2i(cell(paintings[0],3,2)))
 disc.convert(Image.FORMAT_RGBA8)
 var radius=disc.get_width()*.5
 for y in disc.get_height():
  for x in disc.get_width():
   if Vector2(x+.5-radius,y+.5-radius).length()>radius-2.: disc.set_pixel(x,y,Color.TRANSPARENT)
 disc.generate_mipmaps()
 coin=ImageTexture.create_from_image(disc)
 for role in Roster.TEAM_SIZE:'''),
(' var page=paintings[id/16]',''' if id==COIN:
  h.draw_texture_rect(coin,r,false,tint)
  return
 var page=paintings[id/16]'''),
(' var edge=h.GOLD if h.hovered(card)',' var trainable=h.Build.P.can_train(a,j)\n var edge=h.GOLD if h.hovered(card)'),
(' else: icon(h,card,id,Color.WHITE if ready else Color("6a7382"))',' else: icon(h,card,id,Color.WHITE if ready else (Color("b9c5cb") if trainable else Color("7e8794")))'))
edit('field_hud.gd',(' h.glyph("bag",32,30,h.GOLD,.75)',' h.art.painting(h,Rect2(22,20,20,20),h.art.COIN)'))
edit('hud_icons.gd',('      var d=absf(p.x)+absf(p.y)\n      if d>8.: continue\n      ink=Color("ac6529") if d<2. else (color if d<6. else OUTLINE)','''      var d=p.length()
      if d>8.: continue
      if d<6.7: ink=Color("ffe291") if p.y<0 else Color("c5802d")
      if d<5.2: ink=Color("d88b2a") if p.x+p.y<0. else Color("f6b947")
      if absf(p.x)+absf(p.y)<3.6: ink=Color("fff1ab")'''),
('      elif Geometry2D.is_point_in_polygon(p,polygons[1]): ink=color','      elif Geometry2D.is_point_in_polygon(p,polygons[1]): ink=color.lightened(.34) if p.y< -2 else color'),
('p.y+7.): ink=color','p.y+7.): ink=color.lerp(Color("087ad4"),clampf((p.x+p.y+1.)/7.,0.,1.))'))
