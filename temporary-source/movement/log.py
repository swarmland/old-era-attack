from edit import edit
edit("graphics_check.gd",("var game\nvar failed=false",'''# Godot can continue drawing after a failed canvas polygon or an exception
# in a HUD callback. Make the test process fail on those errors too.
class CheckLog extends Logger:
 var error=false
 func _log_error(_function:String,_file:String,_line:int,_code:String,_rationale:String,
   _editor_notify:bool,error_type:int,_backtraces:Array[ScriptBacktrace])->void:
  if error_type!=Logger.ERROR_TYPE_WARNING: error=true

var report_log=CheckLog.new()
var game
var failed=false'''),(' var ferry=sim.spawn("transport",0,points[2])',' var ferry=sim.spawn("transport",0,points[2])\n ferry.aboard=0\n ferry.heavy=false'),(' game=load("res://main.tscn")',' OS.add_logger(report_log)\n game=load("res://main.tscn")'),(' frame_number+=1',' if report_log.error: failed=true\n frame_number+=1'),(' if not failed: print("Graphics checks complete")',' OS.remove_logger(report_log)\n failed=failed or report_log.error\n if not failed: print("Graphics checks complete")'))
