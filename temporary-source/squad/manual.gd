extends "res://playtest/watch.gd"
func _initialize():
 super._initialize()
 exercise.call_deferred()

func key(k):
 var event=InputEventKey.new()
 event.pressed=true
 event.keycode=k
 replay_input(event)

func exercise():
 await create_timer(.25).timeout
 for slot in 4:
  key(KEY_1+slot)
  await create_timer(.24).timeout
  print("role ",role," frame ",frame)
  if role!=slot:
   quit(1)
   return
 key(KEY_SPACE)
 await create_timer(.13).timeout
 var here=frame
 await create_timer(.25).timeout
 if frame!=here:
  quit(1)
  return
 key(KEY_RIGHT)
 await create_timer(.27).timeout
 print("Forward ",frame)
 if frame<300:
  quit(1)
  return
 key(KEY_LEFT)
 key(KEY_TAB)
 await create_timer(.2).timeout
 print("Back ",frame," rate ",rate)
 key(KEY_0)
 seek_to=bookmarks.size()-2
 await create_timer(5.).timeout
 print("Unexpected timeout")
 quit(1)
