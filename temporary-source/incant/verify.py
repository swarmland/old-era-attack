exec(open('.tmp/incant/edit.py').read().split("s=read('wizard')")[0])
save('test_bots',read('test_bots').replace(' check(warrior.hp>75,"Wizard heals injured player")',''' check(m.u[2].spell and warrior.hp<75,"AI begins healing without an instant effect")
 for j in 11: m.tick(.05)
 check(warrior.hp>75 and m.u[2].cd[0]>0,"Wizard heals injured player after casting")'''))
s=read('snapshot').replace('static func valid_units','''static func valid_spell(hero,friendly):
 var spell=hero.get("spell")
 if not spell is Dictionary or hero.role!=Roster.WIZARD or hero.get("hidden",false): return false
 if spell.is_empty(): return true
 if not number(spell.get("ends")) or not number(spell.get("duration")) or spell.duration<=0: return false
 if not friendly: return spell.size()==2
 if not spell.get("slot") is int or spell.slot<0 or spell.slot>3: return false
 if not spell.get("action") is int or not number(spell.get("rad")): return false
 return spell.get("q") is Vector2 and spell.q.is_finite()

static func valid_units''').replace('  if hero.has("carrier"):', '''  if hero.has("spell") and not valid_spell(hero,Roster.allies(slot,id)): return false
  if Roster.allies(slot,id) and hero.role==Roster.WIZARD and not hero.has("spell"): return false
  if hero.has("carrier"):''')
save('snapshot',s)
s=read('test_authority').replace('func _initialize():','''func spell_frames():
 var host=Match.new()
 var mage=host.u[2]
 host.command(2,Cmd.PRIMARY,mage.p)
 var view=View.new()
 var stream=Stream.new()
 var client=Match.new()
 var state=view.build(host,0,[])
 stream.advance(state,[],2)
 check(Stream.install(client,2,-1,stream.frame(state,[],-1),{}) and client.u[2].spell==mage.spell,"Allies receive cast and target")
 check(not view.build(host,1,[]).u[2].has("spell"),"Fog hides enemy casts")
 host.u[4].p=mage.p+Vector2.RIGHT
 var visible=view.build(host,1,[]).u[2]
 check(visible.spell.size()==2 and visible.spell.ends==mage.spell.ends and not visible.spell.has("q"),"Visible cast exposes timing only")
 host.command(2,Cmd.CANCEL_CAST,mage.p)
 state=view.build(host,0,[])
 stream.advance(state,[],4)
 check(Stream.install(client,2,2,stream.frame(state,[],2),{}) and client.u[2].spell.is_empty(),"Cancellation clears the client cast bar")
 check(Cmd.allowed(2,Cmd.CANCEL_CAST) and not Cmd.allowed(3,Cmd.CANCEL_CAST),"Only Wizard can cancel a spell")

func _initialize():
 spell_frames()''')
save('test_authority',s)
