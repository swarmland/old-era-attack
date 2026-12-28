from pathlib import Path
p=Path('playtest/watch.gd')
s=p.read_text().replace('const D="res://recordings/squad/"','''const DEFAULT_SESSION="squad"
var bookmarks=[]
var seek_to=-1
var rate=1.''').replace(' if event.keycode==KEY_ESCAPE: quit()', ''' if event.keycode==KEY_ESCAPE: quit()
 if event.keycode==KEY_TAB: rate=1. if rate>=4. else rate*2.
 if event.keycode in [KEY_LEFT,KEY_RIGHT] and bookmarks:
  seek_to=clampi(int(frame/20)+(15 if event.keycode==KEY_RIGHT else -15),0,bookmarks.size()-1)
  frozen=false''').replace(' var file=FileAccess.open(D+"game.bin",FileAccess.READ)',''' var session=args[3] if args.size()>3 else DEFAULT_SESSION
 if not session.is_valid_identifier() or camera_mode not in [-1,0,1,2,3]:
  quit(1)
  return
 var file=FileAccess.open("res://recordings/"+session+"/game.bin",FileAccess.READ)''').replace(' for skip in first:', ''' if not film:
  var index=0
  while file.get_position()+4<=file.get_length():
   if index%20==0: bookmarks.append(file.get_position())
   var n=file.get_32()
   file.seek(file.get_position()+n)
   index+=1
  file.seek(0)
 for skip in first:''').replace('  if frozen:', '''  if seek_to>=0:
   frame=seek_to*20
   file.seek(bookmarks[seek_to])
   seek_to=-1
   m.winner=-1
   end_frames=0
   role=-1
   cut=0
  if frozen:''').replace('else: await create_timer(.1).timeout','else: await create_timer(.1/rate).timeout')
p.write_text(s)
p=Path('playtest/export.py')
s=p.read_text().replace('import time','import sys\nimport time').replace('take = Path("recordings/squad")\ntemp = Path(".tmp/squad/film")','''session = sys.argv[1] if len(sys.argv) > 1 else "squad"
if not session.isidentifier() or not session.isascii():
    raise SystemExit("Use a local session name")
take = Path("recordings") / session
temp = Path(".tmp") / session / "film"''').replace('str(start), str(end)],','str(start), str(end), session],')
p.write_text(s)
p=Path('playtest/controller.gd')
s=p.read_text().replace('  if id==2 and a.spell: continue','''   if o.has("tonic") and m.Tonics.unlocked(a) and m.clock>=a.tonic_ready and a.gold>=m.Tonics.PRICE:
    issue(m,id,C.EMBER_TONIC+int(o.tonic))
  if id==2 and a.spell: continue''')
p.write_text(s)
