extends SceneTree
var g
var errors=0

func check(ok,label):
 if ok: print("PASS ",label)
 else:
  errors+=1
  push_error(label)

func key(k,pressed=true):
 var e=InputEventKey.new()
 e.keycode=k
 e.pressed=pressed
 g._unhandled_input(e)

func click(id):
 for button in g.hud.buttons:
  if button[1]!=id: continue
  var e=InputEventMouseButton.new()
  e.button_index=1
  e.pressed=true
  e.position=button[0].get_center()
  g._unhandled_input(e)
  return
 check(false,"Missing menu button %d"%id)

func refresh():
 await process_frame
 await process_frame

func check_targets(screen):
 var h=g.hud
 var valid=true
 var targets=[]
 if g.address.visible: targets.append(Rect2(g.address.position,g.address.size))
 for button in h.buttons:
  var rect=button[0]
  valid=valid and Rect2(Vector2.ZERO,h.size).encloses(rect)
  for prior in targets:
   if prior.intersects(rect): valid=false
  targets.append(rect)
 check(valid,screen+" has separate on-screen controls")

func check_hero_bar(h,margin):
 var bounds=h.action_bounds()
 for i in 4:
  var card=h.skill_box(i)
  check(bounds.grow_individual(-margin,0,-margin,0).encloses(card),"Skill %d clears portrait and resource displays"%i)
  if i: check(not card.intersects(h.skill_box(i-1)),"Skill %d has a separate click target"%i)

func check_book(h):
 var a=g.sim.u[g.me]
 var origin=h.Build.bounds(h).position
 var e=InputEventKey.new()
 e.pressed=true
 e.ctrl_pressed=true
 e.keycode=KEY_Q
 g._unhandled_input(e)
 check(a.ranks[0]==1 and a.points==0 and g.build_open,"Ctrl learns a skill from the open book")
 check(h.Build.skill_status(a,0)=="Level 3" and h.Build.skill_status(a,1)=="Unlearned","Rank gates and unlearned skills have distinct labels")
 check(h.Build.rank_tip(h,a,0).contains("Rank 2"),"Skill preview gives the next rank")
 a.gold=800
 for code in [KEY_1,KEY_1,KEY_2,KEY_3]: key(code)
 check(a.items==["Power","Power","Vitality","Blast"],"Top-row shopping keys work inside the book")
 var price=a.gold
 var spot=origin+h.Build.tonic_card(2).get_center()
 h.Build.click(h,spot)
 check(a.gold==price,"Last item cannot accidentally buy a tonic")
 a.tonic_ready=g.sim.clock
 h.Build.click(h,spot)
 key(KEY_2)
 check(a.gold==price-h.Tonics.PRICE and a.tonic==2,"Full book shows tonics with a shared cooldown")
 h.Build.click(h,origin+h.Build.tile(15).get_center())
 check(a.forged==1,"Forge remains accessible with a full inventory")
 await refresh()

func check_picker():
 var h=g.hud
 var picker=g.matcher
 var old=g.choices.duplicate()
 var seats=PackedInt32Array([-2,-1,-3,1,-1,-1,-1,-1])
 picker.update(seats,0,1,g.choices)
 picker.select(1)
 g.mode="connecting"
 g.connecting=g.elapsed
 picker.deadline=g.elapsed+60.
 await refresh()
 check_targets("Seat picker")
 click(h.LobbyHUD.RACE+4+2)
 check(g.choices[1]==2,"Pick a race for an open role before confirming")
 key(KEY_DOWN)
 check(picker.selected==3,"Arrow navigation skips a reserved seat")
 key(KEY_3)
 check(g.choices[3]==old[3],"Inherited race is read only")
 key(KEY_RIGHT)
 key(KEY_2)
 check(picker.selected==7 and g.choices[3]==1,"Switch teams and update an open character")
 h.LobbyHUD.choose(g,h.LobbyHUD.RACE+4)
 check(g.choices[1]==2,"Delayed clicks cannot edit a previous seat")
 picker.pending=true
 key(KEY_1)
 key(KEY_UP)
 check(g.choices[3]==1 and picker.selected==7,"Pending claims freeze race and role controls")
 seats.fill(-2)
 picker.pending=false
 picker.update(seats,0,1,g.choices)
 await refresh()
 check(h.buttons.size()==1 and h.buttons[0][1]==31,"Full lobby leaves only Back")
 g.mode="menu"
 g.matcher=g.Matching.new()
 g.choices=old
 await refresh()

