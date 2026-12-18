extends Node
const Roster=preload("res://sim/roster.gd")

const CALLS=["Attack!","On my way","Defend!","Need help","Fall back!","Thanks!","Group up","To shrine!"]
const LIMIT=120
var game
var entry
var voice=preload("res://net/voice.gd").new()
var everyone=false
var wheel=false
var inspecting=false
var cursor=Vector2.ZERO
var offset=Vector2.ZERO
var history=[]
var deadlines={}
var notice=""
var until=0.

func _ready():
 game=get_parent()
 voice.name="Voice"
 add_child(voice)
 if game.dedicated:
  set_process(false)
  set_process_input(false)
  return
 entry=LineEdit.new()
 game.hud.add_child(entry)
 entry.hide()
 entry.max_length=LIMIT
 entry.size=Vector2(318,36)
 entry.add_theme_font_override("font",game.hud.body)
 entry.add_theme_font_size_override("font_size",16)
 entry.add_theme_color_override("font_color",game.hud.IVORY)
 var style=StyleBoxFlat.new()
 style.bg_color=game.hud.PANEL
 style.content_margin_left=8
 style.content_margin_right=8
 entry.add_theme_stylebox_override("normal",style)
 entry.text_submitted.connect(submit)

func busy():
 return inspecting or wheel or entry.visible

func active():
 if game.leaving: return false
 return game.me>=0 and not game.lobby.staging and game.sim.winner<0 and not game.build_open and not game.options and not game.roster and not game.hud.atlas.expanded

func close():
 voice.stop_mic()
 if not busy(): return
 entry.release_focus()
 entry.hide()
 entry.clear()
 wheel=false
 inspecting=false
 Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if active() and not game.eagle and Roster.mouse_look(game.player_role) else Input.MOUSE_MODE_VISIBLE
 if active() and not Roster.mouse_look(game.player_role) and get_window().has_focus(): game.hud.get_viewport().warp_mouse(cursor)
 game.suppress_fire=Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)

func reset():
 close()
 history.clear()
 deadlines.clear()
 until=0.
 voice.reset()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game and not game.dedicated: close()

func _process(_dt):
 if not active(): close()
 elif entry.visible:
  entry.position=game.hud.size-Vector2(348,228)
  if not entry.has_focus(): entry.grab_focus()

func selected():
 if offset.length()<48: return -1
 return posmod(roundi((offset.angle()+PI/2)*8/TAU),8)

func handle(e):
 if e is InputEventKey and e.keycode==KEY_X and not e.pressed: voice.stop_mic()
 if not active(): return false
 if busy():
  if e is InputEventKey and e.pressed and e.keycode==KEY_ESCAPE: close()
  elif inspecting and e is InputEventKey and e.keycode==KEY_F1 and not e.pressed: close()
  elif wheel:
   if e is InputEventMouseMotion: offset=(offset+e.relative).limit_length(162)
   if e is InputEventKey and e.keycode==KEY_C and not e.pressed:
    var choice=selected()
    close()
    if choice>=0:
     send(CALLS[choice],false)
     if choice==3: game.issue(game.sim.Bots.CALL,Vector2.ZERO)
  return true
 if not e is InputEventKey or not e.pressed or e.echo: return false
 match e.keycode:
  KEY_X: voice.start_mic()
  KEY_J:
   if game.player_role==Roster.KING and not e.shift_pressed: return false
   voice.toggle()
  KEY_F1:
   voice.stop_mic()
   game._cancel_pointer_gestures()
   cursor=game.hud.get_local_mouse_position()
   inspecting=true
   Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  KEY_ENTER,KEY_KP_ENTER,KEY_C:
   if game.tutorial and game.tutorial.step==game.Tutorial.DONE and e.keycode!=KEY_C: return false
   open_chat(e.shift_pressed,e.keycode==KEY_C)
  _: return false
 return true

func open_chat(all_chat=false,calls=false):
 voice.stop_mic()
 game._cancel_pointer_gestures()
 game.placement=-1
 cursor=game.hud.get_local_mouse_position()
 wheel=calls
 offset=Vector2.ZERO
 if wheel: Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
 else:
  everyone=all_chat
  Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
  entry.placeholder_text="Message everyone" if everyone else "Message teammates"
  entry.show()
  entry.grab_focus()

func inform(msg):
 notice=msg
 until=game.elapsed+2.

func submit(value):
 close()
 send(value,everyone)

func send(value,all_chat):
 if game.mode=="join": request_text.rpc_id(1,value,all_chat)
 else: relay(game.me,value,all_chat)

@rpc("any_peer","call_remote","reliable",3)
func request_text(value:String,all_chat:bool):
 var peer=multiplayer.get_remote_sender_id()
 if game.mode=="host" and game.peers.has(peer): relay(game.peers[peer],value,all_chat)

func relay(slot,value,all_chat):
 if game.sim.winner>=0 or value.length()>LIMIT: return
 value=value.strip_escapes().strip_edges()
 if value.is_empty() or game.elapsed<deadlines.get(slot,0.): return
 deadlines[slot]=game.elapsed+.4
 if game.me>=0 and (all_chat or Roster.allies(slot,game.me)): receive_text(slot,value,all_chat)
 for peer in game.peers:
  if all_chat or Roster.allies(slot,game.peers[peer]): receive_text.rpc_id(peer,slot,value,all_chat)

@rpc("authority","call_remote","reliable",3)
func receive_text(slot:int,value:String,all_chat:bool):
 history.append({slot=slot,text=value,global_chat=all_chat,time=game.elapsed})
 if history.size()>12: history.pop_front()
 if slot!=game.me: game.sound.cue("click",-20)

# Intercept focus traversal while typing so Tab never strands an open chat.
func _input(e):
 if entry.visible and e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_TAB]:
  if e.keycode==KEY_ESCAPE: close()
  get_viewport().set_input_as_handled()