func check_art():
 var h=g.hud
 var art=h.art
 check(art.views.size()==4 and art.views.all(func(view):return view and view.get_size()==Vector2(640,400)),"Every role previews its gameplay camera")
 for job in 4:
  for race in h.Loadouts.count(job):
   var actions=h.Welcome.steps(job,race)
   var fits=actions.all(func(row):return h.body.get_string_size(row[1],HORIZONTAL_ALIGNMENT_LEFT,-1,16).x<=441)
   check(actions.size()==3 and fits,"Opening steps fit role %d race %d"%[job,race])
   if h.Roster.click_hero(job):
    for slot in 4:
     var text=h.Loadouts.summary(job,race,slot)
     var points=h.fit(text,h.body,15,374)
     var width=h.body.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x
     check(not text.is_empty() and width<=374 and points>=14,"Role guide fits %d / %d / %d"%[job,race,slot])
 var symbols=preload("res://hud/ability_symbols.gd").new()
 check(symbols.texture!=null,"Skill silhouettes rasterize")
 for j in 4: check(symbols.TILES.has(44+j),"Alternate spell has a symbol")
 var ids={}
 for item in h.Production.CATALOG:
  check(art.TROOPS.has(item.kind),"Painted production tile for "+item.kind)
 var paintings=art.ABILITIES.values()+art.TROOPS.values()
 var unique={}
 for index in paintings: unique[index]=true
 check(unique.size()==paintings.size() and paintings.max()<art.paintings.size()*16,"Each skill and unit has a separate painting")
 check(art.coin.get_image().get_pixel(0,0).a==0,"Coin corners are transparent")
 for texture in [art.portraits,art.shared]+art.paintings:
  check(texture.get_width()==texture.get_height() and texture.get_width()>=512,"HUD sheet has four square rows")
 for role in 3:
  for race in h.Loadouts.count(role):
   for slot in 4:
    var id=art.skill_id(role,race,slot)
    var shared=role==h.Roster.SHOOTER and slot<3
    check(symbols.TILES.has(id),"Skill %d has a symbol"%id)
    check(art.ABILITIES.has(id) or shared,"Painted icon for skill %d"%id)
    if shared and id!=art.skill_id(role,0,slot):
     check(false,"Shared commands keep their icons across lineages")
    if role==h.Roster.WARRIOR:
     check(id==art.skill_id(role,0 if race in [0,3] else 1,slot),"Paired warrior icons agree")
    ids[id]=true
 check(ids.size()==30 and ids.keys().min()==0 and ids.keys().max()==43,"Each distinct ability has its own tile outside the item row")
 for slot in 4:
  var card=h.skill_box(slot)
  check(h.action_bounds().encloses(card) and not card.intersects(h.layout_button()) and
   (slot==0 or not card.intersects(h.skill_box(slot-1))),"Skill %d has its own inspect region"%slot)

func _initialize(): run.call_deferred()
func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 await refresh()
 check_art()
 check(not g.address.visible and g.hud.lobby_mode==0,"Solo hides connection settings")
 await check_picker()
 var h=g.hud
 for job in 4:
  key(KEY_1+job)
  check(g.pick==job,"Number selects banner %d"%job)
 for b in h.buttons:
  if b[1]==1:
   h.click(b[0].end-Vector2(3,3))
   check(g.pick==3,"Empty space beside the pennant tip does not select a role")
 for job in [1,2,3,0]:
  click(job)
  await refresh()
  check(g.pick==job and not h.customizing,"Banner selects role %d"%job)
  check_targets("Role %d"%job)
 check(not h.customizing and h.buttons.all(func(b):return b[1] not in [4,5,11,12,13,14]),"Opening screen skips team and race decisions")
 check(h.buttons.any(func(b):return b[1]==36) and h.buttons.any(func(b):return b[1]==6),"Practice and a full bot match are both one click away")
 click(h.Welcome.CUSTOMIZE)
 await refresh()
 check_targets("Character preview")
 click(12)
 click(5)
 click(h.Welcome.CUSTOMIZE)
 await refresh()
 check(not h.customizing and g.side==1 and g.selection()==1,"Done keeps chosen team and race")
 key(KEY_LEFT)
 await refresh()
 check(h.customizing and g.selection()==0,"Arrow shortcut shows the change in Customize")
 key(KEY_ESCAPE)
 await refresh()
 check(not h.customizing and g.mode=="menu","Escape returns to the role overview")
 click(22)
 await refresh()
 check_targets("Join")
 check(g.address.visible,"Join reveals the host address")
 g.address.text=""
 click(6)
 check(g.mode=="menu" and g.status!="","Empty address keeps the lobby open")
 await refresh()
 check(h.buttons.any(func(b):return b[1]==24),"Connection errors leave sound settings accessible")
 g.address.text_changed.emit("example.invalid")
 check(g.status=="","Editing the address clears its previous validation warning")
 click(21)
 await refresh()
 check(not g.address.visible and g.hud.lobby_mode==1,"Host hides the address")
 check(g.locked,"Host defaults to invite only")
 click(41)
 check(not g.locked,"Open hosting is optional")
 click(40)
 check(g.locked,"Host can restore invite-only admission")
 click(20)
 click(h.Welcome.CUSTOMIZE)
 await refresh()
 click(5)
 key(KEY_UP)
 check(g.pick==3 and g.side==1,"Arrow keys wrap role selection")
 # One articulated character and three stacked pedestal discs per preview.
 for r in 4:
  click(r)
  await refresh()
  for lineage in (4 if r%2==0 else 3):
   click(11+lineage)
   await refresh()
   var rigged=g.world.preview_actor.head!=null and g.world.preview_actor.feet.size()==2
   check(g.selection()==lineage and g.world.champion.visible and g.world.champion.get_child_count()==4 and rigged,"Preview role %d lineage %d"%[r,lineage])
  key(KEY_RIGHT)
  check(g.selection()==0,"Lineage navigation wraps")
 click(2)
 await refresh()
 key(KEY_ENTER)
 await refresh()
 check(g.mode=="solo" and g.me==6,"Enter starts chosen role and banner")
 key(KEY_F1)
 var angle=g.yaw
 var motion=InputEventMouseMotion.new()
 motion.relative=Vector2(50,50)
 g._unhandled_input(motion)
 var mana=g.sim.u[g.me].mana
 key(KEY_Q)
 check(g.comms.inspecting and g.yaw==angle and g.sim.u[g.me].mana==mana,"Inspect mode blocks aim and spells")
 check(g.input_dir()==Vector2.ZERO and not g.wants_fire(),"Inspection suppresses held controls")
 key(KEY_F1,false)
 check(not g.comms.busy(),"Release F1 returns to cursor targeting")
 key(KEY_F1)
 key(KEY_ESCAPE)
 check(not g.comms.busy() and not g.options,"Escape dismisses inspection before pause")
 g.camera(.016)
 check(g.world.cam.projection==Camera3D.PROJECTION_PERSPECTIVE and not g.Roster.mouse_look(g.player_role),"Wizard follows with a visible pointer")
 check(g.hud.focused(),"Compact HUD is the gameplay default")
 var book_origin=h.Build.bounds(h).position
 g.set_build(true)
 await check_book(h)
 h.Build.click(h,book_origin+Vector2(-15,140))
 check(g.build_open,"Clicking the leather binding keeps the book open")
 h.Build.click(h,book_origin+h.Build.CLOSE.get_center())
 check(not g.build_open,"The painted seal closes the book")
 g.set_build(true)
 h.Build.click(h,book_origin+h.Build.COVER.position-Vector2.ONE)
 check(not g.build_open,"Clicking outside the cover closes the book")
 check_hero_bar(h,94)
 check(g.hud.atlas.panel.size.y<140,"Compact map omits the legend")
 key(KEY_F7)
 check(not g.hud.focused(),"F7 restores detailed controls")
 key(KEY_F7)
 await refresh()
 check(g.hud.focused(),"F7 reduces HUD clutter")
 key(KEY_TAB)
 await refresh()
 check(g.roster and not g.wants_fire() and g.input_dir()==Vector2.ZERO,"Roster blocks movement and attacks")
 click(35)
 check(not g.roster and not g.options,"Roster close button resumes control")
 key(KEY_M)
 key(KEY_TAB)
 check(g.roster and not g.hud.atlas.expanded,"Roster replaces tactical map")
 key(KEY_ESCAPE)
 check(not g.roster and not g.options,"Escape dismisses roster before match menu")
 key(KEY_ESCAPE)
 var time=g.sim.clock
 await refresh()
 g._process(.1)
 check(g.options and g.sim.clock==time,"Esc freezes solo simulation")
 var index=g.sim.u[6].cd[0]
 key(KEY_Q)
 check(g.sim.u[6].cd[0]==index,"Menu blocks combat abilities")
 click(37)
 check(not g.hud.focused() and g.options,"Pause menu restores full HUD")
 click(44)
 check(g.sound.score.level==3 and not g.sound.muted,"Music level leaves other audio enabled")
 click(24)
 click(9)
 check(g.sound.muted and g.fast,"Audio and graphics controls")
 click(31)
 await refresh()
 check(g.confirm_leave and g.options,"Leaving requires confirmation")
 click(32)
 await refresh()
 check(not g.confirm_leave and g.options,"Stay returns to match menu")
 click(6)
 await refresh()
 g._process(.1)
 check(not g.options and g.sim.clock>time,"Resume restores live play")
 g.mode="host"
 key(KEY_ESCAPE)
 time=g.sim.clock
 g._process(.1)
 check(g.options and g.sim.clock>time,"Online menu leaves simulation running")
 g.mode="solo"
 key(KEY_ESCAPE)
 var prior=g.sim
 g.sim.u[6].kills=3
 check(g.results.contribution({kills=1,assists=1})=="1 kill    ·    1 assist","Single contributions use singular labels")
 check(g.results.leader(g.sim)==6,"Result credits the leading hero")
 g.sim.u[2].assists=3
 check(g.results.leader(g.sim)==-1,"Tied contributions do not give a false award")
 g.sim.u[2].assists=0
 g.sim.winner=1
 g.play_effects()
 await refresh()
 check_targets("Opening match result")
 var actions=g.hud.buttons.duplicate(true)
 check(g.hud.buttons.size()==2,"Solo replay and return are available during the opening shot")
 g.elapsed+=5.
 g.hud.queue_redraw()
 await refresh()
 check_targets("Settled match result")
 check(actions==g.hud.buttons,"Result controls stay fixed through the reveal")
 click(6)
 await refresh()
 check(g.mode=="solo" and g.sim!=prior and g.sim.winner==-1 and g.me==6 and g.sim.u[6].kills==0,"Play again creates a fresh match")
 key(KEY_ESCAPE)
 await refresh()
 click(31)
 await refresh()
 click(33)
 await refresh()
 check(g.mode=="menu" and g.me==-1 and not g.options,"Leave returns to the hall")
 g.mode="connecting"
 g.retry.ticket="temporary"
 g.retry.schedule(g.elapsed)
 await refresh()
 check(h.buttons.size()==1 and h.buttons[0][1]==23,"Reconnecting leaves only the cancel action")
 key(KEY_ESCAPE)
 check(g.mode=="menu" and g.retry.ticket.is_empty() and g.retry.until==0.,"Escape cancels reconnect and clears ticket")
 g.mode="connecting"
 g.retry.schedule(g.elapsed)
 g.elapsed=g.retry.until+1.
 g.check_connections()
 check(g.mode=="menu" and g.status.contains("Reconnect timed out"),"Reconnect deadline returns to menu")
 g.pick=0
 g.start("solo")
 var event=InputEventMouseButton.new()
 event.button_index=MOUSE_BUTTON_LEFT
 event.pressed=true
 event.position=g.hud.layout_button().get_center()
 var goal=g.sim.u[g.me].goal
 g._unhandled_input(event)
 check(g.hud.focused() and g.sim.u[g.me].goal==goal,"HUD toggle does not move Warrior")
 check_hero_bar(h,8)
 check(not g.hud.sidebar_click(Vector2(60,139),0),"Hidden shop rows release the battlefield")
 event.position=g.hud.Field.SHOP.get_center()
 g._unhandled_input(event)
 check(g.build_open and g.hud.focused(),"Compact bag opens upgrades without changing layout")
 key(KEY_ESCAPE)
 key(KEY_F7)
 for i in 3:
  var tile=g.hud.offer_box(i,0)
  check(g.hud.sidebar_click(tile.get_center(),0),"Shop tile %d accepts clicks"%i)
 check(g.sim.u[g.me].items==["Power"],"Shop respects gold and preserves slot order")
 g.reset()
 g.pick=3
 g.start("solo")
 for i in g.hud.Production.FARM:
  var tile=g.hud.production_row(i)
  var distinct=g.hud.city_bounds().encloses(tile) and not g.hud.production_row(11).intersects(tile)
  for j in i:
   if tile.intersects(g.hud.production_row(j)): distinct=false
  check(distinct and g.hud.icons.strokes.has(g.hud.Production.CATALOG[i].kind),"Distinct tile and icon for production %d"%i)
 key(KEY_F1)
 var hover=InputEventMouseMotion.new()
 hover.position=root.get_final_transform()*g.hud.production_row(g.hud.Production.ARCHER).get_center()
 hover.global_position=hover.position
 Input.parse_input_event(hover)
 Input.flush_buffered_events()
 await refresh()
 check("35 gold" in g.hud.tip_body and "armory" in g.hud.tip_body,"Locked archer explains price and missing armory")
 event.position=g.hud.production_row(6).get_center()
 g._unhandled_input(event)
 check(g.placement<0,"Inspecting a building never queues it")
 key(KEY_F1,false)
 g._unhandled_input(event)
 check(g.placement==g.Cmd.production(6),"Armory tile starts placement after inspection")
 key(KEY_ESCAPE)
 key(KEY_F7)
 var tools=g.hud.tools
 var dock=tools.dock(h)
 var previous=h.court()
 for page in [tools.ORDERS,tools.TRAIN,tools.BUILD]:
  var tab=tools.tab(h,page)
  check(dock.encloses(tab) and not previous.intersects(tab),"Command tab %d fits the King deck"%page)
  previous=tab
 check(not previous.intersects(h.city.button(h)) and dock.size.x==616,"City and orders share the tray width")
 check(tools.current(g.hud)==tools.CLOSED and not g.hud.city_bounds().has_area(),"King starts with trays folded")
 g.hud.sidebar_click(tools.tab(g.hud,tools.ORDERS).get_center(),3)
 check(g.hud.sidebar_click(g.hud.squad_box(2).get_center(),3) and g.army==2,"Compact King retains army buttons")
 for i in 4:
  check(g.hud.army_bounds().encloses(g.hud.squad_box(i)),"Squad button fits army strip %d"%i)
 check(not g.hud.sidebar_click(Vector2(100,690),3),"Shorter command panel releases battlefield clicks")
 check(not g.hud.sidebar_click(Vector2(g.hud.size.x-200,430),3),"Shorter population panel releases battlefield clicks")
 for page in [tools.TRAIN,tools.BUILD]:
  g.hud.sidebar_click(tools.tab(g.hud,page).get_center(),3)
  for j in tools.items(g.hud):
   var tile=tools.tile(g.hud,j)
   check(tile.has_area() and g.hud.city_bounds().encloses(tile),"Compact production tile fits")
   for other in tools.items(g.hud):
    if other!=j: check(not tools.tile(g.hud,other).intersects(tile),"Each tool has its own target")
 check(not g.hud.king_panel_at(Vector2(44,161)),"Hidden economy panel releases the field")
 key(KEY_F7)
 event.position=g.hud.CHAT_BUTTON.get_center()
 g._unhandled_input(event)
 check(g.comms.entry.visible and not g.roster and not g.options,"Chat opens from the shortcut strip")
 key(KEY_ESCAPE)
 event.shift_pressed=true
 g._unhandled_input(event)
 check(g.comms.entry.visible and g.comms.everyone,"Shift-click opens all chat")
 key(KEY_ESCAPE)
 g.queue_free()
 await refresh()
 quit(errors)
